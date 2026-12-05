//// Compositional container: a surface panel with header, content, and footer
//// sections.
////
//// A card is pure structure. `card` renders the panel (surface background,
//// hairline border, large radius, small shadow); `card_header`,
//// `card_content`, and `card_footer` render its padded sections — the header
//// and footer carry hairline rules. Every section is optional and the panel
//// stacks whatever it is given.
////
//// Deviation from the library's `Props` pattern, documented here: a card has
//// no option axis yet, so all four functions take `(attrs, content)` only —
//// no `props` label. When the first real option arrives (e.g. a padding
//// variant), a `Props` type is added and takes the leading slot.
////
//// Accessibility: no WAI-ARIA APG pattern applies — a card is a grouping, not
//// a widget. Give `card_header` a real heading element for document
//// structure. If a card becomes interactive, put a single interactive element
//// inside it and let that own focus; do not make the card itself a click
//// target without following the button pattern.
////
//// Tokens consumed: `--gamut-surface`, `--gamut-border-subtle`,
//// `--gamut-radius-lg`, `--gamut-shadow-sm`, and `--gamut-space-m` via the
//// `--gamut-card-padding` component token — override it to re-pad every
//// section at once.
////
//// ```gleam
//// card.card(
////   attrs: [],
////   content: [
////     card.card_header(attrs: [], content: [html.h2([], [html.text("Plan"])])]),
////     card.card_content(attrs: [], content: [html.text("Usage this month")]),
////     card.card_footer(attrs: [], content: [html.text("Updated 2m ago")]),
////   ],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Render the card panel.
///
/// Both arguments are labelled; content is the list of sections.
pub fn card(
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(attrs.merge([attribute.class("gamut-card")], attrs), content)
}

/// Render the top section: padded, with a hairline rule below it.
///
/// Stacks its content in a column — title over description, typically with a
/// heading element carrying the title.
pub fn card_header(
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge([attribute.class("gamut-card-header")], attrs),
    content,
  )
}

/// Render the body section: padded, no rules.
pub fn card_content(
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge([attribute.class("gamut-card-content")], attrs),
    content,
  )
}

/// Render the bottom section: padded, hairline rule above, laid out as a row.
///
/// Inside the panel it pins to the bottom edge whenever the body is shorter
/// than the card.
pub fn card_footer(
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge([attribute.class("gamut-card-footer")], attrs),
    content,
  )
}
