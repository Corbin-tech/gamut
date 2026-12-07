//// Resizable panels — two panels with a handle between them that the
//// user drags, or moves with the keyboard.
////
//// The handle implements the WAI-ARIA APG Window Splitter pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/windowsplitter/>): a
//// focusable `role="separator"` with `aria-valuenow` (the first panel's
//// share, in percent), `aria-valuemin`, `aria-valuemax`, and
//// `aria-controls` on the first panel.
////
//// ## Keyboard contract (on the handle)
////
//// - Side by side: `Left Arrow` / `Right Arrow` shrink / grow the first
////   panel by `step`. Stacked: `Up Arrow` / `Down Arrow`.
//// - `Home` / `End`: the minimum / maximum size.
////
//// With `dir="rtl"` on `<html>`, the arrows follow the reading direction:
//// the first panel is on the right, and `Left Arrow` grows it.
////
//// ```gleam
//// SplitAction(resizable.Resize(size)) -> #(Model(..model, split: size), effect.none())
//// SplitAction(resizable.DragStarted) -> #(
////   model,
////   resizable.drag("editor", resizable.props(), fn(size) { SplitAction(resizable.Resize(size)) }),
//// )
//// ```

import gamut/internal/attrs
import gleam/dynamic/decode
import gleam/int
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// How the panels sit.
pub type Orientation {
  /// Side by side, with a vertical handle.
  Horizontal
  /// One above the other, with a horizontal handle.
  Vertical
}

/// Typed, defaulted configuration. Sizes are percentages of the group.
/// `label` names the handle; set it to translate.
pub type Props {
  Props(orientation: Orientation, min: Int, max: Int, step: Int, label: String)
}

/// Default configuration: side by side, 15–85%, 5% per key press.
pub fn props() -> Props {
  Props(orientation: Horizontal, min: 15, max: 85, step: 5, label: "Resize")
}

/// What the handle asks for.
pub type Action {
  /// Set the first panel to this share, already clamped to min–max.
  Resize(size: Int)
  /// A pointer drag began: return [`drag`](#drag).
  DragStarted
}

/// Render the group. `size` is the first panel's share in percent. The
/// group gets `id`, and the first panel `{id}-first`.
pub fn resizable(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  size size: Int,
  first first: List(Element(msg)),
  second second: List(Element(msg)),
  on_action on_action: fn(Action) -> msg,
) -> Element(msg) {
  let size = int.clamp(size, props.min, props.max)
  let #(class, handle_orientation) = case props.orientation {
    Horizontal -> #("gamut-resizable--horizontal", "vertical")
    Vertical -> #("gamut-resizable--vertical", "horizontal")
  }
  html.div(
    attrs.merge(
      [
        attribute.id(id),
        attribute.class("gamut-resizable " <> class),
        attribute.style("--gamut-resizable-size", int.to_string(size) <> "%"),
      ],
      attrs,
    ),
    [
      html.div(
        [
          attribute.id(id <> "-first"),
          attribute.class("gamut-resizable__panel"),
        ],
        first,
      ),
      html.div(
        [
          attribute.role("separator"),
          attribute.class("gamut-resizable__handle"),
          attribute.tabindex(0),
          attribute.aria_label(props.label),
          attribute.aria_controls(id <> "-first"),
          attribute.attribute("aria-orientation", handle_orientation),
          attribute.attribute("aria-valuenow", int.to_string(size)),
          attribute.attribute("aria-valuemin", int.to_string(props.min)),
          attribute.attribute("aria-valuemax", int.to_string(props.max)),
          key_listener(props, size, on_action),
          event.advanced(
            "pointerdown",
            decode.success(event.handler(
              dispatch: on_action(DragStarted),
              prevent_default: True,
              stop_propagation: False,
            )),
          ),
        ],
        [],
      ),
      html.div([attribute.class("gamut-resizable__panel")], second),
    ],
  )
}

/// The new size for a key, or `Error(Nil)` for a key the handle ignores.
/// `rtl` is True in right-to-left text.
pub fn action(
  key key: String,
  rtl rtl: Bool,
  size size: Int,
  props props: Props,
) -> Result(Int, Nil) {
  let grow = int.clamp(size + props.step, props.min, props.max)
  let shrink = int.clamp(size - props.step, props.min, props.max)
  case props.orientation, key, rtl {
    Horizontal, "ArrowRight", False | Horizontal, "ArrowLeft", True -> Ok(grow)
    Horizontal, "ArrowLeft", False | Horizontal, "ArrowRight", True ->
      Ok(shrink)
    Vertical, "ArrowDown", _ -> Ok(grow)
    Vertical, "ArrowUp", _ -> Ok(shrink)
    _, "Home", _ -> Ok(props.min)
    _, "End", _ -> Ok(props.max)
    _, _, _ -> Error(Nil)
  }
}

fn key_listener(
  props: Props,
  size: Int,
  on_action: fn(Action) -> msg,
) -> Attribute(msg) {
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    use rtl <- decode.then(right_to_left())
    case action(key:, rtl:, size:, props:) {
      Ok(new_size) ->
        decode.success(event.handler(
          dispatch: on_action(Resize(new_size)),
          prevent_default: True,
          stop_propagation: False,
        ))
      Error(Nil) ->
        decode.failure(
          event.handler(on_action(DragStarted), False, False),
          "a key",
        )
    }
  })
}

// Reads the document direction off the live event, so the handle knows
// it without a model field. gamut theming is root-level, and so is `dir`.
fn right_to_left() -> decode.Decoder(Bool) {
  decode.one_of(
    decode.at(
      ["target", "ownerDocument", "documentElement", "dir"],
      decode.string,
    ),
    [decode.success("")],
  )
  |> decode.map(fn(dir) { dir == "rtl" })
}

/// Follow the pointer until it is released, and dispatch `to_msg(size)`
/// with the first panel's share, clamped to `props`. Return it on
/// `DragStarted`. A no-op on the server.
pub fn drag(id: String, props: Props, to_msg: fn(Int) -> msg) -> Effect(msg) {
  let vertical = props.orientation == Vertical
  effect.from(fn(dispatch) {
    follow_pointer(id, vertical, fn(percent) {
      dispatch(to_msg(int.clamp(percent, props.min, props.max)))
    })
  })
}

@external(erlang, "gamut_resizable_ffi", "follow_pointer")
@external(javascript, "../resizable.ffi.mjs", "followPointer")
fn follow_pointer(id: String, vertical: Bool, callback: fn(Int) -> Nil) -> Nil
