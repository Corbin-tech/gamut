import gamut/ui/alert
import gamut/ui/tone
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn alert_renders_default_classes_test() {
  let rendered =
    element.to_string(
      alert.alert(props: alert.props(), attrs: [], content: [
        html.text("Draft saved"),
      ]),
    )

  should.be_true(string.contains(rendered, "gamut-alert"))
  should.be_true(string.contains(rendered, "gamut-alert--neutral"))
  should.be_true(string.contains(rendered, ">Draft saved</div>"))
}

pub fn alert_renders_tone_class_test() {
  let rendered =
    element.to_string(
      alert.alert(props: alert.Props(tone: tone.Danger), attrs: [], content: [
        html.text("Connection lost"),
      ]),
    )

  should.be_true(string.contains(rendered, "gamut-alert--danger"))
  should.be_false(string.contains(rendered, "gamut-alert--neutral"))
}

pub fn alert_has_no_role_by_default_test() {
  let rendered =
    element.to_string(alert.alert(props: alert.props(), attrs: [], content: []))

  should.be_false(string.contains(rendered, "role="))
}

pub fn alert_accepts_role_via_attrs_test() {
  let rendered =
    element.to_string(
      alert.alert(
        props: alert.props(),
        attrs: [attribute.role("alert")],
        content: [html.text("Session expired")],
      ),
    )

  should.be_true(string.contains(rendered, "role=\"alert\""))
}

pub fn alert_body_wraps_title_and_content_test() {
  let rendered =
    alert.body(title: [html.text("Saved")], content: [html.text("Done.")])
    |> element.to_string

  should.be_true(string.contains(rendered, "gamut-alert__body"))
  should.be_true(string.contains(rendered, "gamut-alert__title"))
  should.be_true(string.contains(rendered, "Saved"))
}
