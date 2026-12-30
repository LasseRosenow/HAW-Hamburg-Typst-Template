#import "../translations.typ": translate
#import "../utils.typ": as-array, is-set

#let abstract_page(
  language: "en",
  author: "",
  title: "",
  keywords: (),
  abstract: "",
) = {
  let translations = translate(language)
  let custom_title(title) = {
    text(title, weight: "bold")
  }

  set text(lang: language)
  set par(justify: true)

  // Leave out everything that was not provided
  let sections = (
    (translations.title-of-thesis, title),
    (translations.keywords, as-array(keywords).join(", ")),
    (translations.abstract, abstract),
  ).filter(((_, content)) => is-set(content))

  stack(
    spacing: 9mm,
    custom_title(author),
    ..sections.map(((heading, content)) => stack(spacing: 6mm, custom_title(heading), text(content))),
  )
}
