# Agent Guidelines

Instructions for AI coding agents working on this repository.

## Repository Structure

- `lib/` — Core `@preview/haw-hamburg` Typst package (`lib.typ`, `template.typ`, `translations.typ`, `figures.typ`, `utils.typ`, `pages/`, `assets/`).
- `templates/` — Dedicated Typst Universe starter packages (`bachelor-thesis`, `master-thesis`, `report`, `expose`) that re-export from `@preview/haw-hamburg`.
- `examples/` — Local example documents importing `../../lib/lib.typ` directly, plus committed reference PDFs (`examples/*/main.pdf`).
- `typst.toml` — Shared package metadata merged into every package by `generate_releases.py`.
- `generate_new_version.py` / `generate_releases.py` — Release scripts (for maintainers cutting a release, not for normal PRs).

## Core Rules

1. **Match the HAW Hamburg LaTeX templates.** Layout, cover geometry, typography, and wording follow the official HAW Hamburg Informatik LaTeX templates (`template-latex_std` and `template-latex_termpaper`), available at https://thomas-lehmann.inf.haw-hamburg.de/batemplate/. Do not make unrequested cosmetic redesigns or alter cover placement/margins without verifying against the LaTeX reference.
2. **Keep diffs minimal and focused.** Solve only the stated issue. Do not bundle unrelated refactors, formatting sweeps, speculative helpers, or unused parameters.
3. **Zero external dependencies in `lib/`.** Do not add `@preview/...` imports to `lib/`. Starter-only packages like `glossarium` belong in `templates/*/src/dependencies.typ` and `examples/*/dependencies.typ`.
4. **Stay bilingual (`en` and `de`).** Every user-facing string in `lib/` must support both English and German via `lib/translations.typ` and avoid hard line breaks inside paragraph strings.
5. **Keep public APIs consistent.** New template parameters or helpers exported from `lib/lib.typ` should be forwarded cleanly from all applicable public functions (`report`, `expose`, `bachelor-thesis`, `master-thesis`) and re-exported in `templates/*/lib.typ` where appropriate.
6. **Do not bump versions.** Never run `generate_new_version.py` or edit version numbers in `typst.toml` / `@preview/...` imports in a feature or bugfix PR.
7. **Keep `CHANGELOG.md` concise and consistent.** Add only short, one-line, user-facing bullets under `## Unreleased` (create the `## Unreleased` heading at the top if missing), matching the existing style and credit format (e.g. `- Fix XYZ (#12) Thanks @username!`). Omit internal tooling or CI-only changes.

## Required Verification

Before finishing any change:

1. Compile every example with Typst (requires version matching `compiler` in `typst.toml`):
   ```bash
   for dir in examples/*/; do
     typst compile --root . "${dir}main.typ" /tmp/out.pdf
   done
   ```
2. Run visual regression tests if present in the repo:
   ```bash
   python3 tests/run_tests.py
   ```
   - Visually inspect any diff in `tests/output/report.html` before accepting it.
   - Only run `python3 tests/run_tests.py --update` when visual changes are intentional, and explain every changed page in the PR description.
   - Never blindly `--update` snapshots to silence a failing test.
3. Test both `language: "en"` and `language: "de"` plus optional/empty fields (`none`, `""`, `()`) when modifying `lib/pages/` or `lib/template.typ`.
4. If touching packaging files, run `python3 generate_releases.py`, verify the generated `typst.toml` files parse cleanly, and remove `generated/` afterward.

## PR & AI Hygiene

- **Keep PR descriptions short and concise.** Write a few plain sentences or brief bullets covering what changed and why—no walls of AI-generated boilerplate, filler prose, or verbose summaries that no human would read.
- Clearly disclose AI assistance in the PR description (tools/models used and what was verified by a human).
- Do not commit temporary files, scratch outputs, or `generated/`.
- Do not push branches, force-push, or open PRs unless explicitly asked.
