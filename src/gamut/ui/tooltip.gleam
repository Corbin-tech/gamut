//// Tooltip — a hover/focus bubble that labels or describes its trigger.
////
//// Implements the WAI-ARIA APG Tooltip pattern (the pattern is itself
//// marked work-in-progress by the APG):
//// <https://www.w3.org/WAI/ARIA/apg/patterns/tooltip/>
////
//// gamut tooltips are CSS-only in v0.1: the bubble appears when the
//// wrapper is hovered or contains focus (`:focus-within`) after a short
//// delay (`--gamut-tooltip-show-delay`, 400ms by default; 0ms on hide),
//// and disappears on mouse-out or blur. It is never focusable, and focus
//// stays on the trigger, as the pattern requires.
////
//// The association is yours to wire, per the pattern: set an `id` in
//// `props` and reference it from your trigger with `aria-describedby`.
//// `attrs` land on the wrapper `span`; pass your trigger (button, link,
//// icon…) as `content` with its own attributes and events.
////
//// ## Keyboard contract
////
//// - `Escape` dismisses the tooltip. The component holds no state, so
////   this is yours to wire: set `dismissed` in `props` when the trigger
////   reports an `Escape` keydown, and clear it when the pointer or focus
////   leaves. The trigger stays mounted and keeps focus; only the bubble
////   hides. The example wires exactly this.
//// - If invoked on focus, the tooltip is dismissed when the trigger loses
////   focus — handled by CSS (`:focus-within`).
//// - If invoked by hovering, it remains open while the cursor is over the
////   trigger or the bubble — the bubble keeps receiving pointer events.
//// - Focus never moves into the tooltip.
////
//// ## Example
////
//// A trigger whose tooltip can be dismissed with `Escape`:
////
//// ```gleam
//// import gamut/ui/tooltip
//// import gleam/dynamic/decode
//// import lustre/attribute.{attribute}
//// import lustre/element.{type Element, text}
//// import lustre/element/html
//// import lustre/event
////
//// pub type Model {
////   Model(tooltip_dismissed: Bool)
//// }
////
//// pub type Msg {
////   TriggerKeyed(String)
////   TriggerLeft
//// }
////
//// pub fn update(model: Model, msg: Msg) -> Model {
////   case msg {
////     TriggerKeyed("Escape") -> Model(tooltip_dismissed: True)
////     TriggerKeyed(_) -> model
////     // Show it again the next time the trigger is hovered or focused.
////     TriggerLeft -> Model(tooltip_dismissed: False)
////   }
//// }
////
//// pub fn view(model: Model) -> Element(Msg) {
////   tooltip.tooltip(
////     props: tooltip.Props(
////       ..tooltip.props(),
////       id: "copy-tip",
////       dismissed: model.tooltip_dismissed,
////     ),
////     attrs: [event.on("mouseleave", decode.success(TriggerLeft))],
////     label: "Copies the invoice number to your clipboard",
////     content: [
////       html.button(
////         [
////           attribute("aria-describedby", "copy-tip"),
////           event.on_keydown(TriggerKeyed),
////           event.on_blur(TriggerLeft),
////         ],
////         [text("Copy")],
////       ),
////     ],
////   )
//// }
//// ```

import gamut/internal/attrs
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Which side of the trigger the bubble sits on. `Top` is the default —
/// tooltips above the trigger cover less of the content the user is
/// reading.
pub type Placement {
  Top
  Bottom
}

/// Typed, defaulted configuration for a tooltip.
///
/// `id` is rendered on the bubble so your trigger can reference it with
/// `aria-describedby`; leave it at `""` when nothing needs the reference.
pub type Props {
  Props(
    id: String,
    placement: Placement,
    /// Hide the bubble although the trigger is hovered or focused: set it
    /// on `Escape`, clear it when the pointer or focus leaves.
    dismissed: Bool,
  )
}

/// Default tooltip configuration: no id, placed above the trigger.
pub fn props() -> Props {
  Props(id: "", placement: Top, dismissed: False)
}

/// A tooltip: a wrapper `span` containing your trigger (`content`) and the
/// bubble — a `span` with `role="tooltip"` and the `label` text. The bubble
/// reveals on hover or focus within the wrapper, after the show delay.
pub fn tooltip(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  label label: String,
  content content: List(Element(msg)),
) -> Element(msg) {
  let bubble_id = case props.id {
    "" -> []
    id -> [attribute.id(id)]
  }
  let dismissed = case props.dismissed {
    True -> [attribute.data("dismissed", "")]
    False -> []
  }
  html.span(
    attrs.merge(
      [
        attribute.class("gamut-tooltip " <> placement_class(props.placement)),
        ..dismissed
      ],
      attrs,
    ),
    list.append(content, [
      html.span(
        [
          attribute.class("gamut-tooltip__bubble"),
          attribute.attribute("role", "tooltip"),
          ..bubble_id
        ],
        [html.text(label)],
      ),
    ]),
  )
}

fn placement_class(placement: Placement) -> String {
  case placement {
    Top -> "gamut-tooltip--top"
    Bottom -> "gamut-tooltip--bottom"
  }
}
