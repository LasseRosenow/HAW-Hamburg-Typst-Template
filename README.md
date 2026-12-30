# HAW Hamburg Typst Template

This is an **`unofficial`** template for writing a report or thesis in the `HAW Hamburg` Faculty of `Computer Science and Digital Society` style using [Typst](https://github.com/typst/typst).

## Usage

To use this package just add the following code to your [Typst](https://github.com/typst/typst) document:

### Report

```typst
#import "@preview/haw-hamburg:0.13.0": report

#show: report.with(
  language: "en",
  title: "Example title",
  author: "Example author",
  faculty: "Computer Science and Digital Society",
)
```

### Bachelor Thesis

```typst
#import "@preview/haw-hamburg:0.13.0": bachelor-thesis

#show: bachelor-thesis.with(
  language: "en",

  title-de: "Beispiel Titel",
  keywords-de: ("Stichwort", "Wichtig", "Super"),
  abstract-de: "Beispiel Zusammenfassung",

  title-en: "Example title",
  keywords-en: ("Keyword", "Important", "Super"),
  abstract-en: "Example abstract",

  author: "Example author",
  faculty: "Computer Science and Digital Society",
  study-course: "Bachelor of Science Informatik Technischer Systeme",
  supervisors: ("Prof. Dr. Example", "Prof. Dr. Example"),
  submission-date: datetime(year: 1948, month: 12, day: 10),
)
```

### Master Thesis

```typst
#import "@preview/haw-hamburg:0.13.0": master-thesis

#show: master-thesis.with(
  language: "en",

  title-de: "Beispiel Titel",
  keywords-de: ("Stichwort", "Wichtig", "Super"),
  abstract-de: "Beispiel Zusammenfassung",

  title-en: "Example title",
  keywords-en: ("Keyword", "Important", "Super"),
  abstract-en: "Example abstract",

  author: "The Computer",
  faculty: "Computer Science and Digital Society",
  study-course: "Master of Science Computer Science",
  supervisors: ("Prof. Dr. Example", "Prof. Dr. Example"),
  submission-date: datetime(year: 1948, month: 12, day: 10),
)
```

### Exposé

```typst
#import "@preview/haw-hamburg:0.13.0": expose

#show: expose.with(
  language: "en",
  title: "Example title",
  keywords: ("Keyword", "Important", "Super"),
  author: "Example author",
  faculty: "Computer Science and Digital Society",
  supervisors: ("Prof. Dr. Example", "Prof. Dr. Example"),
  submission-date: datetime(year: 1948, month: 12, day: 10),
)
```

## Optional Parameters & Helpers

All template functions (`report`, `expose`, `bachelor-thesis`, `master-thesis`) accept the following optional parameters:

| Parameter | Default | Description |
| --- | --- | --- |
| `author` | `""` | Name of the author or an array of names for group work. |
| `supervisors` | `()` | Single examiner string/content or an array of up to two examiners. |
| `submission-date` | `none` | `datetime` printed on the cover / title page and stored in PDF metadata. |
| `two-sided` | `false` | Theses only: layout for double-sided printing, with mirrored margins and every part of the front matter on a right-hand page. |
| `before-content` | `none` | Content inserted after the front-matter lists and before page 1 (e.g. list of abbreviations). |
| `after-content` | `none` | Content appended after the main body (e.g. glossary, bibliography, appendix, declaration). |
| `table-of-contents` | `true` | Toggle the table of contents. |
| `list-of-figures` | `true` (theses) / `false` (report, exposé) | Toggle the list of figures (only shown if figures exist). |
| `list-of-tables` | `true` (theses) / `false` (report, exposé) | Toggle the list of tables (only shown if tables exist). |
| `listings` | `true` (theses) / `false` (report, exposé) | Toggle the list of code listings (only shown if raw figures exist). |

Like in the LaTeX templates, figures, tables and listings are numbered per chapter in theses (`Figure 2.1`) and continuously in reports and exposés (`Figure 1`).

Additional exported helpers:

- **`appendix(body)`** — Switches headings to `A.1` numbering with localized `Appendix` / `Anhang` supplements and numbers figures per appendix chapter (`A.1`, `A.2`, ...).
- **`declaration-of-independent-processing`** — Adds the localized HAW Hamburg Declaration of Independent Processing (*Erklärung zur selbständigen Bearbeitung*). Place it inside `after-content` or at the end of your document.

## How to Compile

This project contains an example setup that splits individual chapters into different files.\
This can cause problems when using references etc.\
These problems can be avoided by following these steps:

- Make sure to always compile your `main.typ` file which includes all of your chapters for references to work correctly.
- **CLI**:
  - Install [Typst](https://github.com/typst/typst) on your system.
  - Open the terminal and run: `typst compile main.typ`.
- **VSCode**:
  - Install the [Tinymist Typst](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist) extension.
  - Make sure to start the `PDF` or `Live Preview` only from within your `main.typ` file.
  - References and the language server in general only work correctly when the `Live Preview` of the `main.typ` file is running in the background.
  - If problems occur it usually helps to close the preview and restart it from your `main.typ` file.

## Examples

Examples can be found inside of the [templates](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/main/templates) directory

- For Bachelor theses see: [Bachelor thesis example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/main/templates/bachelor-thesis/src)
- For Master theses see: [Master thesis example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/main/templates/master-thesis/src)
- For reports see: [Report example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/main/templates/report/src)
- For exposés see: [Expose example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/main/templates/expose/src)

## Development & Visual Tests

All examples (`examples/*/main.typ`) and edge-case tests (`tests/cases/*.typ`) are covered by pixel-exact visual regression tests using Typst's bundled fonts (`--ignore-system-fonts`):

```bash
# Run all visual regression tests
python3 tests/run_tests.py

# Run a single case
python3 tests/run_tests.py --filter expose

# Accept intentional visual changes by updating reference snapshots
python3 tests/run_tests.py --update
```

When a test fails, a side-by-side HTML diff report with highlighted pixel diffs is written to `tests/output/report.html` (and uploaded as a CI artifact on pull requests).
