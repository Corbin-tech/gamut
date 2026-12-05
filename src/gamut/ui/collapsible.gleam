//// Collapsible — a disclosure button that reveals a section of content.
////
//// Implements the WAI-ARIA APG Disclosure (Show/Hide) pattern:
//// <https://www.w3.org/WAI/ARIA/apg/patterns/disclosure/>
////
//// gamut collapsibles are controlled: your model owns the open state, this
//// module renders the button with `aria-expanded` and `aria-controls` and
//// the panel, and you wire the toggle event. The root renders
//// `data-open="true"`/`"false"`, and CSS alone drives the reveal: the panel
//// is a one-row grid whose row animates from `0fr` (closed) to `1fr`
//// (open) — the modern height animation, no JavaScript. Closed content
//// stays in the DOM for the animation but is `visibility: hidden`, which
//// takes it out of the tab order and the accessibility tree.
////
//// `attrs` land on the disclosure **button** — that is where you wire
//// `event.on_click`.
////
//// ## Keyboard contract
////
//// - `Enter` activates the disclosure button and toggles the content.
//// - `Space` does the same.
//// - Both come free from the native `<button type="button">` — you only
////   wire the toggle message.
//// - `Tab` / `Shift + Tab` flow through the page sequence naturally: the
////   button, then the content while it is open; closed content is not
////   focusable.
////
//// ## Example
////
//// A controlled disclosure — the model owns the open state:
////
//// ```gleam
//// import gamut/ui/collapsible
//// import lustre/element.{type Element, text}
//// import lustre/element/html
//// import lustre/event
////
//// pub type Model {
////   Model(open: Bool)
//// }
////
//// pub type Msg {
////   Toggle
//// }
////
//// pub fn update(model: Model, msg: Msg) -> Model {
////   case msg {
////     Toggle -> Model(open: !model.open)
////   }
//// }
////
//// pub fn view(model: Model) -> Element(Msg) {
////   collapsible.collapsible(
////     props: collapsible.props(),
////     attrs: [event.on_click(Toggle)],
////     id: "invoice-notes",
////     open: model.open,
////     summary: [text("Notes")],
////     content: [
////       html.p([], [
////         text("Booked by Priya. Promised a follow-up call on Thursday."),
////       ]),
////     ],
////   )
//// }
//// ```

import gamut/internal/attrs
import gamut/ui/icons/actions
import gamut/ui/icons/navigation
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// The rotating affordance at the trailing edge of the button. The chevron
/// turns 180°; the plus turns 45° into a close cross.
pub type Marker {
  Chevron
  Plus
}

/// Typed, defaulted configuration for a collapsible.
pub type Props {
  Props(marker: Marker)
}

/// Default collapsible configuration: chevron marker.
pub fn props() -> Props {
  Props(marker: Chevron)
}

/// A single disclosure: the button (id `"{id}-button"`, `aria-expanded`,
/// `aria-controls`), then the panel — id `"{id}-panel"`, an animatable
/// grid wrapper whose inner element clips and hides closed content.
///
/// `attrs` land on the disclosure button: wire `event.on_click` there.
pub fn collapsible(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  summary summary: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  let button_id = id <> "-button"
  let panel_id = id <> "-panel"
  html.div(
    [
      attribute.class("gamut-collapsible"),
      // CSS reads this to drive the grid-row and marker animation.
      attribute.data("open", bool_name(open)),
    ],
    [
      html.button(
        attrs.merge(
          [
            attribute.class("gamut-collapsible__button"),
            attribute.id(button_id),
            attribute.attribute("type", "button"),
            attribute.attribute("aria-expanded", bool_name(open)),
            attribute.attribute("aria-controls", panel_id),
          ],
          attrs,
        ),
        [
          html.span([attribute.class("gamut-collapsible__summary")], summary),
          marker_icon(props.marker),
        ],
      ),
      html.div(
        [
          attribute.class("gamut-collapsible__panel"),
          attribute.id(panel_id),
        ],
        [
          html.div([attribute.class("gamut-collapsible__inner")], content),
        ],
      ),
    ],
  )
}

fn marker_icon(marker: Marker) -> Element(msg) {
  let classes =
    "gamut-collapsible__marker "
    <> case marker {
      Chevron -> "gamut-collapsible__marker--chevron"
      Plus -> "gamut-collapsible__marker--plus"
    }
  case marker {
    Chevron -> navigation.chevron_down([attribute.class(classes)])
    Plus -> actions.plus([attribute.class(classes)])
  }
}

fn bool_name(value: Bool) -> String {
  case value {
    True -> "true"
    False -> "false"
  }
}
