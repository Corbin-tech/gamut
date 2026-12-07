//// Type-to-select for menus and listboxes: the APG asks that a printable
//// character moves focus to the next item whose label starts with it, and
//// that characters typed in quick succession match as one string.

import gleam/int
import gleam/list
import gleam/string

/// Whether `key` (a `KeyboardEvent.key`) is one printable character. A
/// space is not: menus and listboxes use it to activate.
pub fn printable(key: String) -> Bool {
  string.length(key) == 1 && key != " "
}

/// The item a keydown selects by its first letters, if any: `key` must be
/// printable and pressed without Ctrl, Alt or Meta. Call it once per
/// keydown; it records the key.
pub fn on_key(
  key key: String,
  modified modified: Bool,
  labels labels: List(String),
  active active: Int,
) -> Result(Int, Nil) {
  case printable(key) && !modified {
    True -> search(labels:, active:, typed: typed(key))
    False -> Error(Nil)
  }
}

/// Add `key` to the characters typed so far and return them all. The run
/// starts again after half a second without a key, when focus moves to
/// another widget, or after [`reset`](#reset). On the server every key is
/// its own run.
pub fn typed(key: String) -> String {
  push(key)
}

/// Clear the buffered characters (called when a non-typeahead key such as
/// an arrow, Escape, Enter, or Tab is handled).
pub fn reset() -> Nil {
  ffi_reset()
}

/// The index of the item that `typed` selects, searching from the item
/// after `active` and wrapping. One repeated character ("aaa") steps
/// through the items that start with it. A longer string may keep the
/// active item if it still matches. `Error(Nil)` when nothing matches.
pub fn search(
  labels labels: List(String),
  active active: Int,
  typed typed: String,
) -> Result(Int, Nil) {
  let typed = string.lowercase(typed)
  let letters = string.to_graphemes(typed)
  let #(prefix, from) = case list.unique(letters) {
    [] -> #("", active)
    [letter] -> #(letter, active + 1)
    _ -> #(typed, active)
  }
  let count = list.length(labels)
  let matches =
    labels
    |> list.index_map(fn(label, index) { #(index, string.lowercase(label)) })
    |> list.filter(fn(item) { string.starts_with(item.1, prefix) })
    |> list.map(fn(item) { item.0 })
  // The first match at or after `from`, else the first match of all.
  case
    prefix,
    list.find(matches, fn(index) { index >= from % int.max(count, 1) })
  {
    "", _ -> Error(Nil)
    _, Ok(index) -> Ok(index)
    _, Error(Nil) -> list.first(matches)
  }
}

@external(erlang, "gamut_typeahead_ffi", "push")
@external(javascript, "./typeahead.ffi.mjs", "push")
fn push(key: String) -> String

@external(erlang, "gamut_typeahead_ffi", "reset")
@external(javascript, "./typeahead.ffi.mjs", "reset")
fn ffi_reset() -> Nil
