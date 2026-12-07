//// Shared base for generated icon components.
////
//// Icons are decorative by default (`aria-hidden="true"`), inherit color
//// from text via `currentColor`, and size themselves from the font
//// (`.gamut-icon` is a 1em square, optically baseline-aligned). Category
//// modules live in `gamut/ui/icons/*` — one typed function per icon,
//// tree-shaken at the function level by any ES-module bundler. The soft
//// style lives in `gamut/ui/icons/soft/*` with the same function names.
////
//// Motion is opt-in. Some icons carry one motion that acts out what the
//// object does (a bin lid lifts, a bell swings). Add `animated()` to play
//// it once when the nearest button, link, or menu item is hovered or gets
//// keyboard focus, or set `data-play` on the icon to play it from your
//// own state. Nothing plays under `prefers-reduced-motion`.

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

/// Opt this icon in to its motion. An icon without a motion ignores it.
///
/// ```gleam
/// button.button(props: button.props(), attrs: [], content: [
///   actions.trash([icon.animated()]),
///   html.text("Delete"),
/// ])
/// ```
pub fn animated() -> Attribute(msg) {
  attribute.class("gamut-icon--animated")
}

/// The icon root for an icon that has a motion. Generated code calls this;
/// `turn` is the rotation in degrees for the `rotate` motion, or `""`.
pub fn motion(
  preset: String,
  turn: String,
  attrs: List(Attribute(msg)),
  glyphs: List(Element(msg)),
) -> Element(msg) {
  let turn_style = case turn {
    "" -> []
    _ -> [attribute.style("--gamut-icon-turn", turn <> "deg")]
  }
  icon(
    attrs.merge(
      [attribute.attribute("data-motion", preset), ..turn_style],
      attrs,
    ),
    glyphs,
  )
}

/// A `<path>` with part attributes: `moving`, `pivot`, `vector`, `drawn`,
/// `light`.
pub fn part(d: String, attrs: List(Attribute(msg))) -> Element(msg) {
  path([attribute.attribute("d", d), ..attrs])
}

/// Marks a part as one that moves.
pub fn moving() -> Attribute(msg) {
  attribute.class("gamut-icon__move")
}

/// The point a moving part turns or scales around, in grid units
/// (`"12px 4px"`).
pub fn pivot(origin: String) -> Attribute(msg) {
  attribute.style("transform-origin", origin)
}

/// The direction a `nudge` part travels, in grid units.
pub fn vector(dx: String, dy: String) -> Attribute(msg) {
  attribute.styles([
    #("--gamut-icon-dx", dx <> "px"),
    #("--gamut-icon-dy", dy <> "px"),
  ])
}

/// Normalizes the path length so the `draw` motion can draw it on.
pub fn drawn() -> Attribute(msg) {
  attribute.attribute("pathLength", "1")
}

/// Paints the part in the second tone (`--gamut-icon-tone`).
pub fn light() -> Attribute(msg) {
  attribute.attribute("data-tone", "light")
}
