// Whether an optional field was filled in by the user.
#let is-set(value) = value not in (none, "", (), [])

// Lets fields accept nothing, a single value or an array of values.
#let as-array(value) = if not is-set(value) {
  ()
} else if type(value) == array {
  value
} else {
  (value,)
}

// Sets the number of an outline entry in a column of the given width.
// The column only grows if the number would touch the title.
#let outline-number(number, width) = if number != none {
  context box(width: calc.max(width.to-absolute(), measure(number).width + 0.5em.to-absolute()), number)
}
