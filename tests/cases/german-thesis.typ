#import "/lib/lib.typ": appendix, bachelor-thesis, declaration-of-independent-processing

#show: bachelor-thesis.with(
  language: "de",
  title-de: [Ein _formatierter_ Titel für verteilte Echtzeitsysteme],
  keywords-de: ("Echtzeit", "Fehlertoleranz"),
  abstract-de: "Diese Arbeit untersucht komplexe Datenverarbeitungsalgorithmen und Kommunikationsarchitekturen zur systematischen Entscheidungsunterstützung in verteilten Echtzeitsystemen unter besonderer Berücksichtigung der Fehlertoleranz.",
  title-en: "A Formatted Title for Distributed Real-Time Systems",
  keywords-en: (),
  abstract-en: "This thesis investigates fault-tolerant communication architectures for distributed real-time systems.",
  author: "Max Mustermann",
  faculty: "",
  study-course: "Bachelor of Science Informatik",
  supervisors: none,
  submission-date: datetime(year: 2026, month: 3, day: 15),
  after-content: {
    appendix({
      heading[Anhang]
      lorem(450)
    })
    declaration-of-independent-processing
  },
)

= Einleitung

#lorem(60)
