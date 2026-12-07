import gamut/internal/attrs
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

fn render(defaults, user) {
  element.to_string(html.div(attrs.merge(defaults, user), []))
}

pub fn user_attribute_replaces_default_of_same_name_test() {
  let rendered =
    render([attribute.attribute("role", "dialog")], [
      attribute.attribute("role", "alertdialog"),
    ])

  should.be_true(string.contains(rendered, "role=\"alertdialog\""))
  should.be_false(string.contains(rendered, "role=\"dialog\""))
}

pub fn styles_concatenate_library_first_test() {
  let rendered =
    render([attribute.style("anchor-name", "--gamut-anchor-menu")], [
      attribute.style("--gamut-input-height", "3rem"),
    ])

  should.be_true(string.contains(rendered, "anchor-name:--gamut-anchor-menu"))
  should.be_true(string.contains(rendered, "--gamut-input-height:3rem"))
}
