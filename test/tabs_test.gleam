import gamut/ui/tabs
import gleeunit/should
import gleam/string
import lustre/element
import lustre/element/html

pub fn tablist_renders_role_and_default_orientation_test() {
  let rendered =
    element.to_string(tabs.tablist(props: tabs.props(), attrs: [], content: []))

  should.be_true(string.contains(rendered, "gamut-tabs__list"))
  should.be_true(string.contains(rendered, "gamut-tabs__list--horizontal"))
  should.be_true(string.contains(rendered, "role=\"tablist\""))
  should.be_true(string.contains(rendered, "aria-orientation=\"horizontal\""))
}

pub fn tablist_renders_vertical_modifier_test() {
  let rendered =
    element.to_string(
      tabs.tablist(
        props: tabs.Props(orientation: tabs.Vertical),
        attrs: [],
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-tabs__list--vertical"))
  should.be_true(string.contains(rendered, "aria-orientation=\"vertical\""))
}

pub fn tab_renders_selected_state_test() {
  let rendered =
    element.to_string(
      tabs.tab(
        props: tabs.props(),
        attrs: [],
        id: "invoice-tab-1",
        controls: "invoice-panel-1",
        selected: True,
        content: [html.text("Line items")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-tabs__tab"))
  should.be_true(string.contains(rendered, "role=\"tab\""))
  should.be_true(string.contains(rendered, "id=\"invoice-tab-1\""))
  should.be_true(string.contains(rendered, "aria-selected=\"true\""))
  should.be_true(string.contains(rendered, "aria-controls=\"invoice-panel-1\""))
  // Roving tabindex: the selected tab is the tab-list's tab stop.
  should.be_true(string.contains(rendered, "tabindex=\"0\""))
  should.be_true(string.contains(rendered, "type=\"button\""))
  should.be_true(string.contains(rendered, ">Line items</button>"))
}

pub fn tab_roves_tabindex_when_unselected_test() {
  let rendered =
    element.to_string(
      tabs.tab(
        props: tabs.props(),
        attrs: [],
        id: "invoice-tab-0",
        controls: "invoice-panel-0",
        selected: False,
        content: [html.text("Overview")],
      ),
    )

  should.be_true(string.contains(rendered, "aria-selected=\"false\""))
  should.be_true(string.contains(rendered, "tabindex=\"-1\""))
}

pub fn panel_renders_active_state_test() {
  let rendered =
    element.to_string(
      tabs.panel(
        props: tabs.props(),
        attrs: [],
        labelled_by: "invoice-tab-1",
        active: True,
        content: [html.text("Two line items.")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-tabs__panel"))
  should.be_true(string.contains(rendered, "role=\"tabpanel\""))
  should.be_true(string.contains(rendered, "aria-labelledby=\"invoice-tab-1\""))
  should.be_true(string.contains(rendered, "tabindex=\"0\""))
  should.be_false(string.contains(rendered, " hidden"))
  should.be_true(string.contains(rendered, "Two line items."))
}

pub fn panel_is_hidden_when_inactive_test() {
  let rendered =
    element.to_string(
      tabs.panel(
        props: tabs.props(),
        attrs: [],
        labelled_by: "invoice-tab-0",
        active: False,
        content: [],
      ),
    )

  should.be_true(string.contains(rendered, " hidden"))
}

pub fn next_index_wraps_around_test() {
  should.equal(tabs.next_index(0, 3), 1)
  should.equal(tabs.next_index(2, 3), 0)
  should.equal(tabs.next_index(1, 1), 0)
  should.equal(tabs.next_index(0, 0), 0)
}

pub fn prev_index_wraps_around_test() {
  should.equal(tabs.prev_index(2, 3), 1)
  should.equal(tabs.prev_index(0, 3), 2)
  should.equal(tabs.prev_index(0, 1), 0)
  should.equal(tabs.prev_index(0, 0), 0)
}
