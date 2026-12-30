#import "../translations.typ": translate

#context {
  let translations = translate(text.lang)

  // Like in LaTeX, this page has a small heading and no running header
  set page(header: none)
  show heading: it => block(below: par.spacing, text(size: 12pt, it.body))

  heading(
    outlined: true,
    numbering: none,
    bookmarked: true,
    translations.declaration-of-independent-processing,
  )

  translations.declaration-of-independent-processing-content.split("\n\n").join(parbreak())

  v(36pt)

  grid(
    columns: 3,
    gutter: 10pt,
    line(length: 85pt, stroke: 1pt), line(length: 85pt, stroke: 1pt), line(length: 170pt, stroke: 1pt),
    align(center, text(translations.place, size: 9pt)),
    align(center, text(translations.date, size: 9pt)),
    align(center, text(translations.signature, size: 9pt)),
  )
}
