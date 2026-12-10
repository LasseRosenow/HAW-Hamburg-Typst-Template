# Contributing

Thanks for helping improve the HAW Hamburg Typst Template!

## Guiding Principle

This template aims to stay faithful to the official **HAW Hamburg** (Faculty of Computer Science and Digital Society) LaTeX templates (`template-latex_std` and `template-latex_termpaper`). Before proposing layout, spacing, or wording changes, please check how the official LaTeX templates handle it.

## Local Setup

1. Install [Typst](https://github.com/typst/typst) matching the minimum version in [`typst.toml`](typst.toml).
2. Edit files in `lib/` and test against the local examples in `examples/` (which import `../../lib/lib.typ` directly):
   ```bash
   for dir in examples/*/; do
     typst compile --root . "${dir}main.typ" /tmp/out.pdf
   done
   ```
3. Run the visual regression tests (if `tests/run_tests.py` is present on your branch):
   ```bash
   python3 tests/run_tests.py
   ```
   - On visual differences, open `tests/output/report.html` and review every changed page.
   - Only run `python3 tests/run_tests.py --update` if the visual change is intentional, and describe why those pages changed in your PR.

## Pull Request Guidelines

- **One topic per PR.** Keep changes focused and minimal—avoid mixing bug fixes with unrelated refactors or formatting sweeps.
- **Short PR descriptions.** Keep descriptions brief and to the point (what changed, why, and any visual diffs)—avoid walls of filler or verbose AI-generated text that no human wants to read.
- **Test both languages.** If you touch `lib/pages/`, `lib/template.typ`, or `lib/translations.typ`, check both `language: "en"` and `language: "de"`, as well as missing/empty optional fields.
- **Keep `lib/` dependency-free.** Do not introduce external `@preview/...` dependencies into `lib/` without discussing it in an issue first.
- **Changelog entries.** For user-facing changes, add a short one-line bullet under `## Unreleased` in [`CHANGELOG.md`](CHANGELOG.md) (create `## Unreleased` at the top if missing), matching the existing style and credit format (e.g. `- Add XYZ (#12) Thanks @username!`). Omit internal CI/tooling changes, and do not bump version numbers or run `generate_new_version.py`—maintainers handle releases.
- **Example PDFs.** Only recompile `examples/*/main.pdf` if your change intentionally affects the rendered examples.

## AI Usage Policy

AI coding tools are allowed, but **you are responsible for every line in your PR**:

- **Disclose AI usage** in the PR description (which tool/model was used and to what extent).
- **Keep AI-written descriptions brief.** Don't submit bloated, generic AI-generated PR summaries—keep the text short, direct, and easy for a human reviewer to scan.
- **Review and verify everything yourself.** Compile the examples, inspect the rendered PDF/PNG output with your own eyes, and check that no unrelated files or speculative abstractions slipped in.
- **No unreviewed AI dumps.** PRs that appear unreviewed, fail basic compilation/visual checks, or ignore repository conventions (see [`AGENTS.md`](AGENTS.md)) may be closed without review.
