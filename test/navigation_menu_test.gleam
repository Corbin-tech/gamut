import gamut/ui/navigation_menu.{Link, Page, Section}
import gleam/option.{None, Some}
import gleam/string
import gleeunit/should
import lustre/element

fn render(open) {
  navigation_menu.navigation_menu(
    props: navigation_menu.props(),
    attrs: [],
    id: "site",
    open: open,
    items: [
      Page(Link("Home", "/", True, "")),
      Section("docs", "Docs", [
        Link("Theming", "/docs/theming", False, "Tokens and brands"),
      ]),
    ],
    on_toggle: fn(s) { s },
  )
  |> element.to_string
}

pub fn menu_is_a_labelled_nav_with_disclosures_test() {
  let rendered = render(None)

  should.be_true(string.contains(rendered, "<nav"))
  should.be_true(string.contains(rendered, "aria-label=\"Main\""))
  should.be_true(string.contains(rendered, "aria-current=\"page\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  should.be_true(string.contains(rendered, "aria-controls=\"site-docs-panel\""))
  should.be_false(string.contains(rendered, "role=\"menu\""))
  should.be_false(string.contains(rendered, "Theming"))
}

pub fn open_section_shows_its_links_test() {
  let rendered = render(Some("docs"))

  should.be_true(string.contains(rendered, "aria-expanded=\"true\""))
  should.be_true(string.contains(rendered, "id=\"site-docs-panel\""))
  should.be_true(string.contains(rendered, "Tokens and brands"))
  navigation_menu.section_id("site", "docs") |> should.equal("site-docs")
}
