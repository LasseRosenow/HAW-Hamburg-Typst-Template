// Exercises double-sided printing: mirrored margins, blank pages, headers and page numbers.
#import "/lib/lib.typ": bachelor-thesis

#show: bachelor-thesis.with(
  language: "en",
  title-en: "Two-sided thesis",
  author: "Alice Example",
  faculty: "Computer Science and Digital Society",
  two-sided: true,
)

= Introduction

#lorem(900)

= Conclusion

#lorem(20)
