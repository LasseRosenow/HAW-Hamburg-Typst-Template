#import "figures.typ": number-figures-per-chapter
#import "pages/abstract.typ": abstract_page
#import "pages/cover.typ": cover_page
#import "pages/figure_list.typ": figure_list
#import "translations.typ": languages, translate
#import "utils.typ": as-array, is-set

// Applies a heading style to all headings of the given level.
#let style-headings(level, style, body) = {
  show heading.where(level: level): set text(size: style.size)
  show heading.where(level: level): set par(leading: style.leading)
  show heading.where(level: level): set block(above: style.above, below: style.below)
  body
}

#let template(
  is-thesis: true,
  is-master-thesis: false,
  is-bachelor-thesis: true,
  is-report: false,
  is-expose: false,
  // Language
  language: "en",
  // German
  title-de: "",
  keywords-de: none,
  abstract-de: none,
  // English
  title-en: none,
  keywords-en: none,
  abstract-en: none,
  // Basic fields
  author: "",
  faculty: "",
  study-course: "",
  supervisors: (),
  submission-date: none,
  two-sided: false,
  before-content: none,
  after-content: none,
  body,
  // Content
  table-of-contents: true,
  list-of-figures: true,
  list-of-tables: true,
  listings: true,
) = {
  let THESIS_HEADING_EXTRA_TOP_MARGIN = 70pt

  // Same distance between paragraphs as `parskip=half` in LaTeX
  let PARAGRAPH_SPACING = 17.2pt

  assert(
    language in languages,
    message: "unsupported language " + repr(language) + ", expected one of " + languages.map(repr).join(", "),
  )
  assert(
    as-array(supervisors).len() <= 2,
    message: "expected at most two supervisors, found " + str(as-array(supervisors).len()),
  )
  let translations = translate(language)

  // Fall back to the title of the other language if one is missing
  let titles = if language == "en" { (title-en, title-de) } else { (title-de, title-en) }
  let title = titles.filter(is-set).at(0, default: "")

  let keywords = if language == "en" { keywords-en } else { keywords-de }

  let authors = as-array(author)
  let author = authors.join(", ", default: "")

  // Set the document's basic properties.
  set document(
    author: authors,
    title: title,
    date: submission-date,
    // PDF metadata only supports plain strings
    keywords: as-array(keywords).filter(keyword => type(keyword) == str),
  )
  set page(
    margin: (
      // Both pages of a spread share the space in the middle
      inside: if two-sided { 25.2mm } else { 31.5mm },
      outside: if two-sided { 37.8mm } else { 31.5mm },
      top: 37mm,
      bottom: 56mm,
    ),
    numbering: "i",
    number-align: right,
    binding: left,
    header-ascent: 24pt,
    header: context {
      let current-page = here().page()
      let headings = query(heading.where(level: 1)).filter(h => h.location().page() <= current-page)
      let headings-on-page = headings.filter(h => h.location().page() == current-page)

      // Pages that start a chapter have no header
      if is-thesis and headings-on-page.len() > 0 {
        return
      }

      let body-start = query(<haw-body-start>)
      if body-start.len() > 0 {
        let body-start-page = body-start.first().location().page()
        if current-page >= body-start-page {
          headings = headings.filter(h => h.location().page() >= body-start-page)
        }
      }

      if headings.len() == 0 {
        return
      }

      // Like in LaTeX, the first heading on this page or else the last one before it
      let heading = headings-on-page.at(0, default: headings.last())

      grid(
        rows: 2,
        gutter: 5pt,
        align: if two-sided and calc.even(current-page) { right } else { left },
        if heading.numbering != none {
          emph(counter(heading.func()).display(at: heading.location()) + h(0.5em) + heading.body)
        } else {
          emph(heading.body)
        },
        line(length: 100%, stroke: 0.4pt),
      )
    },
  )
  // Two-sided documents have their page numbers on the outside
  set page(footer: context if page.numbering != none {
    align(if calc.even(here().page()) { left } else { right }, counter(page).display(page.numbering))
  }) if two-sided

  // Continues on the next right-hand page and leaves a skipped page blank.
  let clear-double-page = if two-sided {
    set page(header: none, footer: none)
    pagebreak(weak: true, to: "odd")
  }

  set par(leading: 9pt, spacing: PARAGRAPH_SPACING)
  set text(font: "New Computer Modern", lang: language, size: 10.85pt)
  set heading(
    numbering: "1.1",
  )

  // List configuration
  set list(indent: 13.4pt, spacing: PARAGRAPH_SPACING, marker: ([•], [–], [∗], [·]))
  set enum(indent: 13.6pt, spacing: PARAGRAPH_SPACING)
  set terms(spacing: PARAGRAPH_SPACING)
  // Lists have a bit more space around them, but not nested ones
  let lists = selector.or(list, enum, terms)
  show lists: set block(spacing: 20.2pt)
  show lists: it => {
    show lists: set block(spacing: PARAGRAPH_SPACING)
    it
  }

  // Figure configuration
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: raw): set block(breakable: true)
  set figure(gap: 12.2pt)
  show figure.where(kind: table): set figure(gap: 5pt)
  show figure.where(placement: none): it => {
    if it.caption == none {
      return it
    }
    // The side with the caption gets more space
    let (above, below) = if it.kind == table { (26pt, 18pt) } else { (13.8pt, 23pt) }
    block(above: above, below: below, it)
  }
  // Invisible figures only serve as link targets, e.g. in glossaries. PDF/UA would ask for their alternative text.
  show figure.where(body: [], caption: none): pdf.artifact

  // Bibliography configuration
  set bibliography(title: if is-thesis { translations.bibliography } else { translations.references })
  show bibliography: set par(spacing: 15.8pt)

  // Heading configuration
  // The styles are named after and measured from the headings of the LaTeX templates.
  // Theses are based on `scrreprt`, reports and exposés on `scrartcl`, which has no chapters.
  let chapter = (size: 20.7pt, leading: 16pt, above: 25pt, below: 45.5pt)
  let section = (size: 14.4pt, leading: 12pt, above: 36.5pt, below: 28pt)
  let subsection = (size: 12pt, leading: 9pt, above: 32pt, below: 24pt)
  let subsubsection = (size: 10.9pt, leading: 9pt, above: 32pt, below: 24pt)
  let (level-1, level-2, level-3, level-4) = if is-thesis {
    (chapter, section, subsection, subsubsection)
  } else {
    (section, subsection, subsubsection, subsubsection)
  }

  show heading: set text(hyphenate: false)
  show heading: set par(justify: false)
  show: style-headings.with(1, level-1)
  show: style-headings.with(2, level-2)
  show: style-headings.with(3, level-3)
  show: style-headings.with(4, level-4)

  show heading.where(level: 1): it => {
    if is-thesis {
      pagebreak(weak: true)
      v(THESIS_HEADING_EXTRA_TOP_MARGIN)
    }
    it
  }
  show heading.where(level: 1): set heading(supplement: translations.chapter) if is-thesis

  show: body => if is-thesis {
    number-figures-per-chapter("1.1", body)
  } else {
    body
  }

  // Cover
  cover_page(
    is-thesis: is-thesis,
    is-master-thesis: is-master-thesis,
    is-bachelor-thesis: is-bachelor-thesis,
    is-report: is-report,
    is-expose: is-expose,

    language: language,
    title: title,
    author: author,
    faculty: faculty,
    study-course: study-course,
    supervisors: supervisors,
    submission-date: submission-date,
    two-sided: two-sided,
  )

  // Abstract
  let page-de = (
    language: "de",
    author: author,
    title: title-de,
    keywords: keywords-de,
    abstract: abstract-de,
  )
  let page-en = (
    language: "en",
    author: author,
    title: title-en,
    keywords: keywords-en,
    abstract: abstract-en,
  )

  // Show both languages, the document language first.
  let pages = if language == "en" { (page-en, page-de) } else { (page-de, page-en) }

  // Front matter
  {
    show heading.where(level: 1): it => clear-double-page + it
    clear-double-page

    // Skip a language if its abstract is `none` or nothing was provided for it.
    // An empty abstract still shows the title and keywords.
    pages
      .filter(p => p.abstract != none and (p.title, p.keywords, p.abstract).any(is-set))
      .map(p => abstract_page(
        ..p,
        title: if is-set(p.title) { p.title } else { title },
      ))
      .join(v(20.5pt))

    // Table of contents.
    if table-of-contents {
      include "pages/outline.typ"
    }

    // List of Figures, List of Tables, Listings
    if list-of-figures {
      figure_list(image, translations.list-of-figures)
    }

    if list-of-tables {
      figure_list(table, translations.list-of-tables)
    }

    if listings {
      figure_list(raw, translations.listings)
    }

    // Include before-content pages
    before-content
  }

  clear-double-page

  // Content
  {
    // Reset page numbering and set it to numbers
    set page(numbering: "1")
    counter(page).update(1)
    [#metadata("body-start") <haw-body-start>]

    set par(justify: true)

    // Keywords are expose only, as it has no abstract page
    if is-expose and is-set(keywords) {
      text(translations.keywords + ": " + as-array(keywords).join(", "), weight: "bold")
      parbreak()
    }

    body

    // Include after-content pages
    after-content
  }
}
