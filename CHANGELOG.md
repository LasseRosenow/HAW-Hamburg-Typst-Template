# Changelog

## Unreleased

- Match paragraph, list, figure, heading and table of contents spacing and heading sizes of the HAW LaTeX templates
- Number figures, tables and listings per chapter in theses (e.g. `Figure 2.1`) and list them without the `Figure` prefix
- Use `Chapter` / `Kapitel` when referencing chapters in theses
- Use `Literaturverzeichnis` (theses) and `References` / `Literatur` (reports and exposés) as bibliography title
- Support multiple authors by passing an array to `author`
- Allow long listings to break across pages instead of being cut off
- Shrink long titles so the thesis title page always fits on one page
- Fix stretched word spacing in multi-line headings
- Fix empty PDF bookmarks for localized headings, which also prevented PDF/UA export
- Fix figure numbering in appendices with unnumbered headings or custom figure kinds
- Fix missing title when only the other language is set and hide the heading of an empty abstract
- Show clear errors for unsupported languages and more than two supervisors

## 0.13.0

- Expose section toggle parameters (`table-of-contents`, `list-of-figures`, `list-of-tables`, `listings`) on all templates
- Fix running header bugs (exposé page 1, mid-page headings, final chapter)
- Fix cover page title rule, spacing, and optional field handling
- Fix abstract page language hyphenation and empty keywords handling
- Disable heading hyphenation
- Fix German declaration line breaks and English university name typo
- Fix typos and formatting in examples, templates, READMEs, and release script

## 0.12.0

- Place table captions above tables (#15) Thanks @BennetKrz!
- Add `appendix` helper function and example appendix with a tools and aids table (#15) Thanks @BennetKrz!
- Re-export template functions from each template package's `lib.typ`

## 0.11.0

- Always show title, keywords and abstract in both German and English (#13 and #14) Thanks @Tosch-IT and @UweKrause!

## 0.10.0

- Make sections configurable: toc, lof, lot, listings (#11) Thanks @ceribus!
- Update declaration of independent work (#12) Thanks @motforp!

## 0.9.0

- Huge thanks to @BennetKrz for the following changes!
- Add `expose` template for writing an exposé (thesis proposal), mirroring the exposé support of the official HAW LaTeX termpaper template:
  - Cover page shows the document kind ("EXPOSÉ" / "PROPOSAL") above the author
  - No abstract and no declaration of independent processing
  - Optional `keywords` are printed at the beginning of the content
- Fix German dates showing English month names
- Add keywords as document property
- Optimize template internals
- Bump minimal compiler version to 0.15

## 0.8.2

- Fix margin on abstract page
- Make `keywords` optional
- Cleanup unused parameters
- Update glossarium to 0.5.10

## 0.8.1

- Update glossarium to 0.5.9

## 0.8.0

- Use new #title() function in cover page
- Require at least `Typst` 0.14

## 0.7.0

- Remove department
- Rename Faculty of `Computer Science` to `Computer Science and Digital Society`

## 0.6.2

- Fix incorrect supervisor capitalization
- Fix wrong date format in english template

## 0.6.1

- Abstract: Fix case where only one keyword exists (#5) Thanks @AnnsAnns!

## 0.6.0

- Update glossarium to 0.5.8
- Add `before-content` and `after-content` properties to inject `abbreviations` or `glossaries` before and after the content letting them use the page counter before the actual content
- Expose `declaration-of-independent-processing` page
- **Breaking:**\
  Remove `include-declaration-of-independent-processing` property. Please import `declaration-of-independent-processing` from this library and put it into `after-content` or wherever you want it to be.

## 0.5.1

- Remove leftover deprecated use of `fill` and `indent: true` inside the outline

## 0.5.0

- Add optional supervisor to report template
- Add optional submission date to report template

## 0.4.0

- Support typst 0.13.0
- Simplify header styles and add margin collapse

## 0.3.3

- Simplify outline implementation
- Remove deprecated use of "label" and outline(indent: true)

## 0.3.2

- Fix wrong counter in page-header for reports
- Improve spacing between headers for reports

## 0.3.1

- Fix typst 0.12 compatibility
- Update glossarium to 0.5.1

## 0.3.0

- Fixed documentation pointing to an outdated version of the template
- Added dedicated template packages for `report`, `bachelor-thesis` and `master-thesis`

## 0.2.0

- Improved Readme documentation around fonts
- Added `List of Figures` page
- Added `List of Tables` page
- Added `Listings` page
- Added abbreviations to the template
- Fixed header showing chapter with number "0" for chapters without numbering

## 0.1.0

Initial release
