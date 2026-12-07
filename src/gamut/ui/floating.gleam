//// The positioning engine behind popover, dropdown menu, and select: it
//// places a panel next to its anchor and keeps it on screen.
////
//// Where the browser supports CSS anchor positioning, the panel is
//// tethered to the anchor with `position-anchor` and `position-area`, and
//// `position-try-fallbacks: flip-block, flip-inline` flips it to the other
//// side when it would leave the viewport. Elsewhere, the panel falls back
//// to absolute positioning inside the anchor, on the requested side, with
//// no flipping. No JavaScript measures anything in either case.
////
//// You rarely use this module to render: the overlay components call
//// [`anchor`](#anchor) and [`panel`](#panel) for you. You use it for
//// [`Placement`](#Placement), and for light dismiss: return
//// [`dismiss`](#dismiss) from `update` when an overlay opens, so that a
//// pointer press outside it closes it.
////
//// ```gleam
//// MenuOpened -> #(
////   Model(..model, menu_open: True),
////   floating.dismiss("file-menu", MenuClosed),
//// )
//// ```

import gamut/internal/focus
import gleam/dynamic/decode
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/event

/// The side of the anchor that the panel sits on. The inline sides are
/// logical: `InlineEnd` is the right in left-to-right text and the left in
/// right-to-left text.
pub type Side {
  Top
  Bottom
  InlineStart
  InlineEnd
}

/// How the panel lines up along that side.
pub type Align {
  Start
  Center
  End
}

/// Where the panel goes, before any flip.
pub type Placement {
  Placement(side: Side, align: Align)
}

/// Below the anchor, aligned to its start edge.
pub fn placement() -> Placement {
  Placement(side: Bottom, align: Start)
}

/// Attributes for the element that the panel is tethered to: the
/// `gamut-anchor` wrapper class and its anchor name, derived from `id`.
/// `id` must be a valid CSS identifier, such as `"file-menu"`.
pub fn anchor(id: String) -> List(Attribute(msg)) {
  [
    attribute.class("gamut-anchor"),
    attribute.style("anchor-name", anchor_name(id)),
  ]
}

/// Attributes for the floating panel tethered to the anchor named `id`.
pub fn panel(id: String, placement: Placement) -> List(Attribute(msg)) {
  [
    attribute.class(
      "gamut-floating gamut-floating--"
      <> side_name(placement.side)
      <> " gamut-floating--"
      <> align_name(placement.align),
    ),
    attribute.style("position-anchor", anchor_name(id)),
  ]
}

/// Light dismiss: the next pointer press outside the element with `id`
/// (the anchor wrapper, which holds the trigger and the panel) dispatches
/// `on_dismiss`, once. Return it from `update` when the overlay opens. A
/// second `dismiss` for the same `id` replaces the first. A no-op on the
/// server.
pub fn dismiss(id: String, on_dismiss: msg) -> Effect(msg) {
  effect.from(fn(dispatch) { watch_outside(id, fn() { dispatch(on_dismiss) }) })
}

/// Stop watching for an outside press on `id`. Return it when the overlay
/// closes in another way (Escape, a chosen item), so that a stale
/// listener does not dispatch later.
pub fn release(id: String) -> Effect(msg) {
  effect.from(fn(_) { unwatch_outside(id) })
}

/// A keydown listener that dispatches `msg` on `Escape` only, and
/// prevents its default. Put it on the overlay's wrapper, so that it hears
/// keys from the trigger and the panel.
pub fn on_escape(msg: msg) -> Attribute(msg) {
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    case key {
      "Escape" ->
        decode.success(event.handler(
          dispatch: msg,
          prevent_default: True,
          stop_propagation: False,
        ))
      _ -> decode.failure(event.handler(msg, False, False), "Escape")
    }
  })
}

/// Close-by-keyboard effect for the overlay `id`: stop the outside-press
/// watcher and move focus back to its trigger, `{id}-trigger`, as the APG
/// asks after `Escape`.
pub fn return_focus(id: String) -> Effect(msg) {
  effect.batch([release(id), focus.element(id <> "-trigger")])
}

fn anchor_name(id: String) -> String {
  "--gamut-anchor-" <> id
}

fn side_name(side: Side) -> String {
  case side {
    Top -> "top"
    Bottom -> "bottom"
    InlineStart -> "inline-start"
    InlineEnd -> "inline-end"
  }
}

fn align_name(align: Align) -> String {
  case align {
    Start -> "start"
    Center -> "center"
    End -> "end"
  }
}

@external(erlang, "gamut_floating_ffi", "watch_outside")
@external(javascript, "../floating.ffi.mjs", "watchOutside")
fn watch_outside(id: String, callback: fn() -> Nil) -> Nil

@external(erlang, "gamut_floating_ffi", "unwatch_outside")
@external(javascript, "../floating.ffi.mjs", "unwatchOutside")
fn unwatch_outside(id: String) -> Nil
