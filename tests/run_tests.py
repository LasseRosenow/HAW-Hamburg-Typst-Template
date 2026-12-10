#!/usr/bin/env python3
"""Visual regression test runner for HAW Hamburg Typst Template.

Renders all example documents (`examples/*/main.typ`) and edge-case test files
(`tests/cases/*.typ`) to PNG using `typst compile --ignore-system-fonts` and
compares every page pixel-by-pixel against reference snapshots in
`tests/snapshots/`.

Usage:
  python3 tests/run_tests.py                  # Run all visual tests
  python3 tests/run_tests.py --filter expose  # Run matching test cases only
  python3 tests/run_tests.py --update         # Update reference snapshots
"""

from __future__ import annotations

import argparse
import html
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib
from dataclasses import dataclass, field
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
EXAMPLES_DIR = REPO_ROOT / "examples"
CASES_DIR = REPO_ROOT / "tests" / "cases"
SNAPSHOTS_DIR = REPO_ROOT / "tests" / "snapshots"
OUTPUT_DIR = REPO_ROOT / "tests" / "output"
PPI = 100

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


# ---------------------------------------------------------------------------
# Minimal pure-Python PNG decoder / encoder (zero third-party dependencies)
# ---------------------------------------------------------------------------


def _paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa = abs(p - a)
    pb = abs(p - b)
    pc = abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def decode_png_rgba(data: bytes) -> tuple[int, int, bytearray]:
    """Decode an 8-bit non-interlaced PNG into (width, height, rgba_bytes)."""
    if not data.startswith(PNG_SIGNATURE):
        raise ValueError("Not a PNG file")

    pos = 8
    width = height = bit_depth = color_type = interlace = 0
    idat_parts: list[bytes] = []

    while pos < len(data):
        length, chunk_type = struct.unpack(">I4s", data[pos : pos + 8])
        chunk_data = data[pos + 8 : pos + 8 + length]
        pos += 12 + length

        if chunk_type == b"IHDR":
            width, height, bit_depth, color_type, _, _, interlace = struct.unpack(
                ">IIBBBBB", chunk_data
            )
        elif chunk_type == b"IDAT":
            idat_parts.append(chunk_data)
        elif chunk_type == b"IEND":
            break

    if bit_depth != 8 or interlace != 0:
        raise ValueError(
            f"Unsupported PNG format (bit_depth={bit_depth}, interlace={interlace})"
        )

    channels_by_type = {0: 1, 2: 3, 4: 2, 6: 4}
    if color_type not in channels_by_type:
        raise ValueError(f"Unsupported PNG color_type={color_type}")
    bpp = channels_by_type[color_type]

    raw = zlib.decompress(b"".join(idat_parts))
    stride = width * bpp
    recon = bytearray(height * stride)

    src = 0
    for y in range(height):
        filt = raw[src]
        src += 1
        row_start = y * stride
        prev_start = (y - 1) * stride

        if filt == 0:  # None
            recon[row_start : row_start + stride] = raw[src : src + stride]
        elif filt == 1:  # Sub
            for i in range(stride):
                left = recon[row_start + i - bpp] if i >= bpp else 0
                recon[row_start + i] = (raw[src + i] + left) & 0xFF
        elif filt == 2:  # Up
            if y == 0:
                recon[row_start : row_start + stride] = raw[src : src + stride]
            else:
                for i in range(stride):
                    recon[row_start + i] = (raw[src + i] + recon[prev_start + i]) & 0xFF
        elif filt == 3:  # Average
            for i in range(stride):
                left = recon[row_start + i - bpp] if i >= bpp else 0
                up = recon[prev_start + i] if y > 0 else 0
                recon[row_start + i] = (raw[src + i] + ((left + up) >> 1)) & 0xFF
        elif filt == 4:  # Paeth
            for i in range(stride):
                left = recon[row_start + i - bpp] if i >= bpp else 0
                up = recon[prev_start + i] if y > 0 else 0
                up_left = recon[prev_start + i - bpp] if (y > 0 and i >= bpp) else 0
                recon[row_start + i] = (
                    raw[src + i] + _paeth(left, up, up_left)
                ) & 0xFF
        else:
            raise ValueError(f"Unknown PNG filter type {filt}")

        src += stride

    if color_type == 6:
        return width, height, recon

    # Convert Gray / GrayAlpha / RGB to RGBA
    rgba = bytearray(width * height * 4)
    if color_type == 2:  # RGB
        for i in range(width * height):
            rgba[i * 4 : i * 4 + 3] = recon[i * 3 : i * 3 + 3]
            rgba[i * 4 + 3] = 255
    elif color_type == 0:  # Gray
        for i in range(width * height):
            v = recon[i]
            rgba[i * 4 : i * 4 + 4] = bytes((v, v, v, 255))
    elif color_type == 4:  # GrayAlpha
        for i in range(width * height):
            v = recon[i * 2]
            a = recon[i * 2 + 1]
            rgba[i * 4 : i * 4 + 4] = bytes((v, v, v, a))
    return width, height, rgba


