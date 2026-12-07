import gamut/ui/toggle_group
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn toggle_group_renders_role_group_test() {
  let rendered =
    element.to_string(
      toggle_group.toggle_group(
        props: toggle_group.props(),
        attrs: [attribute.aria_label("Text style")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "<div"))
  should.be_true(string.contains(rendered, "role=\"group\""))
  should.be_true(string.contains(rendered, "gamut-toggle-group--inline"))
  should.be_true(string.contains(rendered, "aria-label=\"Text style\""))
}

pub fn toggle_group_stacked_orientation_test() {
  let rendered =
    element.to_string(
      toggle_group.toggle_group(
        props: toggle_group.Props(orientation: toggle_group.Stacked),
        attrs: [],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-toggle-group--stacked"))
}

pub fn toggle_renders_pressed_button_test() {
  let rendered =
    element.to_string(
      toggle_group.toggle(
        props: toggle_group.toggle_props(),
        attrs: [],
        pressed: True,
        content: [html.text("Bold")],
      ),
    )

  should.be_true(string.contains(rendered, "<button"))
  should.be_true(string.contains(rendered, "type=\"button\""))
  should.be_true(string.contains(rendered, "aria-pressed=\"true\""))
  should.be_true(string.contains(rendered, "gamut-toggle--md"))
  should.be_true(string.contains(rendered, ">Bold</button>"))
}

pub fn toggle_renders_unpressed_button_test() {
  let rendered =
    element.to_string(
      toggle_group.toggle(
        props: toggle_group.toggle_props(),
        attrs: [],
        pressed: False,
        content: [html.text("Italic")],
      ),
    )

  should.be_true(string.contains(rendered, "aria-pressed=\"false\""))
}

pub fn toggle_renders_size_class_test() {
  let rendered =
    element.to_string(
      toggle_group.toggle(
        props: toggle_group.ToggleProps(size: toggle_group.Sm),
        attrs: [],
        pressed: False,
        content: [html.text("B")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-toggle--sm"))
}

pub fn toggle_attrs_land_on_the_button_test() {
  let rendered =
    element.to_string(
      toggle_group.toggle(
        props: toggle_group.toggle_props(),
        attrs: [attribute.name("style-bold"), attribute.disabled(True)],
        pressed: True,
        content: [html.text("Bold")],
      ),
    )

  should.be_true(string.contains(rendered, "name=\"style-bold\""))
  should.be_true(string.contains(rendered, " disabled"))
}
