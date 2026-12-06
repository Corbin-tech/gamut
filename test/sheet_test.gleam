import gamut/ui/sheet
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn sheet_shows_a_close_button_by_default_test() {
  // Unlike the alert dialog, a sheet is closable out of the box.
  let rendered =
    element.to_string(
      sheet.sheet(
        props: sheet.Props(..sheet.props(), id: "filters"),
        attrs: [],
        open: True,
        side: sheet.Right,
        title: [html.text("Filters")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "aria-label=\"Close\""))
  should.be_true(string.contains(rendered, "type=\"button\""))
}

pub fn sheet_wires_label_and_modal_role_test() {
  let rendered =
    element.to_string(
      sheet.sheet(
        props: sheet.Props(..sheet.props(), id: "filters"),
        attrs: [],
        open: True,
        side: sheet.Bottom,
        title: [html.text("Filters")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "role=\"dialog\""))
  should.be_true(string.contains(rendered, "aria-modal=\"true\""))
  should.be_true(string.contains(rendered, "aria-labelledby=\"filters-title\""))
  should.be_true(string.contains(rendered, "gamut-sheet--bottom"))
}

pub fn sheet_omits_label_wiring_without_an_id_test() {
  let rendered =
    element.to_string(
      sheet.sheet(
        props: sheet.props(),
        attrs: [],
        open: True,
        side: sheet.Left,
        title: [html.text("Filters")],
        content: [],
      ),
    )

  should.be_false(string.contains(rendered, "aria-labelledby"))
  should.be_true(string.contains(rendered, "gamut-sheet--left"))
}

pub fn sheet_merges_user_classes_and_attrs_test() {
  let rendered =
    element.to_string(
      sheet.sheet(
        props: sheet.Props(..sheet.props(), id: "filters"),
        attrs: [attribute.class("drawer"), attribute.id("filters-panel")],
        open: True,
        side: sheet.Right,
        title: [html.text("Filters")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-sheet--right drawer"))
  should.be_true(string.contains(rendered, "id=\"filters-panel\""))
}
