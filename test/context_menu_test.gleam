import gamut/ui/context_menu
import gamut/ui/dropdown_menu
import gleam/option.{None, Some}
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

fn render(open) {
  context_menu.context_menu(
    props: context_menu.Props(label: "Invoice #0042"),
    attrs: [],
    id: "file",
    open: open,
    target: [html.text("Invoice #0042")],
    items: [dropdown_menu.item(attrs: [], content: [html.text("Rename")])],
    on_open: fn(x, y) { #(x, y) },
  )
  |> element.to_string
}

pub fn target_is_a_focusable_named_region_test() {
  let rendered = render(None)

  should.be_true(string.contains(rendered, "role=\"region\""))
  should.be_true(string.contains(rendered, "aria-label=\"Invoice #0042\""))
  should.be_true(string.contains(rendered, "tabindex=\"0\""))
  should.be_false(string.contains(rendered, "role=\"menu\""))
}

pub fn pointer_open_places_the_menu_at_the_pointer_test() {
  let rendered = render(Some(#(120, 340)))

  should.be_true(string.contains(rendered, "role=\"menu\""))
  // Custom properties, not left/top: the stylesheet clamps the menu to
  // the viewport.
  should.be_true(string.contains(rendered, "--gamut-context-menu-x:120px"))
  should.be_true(string.contains(rendered, "--gamut-context-menu-y:340px"))
  should.be_false(string.contains(rendered, "left:120px"))
  should.be_true(string.contains(rendered, "id=\"file-item-0\""))
}

pub fn keyboard_open_anchors_below_the_region_test() {
  let rendered = render(Some(#(0, 0)))

  should.be_true(string.contains(
    rendered,
    "position-anchor:--gamut-anchor-file",
  ))
  should.be_false(string.contains(rendered, "left:0px"))
}
