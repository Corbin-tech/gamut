//// Typed skeleton: a loading placeholder in the shape of the content to come.
////
//// `Line` renders a full-width text bar, `Circle` an avatar-class disc,
//// `Rect` a thumbnail block. The pulse animates opacity only — compositor
//// work, no layout, and deliberately no gradient shimmer.
////
//// Childless, documented deviation from the library's default signature: the
//// render function takes `(props, attrs)` — a placeholder has no content.
////
//// Accessibility: `aria-hidden="true"` is baked in — the placeholder is
//// decoration, never the loading announcement. Announce loading from a parent
//// `role="status"` live region that exists in the DOM before the
//// announcement (the gamut floor), e.g. with visually hidden text such as
//// "Loading…". No WAI-ARIA APG pattern applies. Under
//// `prefers-reduced-motion: reduce` the pulse stops explicitly, leaving a
//// static placeholder.
////
//// Tokens consumed: `--gamut-bg-element` for the block, the radius scale per
//// shape, and pulse timing through the component tokens
//// `--gamut-skeleton-pulse-duration` and `--gamut-skeleton-pulse-min-opacity`.
////
//// ```gleam
//// skeleton.skeleton(
////   props: skeleton.Props(shape: skeleton.Circle),
////   attrs: [],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// The block shape that mirrors the content being loaded.
pub type Shape {
  /// A full-width bar, one line of text tall. The default.
  Line
  /// A disc the size of a medium avatar.
  Circle
  /// A thumbnail block.
  Rect
}

/// Typed, defaulted configuration for a skeleton.
pub type Props {
  Props(shape: Shape)
}

/// Default skeleton configuration: line.
pub fn props() -> Props {
  Props(shape: Line)
}

fn shape_class(shape: Shape) -> String {
  case shape {
    Line -> "gamut-skeleton--line"
    Circle -> "gamut-skeleton--circle"
    Rect -> "gamut-skeleton--rect"
  }
}

/// Render a skeleton placeholder.
///
/// Both arguments are labelled. Use record-update on `props()` to vary the
/// shape; extra attributes merge into the root (a caller may still override
/// `aria-hidden` if a placeholder must be exposed).
pub fn skeleton(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge(
      [
        attribute.class("gamut-skeleton " <> shape_class(props.shape)),
        attribute.attribute("aria-hidden", "true"),
      ],
      attrs,
    ),
    [],
  )
}
