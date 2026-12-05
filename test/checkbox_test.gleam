import gamut/ui/checkbox
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn checkbox_renders_native_checked_input_test() {
  let rendered =
    element.to_string(
      checkbox.checkbox(props: checkbox.props(), attrs: [], checked: True),
    )

  should.be_true(string.contains(rendered, "type=\"checkbox\""))
  should.be_true(string.contains(rendered, "gamut-checkbox--md"))
  should.be_true(string.contains(rendered, " checked"))
  // The decorative tick carrier is hidden from assistive tech.
  should.be_true(string.contains(rendered, "gamut-checkbox__visual"))
  should.be_true(string.contains(rendered, "aria-hidden=\"true\""))
  should.be_true(string.contains(rendered, "aria-hidden=\"true\""))
}

pub fn checkbox_unchecked_omits_checked_test() {
  let rendered =
    element.to_string(
      checkbox.checkbox(props: checkbox.props(), attrs: [], checked: False),
    )

  should.be_true(string.contains(rendered, "type=\"checkbox\""))
  should.be_false(string.contains(rendered, " checked"))
}

pub fn checkbox_renders_size_class_test() {
  let rendered =
    element.to_string(
      checkbox.checkbox(
        props: checkbox.Props(size: checkbox.Lg),
        attrs: [],
        checked: False,
      ),
    )

  should.be_true(string.contains(rendered, "gamut-checkbox--lg"))
}

pub fn checkbox_attrs_land_on_the_input_test() {
  let rendered =
    element.to_string(
      checkbox.checkbox(
        props: checkbox.props(),
        attrs: [attribute.name("newsletter"), attribute.disabled(True)],
        checked: True,
      ),
    )

  should.be_true(string.contains(rendered, "name=\"newsletter\""))
  should.be_true(string.contains(rendered, " disabled"))
}

pub fn checkbox_user_classes_merge_after_library_classes_test() {
  let rendered =
    element.to_string(
      checkbox.checkbox(
        props: checkbox.props(),
        attrs: [attribute.class("promo")],
        checked: False,
      ),
    )

  should.be_true(string.contains(rendered, "gamut-checkbox__input promo"))
}

pub fn checkbox_labeled_wraps_control_in_label_test() {
  let rendered =
    element.to_string(
      checkbox.labeled(
        props: checkbox.props(),
        attrs: [attribute.name("tos")],
        checked: True,
        content: [html.text("I agree")],
      ),
    )

  should.be_true(string.contains(rendered, "<label"))
  should.be_true(string.contains(rendered, "gamut-checkbox-label"))
  should.be_true(string.contains(rendered, "name=\"tos\""))
  should.be_true(string.contains(rendered, ">I agree</label>"))
}
