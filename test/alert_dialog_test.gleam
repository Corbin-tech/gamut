import gamut/ui/alert_dialog
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn alert_dialog_renders_nothing_when_closed_test() {
  let rendered =
    element.to_string(
      alert_dialog.alert_dialog(
        props: alert_dialog.Props(..alert_dialog.props(), id: "delete"),
        attrs: [],
        open: False,
        title: [html.text("Delete the file?")],
        content: [html.text("This cannot be undone.")],
      ),
    )

  should.equal(rendered, "")
}

pub fn alert_dialog_can_show_a_close_button_when_asked_test() {
  // The default is no close affordance; opting in renders the labelled button.
  let rendered =
    element.to_string(
      alert_dialog.alert_dialog(
        props: alert_dialog.Props(..alert_dialog.props(), show_close: True),
        attrs: [],
        open: True,
        title: [html.text("Delete the file?")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "aria-label=\"Close\""))
  should.be_true(string.contains(rendered, "gamut-dialog__close"))
}

pub fn alert_dialog_user_attrs_override_and_merge_test() {
  let rendered =
    element.to_string(
      alert_dialog.alert_dialog(
        props: alert_dialog.Props(..alert_dialog.props(), id: "delete"),
        attrs: [
          attribute.attribute("aria-labelledby", "custom-label"),
          attribute.class("wide"),
        ],
        open: True,
        title: [html.text("Delete the file?")],
        content: [html.text("This cannot be undone.")],
      ),
    )

  // User aria wiring wins over the library default; classes concatenate.
  should.be_true(string.contains(rendered, "aria-labelledby=\"custom-label\""))
  should.be_false(string.contains(rendered, "aria-labelledby=\"delete-title\""))
  should.be_true(string.contains(rendered, "gamut-alert-dialog wide"))
  // The description wiring survives the override of the label.
  should.be_true(string.contains(
    rendered,
    "aria-describedby=\"delete-content\"",
  ))
}
