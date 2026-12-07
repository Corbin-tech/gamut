//// Toggle — one button that is either on or off, such as Bold in a
//// toolbar.
////
//// Implements the toggle variant of the WAI-ARIA APG Button pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/button/>): a native button
//// with `aria-pressed`. `Enter` and `Space` come from the platform, and
//// the pressed styling keys off the attribute, so it is CSS-only.
////
//// - The label must not change with the state: "Bold" is pressed or not;
////   it never becomes "Not bold".
//// - An icon-only toggle needs `attribute.aria_label(…)` in `attrs`.
//// - For a set of related toggles, use `gamut/ui/toggle_group`.
////
//// ```gleam
//// toggle.toggle(
////   props: toggle.Props(..toggle.props(), variant: toggle.Ghost),
////   attrs: [attribute.aria_label("Bold"), event.on_click(BoldToggled)],
////   pressed: model.bold,
////   content: [icon.bold([])],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Visual style of the toggle.
pub type Variant {
  /// Hairline border, the toggle-group look. The default.
  Outline
  /// No border until hovered or pressed, for toolbars.
  Ghost
}

/// Control size, matching the button heights.
pub type Size {
  Sm
  Md
  Lg
}

/// Typed, defaulted configuration for a toggle.
pub type Props {
  Props(variant: Variant, size: Size)
}

/// Default toggle configuration: outline, medium.
pub fn props() -> Props {
  Props(variant: Outline, size: Md)
}

/// Render a toggle button.
pub fn toggle(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  pressed pressed: Bool,
  content content: List(Element(msg)),
) -> Element(msg) {
  html.button(
    attrs.merge(
      [
        attribute.class(
          "gamut-toggle "
          <> variant_class(props.variant)
          <> " "
          <> size_class(props.size),
        ),
        attribute.type_("button"),
        attribute.aria_pressed(case pressed {
          True -> "true"
          False -> "false"
        }),
      ],
      attrs,
    ),
    content,
  )
}

fn variant_class(variant: Variant) -> String {
  case variant {
    Outline -> "gamut-toggle--outline"
    Ghost -> "gamut-toggle--ghost"
  }
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-toggle--sm"
    Md -> "gamut-toggle--md"
    Lg -> "gamut-toggle--lg"
  }
}