def encode_png_rgba(width: int, height: int, rgba: bytes | bytearray) -> bytes:
    """Encode an 8-bit RGBA buffer to a valid PNG byte string."""

    def chunk(chunk_type: bytes, payload: bytes) -> bytes:
        crc = zlib.crc32(chunk_type + payload) & 0xFFFFFFFF
        return struct.pack(">I", len(payload)) + chunk_type + payload + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    stride = width * 4
    rows = bytearray((stride + 1) * height)
    for y in range(height):
        dst = y * (stride + 1)
        rows[dst] = 0  # Filter type 0 (None)
        rows[dst + 1 : dst + 1 + stride] = rgba[y * stride : (y + 1) * stride]

    compressed = zlib.compress(bytes(rows), level=6)
    return (
        PNG_SIGNATURE
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", compressed)
        + chunk(b"IEND", b"")
    )


def compare_pngs(
    expected_path: Path, actual_path: Path
) -> tuple[bool, int, int, int, bytes | None]:
    """Compare two PNGs pixel-by-pixel.

    Returns:
      (identical, changed_pixels, total_pixels, max_delta, diff_png_bytes_or_none)
    """
    exp_bytes = expected_path.read_bytes()
    act_bytes = actual_path.read_bytes()

    # Fast path: identical file bytes
    if exp_bytes == act_bytes:
        return True, 0, 0, 0, None

    ew, eh, exp_rgba = decode_png_rgba(exp_bytes)
    aw, ah, act_rgba = decode_png_rgba(act_bytes)

    if (ew, eh) != (aw, ah):
        # Dimension mismatch: compose a red-tinted canvas of max bounds
        mw, mh = max(ew, aw), max(eh, ah)
        diff = bytearray(mw * mh * 4)
        for i in range(0, len(diff), 4):
            diff[i : i + 4] = b"\xef\x44\x44\xff"
        return False, mw * mh, mw * mh, 255, encode_png_rgba(mw, mh, diff)

    if exp_rgba == act_rgba:
        return True, 0, ew * eh, 0, None

    total = ew * eh
    changed = 0
    max_delta = 0
    diff = bytearray(total * 4)

    for idx in range(0, total * 4, 4):
        er, eg, eb, ea = exp_rgba[idx], exp_rgba[idx + 1], exp_rgba[idx + 2], exp_rgba[idx + 3]
        ar, ag, ab, aa = act_rgba[idx], act_rgba[idx + 1], act_rgba[idx + 2], act_rgba[idx + 3]
        d = max(abs(er - ar), abs(eg - ag), abs(eb - ab), abs(ea - aa))
        if d > 0:
            changed += 1
            if d > max_delta:
                max_delta = d
            # Highlight changed pixels in bright red
            diff[idx] = 239
            diff[idx + 1] = 35
            diff[idx + 2] = 60
            diff[idx + 3] = 255
        else:
            # Fade unchanged pixels toward white so differences pop visually
            gray = (er * 77 + eg * 150 + eb * 29) >> 8
            faded = 255 - ((255 - gray) // 4)
            diff[idx] = faded
            diff[idx + 1] = faded
            diff[idx + 2] = faded
            diff[idx + 3] = 255

    return False, changed, total, max_delta, encode_png_rgba(ew, eh, diff)


# ---------------------------------------------------------------------------
# Test discovery, execution, and reporting
# ---------------------------------------------------------------------------


@dataclass
class PageDiff:
    page_name: str
    kind: str  # "changed", "added", "removed"
    changed_pixels: int = 0
    total_pixels: int = 0
    max_delta: int = 0
    expected_rel: str | None = None
    actual_rel: str | None = None
    diff_rel: str | None = None


@dataclass
class CaseResult:
    name: str
    source: Path
    status: str  # "passed", "failed", "updated", "error"
    page_count: int = 0
    error: str | None = None
    diffs: list[PageDiff] = field(default_factory=list)


def discover_cases(filter_text: str | None = None) -> list[tuple[str, Path]]:
    cases: list[tuple[str, Path]] = []

    if EXAMPLES_DIR.exists():
        for entry in sorted(EXAMPLES_DIR.iterdir()):
            main_typ = entry / "main.typ"
            if entry.is_dir() and main_typ.exists():
                cases.append((f"examples/{entry.name}", main_typ))

    if CASES_DIR.exists():
        for entry in sorted(CASES_DIR.glob("*.typ")):
            cases.append((f"cases/{entry.stem}", entry))

    if filter_text:
        cases = [(name, path) for name, path in cases if filter_text in name]

    return cases


def compile_to_pngs(source: Path, out_dir: Path) -> list[Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    pattern = out_dir / "raw-{p}.png"
    cmd = [
        "typst",
        "compile",
        "--root",
        str(REPO_ROOT),
        "--ignore-system-fonts",
        "--format",
        "png",
        "--ppi",
        str(PPI),
        str(source),
        str(pattern),
    ]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr.strip() or proc.stdout.strip() or "typst compile failed")

    # Normalize to fixed 3-digit zero-padded names so adding page 10 never renames pages 1-9.
    pages: list[Path] = []
    for raw_file in out_dir.glob("raw-*.png"):
        page_num = int(raw_file.stem.split("-", 1)[1])
        normalized = out_dir / f"page-{page_num:03d}.png"
        raw_file.rename(normalized)
        pages.append(normalized)
    return sorted(pages)


def run_case(name: str, source: Path, update: bool, report_dir: Path) -> CaseResult:
    snap_dir = SNAPSHOTS_DIR / name

    with tempfile.TemporaryDirectory() as tmp:
        tmp_dir = Path(tmp)
        try:
            actual_pages = compile_to_pngs(source, tmp_dir)
        except RuntimeError as exc:
            return CaseResult(name=name, source=source, status="error", error=str(exc))

        if update:
            if snap_dir.exists():
                shutil.rmtree(snap_dir)
            snap_dir.mkdir(parents=True, exist_ok=True)
            for page in actual_pages:
                shutil.copy2(page, snap_dir / page.name)
            return CaseResult(
                name=name, source=source, status="updated", page_count=len(actual_pages)
            )

        expected_pages = sorted(snap_dir.glob("page-*.png")) if snap_dir.exists() else []
        expected_map = {p.name: p for p in expected_pages}
        actual_map = {p.name: p for p in actual_pages}
        all_names = sorted(set(expected_map) | set(actual_map))

        diffs: list[PageDiff] = []
        case_out = report_dir / name

        for page_name in all_names:
            exp = expected_map.get(page_name)
            act = actual_map.get(page_name)

            if exp is None and act is not None:
                case_out.mkdir(parents=True, exist_ok=True)
                act_dst = case_out / f"actual-{page_name}"
                shutil.copy2(act, act_dst)
                diffs.append(
                    PageDiff(
                        page_name=page_name,
                        kind="added",
                        actual_rel=str(act_dst.relative_to(report_dir)),
                    )
                )
            elif act is None and exp is not None:
                case_out.mkdir(parents=True, exist_ok=True)
                exp_dst = case_out / f"expected-{page_name}"
                shutil.copy2(exp, exp_dst)
                diffs.append(
                    PageDiff(
                        page_name=page_name,
                        kind="removed",
                        expected_rel=str(exp_dst.relative_to(report_dir)),
                    )
                )
            elif exp is not None and act is not None:
                same, changed, total, max_delta, diff_png = compare_pngs(exp, act)
                if not same:
                    case_out.mkdir(parents=True, exist_ok=True)
                    exp_dst = case_out / f"expected-{page_name}"
                    act_dst = case_out / f"actual-{page_name}"
                    diff_dst = case_out / f"diff-{page_name}"
                    shutil.copy2(exp, exp_dst)
                    shutil.copy2(act, act_dst)
                    if diff_png is not None:
                        diff_dst.write_bytes(diff_png)
                    diffs.append(
                        PageDiff(
                            page_name=page_name,
                            kind="changed",
                            changed_pixels=changed,
                            total_pixels=total,
                            max_delta=max_delta,
                            expected_rel=str(exp_dst.relative_to(report_dir)),
                            actual_rel=str(act_dst.relative_to(report_dir)),
                            diff_rel=str(diff_dst.relative_to(report_dir)),
                        )
                    )

        return CaseResult(
            name=name,
            source=source,
            status="passed" if not diffs else "failed",
            page_count=len(actual_pages),
            diffs=diffs,
        )


def write_html_report(results: list[CaseResult], report_dir: Path) -> Path:
    report_path = report_dir / "report.html"
    sections: list[str] = []

    for res in results:
        if res.status == "error":
            sections.append(
                f"<section class='case'><h2>{html.escape(res.name)} "
                f"<span class='badge bad'>compile error</span></h2>"
                f"<pre>{html.escape(res.error or '')}</pre></section>"
            )
            continue

        if not res.diffs:
            continue

        cards: list[str] = []
        for d in res.diffs:
            if d.kind == "changed":
                pct = (d.changed_pixels / d.total_pixels * 100) if d.total_pixels else 0.0
                meta = f"{d.changed_pixels:,} px changed ({pct:.3f}%), max delta {d.max_delta}"
                panes = (
                    f"<figure><figcaption>Expected</figcaption><img src='{html.escape(d.expected_rel or '')}'></figure>"
                    f"<figure><figcaption>Pixel Diff</figcaption><img src='{html.escape(d.diff_rel or '')}'></figure>"
                    f"<figure><figcaption>Actual</figcaption><img src='{html.escape(d.actual_rel or '')}'></figure>"
                )
            elif d.kind == "added":
                meta = "New page (not in baseline snapshot)"
                panes = (
                    "<figure class='empty'><figcaption>Expected</figcaption><div>(none)</div></figure>"
                    "<figure class='empty'><figcaption>Pixel Diff</figcaption><div>(added)</div></figure>"
                    f"<figure><figcaption>Actual</figcaption><img src='{html.escape(d.actual_rel or '')}'></figure>"
                )
            else:
                meta = "Page removed (missing from actual render)"
                panes = (
                    f"<figure><figcaption>Expected</figcaption><img src='{html.escape(d.expected_rel or '')}'></figure>"
                    "<figure class='empty'><figcaption>Pixel Diff</figcaption><div>(removed)</div></figure>"
                    "<figure class='empty'><figcaption>Actual</figcaption><div>(none)</div></figure>"
                )

            cards.append(
                f"<div class='page-card'>"
                f"<div class='page-head'><strong>{html.escape(d.page_name)}</strong>"
                f"<span class='badge bad'>{html.escape(d.kind)}</span>"
                f"<span class='meta'>{html.escape(meta)}</span></div>"
                f"<div class='grid'>{panes}</div></div>"
            )

        sections.append(
            f"<section class='case'><h2>{html.escape(res.name)} "
            f"<span class='badge bad'>{len(res.diffs)} page(s) differed</span></h2>"
            + "\n".join(cards)
            + "</section>"
        )

    doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Visual Regression Diff Report</title>
<style>
  body {{ font-family: system-ui, -apple-system, sans-serif; margin: 24px; background: #f8fafc; color: #0f172a; }}
  h1 {{ margin: 0 0 8px; font-size: 22px; }}
  .hint {{ margin: 0 0 24px; color: #475569; }}
  code {{ background: #e2e8f0; padding: 2px 6px; border-radius: 4px; }}
  .case {{ margin-bottom: 28px; }}
  .case h2 {{ font-size: 17px; margin: 0 0 12px; display: flex; align-items: center; gap: 8px; }}
  .badge {{ font-size: 11px; font-weight: 600; padding: 2px 8px; border-radius: 999px; text-transform: uppercase; }}
  .badge.bad {{ background: #fee2e2; color: #b91c1c; }}
  .page-card {{ background: #fff; border: 1px solid #cbd5e1; border-radius: 8px; padding: 14px; margin-bottom: 16px; }}
  .page-head {{ display: flex; align-items: center; gap: 10px; margin-bottom: 10px; flex-wrap: wrap; }}
  .meta {{ color: #475569; font-size: 13px; }}
  .grid {{ display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px; }}
  figure {{ margin: 0; border: 1px solid #e2e8f0; border-radius: 6px; overflow: hidden; background: #fff; }}
  figcaption {{ padding: 6px 10px; font-size: 12px; font-weight: 600; background: #f1f5f9; border-bottom: 1px solid #e2e8f0; }}
  figure img {{ display: block; width: 100%; height: auto; }}
  figure.empty div {{ padding: 48px 16px; text-align: center; color: #94a3b8; }}
  pre {{ background: #1e293b; color: #f8fafc; padding: 12px; border-radius: 6px; overflow-x: auto; }}
</style>
</head>
<body>
  <h1>Visual Regression Diff Report</h1>
  <p class="hint">Review each changed page below. If the changes are intentional, run <code>python3 tests/run_tests.py --update</code> and commit the updated snapshots.</p>
  {"".join(sections)}
</body>
</html>
"""
    report_path.write_text(doc, encoding="utf-8")
    return report_path


def write_github_summary(results: list[CaseResult]) -> None:
    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if not summary_path:
        return

    lines = ["## Visual Regression Test Summary", "", "| Case | Status | Pages | Details |", "| --- | --- | ---: | --- |"]
    for res in results:
        if res.status == "passed":
            icon, details = "PASS", "All pages match baseline"
        elif res.status == "updated":
            icon, details = "UPDATED", "Baseline updated"
        elif res.status == "error":
            icon, details = "ERROR", (res.error or "").splitlines()[0]
        else:
            icon = "FAIL"
            details = ", ".join(f"{d.page_name} ({d.kind})" for d in res.diffs)
        lines.append(f"| `{res.name}` | {icon} | {res.page_count} | {details} |")

    if any(r.status in ("failed", "error") for r in results):
        lines.extend(
            [
                "",
                "Download the **`visual-diff-report`** workflow artifact and open `report.html` to inspect side-by-side diffs.",
                "If the visual changes are intentional, run `python3 tests/run_tests.py --update` and commit the updated snapshots.",
            ]
        )

    with open(summary_path, "a", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")


def main() -> int:
    parser = argparse.ArgumentParser(description="Run Typst visual regression tests.")
    parser.add_argument(
        "--update",
        action="store_true",
        help="Update baseline reference snapshots in tests/snapshots/.",
    )
    parser.add_argument(
        "--filter",
        default=None,
        help="Only run cases whose name contains this substring.",
    )
    args = parser.parse_args()

    cases = discover_cases(args.filter)
    if not cases:
        print("No matching test cases found.", file=sys.stderr)
        return 1

    if not args.update:
        if OUTPUT_DIR.exists():
            shutil.rmtree(OUTPUT_DIR)
        OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    results: list[CaseResult] = []
    for name, source in cases:
        res = run_case(name, source, update=args.update, report_dir=OUTPUT_DIR)
        results.append(res)

        if res.status == "passed":
            print(f"  PASS    {res.name} ({res.page_count} pages)")
        elif res.status == "updated":
            print(f"  UPDATE  {res.name} ({res.page_count} pages)")
        elif res.status == "error":
            print(f"  ERROR   {res.name}: {res.error}")
        else:
            print(f"  FAIL    {res.name} ({len(res.diffs)}/{res.page_count} pages differed)")
            for d in res.diffs:
                if d.kind == "changed":
                    pct = (d.changed_pixels / d.total_pixels * 100) if d.total_pixels else 0.0
                    print(
                        f"            - {d.page_name}: {d.changed_pixels:,} px changed ({pct:.3f}%, max delta {d.max_delta})"
                    )
                else:
                    print(f"            - {d.page_name}: {d.kind}")

    write_github_summary(results)

    failed = [r for r in results if r.status in ("failed", "error")]
    if failed:
        report_path = write_html_report(results, OUTPUT_DIR)
        print(f"\nVisual regression test failed ({len(failed)}/{len(results)} cases).")
        print(f"Diff report: {report_path.relative_to(REPO_ROOT)}")
        print("If these changes are intentional, run: python3 tests/run_tests.py --update")
        return 1

    if not args.update and OUTPUT_DIR.exists():
        shutil.rmtree(OUTPUT_DIR)

    action = "Updated" if args.update else "Passed"
    print(f"\n{action} {len(results)}/{len(results)} visual test cases.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
