//// Shared base for generated icon components.
////
//// Icons are decorative by default (`aria-hidden="true"`), inherit color
//// from text via `currentColor`, and size themselves from the font
//// (`.gamut-icon` is a 1em square, optically baseline-aligned). Category
//// modules live in `gamut/ui/icons/*` — one typed function per icon,
//// tree-shaken at the function level by any ES-module bundler.

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/svg.{path, svg}

/// Wrap SVG path data into a `<path>` element.
pub fn glyph(d: String) -> Element(msg) {
  path([attribute.attribute("d", d)])
}

/// The shared icon root: 24px grid, 2px round stroke, currentColor.
///
/// User attributes win by name; `class` values concatenate. Pass
/// `attribute.attribute("aria-hidden", "false")` plus a label when an icon
/// is meaningful on its own.
pub fn icon(
  attrs: List(Attribute(msg)),
  glyphs: List(Element(msg)),
) -> Element(msg) {
  svg(
    attrs.merge(
      [
        attribute.class("gamut-icon"),
        attribute.attribute("viewBox", "0 0 24 24"),
        attribute.attribute("fill", "none"),
        attribute.attribute("stroke", "currentColor"),
        attribute.attribute("stroke-width", "2"),
        attribute.attribute("stroke-linecap", "round"),
        attribute.attribute("stroke-linejoin", "round"),
        attribute.attribute("aria-hidden", "true"),
      ],
      attrs,
    ),
    glyphs,
  )
}
