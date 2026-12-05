//// Typed native multiline text input.
////
//// Renders `<textarea class="gamut-textarea gamut-textarea--{size}">` —
//// the native control with zero JavaScript and no ARIA roles: the APG has
//// no widget pattern for a plain multiline text box because the native
//// `<textarea>` is already the accessible baseline. The accessible name
//// should come from an associated label and the error state from
//// `aria-invalid` — both come for free through `gamut/ui/field`, which
//// forwards this module its computed attributes.
////
//// Everything textarea-specific flows through `attrs` with lustre's typed
//// helpers — `attribute.rows`, `attribute.placeholder`, `attribute.name`,
//// `attribute.required`, `attribute.disabled`, `attribute.maxlength`,
//// `attribute.readonly`, ... — so this module stays a styling wrapper.
//// The number of visible lines is `attribute.rows` (the browser default
//// is 2); the size class only sets the minimum height.
////
//// ## Deviations from the component pattern
////
//// `<textarea>` holds character data, not elements, so this is a
//// value-bearing component: the third labelled argument is
//// `value: String`, the initial text, mirroring `html.textarea` itself
//// (which sets the `value` property from it). Pass `""` to start empty.
////
//// ```gleam
//// textarea.textarea(
////   props: textarea.props(),
////   attrs: [attribute.rows(4), attribute.placeholder("Add a note")],
////   value: "Ships on Friday",
//// )
//// ```
////
//// ## Styling
////
//// Like `input`, but multiline: full width, `resize: vertical`, and the
//// size classes set a *minimum* height (2rem/2.5rem/3rem for sm/md/lg,
//// matching `button`) so the `rows` attribute can grow the control.
//// Surface background, border that strengthens on hover, danger border
//// under `[aria-invalid="true"]`, muted placeholder, disabled through the
//// shared opacity token. Focus comes from the global `:focus-visible`
//// ring and is not restyled here.
////
//// ## Tokens
////
//// Consumes `--gamut-surface`, `--gamut-border`, `--gamut-border-hover`,
//// `--gamut-danger`, `--gamut-text`, `--gamut-text-muted`,
//// `--gamut-opacity-disabled`, `--gamut-radius-sm`, `--gamut-space-2xs`,
//// `--gamut-space-xs`, `--gamut-text-xs`, `--gamut-text-sm`,
//// `--gamut-text-md`, `--gamut-motion-duration-quick`,
//// `--gamut-motion-easing-standard`. The component token
//// `--gamut-textarea-min-height` drives the minimum height and is the
//// per-instance override point (each size class resets it).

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

/// Typed, defaulted configuration for a textarea.
pub type Props {
  Props(size: Size)
}

/// Default textarea configuration: medium.
pub fn props() -> Props {
  Props(size: Md)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-textarea--sm"
    Md -> "gamut-textarea--md"
    Lg -> "gamut-textarea--lg"
  }
}

/// Render a textarea.
///
/// All three arguments are labelled. Use record-update on `props()` to
/// vary the size; pass `rows`, `placeholder`, `disabled`, and every other
/// attribute in `attrs`. `value` is the initial text; `value` is a DOM
/// property of textareas rather than an attribute, which is why it is a
/// dedicated argument.
pub fn textarea(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  value value: String,
) -> Element(msg) {
  html.textarea(
    attrs.merge(
      [attribute.class("gamut-textarea " <> size_class(props.size))],
      attrs,
    ),
    value,
  )
}
