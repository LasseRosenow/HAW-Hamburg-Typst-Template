#import "/lib/lib.typ": appendix, report

#show: report.with(
  language: "de",
  title: "Laborbericht",
  author: ("Erika Mustermann", "Max Mustermann"),
  faculty: "Informatik und Digitale Gesellschaft",
  supervisors: ("Prof. Dr. Beispiel", "Prof. Dr. Muster"),
  submission-date: datetime(year: 2026, month: 3, day: 5),
  list-of-figures: true,
  after-content: {
    bibliography("/examples/report/bibliography.bib", style: "/lib/assets/ieeetran.csl")
    appendix[
      = Anhang
      #figure(rect(width: 4cm, height: 1.5cm), caption: [Diagramm im Anhang])
    ]
  },
)

= Einleitung <einleitung>

Siehe @einleitung und @UN.

== Aufbau

#lorem(40)

#figure(rect(width: 4cm, height: 1.5cm), caption: [Erstes Diagramm])

=== Details

#lorem(40)

= Durchführung

#figure(rect(width: 4cm, height: 1.5cm), caption: [Zweites Diagramm])

#lorem(40)
