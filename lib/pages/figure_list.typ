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
      link(location, it.indented(number, it.inner()))
    }

    outline(
      title: none,
      indent: auto,
      target: figure.where(kind: kind),
    )
  }
}
