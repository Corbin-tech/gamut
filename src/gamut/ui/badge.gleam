//// Typed count/status chip.
////
//// Renders a compact inline pill for short, non-interactive labels —
//// statuses, counts, categories. Tone (from `gamut/ui/tone`), variant, and
//// size are closed custom types, so an invalid chip does not compile. The
//// only class names emitted are `gamut-badge` plus one modifier per axis.
//// A badge is not a button: an interactive chip is a button, not a badge.
////
//// Accessibility: no WAI-ARIA APG pattern applies to a static chip — the
//// text content carries the status, and the tone color only reinforces it
//// (the gamut floor forbids color-only state). Text stays in natural case.
////
//// Tokens consumed: `--gamut-{tone}`, `--gamut-{tone}-fg` (solid) and
//// `--gamut-{tone}-subtle`, `--gamut-{tone}-text` (subtle) per tone; Neutral
//// has no `{tone}` token group, so it maps onto gray semantics — solid:
//// `--gamut-bg-element` / `--gamut-text`, subtle: `--gamut-bg-subtle` /
//// `--gamut-text-muted`. Sizing rides the component tokens
//// `--gamut-badge-height` and `--gamut-badge-padding-inline`.
////
//// ```gleam
//// badge.badge(
////   props: badge.Props(..badge.props(), tone: tone.Success, variant: badge.Subtle),
////   attrs: [],
////   content: [html.text("Deployed")],
//// )
//// ```

import gamut/internal/attrs
import gamut/ui/tone.{type Tone}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Visual weight of the chip.
pub type Variant {
  /// Filled with the tone solid color. The default.
  Solid
  /// Tone-tinted surface with tone-colored text.
  Subtle
}

/// Chip size.
pub type Size {
  Sm
  Md
}

/// Typed, defaulted configuration for a badge.
pub type Props {
  Props(variant: Variant, tone: Tone, size: Size)
}

/// Default badge configuration: solid, neutral, medium.
pub fn props() -> Props {
  Props(variant: Solid, tone: tone.Neutral, size: Md)
}

fn variant_class(variant: Variant) -> String {
  case variant {
    Solid -> "gamut-badge--solid"
    Subtle -> "gamut-badge--subtle"
  }
}

fn tone_class(value: Tone) -> String {
  "gamut-badge--" <> tone.name(value)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-badge--sm"
    Md -> "gamut-badge--md"
  }
}

/// Render a badge.
///
/// All three arguments are labelled. Use record-update on `props()` to vary
/// the variant, tone, or size; pass extra attributes (e.g. `attribute.id`,
/// `data-*` for tests) in `attrs`; content last.
pub fn badge(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.span(
    attrs.merge(
      [
        attribute.class(
          "gamut-badge "
          <> variant_class(props.variant)
          <> " "
          <> tone_class(props.tone)
          <> " "
          <> size_class(props.size),
        ),
      ],
      attrs,
    ),
    content,
  )
}
