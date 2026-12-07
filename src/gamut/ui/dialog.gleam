//// Controlled modal dialog — the WAI-ARIA APG Dialog (Modal) pattern
//// (https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/).
////
//// ## Keyboard and focus contract
////
//// - Nothing renders while the dialog is closed.
//// - Opening: focus moves to an element inside the panel — the first
////   focusable element, or the panel itself when there is none (it carries
////   `tabindex="-1"`). [`trap`](#trap) does this for you.
//// - `Tab`: next focusable element inside the panel, wrapping from the
////   last to the first. `Shift + Tab`: previous, wrapping from the first
////   to the last. Focus never reaches the background while open.
//// - `Escape`: closes the dialog. You wire this keydown yourself through
////   `attrs` — only your model knows what closing means (recipe below).
//// - Closing: focus returns to the element that invoked the dialog, the
////   Tab cycle stops, and background scrolling unlocks. [`release`](#release)
////   does all three.
//// - While open, the overlay covers the viewport (pointer events to the
////   background are blocked) and the page scroll is locked.
////
//// The panel is `role="dialog"` with `aria-modal="true"`, labelled by its
//// title header via `aria-labelledby="{id}-title"`. Pass an `id` in
//// `props`: it names the panel element (the trap target) and derives the
//// title id. Every user attribute replaces ours by name and classes
//// concatenate, so ARIA overrides go through `attrs`.
////
//// ## Wiring it up
////
//// Dialogs are controlled: your model owns `open`, the component renders
//// nothing while closed, and the trap/release effects run from your
//// `update` — `trap` when `open` becomes `True`, `release` on every close
//// path:
////
//// ```gleam
//// import gamut/ui/button
//// import gamut/ui/dialog
//// import gleam/dynamic/decode
//// import gleam/option
//// import lustre/attribute.{type Attribute}
//// import lustre/effect.{type Effect}
//// import lustre/element.{type Element}
//// import lustre/element/html
//// import lustre/event
////
//// pub type Model {
////   Model(open: Bool)
//// }
////
//// pub type Msg {
////   Opened
////   Closed
//// }
////
//// pub fn init() -> #(Model, Effect(Msg)) {
////   #(Model(False), effect.none())
//// }
////
//// pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
////   case msg {
////     Opened -> #(Model(True), dialog.trap("confirm"))
////     Closed -> #(Model(False), dialog.release("confirm"))
////   }
//// }
////
//// // Escape closes; any other key fails the decoder and is silently ignored.
//// fn on_escape(close: Msg) -> Attribute(Msg) {
////   event.on("keydown", {
////     use key <- decode.field("key", decode.string)
////     case key {
////       "Escape" -> decode.success(close)
////       _ -> decode.failure(close, "Escape")
////     }
////   })
//// }
////
//// pub fn view(model: Model) -> Element(Msg) {
////   dialog.dialog(
////     props: dialog.Props(
////       ..dialog.props(),
////       id: "confirm",
////       on_close: option.Some(Closed),
////     ),
////     attrs: [on_escape(Closed)],
////     open: model.open,
////     title: [html.text("Discard draft?")],
////     content: [
////       html.p([], [html.text("Unsaved changes will be lost.")]),
////       button.button(
////         props: button.props(),
////         attrs: [event.on_click(Closed)],
////         content: [html.text("Keep editing")],
////       ),
////     ],
////   )
//// }
//// ```
////
//// Call [`trap`](#trap) with the same id you passed in `props`: it locks
//// the page scroll and, once the panel is in the DOM (before the browser
//// paints), moves focus inside it. Call [`release`](#release) whenever
//// `open` turns `False` — close button, Escape, or your own logic.

import gamut/internal/attrs
import gamut/ui/button
import gamut/ui/icons/navigation
import gleam/option.{type Option}
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Which dialog role the family renders: `Dialog` for modal dialogs and
/// sheets, `AlertDialog` for the alert dialog preset.
pub type Role {
  Dialog
  AlertDialog
}

/// Typed, defaulted configuration for a dialog.
///
/// - `id` names the panel element and derives the title/content ids used
///   for the ARIA wiring; it is also the selector the focus trap targets.
///   Empty means no wiring is emitted — pass an id.
/// - `show_close` renders the labelled close affordance in the header.
/// - `close_label` names the close affordance (default `"Close"`); set it
///   to translate the dialog.
/// - `on_close` is dispatched by that affordance when clicked; `None`
///   leaves it inert (server-render, or wire your own dismissal).
pub type Props(msg) {
  Props(
    id: String,
    show_close: Bool,
    close_label: String,
    on_close: Option(msg),
  )
}

/// Default dialog configuration: closable, no id, inert close button.
pub fn props() -> Props(msg) {
  Props(id: "", show_close: True, close_label: "Close", on_close: option.None)
}

/// Render a controlled modal dialog.
///
/// All arguments are labelled. Use record-update on `props()` for the id,
/// the close affordance, and its message; pass the Escape keydown (and any
/// ARIA overrides) in `attrs`; `title` and `content` render in the panel's
/// header and body. While `open` is `False` nothing renders at all.
pub fn dialog(
  props props: Props(msg),
  attrs attrs: List(Attribute(msg)),
  open open: Bool,
  title title: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  view(
    props,
    attrs,
    open,
    role: Dialog,
    modifier: "",
    title: title,
    content: content,
  )
}

