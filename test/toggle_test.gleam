import gamut/ui/toggle
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

fn render(props, pressed) {
  toggle.toggle(
    props: props,
    attrs: [attribute.aria_label("Bold")],
    pressed: pressed,
    content: [html.text("B")],
  )
  |> element.to_string
}

pub fn toggle_reports_pressed_state_test() {
  should.be_true(string.contains(
    render(toggle.props(), True),
    "aria-pressed=\"true\"",
  ))
  should.be_true(string.contains(
    render(toggle.props(), False),
    "aria-pressed=\"false\"",
  ))
  should.be_true(string.contains(
    render(toggle.props(), False),
    "type=\"button\"",
  ))
}

pub fn toggle_variant_and_size_classes_test() {
  should.be_true(string.contains(
    render(toggle.props(), False),
    "gamut-toggle gamut-toggle--outline gamut-toggle--md",
  ))
  should.be_true(string.contains(
    render(toggle.Props(variant: toggle.Ghost, size: toggle.Sm), False),
    "gamut-toggle gamut-toggle--ghost gamut-toggle--sm",
  ))
}
