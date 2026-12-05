//// Accordion — vertically stacked sections that expand and collapse.
////
//// Implements the WAI-ARIA APG Accordion pattern:
//// <https://www.w3.org/WAI/ARIA/apg/patterns/accordion/>
////
//// gamut accordions are controlled: your model owns which items are open,
//// this module renders the correct structure and states — per the pattern,
//// each header button is wrapped in a heading with an explicit level, and
//// carries `aria-expanded` and `aria-controls`; each visible panel is a
//// `role="region"` labelled by its button — and you wire the toggle
//// events. Any number of items may be open at once: the pattern allows it,
//// and this module enforces nothing, so a single-open accordion is just a
//// different `update` (shown below).
////
//// Compose it from [`accordion`](#accordion) as the container with
//// [`item`](#item) elements as its content. An `item`'s `attrs` land on its
//// header **button** — that is where you wire `event.on_click`.
////
//// ## Keyboard contract
////
//// - `Enter` or `Space` on a collapsed header expands its panel; on an
////   expanded header it collapses the panel again. The header is a native
////   `<button type="button">`, so this needs no wiring beyond your toggle
////   message.
//// - `Tab` / `Shift + Tab` move through the page tab sequence normally —
////   every header button and every focusable element inside an open panel
////   is part of it.
//// - The pattern defines **no arrow-key behavior** for accordions: arrows
////   keep their normal page semantics (scrolling, moving within a panel).
////   An open panel that would exceed the screen can simply be scrolled.
////
//// ## Example
////
//// A multiple-open accordion — the model keeps a set of open item indexes:
////
//// ```gleam
//// import gamut/ui/accordion
//// import gleam/set.{type Set}
//// import lustre/element.{type Element, text}
//// import lustre/element/html
//// import lustre/event
////
//// pub type Model {
////   Model(open: Set(Int))
//// }
////
//// pub type Msg {
////   Toggle(Int)
//// }
////
//// pub fn update(model: Model, msg: Msg) -> Model {
////   case msg {
////     Toggle(index) ->
////       case set.contains(model.open, index) {
////         True -> Model(open: set.delete(model.open, index))
////         False -> Model(open: set.insert(model.open, index))
////       }
////   }
//// }
////
//// pub fn view(model: Model) -> Element(Msg) {
////   let section = fn(index: Int, title: String, body: String) {
////     accordion.item(
////       props: accordion.props(),
////       attrs: [event.on_click(Toggle(index))],
////       id: "faq-" <> case index {
////         0 -> "shipping"
////         1 -> "returns"
////         _ -> "warranty"
////       },
////       open: set.contains(model.open, index),
////       summary: [text(title)],
////       content: [html.p([], [text(body)])],
////     )
////   }
////
////   accordion.accordion(
////     props: accordion.props(),
////     attrs: [],
////     content: [
////       section(0, "Shipping", "Free over $60, otherwise $4.50 flat."),
////       section(1, "Returns", "30 days. We pay the label; you keep the box."),
////       section(2, "Warranty", "Two years on the motor, lifetime on the oak."),
////     ],
////   )
//// }
//// ```
////
//// For a single-open accordion, make `update` replace the set instead of
//// inserting into it — collapse the previously open item and never allow
//// zero open, or allow zero, as your product requires. The pattern permits
//// both, and some implementations pin one item open with
//// `aria-disabled="true"` on its header.

import gamut/internal/attrs
import gamut/ui/icons/navigation
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// How items are separated visually.
pub type Separators {
  /// Hairline rules between items. The default.
  Hairline
  /// Each item is its own bordered surface, with a gap between items.
  Gap
}

/// The heading level that wraps each item's header button, matching the
/// item's place in the page outline. The APG pattern requires every
/// accordion header button to live inside a heading with an explicit level.
pub type Level {
  H2
  H3
  H4
  H5
  H6
}

/// Typed, defaulted configuration. Both [`accordion`](#accordion) and
/// [`item`](#item) take it: the container reads `separators`, each item
/// reads `level`.
pub type Props {
  Props(separators: Separators, level: Level)
}

/// Default accordion configuration: hairline separators, level-3 headings.
pub fn props() -> Props {
  Props(separators: Hairline, level: H3)
}

/// The container: a `div` stacking [`item`](#item) elements.
pub fn accordion(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge(
      [
        attribute.class("gamut-accordion " <> separator_class(props.separators)),
      ],
      attrs,
    ),
    content,
  )
}

/// One expandable section: a heading of the configured [`Level`](#Level)
/// wrapping a header `button` (id `"{id}-button"`, `aria-expanded`,
/// `aria-controls`), followed by the panel — `role="region"`, id
/// `"{id}-panel"`, labelled by the button, and `hidden` when closed.
///
/// `attrs` land on the header button: wire `event.on_click` there. The
/// summary is grouped to the leading edge of the button and the rotating
/// chevron to the trailing edge.
pub fn item(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  summary summary: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  let button_id = id <> "-button"
  let panel_id = id <> "-panel"
  let panel_hidden = case open {
    True -> []
    False -> [attribute.hidden(True)]
  }
  let header =
    html.button(
      attrs.merge(
        [
          attribute.class("gamut-accordion__button"),
          attribute.id(button_id),
          attribute.attribute("type", "button"),
          attribute.attribute("aria-expanded", bool_name(open)),
          attribute.attribute("aria-controls", panel_id),
        ],
        attrs,
      ),
      [
        html.span([attribute.class("gamut-accordion__summary")], summary),
        navigation.chevron_down([attribute.class("gamut-accordion__chevron")]),
      ],
    )
  html.div(
    [attribute.class("gamut-accordion__item")],
    [
      heading(props.level, header),
      html.div(
        [
          attribute.class("gamut-accordion__panel"),
          attribute.id(panel_id),
          attribute.attribute("role", "region"),
          attribute.attribute("aria-labelledby", button_id),
          ..panel_hidden
        ],
        content,
      ),
    ],
  )
}

fn heading(
  level: Level,
  button: Element(msg),
) -> Element(msg) {
  let attrs = [attribute.class("gamut-accordion__heading")]
  case level {
    H2 -> html.h2(attrs, [button])
    H3 -> html.h3(attrs, [button])
    H4 -> html.h4(attrs, [button])
    H5 -> html.h5(attrs, [button])
    H6 -> html.h6(attrs, [button])
  }
}

fn separator_class(separators: Separators) -> String {
  case separators {
    Hairline -> "gamut-accordion--hairline"
    Gap -> "gamut-accordion--gap"
  }
}

fn bool_name(value: Bool) -> String {
  case value {
    True -> "true"
    False -> "false"
  }
}
