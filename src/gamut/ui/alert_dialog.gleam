//// Alert dialog — the WAI-ARIA APG Alert Dialog preset
//// (https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/examples/alertdialog/),
//// built on the shared dialog core.
////
//// ## Contract
////
//// The keyboard and focus contract is the dialog's: focus moves inside on
//// open, `Tab`/`Shift + Tab` cycle within the panel, `Escape` closes (wire
//// the keydown yourself through `attrs`, mapping it to the least
//// destructive action). The panel is `role="alertdialog"` with
//// `aria-modal="true"` — and, per the APG alert dialog guidance, it is
//// both labelled and described: `aria-labelledby="{id}-title"` points at
//// the title header and `aria-describedby="{id}-content"` at the content
//// container.
////
//// There is no close affordance by default: an alert dialog commits
//// through explicit action buttons, which you render in `content` —
//// typically gamut buttons. Put the least destructive action first so the
//// focus trap lands on it (APG: initial focus belongs on the least
//// destructive action), and never pre-select a destructive default.
////
//// ```gleam
//// alert_dialog.alert_dialog(
////   props: alert_dialog.Props(..alert_dialog.props(), id: "discard"),
////   attrs: [on_escape(Cancelled)],
////   open: model.open,
////   title: [html.text("Discard draft?")],
////   content: [
////     html.p([], [html.text("Unsaved changes will be lost.")]),
////     button.button(
////       props: button.props(),
////       attrs: [event.on_click(Cancelled)],
////       content: [html.text("Keep editing")],
////     ),
////     button.button(
////       props: button.Props(..button.props(), variant: button.Solid),
////       attrs: [event.on_click(Discarded)],
////       content: [html.text("Discard")],
////     ),
////   ],
//// )
//// ```
////
//// The panel carries a subtle danger edge: `border-inline-start` on
//// `--gamut-alert-dialog-accent` (default `--gamut-danger`). Set the token
//// to `transparent` — or any other tone token — if the message is not
//// destructive. Everything else (trap/release effects, the update recipe,
//// attribute overriding) is exactly as documented in
//// [`dialog`](../dialog.html).

import gamut/ui/dialog
import gleam/option.{type Option}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

/// Typed, defaulted configuration for an alert dialog: same shape as
/// `dialog.Props`, but `show_close` defaults to `False` — alert dialogs
/// commit through explicit action buttons, not a close affordance.
pub type Props(msg) {
  Props(
    id: String,
    show_close: Bool,
    close_label: String,
    on_close: Option(msg),
  )
}

/// Default alert dialog configuration: no id, no close affordance.
pub fn props() -> Props(msg) {
  Props(id: "", show_close: False, close_label: "Close", on_close: option.None)
}

/// Render a controlled alert dialog.
///
/// All arguments are labelled, exactly as
/// [`dialog.dialog`](../dialog.html#dialog): pass the Escape keydown and
/// ARIA overrides in `attrs`; `title` and `content` render in the panel's
/// header and body (the content is wired as the dialog's description).
/// While `open` is `False` nothing renders at all.
pub fn alert_dialog(
  props props: Props(msg),
  attrs attrs: List(Attribute(msg)),
  open open: Bool,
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
    role: dialog.AlertDialog,
    modifier: "gamut-alert-dialog",
    title: title,
    content: content,
  )
}
