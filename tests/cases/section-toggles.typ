#import "/lib/lib.typ": report

#show: report.with(
  language: "en",
  title: "Report with Section Toggles",
  author: "Alice Example",
  faculty: "Computer Science and Digital Society",
  supervisors: [Prof. Dr. Example],
  submission-date: datetime(year: 2026, month: 3, day: 15),
  table-of-contents: false,
  list-of-figures: true,
  list-of-tables: true,
  listings: true,
)

= Overview

Leading section exercising `list-of-figures`, `list-of-tables`, and `listings` with `table-of-contents: false`.

#figure(
  rect(width: 4cm, height: 1.5cm, stroke: 0.6pt)[Diagram],
  caption: [Sample diagram],
)

#figure(
  caption: [Sample metrics],
  table(
    columns: 2,
    table.header([*Metric*], [*Value*]),
    [Latency], [12 ms],
  ),
)

#figure(
  caption: [Sample listing],
  ```typst
  #let answer = 42
  ```,
)
