//// Typed native text input.
////
//// Renders `<input class="gamut-input gamut-input--{size}">` — the native
//// control with zero JavaScript and no ARIA roles: the APG has no widget
//// pattern for a plain text box because the native `<input>` is already
//// the accessible baseline. The accessible name should come from an
//// associated label and the error state from `aria-invalid` — both come
//// for free through `gamut/ui/field`, which forwards this module its
//// computed attributes.
////
//// Everything input-specific flows through `attrs` with lustre's typed
//// helpers — `attribute.type_`, `attribute.placeholder`, `attribute.name`,
//// `attribute.value`, `attribute.required`, `attribute.disabled`,
//// `attribute.maxlength`, `attribute.autocomplete`, ... — so this module
//// stays a styling wrapper and never shadows the platform. `type="text"`
//// is the HTML default and is deliberately not re-set.
////
//// ## Deviations from the component pattern
////
//// `<input>` is a void element, so there is no `content` argument: the
//// render function is `input(props, attrs)`. Pass a value with
//// `attribute.value` (initial, uncontrolled) or
//// `attribute.property("value", ...)` for a controlled input.
////
//// ```gleam
//// input.input(
////   props: input.Props(..input.props(), size: input.Sm),
////   attrs: [
////     attribute.type_("email"),
////     attribute.placeholder("you@example.com"),
////   ],
//// )
//// ```
////
//// ## Styling
////
//// Full width; heights 2rem/2.5rem/3rem for sm/md/lg, matching `button`
//// so controls align in a row. Surface background, border that
//// strengthens on hover, danger border under `[aria-invalid="true"]`,
//// muted placeholder, disabled through the shared opacity token. Focus
//// comes from the global `:focus-visible` ring and is not restyled here.
////
//// ## Tokens
////
//// Consumes `--gamut-surface`, `--gamut-border`, `--gamut-border-hover`,
//// `--gamut-danger`, `--gamut-text`, `--gamut-text-muted`,
//// `--gamut-opacity-disabled`, `--gamut-radius-sm`, `--gamut-space-xs`,
//// `--gamut-text-xs`, `--gamut-text-sm`, `--gamut-text-md`,
//// `--gamut-motion-duration-quick`, `--gamut-motion-easing-standard`.
//// The component token `--gamut-input-height` drives the height and is
//// the per-instance override point (each size class resets it).

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Control size.
pub type Size {
  Sm
  Md
  Lg
}

/// Typed, defaulted configuration for an input.
pub type Props {
  Props(size: Size)
}

/// Default input configuration: medium.
pub fn props() -> Props {
  Props(size: Md)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-input--sm"
    Md -> "gamut-input--md"
    Lg -> "gamut-input--lg"
  }
}

/// Render a text input.
///
/// Both arguments are labelled. Use record-update on `props()` to vary the
/// size; pass everything else — `type`, `placeholder`, `value`, `name`,
/// `disabled`, `required`, validation attributes, ARIA overrides — in
/// `attrs`. `<input>` is void, so there is no content argument.
pub fn input(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
) -> Element(msg) {
  html.input(
    attrs.merge(
      [attribute.class("gamut-input " <> size_class(props.size))],
      attrs,
    ),
  )
}
