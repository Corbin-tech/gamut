//// Hover card — a preview of what a link leads to, shown on hover or
//// focus.
////
//// The APG has no hover card pattern. This follows the Tooltip pattern's
//// timing and WCAG 1.4.13 (content on hover or focus): the card appears
//// after a delay token, stays while the pointer is over the link or the
//// card, and shows on keyboard focus too. It is CSS-only, and positioned
//// by `gamut/ui/floating`.
////
//// - The card is a preview only: the link must make sense alone and lead
////   to the same content. Put nothing interactive in it. While hidden it
////   is out of the accessibility tree (`visibility: hidden`); while shown
////   it is exposed like any other content.
//// - `Escape` must dismiss it (WCAG 1.4.13). The component holds no
////   state, so wire it: set `dismissed` in `props` on `Escape`
////   (`floating.on_escape` in `attrs`), and clear it when the pointer or
////   focus leaves. The link stays mounted and keeps focus.
////
//// ```gleam
//// // model: reviewer_dismissed: Bool
//// ReviewerEscaped -> Model(..model, reviewer_dismissed: True)
//// ReviewerLeft -> Model(..model, reviewer_dismissed: False)
//// ```
////
//// ```gleam
//// hover_card.hover_card(
////   props: hover_card.Props(
////     ..hover_card.props(),
////     dismissed: model.reviewer_dismissed,
////   ),
////   attrs: [
////     floating.on_escape(ReviewerEscaped),
////     event.on("mouseleave", decode.success(ReviewerLeft)),
////     event.on("focusout", decode.success(ReviewerLeft)),
////   ],
////   id: "author",
////   trigger: html.a([attribute.href("/people/mira")], [html.text("Mira Patel")]),
////   content: [profile_preview()],
//// )
//// ```

import gamut/internal/attrs
import gamut/ui/floating
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Typed, defaulted configuration for a hover card.
pub type Props {
  Props(
    placement: floating.Placement,
    /// Hide the card although the link is hovered or focused: set it on
    /// `Escape`, clear it when the pointer or focus leaves.
    dismissed: Bool,
  )
}

/// Default configuration: below the link, start-aligned.
pub fn props() -> Props {
  Props(placement: floating.placement(), dismissed: False)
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
  let dismissed = case props.dismissed {
    True -> [attribute.data("dismissed", "")]
    False -> []
  }
  html.span(
    attrs.merge(
      [
        attribute.id(id),
        attribute.class("gamut-hover-card-anchor"),
        ..list.append(dismissed, floating.anchor(id))
      ],
      attrs,
    ),
    [
      trigger,
      html.span(
        [
          attribute.class("gamut-hover-card"),
          ..floating.panel(id, props.placement)
        ],
        content,
      ),
    ],
  )
}
