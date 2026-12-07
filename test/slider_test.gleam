import gamut/ui/slider
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element

pub fn slider_is_a_native_range_with_bounds_test() {
  let rendered =
    slider.slider(
      props: slider.props(),
      attrs: [attribute.aria_label("Volume"), attribute.class("wide")],
      min: 0,
      max: 100,
      step: 5,
      value: 40,
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "type=\"range\""))
  should.be_true(string.contains(rendered, "min=\"0\""))
  should.be_true(string.contains(rendered, "max=\"100\""))
  should.be_true(string.contains(rendered, "step=\"5\""))
  should.be_true(string.contains(rendered, "value=\"40\""))
  should.be_true(string.contains(rendered, "class=\"gamut-slider wide\""))
  should.be_true(string.contains(rendered, "aria-label=\"Volume\""))
}
