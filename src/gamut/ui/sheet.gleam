//// Sheet — a dialog preset that pulls to a viewport edge, following the
//// WAI-ARIA APG Dialog (Modal) pattern
//// (https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/).
////
//// ## Contract
////
//// The keyboard and focus contract is the dialog's, unchanged: focus
//// moves inside on open, `Tab`/`Shift + Tab` cycle within the panel,
//// `Escape` closes (wire the keydown yourself through `attrs`), focus
//// returns to the invoker on close, and the background scroll stays locked
//// while open. The panel is `role="dialog"` with `aria-modal="true"` and
//// the same `aria-labelledby="{id}-title"` wiring — a sheet is just a
//// dialog anchored to an edge.
////
//// `side` picks the edge and its slide-in animation (transform only,
//// standard easing, ≤200ms):
////
//// - `Left` / `Right`: full-height panel, `width: min(92vw, 24rem)`,
////   rounded on its inner edge, sliding in horizontally.
//// - `Bottom`: full-width panel, `max-height: 75vh`, rounded top only,
////   sliding up.
////
//// ```gleam
//// sheet.sheet(
////   props: sheet.Props(
////     ..sheet.props(),
////     id: "filters",
////     on_close: option.Some(Closed),
////   ),
////   attrs: [on_escape(Closed)],
////   open: model.open,
////   side: sheet.Right,
////   title: [html.text("Filters")],
////   content: [html.p([], [html.text("Filter content lives here.")])],
//// )
//// ```
////
//// Everything else (trap/release effects, the update recipe, attribute
//// overriding) is exactly as documented in [`dialog`](../dialog.html).

import gamut/ui/dialog
import gleam/option.{type Option}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

/// Which viewport edge the sheet pulls to.
pub type Side {
  Left
  Right
  Bottom
}

/// Typed, defaulted configuration for a sheet — same shape as
/// `dialog.Props`.
pub type Props(msg) {
  Props(
    id: String,
    show_close: Bool,
    close_label: String,
    on_close: Option(msg),
  )
}

/// Default sheet configuration: closable, no id, inert close button.
pub fn props() -> Props(msg) {
  Props(id: "", show_close: True, close_label: "Close", on_close: option.None)
}

/// Render a controlled sheet.
///
/// All arguments are labelled, exactly as
/// [`dialog.dialog`](../dialog.html#dialog), with `side` picking the edge
/// the panel pulls to. Pass the Escape keydown and ARIA overrides in
/// `attrs`. While `open` is `False` nothing renders at all.
pub fn sheet(
  props props: Props(msg),
  attrs attrs: List(Attribute(msg)),
  open open: Bool,
  side side: Side,
  title title: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  dialog.view(
    props: dialog.Props(
      id: props.id,
      show_close: props.show_close,
      close_label: props.close_label,
      on_close: props.on_close,
    ),
    attrs: attrs,
    open: open,
    role: dialog.Dialog,
    modifier: side_class(side),
    title: title,
    content: content,
  )
}

fn side_class(side: Side) -> String {
  case side {
    Left -> "gamut-sheet--left"
    Right -> "gamut-sheet--right"
    Bottom -> "gamut-sheet--bottom"
  }
}
