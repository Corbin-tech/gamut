//// Typed separator: a structural rule between content.
////
//// Horizontal renders an `<hr>` — the native separator, with the role and
//// horizontal orientation built in. Vertical renders a `div` with an explicit
//// `role="separator"` and `aria-orientation="vertical"` so the semantics
//// match the visual axis. This is a static divider, not a focusable window
//// splitter: no WAI-ARIA APG pattern covers non-interactive separators (the
//// APG's Window Splitter pattern governs the interactive kind, with arrow-key
//// contracts this component deliberately does not take on), so the
//// `separator` role semantics are followed instead.
////
//// Childless, documented deviation from the library's default signature: the
//// render function takes `(props, attrs)` — a separator has no content.
////
//// Tokens consumed: `--gamut-border-subtle` through the component tokens
//// `--gamut-separator-color` and `--gamut-separator-thickness` — override
//// either to restyle every separator at once.
////
//// ```gleam
//// separator.separator(
////   props: separator.Props(orientation: separator.Vertical),
////   attrs: [],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// The axis the rule runs along.
pub type Orientation {
  /// A horizontal rule between stacked content. The default.
  Horizontal
  /// A vertical rule between side-by-side content.
  Vertical
}

/// Typed, defaulted configuration for a separator.
pub type Props {
  Props(orientation: Orientation)
}

/// Default separator configuration: horizontal.
pub fn props() -> Props {
  Props(orientation: Horizontal)
}

/// Render a separator.
///
/// Both arguments are labelled. Use record-update on `props()` to vary the
/// orientation. A vertical separator stretches to its container's cross axis
/// in flex and grid layouts.
pub fn separator(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
) -> Element(msg) {
  case props.orientation {
    Horizontal ->
      html.hr(attrs.merge([attribute.class("gamut-separator")], attrs))
    Vertical ->
      html.div(
        attrs.merge(
          [
            attribute.class("gamut-separator gamut-separator--vertical"),
            attribute.role("separator"),
            attribute.attribute("aria-orientation", "vertical"),
          ],
          attrs,
        ),
        [],
      )
  }
}
