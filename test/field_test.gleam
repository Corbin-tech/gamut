import gamut/ui/field
import gamut/ui/input
import gleam/option
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn field_wires_label_help_and_error_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.props(),
        attrs: [],
        id: "email",
        label: [html.text("Email")],
        help: [html.text("We only use it to sign you in.")],
        error: option.Some([html.text("That address has no @.")]),
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_true(string.contains(rendered, "gamut-field"))
  should.be_true(string.contains(rendered, "for=\"email\""))
  should.be_false(string.contains(rendered, "id=\"email-help\""))
  should.be_true(string.contains(rendered, "id=\"email-error\""))
  should.be_true(string.contains(rendered, "aria-describedby=\"email-error\""))
  should.be_true(string.contains(rendered, "aria-invalid=\"true\""))
  // The control receives the field id, wiring it to the label.
  should.be_true(string.contains(rendered, "gamut-input"))
  should.be_true(string.contains(rendered, "id=\"email\""))
}

pub fn field_help_only_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.props(),
        attrs: [],
        id: "email",
        label: [html.text("Email")],
        help: [html.text("We only use it to sign you in.")],
        error: option.None,
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_true(string.contains(rendered, "aria-describedby=\"email-help\""))
  should.be_false(string.contains(rendered, "aria-invalid"))
  should.be_false(string.contains(rendered, "email-error"))
}

pub fn field_omits_help_and_error_when_absent_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.props(),
        attrs: [],
        id: "email",
        label: [html.text("Email")],
        help: [],
        error: option.None,
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_true(string.contains(rendered, "for=\"email\""))
  should.be_false(string.contains(rendered, "aria-describedby"))
  should.be_false(string.contains(rendered, "aria-invalid"))
  should.be_false(string.contains(rendered, "email-help"))
}

pub fn field_empty_error_list_is_no_error_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.props(),
        attrs: [],
        id: "email",
        label: [html.text("Email")],
        help: [],
        error: option.Some([]),
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_false(string.contains(rendered, "aria-invalid"))
  should.be_false(string.contains(rendered, "aria-describedby"))
  should.be_false(string.contains(rendered, "email-error"))
}

pub fn field_empty_error_list_preserves_help_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.props(),
        attrs: [],
        id: "email",
        label: [html.text("Email")],
        help: [html.text("Work address preferred.")],
        error: option.Some([]),
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_false(string.contains(rendered, "aria-invalid"))
  should.be_false(string.contains(rendered, "email-error"))
  should.be_true(string.contains(rendered, "id=\"email-help\""))
  should.be_true(string.contains(rendered, "aria-describedby=\"email-help\""))
}

pub fn field_disabled_prop_reaches_control_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.Props(disabled: True),
        attrs: [],
        id: "email",
        label: [html.text("Email")],
        help: [],
        error: option.None,
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_true(string.contains(rendered, " disabled"))
}

pub fn field_omits_label_when_empty_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.props(),
        attrs: [],
        id: "email",
        label: [],
        help: [],
        error: option.None,
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_false(string.contains(rendered, "<label"))
}

pub fn field_merges_user_attrs_on_wrapper_test() {
  let rendered =
    element.to_string(
      field.field(
        props: field.props(),
        attrs: [attribute.class("row")],
        id: "email",
        label: [html.text("Email")],
        help: [],
        error: option.None,
        control: fn(attrs) { input.input(input.props(), attrs) },
      ),
    )

  should.be_true(string.contains(rendered, "gamut-field row"))
}
