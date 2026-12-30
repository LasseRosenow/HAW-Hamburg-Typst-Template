#import "../utils.typ": outline-number

#let figure_list(kind, title) = context {
  if query(figure.where(kind: kind)).len() > 0 {
    pagebreak(weak: true)
    heading(title, numbering: none)

    set outline.entry(fill: grid(
      columns: 2,
      gutter: 0pt,
      repeat[~.], h(11pt),
    ))

    // Like in LaTeX, entries start with the bare number instead of "Figure 1.1"
    show outline.entry: it => {
      let figure = it.element
      let location = figure.location()
      let number = if figure.numbering != none {
        figure.counter.display(figure.numbering, at: location)
      }
      // The first figure of a chapter is set apart from the previous chapter
      set block(above: par.leading + 10pt) if figure.counter.at(location).first() == 1
      link(location, it.indented(outline-number(number, 2.3em), it.inner(), gap: 0pt))
    }

    outline(
      title: none,
      indent: _ => 1.5em,
      target: figure.where(kind: kind),
    )
  }
}
