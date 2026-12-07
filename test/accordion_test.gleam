import gamut/ui/accordion
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn accordion_renders_default_separator_modifier_test() {
  let rendered =
    element.to_string(
      accordion.accordion(props: accordion.props(), attrs: [], content: []),
    )

  should.be_true(string.contains(rendered, "gamut-accordion"))
  should.be_true(string.contains(rendered, "gamut-accordion--hairline"))
}

pub fn accordion_renders_gap_modifier_test() {
  let rendered =
    element.to_string(
      accordion.accordion(
        props: accordion.Props(..accordion.props(), separators: accordion.Gap),
        attrs: [],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-accordion--gap"))
  should.be_false(string.contains(rendered, "gamut-accordion--hairline"))
}

pub fn item_open_renders_expanded_structure_test() {
  let rendered =
    element.to_string(
      accordion.item(
        props: accordion.props(),
        attrs: [],
        id: "faq-shipping",
        open: True,
        summary: [html.text("Shipping")],
        content: [html.p([], [html.text("Free over $60.")])],
      ),
    )

  // Header button: id, aria-expanded, aria-controls, native-button type.
  should.be_true(string.contains(rendered, "id=\"faq-shipping-button\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"true\""))
  should.be_true(string.contains(
    rendered,
    "aria-controls=\"faq-shipping-panel\"",
  ))
  should.be_true(string.contains(rendered, "type=\"button\""))
  // APG: the header button is wrapped in a heading with an explicit level.
  should.be_true(string.contains(rendered, "<h3"))
  // The rotating chevron is embedded.
  should.be_true(string.contains(rendered, "gamut-accordion__chevron"))
  should.be_true(string.contains(rendered, "M6 9l6 6 6-6"))
  // Panel: region role, labelled by the button, present when open.
  should.be_true(string.contains(rendered, "role=\"region\""))
  should.be_true(string.contains(
    rendered,
    "aria-labelledby=\"faq-shipping-button\"",
  ))
  should.be_true(string.contains(rendered, "id=\"faq-shipping-panel\""))
  should.be_false(string.contains(rendered, " hidden"))
  should.be_true(string.contains(rendered, "Free over $60."))
}

pub fn item_closed_hides_panel_test() {
  let rendered =
    element.to_string(
      accordion.item(
        props: accordion.props(),
        attrs: [],
        id: "faq-returns",
        open: False,
        summary: [html.text("Returns")],
        content: [html.p([], [html.text("30 days.")])],
      ),
    )

  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  should.be_true(string.contains(rendered, " hidden"))
}

pub fn item_heading_level_is_configurable_test() {
  let rendered =
    element.to_string(
      accordion.item(
        props: accordion.Props(..accordion.props(), level: accordion.H2),
        attrs: [],
        id: "faq-warranty",
        open: False,
        summary: [html.text("Warranty")],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "<h2"))
  should.be_false(string.contains(rendered, "<h3"))
}

pub fn item_attrs_land_on_the_header_button_test() {
  let rendered =
    element.to_string(
      accordion.item(
        props: accordion.props(),
        attrs: [attribute.attribute("data-testid", "shipping-toggle")],
        id: "faq-shipping",
        open: True,
        summary: [html.text("Shipping")],
        content: [],
      ),
    )

  // The marker attribute must sit inside the button tag, not on the item.
  should.be_true(string.contains(rendered, "data-testid=\"shipping-toggle\""))
  let assert Ok(#(before_button, _)) = string.split_once(rendered, "<button")
  should.be_false(string.contains(
    before_button,
    "data-testid=\"shipping-toggle\"",
  ))
}
