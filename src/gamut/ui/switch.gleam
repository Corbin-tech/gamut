//// Controlled switch built on a native checkbox input.
////
//// What it renders: a native `<input type="checkbox" role="switch">` whose
//// visible track is the input itself (`appearance: none` + custom styling in
//// `priv/static/components/switch.css`), wrapped in a positioning
//// `<span class="gamut-switch">` together with one decorative
//// `<span class="gamut-switch__visual" aria-hidden="true">` that is the knob.
//// The knob slides via a `transform: translateX(…)` transition driven purely
//// by the `:checked` pseudo-class — state reflection stays CSS-only.
////
//// Implements the WAI-ARIA APG Switch pattern:
//// https://www.w3.org/WAI/ARIA/apg/patterns/switch/
//// Per APG, "if the switch element is an HTML `input[type=\"checkbox\"]`, it
//// uses the HTML `checked` attribute instead of the `aria-checked` property"
//// — which is exactly what this component does, and why it emits `role`
//// but not `aria-checked`. The keyboard contract is native: Space toggles the
//// switch when it has focus (Enter is optional per APG and comes free here
//// too). APG's labeling rule applies: the label must not change when the
//// state changes.
////
//// This is a controlled component: you own `checked` in your model, pass it
//// back in, and re-render in response to `event.on_check`. Give the switch
//// a stable label via `labeled` (or an explicitly associated `<label>`) —
//// that accessible name is required, and the wrapping label also clears
//// gamut's 24px pointer-target floor.
////
//// Tokens consumed (switch.css): `--gamut-bg-element`,
//// `--gamut-bg-element-hover`, `--gamut-primary`, `--gamut-primary-hover`,
//// `--gamut-surface`, `--gamut-radius-full`,
//// `--gamut-motion-duration-quick`, `--gamut-motion-easing-standard`,
//// `--gamut-opacity-disabled`, `--gamut-space-2xs`, plus the scoped
//// geometry tokens `--gamut-switch-track-width`, `--gamut-switch-track-height`
//// and `--gamut-switch-knob`.
////
//// ```gleam
//// switch.labeled(
////   props: switch.props(),
////   attrs: [attribute.name("autoplay"), event.on_check(fn(_) { ToggleAutoplay })],
////   checked: model.autoplay,
////   content: [html.text("Autoplay")],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Track size of the control.
pub type Size {
  /// 2rem × 1.25rem track.
  Sm
  /// 2.5rem × 1.5rem track. The default.
  Md
  /// 3rem × 2rem track.
  Lg
}

/// Typed, defaulted configuration for a switch.
pub type Props {
  Props(size: Size)
}

/// Default switch configuration: medium.
pub fn props() -> Props {
  Props(size: Md)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-switch--sm"
    Md -> "gamut-switch--md"
    Lg -> "gamut-switch--lg"
  }
}

/// Render a switch control.
///
/// All three arguments are labelled. `attrs` land on the native input (e.g.
/// `attribute.name`, `attribute.id`, `attribute.disabled(True)`,
/// `event.on_check`), so label/`for` wiring and form semantics keep working
/// as usual. `checked` reflects your model's state into the DOM.
pub fn switch(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  checked checked: Bool,
) -> Element(msg) {
  let input =
    html.input(
      attrs.merge(
        [
          attribute.type_("checkbox"),
          attribute.role("switch"),
          attribute.class("gamut-switch__input"),
          attribute.checked(checked),
        ],
        attrs,
      ),
    )

  let visual =
    html.span(
      attrs.merge(
        [attribute.class("gamut-switch__visual"), attribute.aria_hidden(True)],
        [],
      ),
      [],
    )

  html.span(
    attrs.merge([attribute.class("gamut-switch " <> size_class(props.size))], []),
    [input, visual],
  )
}

/// Render a switch wrapped in its `<label>`.
///
/// The label wraps the control and the given content, giving an implicit
/// name association and a pointer target that spans track + text. Per the APG
/// switch pattern, keep this label stable — it must not change when the
/// switch state changes. `attrs` land on the input, exactly as in `switch`.
pub fn labeled(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  checked checked: Bool,
  content content: List(Element(msg)),
) -> Element(msg) {
  html.label(
    attrs.merge([attribute.class("gamut-switch-label")], []),
    [switch(props: props, attrs: attrs, checked: checked), ..content],
  )
}
