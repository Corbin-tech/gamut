//// Hover card — a preview of what a link leads to, shown on hover or
//// focus.
////
//// The APG has no hover card pattern. This follows the Tooltip pattern's
//// timing and WCAG 1.4.13 (content on hover or focus): the card appears
//// after a delay token, stays while the pointer is over the link or the
//// card, and shows on keyboard focus too. It is CSS-only, and positioned
//// by `gamut/ui/floating`.
////
//// - The card is a preview only: it is hidden from assistive technology,
////   so the link must make sense alone and lead to the same content. Put
////   nothing interactive in it.
//// - `Escape` must dismiss it (WCAG 1.4.13). Wire `floating.on_escape` on
////   the hover card and render the trigger alone while dismissed, as the
////   tooltip recipe does.
////
//// ```gleam
//// hover_card.hover_card(
////   props: hover_card.props(),
////   attrs: [],
////   id: "author",
////   trigger: html.a([attribute.href("/people/mira")], [html.text("Mira Patel")]),
////   content: [profile_preview()],
//// )
//// ```

import gamut/internal/attrs
import gamut/ui/floating
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Typed, defaulted configuration for a hover card.
pub type Props {
  Props(placement: floating.Placement)
}

/// Default configuration: below the link, start-aligned.
pub fn props() -> Props {
  Props(placement: floating.placement())
}

/// Render the link and its card. The card is always in the DOM and shown
/// by CSS.
pub fn hover_card(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  trigger trigger: Element(msg),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.span(
    attrs.merge(
      [
        attribute.id(id),
        attribute.class("gamut-hover-card-anchor"),
        ..floating.anchor(id)
      ],
      attrs,
    ),
    [
      trigger,
      html.span(
        [
          attribute.class("gamut-hover-card"),
          attribute.aria_hidden(True),
          ..floating.panel(id, props.placement)
        ],
        content,
      ),
    ],
  )
}
