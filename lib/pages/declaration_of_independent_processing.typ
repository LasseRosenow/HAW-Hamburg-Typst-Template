#import "../translations.typ": translate

#context {
  let translations = translate(text.lang)

  pagebreak(weak: true)

  heading(
    outlined: true,
    numbering: none,
    bookmarked: true,
    translations.declaration-of-independent-processing,
  )

  translations.declaration-of-independent-processing-content.split("\n\n").join(parbreak())

  v(40pt)

  grid(
    columns: 3,
    gutter: 10pt,
    line(length: 85pt, stroke: 1pt), line(length: 85pt, stroke: 1pt), line(length: 150pt, stroke: 1pt),
    align(center, text(translations.place, size: 9pt)),
    align(center, text(translations.date, size: 9pt)),
    align(center, text(translations.signature, size: 9pt)),
  )
}
