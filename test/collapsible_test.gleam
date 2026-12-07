import gamut/ui/collapsible
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn open_renders_disclosure_state_test() {
  let rendered =
    element.to_string(
      collapsible.collapsible(
        props: collapsible.props(),
        attrs: [],
        id: "invoice-notes",
        open: True,
        summary: [html.text("Notes")],
        content: [html.p([], [html.text("Booked by Priya.")])],
      ),
    )

  // The open state drives the CSS animation via data-open.
  should.be_true(string.contains(rendered, "data-open=\"true\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"true\""))
  should.be_true(string.contains(
    rendered,
    "aria-controls=\"invoice-notes-panel\"",
  ))
  should.be_true(string.contains(rendered, "id=\"invoice-notes-button\""))
  should.be_true(string.contains(rendered, "id=\"invoice-notes-panel\""))
  // The animatable structure: grid wrapper + clipping inner.
  should.be_true(string.contains(rendered, "gamut-collapsible__panel"))
  should.be_true(string.contains(rendered, "gamut-collapsible__inner"))
  // Content is in the DOM (not hidden) so the animation can run.
  should.be_false(string.contains(rendered, " hidden"))
  should.be_true(string.contains(rendered, "Booked by Priya."))
}

pub fn closed_renders_collapsed_state_test() {
  let rendered =
    element.to_string(
      collapsible.collapsible(
        props: collapsible.props(),
        attrs: [],
        id: "invoice-notes",
        open: False,
        summary: [html.text("Notes")],
        content: [html.p([], [html.text("Booked by Priya.")])],
      ),
    )

  should.be_true(string.contains(rendered, "data-open=\"false\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  // The panel stays in the DOM — the grid trick needs it there.
  should.be_true(string.contains(rendered, "id=\"invoice-notes-panel\""))
}

pub fn default_marker_is_chevron_test() {
  let rendered =
    element.to_string(
      collapsible.collapsible(
        props: collapsible.props(),
        attrs: [],
        id: "invoice-notes",
        open: False,
        summary: [html.text("Notes")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-collapsible__marker--chevron"))
  should.be_true(string.contains(rendered, "M6 9l6 6 6-6"))
  should.be_false(string.contains(rendered, "gamut-collapsible__marker--plus"))
}

pub fn plus_marker_renders_cross_test() {
  let rendered =
    element.to_string(
      collapsible.collapsible(
        props: collapsible.Props(marker: collapsible.Plus),
        attrs: [],
        id: "invoice-notes",
        open: False,
        summary: [html.text("Notes")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-collapsible__marker--plus"))
  should.be_true(string.contains(rendered, "M12 5v14M5 12h14"))
  should.be_false(string.contains(
    rendered,
    "gamut-collapsible__marker--chevron",
  ))
}

pub fn attrs_land_on_the_disclosure_button_test() {
  let rendered =
    element.to_string(
      collapsible.collapsible(
        props: collapsible.props(),
        attrs: [attribute.attribute("data-testid", "notes-toggle")],
        id: "invoice-notes",
        open: True,
        summary: [html.text("Notes")],
        content: [],
      ),
    )

  // The marker attribute must sit inside the button tag, not on the root.
  should.be_true(string.contains(rendered, "data-testid=\"notes-toggle\""))
  let assert Ok(#(before_button, _)) = string.split_once(rendered, "<button")
  should.be_false(string.contains(before_button, "data-testid=\"notes-toggle\""))
}
