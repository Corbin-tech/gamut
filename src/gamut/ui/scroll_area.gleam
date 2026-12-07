//// Scroll area — a fixed-size region whose content scrolls, with quiet
//// scrollbars.
////
//// The scrollbars stay native (`scrollbar-width: thin` and token colors),
//// so wheel, touch, and assistive technology behave as everywhere else.
//// The region is focusable and named, so keyboard users can scroll it
//// with the arrow keys (WCAG 2.1.1); `props.label` names it.
////
//// ```gleam
//// scroll_area.scroll_area(
////   props: scroll_area.Props(..scroll_area.props(), label: "Release notes"),
////   attrs: [tokens.style([tokens.set(tokens.scroll_area_max_height, tokens.rem(12.0))])],
////   content: release_notes(),
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Which way the content scrolls.
pub type Orientation {
  Vertical
  Horizontal
  Both
}

/// Typed, defaulted configuration. Set `label`: it names the region.
pub type Props {
  Props(orientation: Orientation, label: String)
}

/// Default configuration: vertical.
pub fn props() -> Props {
  Props(orientation: Vertical, label: "")
}

/// Render the scroll area.
pub fn scroll_area(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  let orientation = case props.orientation {
    Vertical -> "gamut-scroll-area--vertical"
    Horizontal -> "gamut-scroll-area--horizontal"
    Both -> "gamut-scroll-area--both"
  }
  html.div(
    attrs.merge(
      [
        attribute.class("gamut-scroll-area " <> orientation),
        attribute.role("region"),
        attribute.aria_label(props.label),
        attribute.tabindex(0),
      ],
      attrs,
    ),
    content,
  )
}
