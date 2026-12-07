//// Typed button primitive.
////
//// The visual variants and sizes are Gleam custom types — an invalid
//// combination does not compile. All styling flows through locked semantic
//// tokens; the only class names emitted are `gamut-button` plus one modifier
//// per axis.
////
//// ```gleam
//// button.button(
////   props: button.Props(..button.props(), variant: button.Outline),
////   attrs: [],
////   content: [html.text("Cancel")],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Visual style of the button.
pub type Variant {
  /// Filled with the brand solid color. The default.
  Solid
  /// Hairline border on the transparent surface.
  Outline
  /// Brand-tinted background with brand text color.
  Soft
  /// No chrome until hovered.
  Ghost
  /// Filled with the danger color: the confirming action of a destructive
  /// choice (delete, discard). Use at most one per view.
  Danger
}

/// Control size.
pub type Size {
  Sm
  Md
  Lg
}

/// Typed, defaulted configuration for a button.
pub type Props {
  Props(variant: Variant, size: Size)
}

/// Default button configuration: solid, medium.
pub fn props() -> Props {
  Props(variant: Solid, size: Md)
}

fn variant_class(variant: Variant) -> String {
  case variant {
    Solid -> "gamut-button--solid"
    Outline -> "gamut-button--outline"
    Soft -> "gamut-button--soft"
    Ghost -> "gamut-button--ghost"
    Danger -> "gamut-button--danger"
  }
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-button--sm"
    Md -> "gamut-button--md"
    Lg -> "gamut-button--lg"
  }
}

/// Mark a button as busy: sets `aria-busy="true"`, which draws a ring before
/// the label and suppresses pointer hits while keeping keyboard focus on the
/// button. Because a focused busy button can still be activated with Enter or
/// Space, guard the action in `update` (or omit `event.on_click`) while busy.
/// Keep the label; say what is happening in it ("Saving…") or in a live region.
pub fn busy() -> Attribute(msg) {
  attribute.aria_busy(True)
}

/// The attributes of an icon-only button: a square at the control height.
/// The label is required, because the icon is decorative.
pub fn icon_only(label label: String) -> List(Attribute(msg)) {
  [attribute.class("gamut-button--icon"), attribute.aria_label(label)]
}

/// Render a button.
///
/// All three arguments are labelled. Use record-update on `props()` to vary
/// the variant or size; pass extra attributes (e.g. `attribute.type_("submit")`,
/// `attribute.disabled(True)`, ARIA overrides) in `attrs`; content last.
pub fn button(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.button(
    attrs.merge(
      [
        // Not the HTML default, "submit": a button in a form does nothing
        // until it is told to. Pass `attribute.type_("submit")` to submit.
        attribute.type_("button"),
        attribute.class(
          "gamut-button "
          <> variant_class(props.variant)
          <> " "
          <> size_class(props.size),
        ),
      ],
      attrs,
    ),
    content,
  )
}
