import gamut/ui/label
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

fn render(props) {
  label.label(props: props, attrs: [], for: "name", content: [
    html.text("Project name"),
  ])
  |> element.to_string
}

pub fn label_points_at_its_control_test() {
  let rendered = render(label.props())

  should.be_true(string.contains(rendered, "for=\"name\""))
  should.be_true(string.contains(rendered, "<label "))
  should.be_true(string.contains(rendered, "Project name"))
  should.be_false(string.contains(rendered, "gamut-label__required"))
}

pub fn required_mark_is_hidden_from_assistive_technology_test() {
  let rendered = render(label.Props(..label.props(), required: True))

  should.be_true(string.contains(
    rendered,
    "<span aria-hidden=\"true\" class=\"gamut-label__required\">*</span>",
  ))
}

pub fn disabled_label_dims_test() {
  render(label.Props(..label.props(), disabled: True))
  |> string.contains("gamut-label gamut-label--disabled")
  |> should.be_true
}
