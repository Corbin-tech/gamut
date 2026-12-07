//// Slider — choose a number in a range by dragging or with the keyboard.
////
//// A native `input[type=range]`, which implements the WAI-ARIA APG Slider
//// pattern (<https://www.w3.org/WAI/ARIA/apg/patterns/slider/>) without
//// extra ARIA: arrows step, `Page Up`/`Page Down` jump, `Home`/`End` go to
//// the ends, and assistive technology reads the value.
////
//// - Name it: inside a `field`, the field's label names it; elsewhere pass
////   `attribute.aria_label(…)` in `attrs`.
//// - When the number alone is unclear ("3" of what?), pass
////   `attribute.attribute("aria-valuetext", "3 stars")` in `attrs`.
//// - Controlled: your model owns `value`; listen with `event.on_input`
////   and parse the string.
////
//// ```gleam
//// slider.slider(
////   props: slider.props(),
////   attrs: [attribute.aria_label("Volume"), event.on_input(VolumeChanged)],
////   min: 0,
////   max: 100,
////   step: 5,
////   value: model.volume,
//// )
//// ```

import gamut/internal/attrs
import gleam/int
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Configuration for a slider. It has no options yet; it keeps the call
/// shape of every other component, so options can arrive without a
/// breaking change.
pub type Props {
  Props
}

/// Default slider configuration.
pub fn props() -> Props {
  Props
}

/// Render a slider.
pub fn slider(
  props _props: Props,
  attrs attrs: List(Attribute(msg)),
  min min: Int,
  max max: Int,
  step step: Int,
  value value: Int,
) -> Element(msg) {
  html.input(attrs.merge(
    [
      attribute.type_("range"),
      attribute.class("gamut-slider"),
      attribute.min(int.to_string(min)),
      attribute.max(int.to_string(max)),
      attribute.step(int.to_string(step)),
      attribute.value(int.to_string(value)),
    ],
    attrs,
  ))
}
