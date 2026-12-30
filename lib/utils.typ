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
