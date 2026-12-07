import gamut/ui/toast
import gamut/ui/tone
import gleam/option.{None, Some}
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

pub fn region_is_a_labelled_polite_live_list_test() {
  let rendered =
    toast.region(props: toast.region_props(), attrs: [], content: [])
    |> element.to_string

  should.be_true(string.contains(rendered, "<section"))
  should.be_true(string.contains(rendered, "aria-label=\"Notifications\""))
  should.be_true(string.contains(rendered, "aria-live=\"polite\""))
  should.be_true(string.contains(rendered, "aria-relevant=\"additions text\""))
}

pub fn danger_toast_is_an_alert_and_others_are_not_test() {
  let render = fn(t) {
    toast.toast(
      props: toast.Props(..toast.props(), tone: t),
      attrs: [],
      title: [html.text("Deploy failed")],
      description: [],
      on_dismiss: None,
    )
    |> element.to_string
  }

  should.be_true(string.contains(render(tone.Danger), "role=\"alert\""))
  should.be_true(string.contains(render(tone.Danger), "gamut-toast--danger"))
  should.be_false(string.contains(render(tone.Success), "role=\"alert\""))
}

pub fn dismiss_button_is_named_test() {
  let rendered =
    toast.toast(
      props: toast.props(),
      attrs: [],
      title: [html.text("Saved")],
      description: [html.text("Draft 3")],
      on_dismiss: Some(Nil),
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "aria-label=\"Dismiss\""))
  should.be_true(string.contains(rendered, "gamut-toast__description"))
}

pub fn region_props_hold_only_the_label_test() {
  should.equal(toast.region_props(), toast.RegionProps(label: "Notifications"))
}

pub fn every_toast_carries_a_decorative_tone_icon_test() {
  let render = fn(t) {
    toast.toast(
      props: toast.Props(..toast.props(), tone: t),
      attrs: [],
      title: [html.text("Status")],
      description: [],
      on_dismiss: None,
    )
    |> element.to_string
  }

  let check = fn(t) {
    let html = render(t)
    should.be_true(string.contains(html, "gamut-icon"))
    should.be_true(string.contains(html, "aria-hidden=\"true\""))
  }

  check(tone.Neutral)
  check(tone.Primary)
  check(tone.Success)
  check(tone.Warning)
  check(tone.Danger)
  check(tone.Info)
}
