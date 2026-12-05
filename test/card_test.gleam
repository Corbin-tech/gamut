import gamut/ui/card
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn card_renders_panel_and_sections_test() {
  let rendered =
    element.to_string(
      card.card(attrs: [], content: [
        card.card_header(attrs: [], content: [html.h2([], [html.text("Usage")])]),
        card.card_content(attrs: [], content: [
          html.text("1,204 builds this month"),
        ]),
        card.card_footer(attrs: [], content: [
          html.text("Updated 2 minutes ago"),
        ]),
      ]),
    )

  should.be_true(string.contains(rendered, "gamut-card"))
  should.be_true(string.contains(rendered, "gamut-card-header"))
  should.be_true(string.contains(rendered, "gamut-card-content"))
  should.be_true(string.contains(rendered, "gamut-card-footer"))
  should.be_true(string.contains(rendered, "<h2>Usage</h2>"))
}

pub fn card_sections_merge_user_attrs_test() {
  let rendered =
    element.to_string(
      card.card(
        attrs: [attribute.class("billing-panel")],
        content: [
          card.card_content(
            attrs: [attribute.class("prose")],
            content: [html.text("Body")],
          ),
        ],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-card billing-panel"))
  should.be_true(string.contains(rendered, "gamut-card-content prose"))
}
