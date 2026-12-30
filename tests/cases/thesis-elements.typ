// Exercises headings, lists, figures, listings and references of a German thesis.
// CI also compiles this file as PDF/UA-1, so every figure needs an alternative text.
#import "/lib/lib.typ": appendix, declaration-of-independent-processing, master-thesis

#let diagram(caption, ..args) = figure(
  rect(width: 4cm, height: 1.5cm, stroke: 0.6pt),
  alt: "Leeres Diagramm",
  caption: caption,
  ..args,
)

#show: master-thesis.with(
  language: "de",
  title-de: "Entwicklung und Evaluation einer hochverfügbaren und fehlertoleranten Kommunikationsarchitektur für verteilte Echtzeitsysteme in der industriellen Automatisierungstechnik",
  title-en: "Development and Evaluation of a Fault-Tolerant Communication Architecture",
  abstract-de: "Diese Arbeit untersucht Kommunikationsarchitekturen.",
  abstract-en: "",
  author: ("Erika Mustermann", "Max Mustermann"),
  faculty: "Informatik und Digitale Gesellschaft",
  study-course: "Master of Science Informatik",
  supervisors: ("Prof. Dr. Beispiel", "Prof. Dr. Muster"),
  after-content: {
    bibliography("/examples/master-thesis/bibliography.bib", style: "/lib/assets/ieeetran.csl")
    appendix[
      = Messungen <messungen>
      == Rohdaten <rohdaten>
      #figure(caption: [Algorithmus], kind: "algorithm", supplement: [Algorithmus])[Schritt 1]
      #heading(numbering: none)[Ergänzung]
      #diagram[Zählt nach nicht nummerierter Überschrift weiter]
      #diagram[Zweites Diagramm]
      = Weitere Messungen
      #figure(caption: [Algorithmus], kind: "algorithm", supplement: [Algorithmus])[Schritt 1] <algorithmus>
      Siehe @messungen, @rohdaten und @algorithmus.
    ]
    declaration-of-independent-processing
  },
)

#heading(numbering: none)[Vorwort]
#diagram[Vor dem ersten nummerierten Kapitel]

= Grundlagen <grundlagen>

Siehe @grundlagen, @listen, @architektur, @metriken und @quelltext in @UN.

#lorem(20)

== Listen <listen>

- Erster Punkt
  - Verschachtelter Punkt
- Zweiter Punkt

Eine nummerierte Liste:

+ Erster Schritt
+ Zweiter Schritt

=== Unterabschnitt

#lorem(20)

==== Unterunterabschnitt

#lorem(20)

#diagram[Architektur] <architektur>

#lorem(20)

#figure(
  caption: [Metriken],
  table(
    columns: 2,
    table.header([*Metrik*], [*Wert*]),
    [Latenz], [12 ms],
  ),
) <metriken>

#lorem(20)

= Eine lange Kapitelüberschrift, die über mehrere Zeilen umgebrochen werden muss

#diagram[Direkt nach der Überschrift]

#figure(
  caption: [Langer Quelltext, der auf der nächsten Seite fortgesetzt wird],
  raw(range(1, 41).map(i => "let x" + str(i) + " = " + str(i)).join("\n"), block: true, lang: "rust"),
) <quelltext>
