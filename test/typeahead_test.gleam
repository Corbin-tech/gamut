import gamut/internal/typeahead
import gleeunit/should

const items = ["Rename", "Duplicate", "Archive", "Delete", "resize"]

pub fn a_letter_finds_the_next_item_that_starts_with_it_test() {
  typeahead.search(labels: items, active: 0, typed: "d") |> should.equal(Ok(1))
  // From Duplicate, "d" moves on to Delete, and then wraps.
  typeahead.search(labels: items, active: 1, typed: "d") |> should.equal(Ok(3))
  typeahead.search(labels: items, active: 3, typed: "d") |> should.equal(Ok(1))
}

pub fn matching_ignores_case_test() {
  typeahead.search(labels: items, active: 0, typed: "R") |> should.equal(Ok(4))
  typeahead.search(labels: items, active: 4, typed: "r") |> should.equal(Ok(0))
}

pub fn several_letters_match_as_one_string_test() {
  typeahead.search(labels: items, active: 0, typed: "de") |> should.equal(Ok(3))
  // The active item stays while it still matches what is typed.
  typeahead.search(labels: items, active: 3, typed: "del")
  |> should.equal(Ok(3))
}

pub fn a_repeated_letter_steps_through_its_items_test() {
  typeahead.search(labels: items, active: 1, typed: "dd") |> should.equal(Ok(3))
}

pub fn no_match_and_no_items_give_nothing_test() {
  typeahead.search(labels: items, active: 0, typed: "x")
  |> should.equal(Error(Nil))
  typeahead.search(labels: [], active: 0, typed: "a")
  |> should.equal(Error(Nil))
  typeahead.search(labels: items, active: 0, typed: "")
  |> should.equal(Error(Nil))
}

pub fn only_plain_printable_keys_are_typed_test() {
  typeahead.printable("a") |> should.be_true
  typeahead.printable("é") |> should.be_true
  typeahead.printable(" ") |> should.be_false
  typeahead.printable("Enter") |> should.be_false
  typeahead.printable("ArrowDown") |> should.be_false

  typeahead.on_key(key: "a", modified: True, labels: items, active: 0)
  |> should.equal(Error(Nil))
  typeahead.on_key(key: "Tab", modified: False, labels: items, active: 0)
  |> should.equal(Error(Nil))
}

pub fn reset_clears_accumulated_prefix_test() {
  typeahead.reset()
  typeahead.on_key(key: "d", modified: False, labels: items, active: 0)
  |> should.equal(Ok(1))
  // Resetting clears the buffer so "a" starts a fresh search for Archive, not "da".
  typeahead.reset()
  typeahead.on_key(key: "a", modified: False, labels: items, active: 1)
  |> should.equal(Ok(2))
  typeahead.reset()
}
