import gamut/ui/separator
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element

pub fn separator_renders_hr_by_default_test() {
  let rendered =
    element.to_string(separator.separator(props: separator.props(), attrs: []))

  should.be_true(string.contains(rendered, "<hr"))
  should.be_true(string.contains(rendered, "gamut-separator"))
}

pub fn separator_vertical_renders_role_and_orientation_test() {
  let rendered =
    element.to_string(
      separator.separator(
        props: separator.Props(orientation: separator.Vertical),
        attrs: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-separator--vertical"))
  should.be_true(string.contains(rendered, "role=\"separator\""))
  should.be_true(string.contains(rendered, "aria-orientation=\"vertical\""))
}

pub fn separator_merges_user_classes_test() {
  let rendered =
    element.to_string(
      separator.separator(
        props: separator.props(),
        attrs: [attribute.class("section-rule")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-separator section-rule"))
}
