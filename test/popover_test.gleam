import gamut/ui/floating
import gamut/ui/popover
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

fn render(open: Bool) -> String {
  popover.popover(
    props: popover.Props(..popover.props(), label: "Filters"),
    attrs: [attribute.class("toolbar-popover")],
    id: "filters",
    open: open,
    trigger: fn(attrs) { html.button(attrs, [html.text("Filters")]) },
    content: [html.text("Status")],
  )
  |> element.to_string
}

pub fn closed_popover_renders_only_the_trigger_test() {
  let rendered = render(False)

  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  should.be_true(string.contains(rendered, "aria-haspopup=\"dialog\""))
  should.be_true(string.contains(rendered, "aria-controls=\"filters-panel\""))
  should.be_false(string.contains(rendered, "role=\"dialog\""))
}

pub fn open_popover_renders_a_labelled_non_modal_dialog_test() {
  let rendered = render(True)

  should.be_true(string.contains(rendered, "aria-expanded=\"true\""))
  should.be_true(string.contains(rendered, "id=\"filters-panel\""))
  should.be_true(string.contains(rendered, "role=\"dialog\""))
  should.be_true(string.contains(rendered, "aria-label=\"Filters\""))
  should.be_false(string.contains(rendered, "aria-modal"))
}

pub fn popover_is_anchored_and_merges_classes_test() {
  let rendered = render(True)

  should.be_true(string.contains(
    rendered,
    "class=\"gamut-anchor toolbar-popover\"",
  ))
  should.be_true(string.contains(rendered, "anchor-name:--gamut-anchor-filters"))
  should.be_true(string.contains(
    rendered,
    "position-anchor:--gamut-anchor-filters",
  ))
  should.be_true(string.contains(
    rendered,
    "gamut-floating gamut-floating--bottom gamut-floating--start",
  ))
}

pub fn placement_sets_side_and_align_classes_test() {
  floating.panel(
    "x",
    floating.Placement(side: floating.Top, align: floating.End),
  )
  |> fn(attrs) { element.to_string(html.div(attrs, [])) }
  |> string.contains("gamut-floating--top gamut-floating--end")
  |> should.be_true
}
