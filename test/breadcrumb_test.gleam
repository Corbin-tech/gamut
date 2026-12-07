import gamut/ui/breadcrumb
import gleam/list
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn breadcrumb_renders_labelled_landmark_and_list_test() {
  let rendered =
    element.to_string(
      breadcrumb.breadcrumb(props: breadcrumb.props(), attrs: [], items: [
        breadcrumb.CrumbLink([html.text("Home")], "/"),
        breadcrumb.CrumbLink([html.text("Projects")], "/projects"),
        breadcrumb.CrumbCurrent([html.text("gamut-components")]),
      ]),
    )

  should.be_true(string.contains(rendered, "<nav"))
  should.be_true(string.contains(rendered, "aria-label=\"Breadcrumb\""))
  should.be_true(string.contains(rendered, "gamut-breadcrumb"))
  should.be_true(string.contains(rendered, "<ol"))
  should.be_true(string.contains(rendered, ">Home</a>"))
  should.be_true(string.contains(rendered, "href=\"/projects\""))
  should.be_true(string.contains(rendered, ">gamut-components</span>"))
  string.split(rendered, "gamut-breadcrumb-separator")
  |> list.length
  |> should.equal(3)
}

pub fn breadcrumb_current_page_is_marked_and_not_a_link_test() {
  let rendered =
    element.to_string(
      breadcrumb.breadcrumb(props: breadcrumb.props(), attrs: [], items: [
        breadcrumb.CrumbCurrent([html.text("gamut-components")]),
      ]),
    )

  should.be_true(string.contains(rendered, "aria-current=\"page\""))
  should.be_true(string.contains(rendered, "gamut-breadcrumb-current"))
  should.be_false(string.contains(rendered, "<a "))
}

pub fn breadcrumb_label_is_overridable_via_attrs_test() {
  let rendered =
    element.to_string(
      breadcrumb.breadcrumb(
        props: breadcrumb.props(),
        attrs: [attribute.aria_label("You are here")],
        items: [],
      ),
    )

  should.be_true(string.contains(rendered, "aria-label=\"You are here\""))
  should.be_false(string.contains(rendered, "aria-label=\"Breadcrumb\""))
}
