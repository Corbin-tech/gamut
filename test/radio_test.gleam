import gamut/ui/radio
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn radio_renders_native_checked_input_test() {
  let rendered =
    element.to_string(radio.radio(
      props: radio.props(),
      attrs: [],
      checked: True,
    ))

  should.be_true(string.contains(rendered, "type=\"radio\""))
  should.be_true(string.contains(rendered, "gamut-radio--md"))
  should.be_true(string.contains(rendered, " checked"))
  // The decorative dot carrier is hidden from assistive tech.
  should.be_true(string.contains(rendered, "gamut-radio__visual"))
  should.be_true(string.contains(rendered, "aria-hidden=\"true\""))
}

pub fn radio_unchecked_omits_checked_test() {
  let rendered =
    element.to_string(radio.radio(
      props: radio.props(),
      attrs: [],
      checked: False,
    ))

  should.be_true(string.contains(rendered, "type=\"radio\""))
  should.be_false(string.contains(rendered, " checked"))
}

pub fn radio_renders_size_class_test() {
  let rendered =
    element.to_string(radio.radio(
      props: radio.Props(size: radio.Sm),
      attrs: [],
      checked: False,
    ))

  should.be_true(string.contains(rendered, "gamut-radio--sm"))
}

pub fn radio_attrs_land_on_the_input_test() {
  let rendered =
    element.to_string(radio.radio(
      props: radio.props(),
      attrs: [attribute.name("speed"), attribute.value("standard")],
      checked: True,
    ))

  should.be_true(string.contains(rendered, "name=\"speed\""))
  should.be_true(string.contains(rendered, "value=\"standard\""))
}

pub fn radio_labeled_wraps_control_in_label_test() {
  let rendered =
    element.to_string(
      radio.labeled(
        props: radio.props(),
        attrs: [attribute.name("speed")],
        checked: False,
        content: [html.text("Express")],
      ),
    )

  should.be_true(string.contains(rendered, "<label"))
  should.be_true(string.contains(rendered, "gamut-radio-label"))
  should.be_true(string.contains(rendered, ">Express</label>"))
}

pub fn group_renders_fieldset_with_legend_test() {
  let rendered =
    element.to_string(
      radio.group(
        props: radio.group_props(),
        attrs: [],
        legend: [html.text("Shipping speed")],
        content: [
          radio.labeled(
            props: radio.props(),
            attrs: [],
            checked: True,
            content: [html.text("Standard")],
          ),
        ],
      ),
    )

  should.be_true(string.contains(rendered, "<fieldset"))
  should.be_true(string.contains(rendered, "gamut-radio-group--stacked"))
  should.be_true(string.contains(rendered, "gamut-radio-group__legend"))
  should.be_true(string.contains(rendered, ">Shipping speed</legend>"))
}

pub fn group_inline_orientation_test() {
  let rendered =
    element.to_string(
      radio.group(
        props: radio.GroupProps(orientation: radio.Inline),
        attrs: [attribute.aria_label("Speed")],
        legend: [],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-radio-group--inline"))
  should.be_true(string.contains(rendered, "aria-label=\"Speed\""))
}
