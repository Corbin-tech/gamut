//// Typed spinner: an indeterminate loading arc, pure CSS.
////
//// Childless and colorless, documented deviations from the library's default
//// signature: the render function takes `(props, attrs)` — an arc has no
//// content — and the arc inherits the surrounding text color through
//// `currentColor`, so it reads correctly inside buttons and text alike.
//// The ring is the text color at low alpha; the top arc is full strength.
////
//// Accessibility: `aria-hidden="true"` is baked in — the arc is decoration,
//// never the loading announcement. Convey loading to assistive technology
//// from the parent: visible text and/or a `role="status"` live region that
//// exists in the DOM before the state changes (the gamut floor), e.g.
//// "Saving…". No WAI-ARIA APG pattern applies to an indeterminate busy
//// indicator. Under `prefers-reduced-motion: reduce` the rotation stops
//// explicitly, leaving a static arc.
////
//// Tokens consumed: none for color (`currentColor`); geometry and timing ride
//// the component tokens `--gamut-spinner-size`, `--gamut-spinner-thickness`,
//// and `--gamut-spinner-duration`.
////
//// ```gleam
//// spinner.spinner(
////   props: spinner.Props(size: spinner.Sm),
////   attrs: [],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Arc diameter.
pub type Size {
  Sm
  Md
  Lg
}

/// Typed, defaulted configuration for a spinner.
pub type Props {
  Props(size: Size)
}

/// Default spinner configuration: medium.
pub fn props() -> Props {
  Props(size: Md)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-spinner--sm"
    Md -> "gamut-spinner--md"
    Lg -> "gamut-spinner--lg"
  }
}

/// Render a spinner.
///
/// Both arguments are labelled. Use record-update on `props()` to vary the
/// size; extra attributes merge into the root (a caller may still override
/// `aria-hidden` if an arc must be exposed).
pub fn spinner(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
) -> Element(msg) {
  html.span(
    attrs.merge(
      [
        attribute.class("gamut-spinner " <> size_class(props.size)),
        attribute.attribute("aria-hidden", "true"),
      ],
      attrs,
    ),
    [],
  )
}
