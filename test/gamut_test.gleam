import gamut/ui/button
import gleeunit
import gleeunit/should
import gleam/string
import lustre/element
import lustre/element/html

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn button_renders_default_classes_test() {
  let rendered =
    element.to_string(
      button.button(
        props: button.props(),
        attrs: [],
        content: [html.text("Save")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-button--solid"))
  should.be_true(string.contains(rendered, "gamut-button--md"))
  should.be_true(string.contains(rendered, ">Save</button>"))
}

pub fn button_renders_variant_and_size_classes_test() {
  let rendered =
    element.to_string(
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: [],
        content: [html.text("Cancel")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-button--outline"))
  should.be_true(string.contains(rendered, "gamut-button--sm"))
}
