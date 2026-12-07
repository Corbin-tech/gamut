import gamut/ui/hover_card
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn card_is_anchored_and_not_hidden_from_assistive_technology_test() {
  let rendered =
    hover_card.hover_card(
      props: hover_card.props(),
      attrs: [],
      id: "author",
      trigger: html.a([attribute.href("/people/mira")], [html.text("Mira")]),
      content: [html.text("Designer, Lisbon")],
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "href=\"/people/mira\""))
  // Shown, the card must be readable; hidden, CSS takes it out of the tree.
  should.be_false(string.contains(rendered, "aria-hidden"))
  should.be_false(string.contains(rendered, "data-dismissed"))
  should.be_true(string.contains(rendered, "anchor-name:--gamut-anchor-author"))
  should.be_true(string.contains(rendered, "gamut-hover-card"))
}

pub fn dismissed_card_is_marked_and_keeps_its_trigger_test() {
  let rendered =
    hover_card.hover_card(
      props: hover_card.Props(..hover_card.props(), dismissed: True),
      attrs: [],
      id: "author",
      trigger: html.a([attribute.href("/people/mira")], [html.text("Mira")]),
      content: [html.text("Designer, Lisbon")],
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "data-dismissed"))
  should.be_true(string.contains(rendered, "href=\"/people/mira\""))
}
