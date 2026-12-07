//// Popover — a non-modal panel of interactive content, anchored to the
//// button that opens it.
////
//// The trigger follows the WAI-ARIA APG Disclosure pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/disclosure/>): a button with
//// `aria-expanded`, `aria-controls`, and `aria-haspopup="dialog"`. The
//// panel is a non-modal `role="dialog"` named by `props.label`: focus is
//// not trapped, and the page stays usable behind it.
////
//// ## Contract
////
//// - Controlled: your model owns `open`. Nothing renders while closed.
//// - The trigger toggles the popover. Clicks go through the trigger
////   callback's attributes, or your own `event.on_click` added to them.
//// - `Escape` closes the popover and returns focus to the trigger: wire
////   [`on_escape`](#on_escape) on the popover and return
////   [`return_focus`](#return_focus) from `update`.
//// - A pointer press outside closes it: return `floating.dismiss(id, …)`
////   when it opens. Focus stays where the user put it.
//// - Placement comes from `props.placement` and flips at the viewport
////   edge where CSS anchor positioning exists (see `gamut/ui/floating`).
////
//// ```gleam
//// // update
//// FiltersToggled -> #(
////   Model(..model, filters_open: !model.filters_open),
////   floating.dismiss("filters", FiltersDismissed),
//// )
//// FiltersDismissed -> #(Model(..model, filters_open: False), effect.none())
//// FiltersEscaped -> #(
////   Model(..model, filters_open: False),
////   popover.return_focus("filters"),
//// )
////
//// // view
//// popover.popover(
////   props: popover.Props(..popover.props(), label: "Filters"),
////   attrs: [popover.on_escape(FiltersEscaped)],
////   id: "filters",
////   open: model.filters_open,
////   trigger: fn(attrs) {
////     button.button(
////       props: button.Props(..button.props(), variant: button.Outline),
////       attrs: [event.on_click(FiltersToggled), ..attrs],
////       content: [html.text("Filters")],
////     )
////   },
////   content: [filter_form(model)],
//// )
//// ```

import gamut/internal/attrs
import gamut/internal/focus
import gamut/ui/floating
import gleam/dynamic/decode
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Typed, defaulted configuration for a popover.
pub type Props {
  Props(placement: floating.Placement, label: String)
}

/// Default popover configuration: below the trigger, start-aligned. Set
/// `label`: it names the panel for assistive technology.
pub fn props() -> Props {
  Props(placement: floating.placement(), label: "")
}

/// Render a popover. `id` names the wrapper; the trigger gets
/// `{id}-trigger` and the panel `{id}-panel`. `trigger` receives the
/// attributes the trigger button must carry.
pub fn popover(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  trigger trigger: fn(List(Attribute(msg))) -> Element(msg),
  content content: List(Element(msg)),
) -> Element(msg) {
  let trigger_attrs = [
    attribute.id(id <> "-trigger"),
    attribute.aria_haspopup("dialog"),
    attribute.aria_expanded(open),
    attribute.aria_controls(id <> "-panel"),
  ]
  let panel = case open {
    False -> []
    True -> [
      html.div(
        [
          attribute.id(id <> "-panel"),
          attribute.role("dialog"),
          attribute.aria_label(props.label),
          attribute.class("gamut-popover"),
          ..floating.panel(id, props.placement)
        ],
        content,
      ),
    ]
  }
  html.div(attrs.merge([attribute.id(id), ..floating.anchor(id)], attrs), [
    trigger(trigger_attrs),
    ..panel
  ])
}

/// A keydown listener that dispatches `msg` on `Escape` only. Put it in
/// the popover's `attrs`, so it hears keys from the trigger and the panel.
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

/// Close-by-keyboard effect: stop the outside-press watcher and move focus
/// back to the trigger, as the APG asks after `Escape`.
pub fn return_focus(id: String) -> Effect(msg) {
  effect.batch([floating.release(id), focus.element(id <> "-trigger")])
}
