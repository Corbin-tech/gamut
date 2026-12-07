//// Roving focus for composite widgets (tabs, menus, listboxes): index
//// arithmetic that wraps at the ends, and an effect that moves DOM focus.

import lustre/effect.{type Effect}

/// The index after `current`, wrapping from the last to the first. An
/// empty widget stays at `0`.
pub fn next(current: Int, count: Int) -> Int {
  case count <= 0 {
    True -> 0
    False -> { current + 1 } % count
  }
}

/// The index before `current`, wrapping from the first to the last. An
/// empty widget stays at `0`.
pub fn prev(current: Int, count: Int) -> Int {
  case count <= 0 {
    True -> 0
    False -> { current - 1 + count } % count
  }
}

/// Move DOM focus to the element with `id` once the updated DOM is in
/// place, before the browser paints. A no-op on the server.
pub fn element(id: String) -> Effect(msg) {
  effect.before_paint(fn(_dispatch, _root) { focus_by_id(id) })
}

/// Scroll the element with `id` into view inside its scroll container,
/// for `aria-activedescendant` widgets where focus does not move.
pub fn reveal(id: String) -> Effect(msg) {
  effect.before_paint(fn(_dispatch, _root) { reveal_by_id(id) })
}

@external(erlang, "gamut_focus_ffi", "reveal_by_id")
@external(javascript, "./focus.ffi.mjs", "revealById")
fn reveal_by_id(id: String) -> Nil

@external(erlang, "gamut_focus_ffi", "focus_by_id")
@external(javascript, "./focus.ffi.mjs", "focusById")
fn focus_by_id(id: String) -> Nil
