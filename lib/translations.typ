#let month-names-de = (
  "Januar",
  "Februar",
  "März",
  "April",
  "Mai",
  "Juni",
  "Juli",
  "August",
  "September",
  "Oktober",
  "November",
  "Dezember",
)

#let translations = (
  submission-date-format: (
    en: date => date.display("[month repr:long] [day], [year]"),
    de: date => date.display("[day]. ") + month-names-de.at(date.month() - 1) + date.display(" [year]"),
  ),
  bachelor-thesis: (
    en: "Bachelor thesis",
    de: "Bachelorarbeit",
  ),
  master-thesis: (
    en: "Master thesis",
    de: "Masterarbeit",
  ),
  expose: (
    en: "Proposal",
    de: "Exposé",
  ),
  keywords: (
    en: "Keywords",
    de: "Stichwörter",
  ),
  faculty-of: (
    en: "Faculty of",
    de: "Fakultät",
  ),
  bachelor-thesis-submitted-for-examination-in-bachelors-degree: (
    en: "Bachelor thesis submitted for examination in Bachelor's degree",
    de: "Bachelorarbeit eingereicht im Rahmen der Bachelorprüfung",
  ),
  master-thesis-submitted-for-examination-in-masters-degree: (
    en: "Master thesis submitted for examination in Master's degree",
    de: "Masterarbeit eingereicht im Rahmen der Masterprüfung",
  ),
  in-the-study-course: (
    en: "in the study course",
    de: "im Studiengang",
  ),
  at-the-faculty-of: (
    en: "at the Faculty of",
    de: "der Fakultät",
  ),
  at-university-of-applied-science-hamburg: (
    en: "at Hamburg University of Applied Sciences",
    de: "der Hochschule für Angewandte Wissenschaften Hamburg",
  ),
  supervising-examiner: (
    en: "Supervising examiner",
    de: "Betreuender Prüfer",
  ),
  second-examiner: (
    en: "Second examiner",
    de: "Zweitgutachter",
  ),
  title-of-thesis: (
    en: "Title of Thesis",
    de: "Thema der Arbeit",
  ),
  abstract: (
    en: "Abstract",
    de: "Kurzzusammenfassung",
  ),
  submitted-on: (
    en: "Submitted on",
    de: "Eingereicht am",
  ),
  list-of-figures: (
    en: "List of Figures",
    de: "Abbildungsverzeichnis",
  ),
  list-of-tables: (
    en: "List of Tables",
    de: "Tabellenverzeichnis",
  ),
  listings: (
    en: "Listings",
    de: "Listings",
  ),
  bibliography: (
    en: "Bibliography",
    de: "Literaturverzeichnis",
  ),
  references: (
    en: "References",
    de: "Literatur",
  ),
  chapter: (
    en: "Chapter",
    de: "Kapitel",
  ),
  appendix: (
    en: "Appendix",
    de: "Anhang",
  ),
  declaration-of-independent-processing: (
    en: "Declaration of Independent Processing",
    de: "Erklärung zur selbstständigen Bearbeitung",
  ),
  declaration-of-independent-processing-content: (
    en: "I hereby declare that I have written this work independently in all its parts and have used no sources or aids other than those stated in the work. I have declared the AI-based tools used in my work (including product names where applicable).

I accept full responsibility for the use of any machine-generated passages included by me, and I bear responsibility for any erroneous or distorted content, incorrect references, breaches of data protection or copyright law, or plagiarism produced by the AI.

I am aware that untruthful statements may be treated as an attempt at deception.",
    de: "Hiermit versichere ich, dass ich die vorliegende Arbeit in allen Teilen selbstständig angefertigt und keine anderen als die in der Arbeit angegebenen Quellen und Hilfsmittel benutzt habe. Die in meiner Arbeit verwendeten KI-basierten Hilfsmittel habe ich (ggf. mit Produktnamen) angegeben.

Ich verantworte die Übernahme jeglicher von mir verwendeter maschinell generierter Passagen vollumfänglich selbst und trage die Verantwortung für eventuell durch die KI generierte fehlerhafte oder verzerrte Inhalte, fehlerhafte Referenzen, Verstöße gegen das Datenschutz- und Urheberrecht oder Plagiate.

Mir ist bewusst, dass wahrheitswidrige Angaben als Täuschungsversuch behandelt werden können.",
  ),
  place: (
    en: "Place",
    de: "Ort",
  ),
  date: (
    en: "Date",
    de: "Datum",
  ),
  signature: (
    en: "Original Signature",
    de: "Unterschrift im Original",
  ),
)

#let languages = ("en", "de")

// Returns all translations for one language as plain values, e.g. `translate("de").appendix`.
// Headings must use these plain strings, as `context` would leave their PDF bookmarks empty.
#let translate(language) = {
  let language = if language in languages { language } else { "en" }
  for (key, value) in translations { ((key): value.at(language)) }
}