/// The shared render core for the dialog family — `dialog`, `alert_dialog`,
/// and `sheet` are presets over this. Prefer those; this is public so the
/// presets can reuse it.
pub fn view(
  props props: Props(msg),
  attrs attrs: List(Attribute(msg)),
  open open: Bool,
  role role: Role,
  modifier modifier: String,
  title title: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  case open {
    False -> element.none()
    True -> render(props, attrs, role, modifier, title, content)
  }
}

fn render(
  props: Props(msg),
  attrs: List(Attribute(msg)),
  role: Role,
  modifier: String,
  title: List(Element(msg)),
  content: List(Element(msg)),
) -> Element(msg) {
  let role_name = case role {
    Dialog -> "dialog"
    AlertDialog -> "alertdialog"
  }
  let panel_class = case modifier {
    "" -> "gamut-dialog__panel"
    _ -> "gamut-dialog__panel " <> modifier
  }
  let described = role == AlertDialog

  let panel_defaults = case props.id, described {
    "", _ -> [
      attribute.class(panel_class),
      attribute.attribute("role", role_name),
      attribute.attribute("aria-modal", "true"),
      attribute.attribute("tabindex", "-1"),
    ]
    _, True -> [
      attribute.class(panel_class),
      attribute.attribute("role", role_name),
      attribute.attribute("aria-modal", "true"),
      attribute.attribute("tabindex", "-1"),
      attribute.id(props.id),
      attribute.attribute("aria-labelledby", props.id <> "-title"),
      attribute.attribute("aria-describedby", props.id <> "-content"),
    ]
    _, False -> [
      attribute.class(panel_class),
      attribute.attribute("role", role_name),
      attribute.attribute("aria-modal", "true"),
      attribute.attribute("tabindex", "-1"),
      attribute.id(props.id),
      attribute.attribute("aria-labelledby", props.id <> "-title"),
    ]
  }

  let title_attrs = case props.id {
    "" -> [attribute.class("gamut-dialog__title")]
    _ -> [
      attribute.class("gamut-dialog__title"),
      attribute.id(props.id <> "-title"),
    ]
  }

  let content_attrs = case props.id, described {
    "", _ -> [attribute.class("gamut-dialog__content")]
    _, True -> [
      attribute.class("gamut-dialog__content"),
      attribute.id(props.id <> "-content"),
    ]
    _, False -> [attribute.class("gamut-dialog__content")]
  }

  let header = case props.show_close {
    True ->
      html.header([attribute.class("gamut-dialog__header")], [
        html.h2(title_attrs, title),
        close_button(props.close_label, props.on_close),
      ])
    False ->
      html.header([attribute.class("gamut-dialog__header")], [
        html.h2(title_attrs, title),
      ])
  }

  html.div([attribute.class("gamut-dialog")], [
    html.div([attribute.class("gamut-dialog__overlay")], []),
    html.div(attrs.merge(panel_defaults, attrs), [
      header,
      html.div(content_attrs, content),
    ]),
  ])
}

fn close_button(label: String, on_close: Option(msg)) -> Element(msg) {
  let events = case on_close {
    option.Some(close) -> [event.on_click(close)]
    option.None -> []
  }
  button.button(
    props: button.Props(variant: button.Ghost, size: button.Sm),
    attrs: attrs.merge(
      [
        attribute.class("gamut-dialog__close"),
        attribute.type_("button"),
        attribute.attribute("aria-label", label),
      ],
      events,
    ),
    content: [navigation.x([])],
  )
}

/// Open-side effect for a dialog: lock the page scroll, then — once the
/// panel is in the DOM, before the browser paints — save the invoking
/// element, move focus inside the panel, and start the Tab cycle. Run this
/// from your `update` when `open` becomes `True`, passing the same id you
/// put in `props`.
pub fn trap(id: String) -> Effect(msg) {
  effect.batch([
    effect.from(fn(_dispatch) { lock_scroll() }),
    // effect.from runs before the render that mounts the panel, so the
    // trap waits for the updated DOM — before_paint guarantees that.
    effect.before_paint(fn(_dispatch, _root) { trap_focus("#" <> id) }),
  ])
}

/// Close-side effect for the dialog `id`: return focus to the invoking
/// element, stop the Tab cycle, and unlock the page scroll once no modal
/// is left open. Run this from your `update` on every close path, with the
/// id you gave [`trap`](#trap).
pub fn release(id: String) -> Effect(msg) {
  effect.from(fn(_dispatch) {
    release_focus("#" <> id)
    unlock_scroll()
  })
}

@external(erlang, "gamut_dialog_ffi", "trap_focus")
@external(javascript, "../dialog.ffi.mjs", "trapFocus")
fn trap_focus(selector: String) -> Nil

@external(erlang, "gamut_dialog_ffi", "release_focus")
@external(javascript, "../dialog.ffi.mjs", "releaseFocus")
fn release_focus(selector: String) -> Nil

@external(erlang, "gamut_dialog_ffi", "lock_scroll")
@external(javascript, "../dialog.ffi.mjs", "lockScroll")
fn lock_scroll() -> Nil

@external(erlang, "gamut_dialog_ffi", "unlock_scroll")
@external(javascript, "../dialog.ffi.mjs", "unlockScroll")
fn unlock_scroll() -> Nil
