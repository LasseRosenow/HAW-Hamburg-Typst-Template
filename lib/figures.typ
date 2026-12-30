// Numbers figures per chapter using `pattern`, e.g. "1.1" or "A.1".
// Figures before the first numbered chapter are just numbered 1, 2, ...
#let number-figures-per-chapter(pattern, body) = {
  show heading.where(level: 1): it => {
    if it.numbering != none {
      context for kind in query(figure).map(f => f.kind).dedup() {
        counter(figure.where(kind: kind)).update(0)
      }
    }
    it
  }
  set figure(numbering: n => {
    let chapter = counter(heading).get().first()
    if chapter > 0 {
      numbering(pattern, chapter, n)
    } else {
      numbering("1", n)
    }
  })

  body
}
