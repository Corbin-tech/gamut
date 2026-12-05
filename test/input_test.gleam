import gamut/ui/input
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element

pub fn input_renders_default_classes_test() {
  let rendered =
    element.to_string(input.input(props: input.props(), attrs: []))

  should.be_true(string.contains(rendered, "gamut-input"))
  should.be_true(string.contains(rendered, "gamut-input--md"))
}

pub fn input_renders_size_classes_test() {
  let sm =
    element.to_string(
      input.input(props: input.Props(size: input.Sm), attrs: []),
    )
  let lg =
    element.to_string(
      input.input(props: input.Props(size: input.Lg), attrs: []),
    )

  should.be_true(string.contains(sm, "gamut-input--sm"))
  should.be_true(string.contains(lg, "gamut-input--lg"))
}

pub fn input_passes_attrs_through_test() {
  let rendered =
    element.to_string(
      input.input(
        props: input.props(),
        attrs: [
          attribute.type_("email"),
          attribute.placeholder("you@example.com"),
          attribute.name("email"),
          attribute.required(True),
          attribute.disabled(True),
          attribute.aria_invalid("true"),
        ],
      ),
    )

  should.be_true(string.contains(rendered, "type=\"email\""))
  should.be_true(string.contains(rendered, "placeholder=\"you@example.com\""))
  should.be_true(string.contains(rendered, "name=\"email\""))
  should.be_true(string.contains(rendered, " required"))
  should.be_true(string.contains(rendered, " disabled"))
  should.be_true(string.contains(rendered, "aria-invalid=\"true\""))
}

pub fn input_merges_user_classes_test() {
  let rendered =
    element.to_string(
      input.input(props: input.props(), attrs: [attribute.class("row-field")]),
    )

  // Library classes first, user classes after.
  should.be_true(string.contains(rendered, "class=\"gamut-input"))
  should.be_true(string.contains(rendered, "gamut-input--md"))
  should.be_true(string.contains(rendered, "row-field"))
}
