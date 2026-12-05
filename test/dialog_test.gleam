import gamut/ui/alert_dialog
import gamut/ui/dialog
import gamut/ui/sheet
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn dialog_renders_nothing_when_closed_test() {
  let rendered =
    element.to_string(
      dialog.dialog(
        props: dialog.props(),
        attrs: [],
        open: False,
        title: [html.text("Discard draft?")],
        content: [html.text("Unsaved changes will be lost.")],
      ),
    )

  should.equal(rendered, "")
}

pub fn dialog_wires_role_modal_and_label_test() {
  let rendered =
    element.to_string(
      dialog.dialog(
        props: dialog.Props(..dialog.props(), id: "confirm"),
        attrs: [],
        open: True,
        title: [html.text("Discard draft?")],
        content: [html.text("Unsaved changes will be lost.")],
      ),
    )

  should.be_true(string.contains(rendered, "role=\"dialog\""))
  should.be_true(string.contains(rendered, "aria-modal=\"true\""))
  should.be_true(string.contains(rendered, "tabindex=\"-1\""))
  should.be_true(string.contains(rendered, "id=\"confirm\""))
  should.be_true(string.contains(rendered, "id=\"confirm-title\""))
  should.be_true(string.contains(rendered, "aria-labelledby=\"confirm-title\""))
  should.be_true(string.contains(rendered, "gamut-dialog__panel"))
  should.be_true(string.contains(rendered, ">Discard draft?</h2>"))
}

pub fn dialog_renders_labelled_close_button_test() {
  let rendered =
    element.to_string(
      dialog.dialog(
        props: dialog.Props(..dialog.props(), id: "confirm"),
        attrs: [],
        open: True,
        title: [html.text("Discard draft?")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "aria-label=\"Close\""))
  should.be_true(string.contains(rendered, "type=\"button\""))
  should.be_true(string.contains(rendered, "gamut-dialog__close"))
  should.be_true(string.contains(rendered, "M6 6l12 12M18 6L6 18"))
}

pub fn dialog_close_button_can_be_hidden_test() {
  let rendered =
    element.to_string(
      dialog.dialog(
        props: dialog.Props(..dialog.props(), show_close: False),
        attrs: [],
        open: True,
        title: [html.text("Discard draft?")],
        content: [],
      ),
    )

  should.be_false(string.contains(rendered, "aria-label=\"Close\""))
}

pub fn dialog_omits_wiring_without_an_id_test() {
  let rendered =
    element.to_string(
      dialog.dialog(
        props: dialog.props(),
        attrs: [],
        open: True,
        title: [html.text("Discard draft?")],
        content: [],
      ),
    )

  should.be_false(string.contains(rendered, "aria-labelledby"))
}

pub fn dialog_user_attrs_override_the_panel_test() {
  let rendered =
    element.to_string(
      dialog.dialog(
        props: dialog.Props(..dialog.props(), id: "confirm"),
        attrs: [
          attribute.attribute("aria-labelledby", "custom-label"),
          attribute.class("wide"),
        ],
        open: True,
        title: [html.text("Discard draft?")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "aria-labelledby=\"custom-label\""))
  // Classes concatenate: the library's stay, the user's are appended.
  should.be_true(string.contains(rendered, "gamut-dialog__panel wide"))
}

pub fn alert_dialog_wires_role_and_description_test() {
  let rendered =
    element.to_string(
      alert_dialog.alert_dialog(
        props: alert_dialog.Props(..alert_dialog.props(), id: "delete"),
        attrs: [],
        open: True,
        title: [html.text("Delete the file?")],
        content: [html.text("This cannot be undone.")],
      ),
    )

  should.be_true(string.contains(rendered, "role=\"alertdialog\""))
  should.be_true(string.contains(rendered, "aria-modal=\"true\""))
  should.be_true(string.contains(rendered, "aria-labelledby=\"delete-title\""))
  should.be_true(string.contains(
    rendered,
    "aria-describedby=\"delete-content\"",
  ))
  should.be_true(string.contains(rendered, "id=\"delete-content\""))
  should.be_true(string.contains(rendered, "gamut-alert-dialog"))
}

pub fn alert_dialog_has_no_close_button_by_default_test() {
  let rendered =
    element.to_string(
      alert_dialog.alert_dialog(
        props: alert_dialog.Props(..alert_dialog.props(), id: "delete"),
        attrs: [],
        open: True,
        title: [html.text("Delete the file?")],
        content: [],
      ),
    )

  should.be_false(string.contains(rendered, "aria-label=\"Close\""))
}

pub fn sheet_renders_side_modifiers_test() {
  let rendered_side =
    element.to_string(
      sheet.sheet(
        props: sheet.Props(..sheet.props(), id: "filters"),
        attrs: [],
        open: True,
        side: sheet.Left,
        title: [html.text("Filters")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered_side, "role=\"dialog\""))
  should.be_true(string.contains(rendered_side, "aria-modal=\"true\""))
  should.be_true(string.contains(rendered_side, "gamut-sheet--left"))

  let rendered_right =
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

  should.be_true(string.contains(rendered_right, "gamut-sheet--right"))

  let rendered_bottom =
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

  should.be_true(string.contains(rendered_bottom, "gamut-sheet--bottom"))
  should.be_false(string.contains(rendered_bottom, "gamut-sheet--left"))
}

pub fn sheet_renders_nothing_when_closed_test() {
  let rendered =
    element.to_string(
      sheet.sheet(
        props: sheet.props(),
        attrs: [],
        open: False,
        side: sheet.Left,
        title: [html.text("Filters")],
        content: [],
      ),
    )

  should.equal(rendered, "")
}
