#let declaration-of-independent-processing = {
  include "pages/declaration_of_independent_processing.typ"
}

#let appendix(body) = {
  import "figures.typ": number-figures-per-chapter
  import "translations.typ": translate

  set heading(numbering: "A.1")
  show heading: set heading(supplement: context translate(text.lang).appendix)
  counter(heading).update(0)

  number-figures-per-chapter("A.1", body)
}

#let report(
  language: "en",
  title: "",
  author: "",
  faculty: "",
  supervisors: (),
  submission-date: none,
  before-content: none,
  after-content: none,
  table-of-contents: true,
  list-of-figures: false,
  list-of-tables: false,
  listings: false,
  body,
) = {
  import "template.typ": template
  template(
    is-thesis: false,
    is-master-thesis: false,
    is-bachelor-thesis: false,
    is-report: true,
    is-expose: false,

    language: language,

    title-de: title,
    keywords-de: none,
    abstract-de: none,

    title-en: title,
    keywords-en: none,
    abstract-en: none,

    author: author,
    faculty: faculty,
    study-course: none,
    supervisors: supervisors,
    submission-date: submission-date,
    before-content: before-content,
    after-content: after-content,
    body,

    table-of-contents: table-of-contents,
    list-of-figures: list-of-figures,
    list-of-tables: list-of-tables,
    listings: listings,
  )
}

#let expose(
  language: "en",
  title: "",
  keywords: none,
  author: "",
  faculty: "",
  supervisors: (),
  submission-date: none,
  before-content: none,
  after-content: none,
  table-of-contents: true,
  list-of-figures: false,
  list-of-tables: false,
  listings: false,
  body,
) = {
  import "template.typ": template
  template(
    is-thesis: false,
    is-master-thesis: false,
    is-bachelor-thesis: false,
    is-report: false,
    is-expose: true,

    language: language,

    title-de: title,
    keywords-de: keywords,
    abstract-de: none,

    title-en: title,
    keywords-en: keywords,
    abstract-en: none,

    author: author,
    faculty: faculty,
    study-course: none,
    supervisors: supervisors,
    submission-date: submission-date,
    before-content: before-content,
    after-content: after-content,
    body,

    table-of-contents: table-of-contents,
    list-of-figures: list-of-figures,
    list-of-tables: list-of-tables,
    listings: listings,
  )
}

#let bachelor-thesis(
  language: "en",
  title-de: "",
  keywords-de: none,
  abstract-de: none,
  title-en: none,
  keywords-en: none,
  abstract-en: none,
  author: "",
  faculty: "",
  study-course: "",
  supervisors: (),
  submission-date: none,
  two-sided: false,
  before-content: none,
  after-content: none,
  table-of-contents: true,
  list-of-figures: true,
  list-of-tables: true,
  listings: true,
  body,
) = {
  import "template.typ": template
  template(
    is-thesis: true,
    is-master-thesis: false,
    is-bachelor-thesis: true,
    is-report: false,
    is-expose: false,

    language: language,

    title-de: title-de,
    keywords-de: keywords-de,
    abstract-de: abstract-de,

    title-en: title-en,
    keywords-en: keywords-en,
    abstract-en: abstract-en,

    author: author,
    faculty: faculty,
    study-course: study-course,
    supervisors: supervisors,
    submission-date: submission-date,
    two-sided: two-sided,
    before-content: before-content,
    after-content: after-content,
    body,

    table-of-contents: table-of-contents,
    list-of-figures: list-of-figures,
    list-of-tables: list-of-tables,
    listings: listings,
  )
}

#let master-thesis(
  language: "en",
  title-de: "",
  keywords-de: none,
  abstract-de: none,
  title-en: none,
  keywords-en: none,
  abstract-en: none,
  author: "",
  faculty: "",
  study-course: "",
  supervisors: (),
  submission-date: none,
  two-sided: false,
  before-content: none,
  after-content: none,
  table-of-contents: true,
  list-of-figures: true,
  list-of-tables: true,
  listings: true,
  body,
) = {
  import "template.typ": template
  template(
    is-thesis: true,
    is-master-thesis: true,
    is-bachelor-thesis: false,
    is-report: false,
    is-expose: false,

    language: language,

    title-de: title-de,
    keywords-de: keywords-de,
    abstract-de: abstract-de,

    title-en: title-en,
    keywords-en: keywords-en,
    abstract-en: abstract-en,

    author: author,
    faculty: faculty,
    study-course: study-course,
    supervisors: supervisors,
    submission-date: submission-date,
    two-sided: two-sided,
    before-content: before-content,
    after-content: after-content,
    body,

    table-of-contents: table-of-contents,
    list-of-figures: list-of-figures,
    list-of-tables: list-of-tables,
    listings: listings,
  )
}
