//// Controlled checkbox built on a native input.
////
//// What it renders: a native `<input type="checkbox">` whose visible box is
//// the input itself (`appearance: none` + custom styling in
//// `priv/static/components/checkbox.css`), wrapped in a positioning
//// `<span class="gamut-checkbox">` together with one decorative
//// `<span class="gamut-checkbox__visual" aria-hidden="true">` that carries
//// the tick. The wrapper is a deliberate deviation from a bare-input render,
//// documented here because it shapes the DOM you get: Firefox does not
//// generate pseudo-elements on `input` elements, so a tick hung on
//// `input::after` would never render there (leaving checked state color-only),
//// and an SVG data-URI tick could not follow the `--gamut-primary-fg` token.
//// Hanging the tick off the decorative sibling keeps it cross-browser,
//// token-pure, and driven purely by the `:checked` pseudo-class — state
//// reflection stays CSS-only.
////
//// Implements the WAI-ARIA APG Checkbox pattern (dual-state):
//// https://www.w3.org/WAI/ARIA/apg/patterns/checkbox/
//// The keyboard contract is the native one — per APG, "when the checkbox has
//// focus, pressing the Space key changes the state of the checkbox".
////
//// Indeterminate (the tri-state pattern's third state) is out of scope for
//// v0.1: `indeterminate` is a DOM property with no HTML attribute, so a
//// declarative render cannot reflect it without client-only scripting.
////
//// This is a controlled component: you own `checked` in your model, pass it
//// back in, and re-render in response to `event.on_check`. The bare control's
//// 1.25rem box is under gamut's 24px pointer-target floor on its own — give
//// it a label via `labeled` (or wrap it in a `<label>` yourself, same
//// pattern), which also supplies the accessible name.
////
//// Tokens consumed (checkbox.css): `--gamut-primary`,
//// `--gamut-primary-hover`, `--gamut-primary-fg`, `--gamut-border`,
//// `--gamut-border-hover`, `--gamut-radius-sm`,
//// `--gamut-motion-duration-quick`, `--gamut-motion-easing-standard`,
//// `--gamut-opacity-disabled`, plus the scoped geometry token
//// `--gamut-checkbox-box`.
////
//// ```gleam
//// checkbox.labeled(
////   props: checkbox.props(),
////   attrs: [attribute.name("tos"), event.on_check(fn(_) { AcceptTos })],
////   checked: model.accepted,
////   content: [html.text("I agree to the terms")],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Box size of the control.
pub type Size {
  /// 1rem box, for text-xs contexts.
  Sm
  /// 1.25rem box. The default.
  Md
  /// 1.5rem box, for text-md contexts.
  Lg
}

/// Typed, defaulted configuration for a checkbox.
pub type Props {
  Props(size: Size)
}

/// Default checkbox configuration: medium.
pub fn props() -> Props {
  Props(size: Md)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-checkbox--sm"
    Md -> "gamut-checkbox--md"
    Lg -> "gamut-checkbox--lg"
  }
}

/// Render a checkbox control.
///
/// All three arguments are labelled. `attrs` land on the native input (e.g.
/// `attribute.name`, `attribute.id`, `attribute.disabled(True)`,
/// `event.on_check`), so label/`for` wiring and form semantics keep working
/// as usual. `checked` reflects your model's state into the DOM.
pub fn checkbox(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  checked checked: Bool,
) -> Element(msg) {
  let input =
    html.input(
      attrs.merge(
        [
          attribute.type_("checkbox"),
          attribute.class("gamut-checkbox__input"),
          attribute.checked(checked),
        ],
        attrs,
      ),
    )

  let visual =
    html.span(
      attrs.merge(
        [attribute.class("gamut-checkbox__visual"), attribute.aria_hidden(True)],
        [],
      ),
      [],
    )

  html.span(
    attrs.merge([attribute.class("gamut-checkbox " <> size_class(props.size))], []),
    [input, visual],
  )
}

/// Render a checkbox wrapped in its `<label>`.
///
/// The label wraps the control and the given content, giving an implicit
/// name association and a pointer target that spans control + text. `attrs`
/// land on the input, exactly as in `checkbox`; style the label by targeting
/// `.gamut-checkbox-label` or by wrapping it.
pub fn labeled(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  checked checked: Bool,
  content content: List(Element(msg)),
) -> Element(msg) {
  html.label(
    attrs.merge([attribute.class("gamut-checkbox-label")], []),
    [checkbox(props: props, attrs: attrs, checked: checked), ..content],
  )
}
