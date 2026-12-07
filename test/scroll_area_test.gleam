import gamut/ui/scroll_area
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

pub fn scroll_area_is_a_focusable_named_region_test() {
  let rendered =
    scroll_area.scroll_area(
      props: scroll_area.Props(orientation: scroll_area.Both, label: "Log"),
      attrs: [],
      content: [html.text("line")],
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "role=\"region\""))
  should.be_true(string.contains(rendered, "aria-label=\"Log\""))
  should.be_true(string.contains(rendered, "tabindex=\"0\""))
  should.be_true(string.contains(rendered, "gamut-scroll-area--both"))
}
