import gamut/ui/switch
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn switch_renders_role_switch_on_checkbox_input_test() {
  let rendered =
    element.to_string(switch.switch(
      props: switch.props(),
      attrs: [],
      checked: True,
    ))

  should.be_true(string.contains(rendered, "type=\"checkbox\""))
  should.be_true(string.contains(rendered, "role=\"switch\""))
  should.be_true(string.contains(rendered, "gamut-switch--md"))
  should.be_true(string.contains(rendered, " checked"))
  // The APG switch pattern: input[type=checkbox] uses the HTML checked
  // attribute instead of aria-checked.
  should.be_false(string.contains(rendered, "aria-checked"))
  // The decorative knob is hidden from assistive tech.
  should.be_true(string.contains(rendered, "gamut-switch__visual"))
  should.be_true(string.contains(rendered, "aria-hidden=\"true\""))
}

pub fn switch_off_omits_checked_test() {
  let rendered =
    element.to_string(switch.switch(
      props: switch.props(),
      attrs: [],
      checked: False,
    ))

  should.be_true(string.contains(rendered, "role=\"switch\""))
  should.be_false(string.contains(rendered, " checked"))
}

pub fn switch_renders_size_class_test() {
  let rendered =
    element.to_string(switch.switch(
      props: switch.Props(size: switch.Lg),
      attrs: [],
      checked: False,
    ))

  should.be_true(string.contains(rendered, "gamut-switch--lg"))
}

pub fn switch_attrs_land_on_the_input_test() {
  let rendered =
    element.to_string(switch.switch(
      props: switch.props(),
      attrs: [attribute.name("autoplay"), attribute.disabled(True)],
      checked: True,
    ))

  should.be_true(string.contains(rendered, "name=\"autoplay\""))
  should.be_true(string.contains(rendered, " disabled"))
}

pub fn switch_labeled_wraps_control_in_label_test() {
  let rendered =
    element.to_string(
      switch.labeled(
        props: switch.props(),
        attrs: [attribute.name("autoplay")],
        checked: True,
        content: [html.text("Autoplay")],
      ),
    )

  should.be_true(string.contains(rendered, "<label"))
  should.be_true(string.contains(rendered, "gamut-switch-label"))
  should.be_true(string.contains(rendered, "role=\"switch\""))
  should.be_true(string.contains(rendered, ">Autoplay</label>"))
}
