import gamut/ui/sidebar.{Link}
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

fn render(open) {
  sidebar.layout(
    props: sidebar.props(),
    attrs: [],
    id: "app-nav",
    open: open,
    sidebar: [
      sidebar.links([Link("Overview", "/", True), Link("Invoices", "/i", False)]),
    ],
    content: [html.text("Page")],
  )
  |> element.to_string
}

pub fn sidebar_is_a_labelled_aside_test() {
  let rendered = render(True)

  should.be_true(string.contains(rendered, "<aside"))
  should.be_true(string.contains(rendered, "aria-label=\"Sidebar\""))
  should.be_true(string.contains(rendered, "aria-current=\"page\""))
  should.be_false(string.contains(rendered, "hidden"))
}

pub fn closed_sidebar_is_hidden_test() {
  should.be_true(string.contains(render(False), "hidden"))
}

pub fn toggle_attrs_wire_the_disclosure_test() {
  html.button(sidebar.toggle_attrs("app-nav", False), [])
  |> element.to_string
  |> fn(rendered) {
    should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
    should.be_true(string.contains(rendered, "aria-controls=\"app-nav\""))
  }
}
