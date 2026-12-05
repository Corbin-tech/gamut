import gamut/ui/badge
import gamut/ui/tone
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn badge_renders_default_classes_test() {
  let rendered =
    element.to_string(
      badge.badge(
        props: badge.props(),
        attrs: [],
        content: [html.text("New")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-badge--solid"))
  should.be_true(string.contains(rendered, "gamut-badge--neutral"))
  should.be_true(string.contains(rendered, "gamut-badge--md"))
  should.be_true(string.contains(rendered, ">New</span>"))
}

pub fn badge_renders_variant_tone_and_size_classes_test() {
  let rendered =
    element.to_string(
      badge.badge(
        // Record-update over props(): size stays the default.
        props:
          badge.Props(..badge.props(), variant: badge.Subtle, tone: tone.Success),
        attrs: [],
        content: [html.text("Deployed")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-badge--subtle"))
  should.be_true(string.contains(rendered, "gamut-badge--success"))
  // The untouched field keeps its default from props().
  should.be_true(string.contains(rendered, "gamut-badge--md"))
}

pub fn badge_merges_user_classes_and_attrs_test() {
  let rendered =
    element.to_string(
      badge.badge(
        props: badge.props(),
        attrs: [attribute.class("page-count"), attribute.id("count")],
        content: [html.text("12")],
      ),
    )

  // Library classes first, user classes after (attrs.merge contract).
  should.be_true(string.contains(rendered, "gamut-badge--md page-count"))
  should.be_true(string.contains(rendered, "id=\"count\""))
}
