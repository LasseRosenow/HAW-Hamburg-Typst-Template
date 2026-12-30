#import "../utils.typ": outline-number

#{
  set outline.entry(fill: grid(
    columns: 2,
    gutter: 0pt,
    repeat[~.], h(11pt),
  ))

  show outline.entry.where(level: 1): set outline.entry(fill: none)
  show outline.entry.where(level: 1): set text(weight: "bold")
  show outline.entry.where(level: 1): set block(above: 20pt)

  show outline.entry: it => {
    let width = (1.5em, 2.3em, 3.2em).at(it.level - 1)
    link(it.element.location(), it.indented(outline-number(it.prefix(), width), it.inner(), gap: 0pt))
  }

  outline(
    depth: 3,
    indent: level => (0em, 1.5em, 3.8em).at(level),
  )
}
