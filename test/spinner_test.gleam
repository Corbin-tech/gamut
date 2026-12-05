import gamut/ui/spinner
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element

pub fn spinner_renders_default_classes_test() {
  let rendered =
    element.to_string(spinner.spinner(props: spinner.props(), attrs: []))

  should.be_true(string.contains(rendered, "gamut-spinner--md"))
  // Baked in: the arc is decoration, never the announcement.
  should.be_true(string.contains(rendered, "aria-hidden=\"true\""))
}

pub fn spinner_renders_size_classes_test() {
  let small =
    element.to_string(
      spinner.spinner(
        props: spinner.Props(size: spinner.Sm),
        attrs: [],
      ),
    )
  should.be_true(string.contains(small, "gamut-spinner--sm"))

  let large =
    element.to_string(
      spinner.spinner(
        props: spinner.Props(size: spinner.Lg),
        attrs: [],
      ),
    )
  should.be_true(string.contains(large, "gamut-spinner--lg"))
}

pub fn spinner_merges_user_classes_test() {
  let rendered =
    element.to_string(
      spinner.spinner(props: spinner.props(), attrs: [attribute.class("saving")]),
    )

  should.be_true(string.contains(rendered, "gamut-spinner--md saving"))
}
