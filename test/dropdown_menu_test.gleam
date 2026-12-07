import gamut/ui/dropdown_menu.{Close, CloseAndLeave, MoveTo, OpenAt}
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

fn render(open: Bool) -> String {
  dropdown_menu.dropdown_menu(
    props: dropdown_menu.props(),
    attrs: [],
    id: "file",
    open: open,
    trigger: fn(attrs) { html.button(attrs, [html.text("File")]) },
    items: [
      dropdown_menu.item(attrs: [], content: [html.text("Rename")]),
      dropdown_menu.separator(),
      dropdown_menu.item(attrs: [], content: [html.text("Delete")]),
    ],
  )
  |> element.to_string
}

pub fn trigger_is_a_menu_button_test() {
  let rendered = render(False)

  should.be_true(string.contains(rendered, "aria-haspopup=\"menu\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  should.be_false(string.contains(rendered, "role=\"menu\""))
}

pub fn open_menu_has_items_numbered_past_separators_test() {
  let rendered = render(True)

  should.be_true(string.contains(rendered, "role=\"menu\""))
  should.be_true(string.contains(rendered, "aria-labelledby=\"file-trigger\""))
  should.be_true(string.contains(rendered, "id=\"file-item-0\""))
  // The separator does not take an index: Delete is item 1.
  should.be_true(string.contains(rendered, "id=\"file-item-1\""))
  should.be_false(string.contains(rendered, "id=\"file-item-2\""))
  should.be_true(string.contains(rendered, "role=\"separator\""))
  should.be_true(string.contains(rendered, "role=\"menuitem\""))
  should.be_true(string.contains(rendered, "tabindex=\"-1\""))
}

pub fn closed_keys_open_the_menu_test() {
  dropdown_menu.action(key: "Enter", open: False, active: 0, count: 3)
  |> should.equal(Ok(OpenAt(0)))
  dropdown_menu.action(key: " ", open: False, active: 0, count: 3)
  |> should.equal(Ok(OpenAt(0)))
  dropdown_menu.action(key: "ArrowDown", open: False, active: 0, count: 3)
  |> should.equal(Ok(OpenAt(0)))
  dropdown_menu.action(key: "ArrowUp", open: False, active: 0, count: 3)
  |> should.equal(Ok(OpenAt(2)))
  dropdown_menu.action(key: "a", open: False, active: 0, count: 3)
  |> should.equal(Error(Nil))
}

pub fn open_keys_rove_and_close_test() {
  dropdown_menu.action(key: "ArrowDown", open: True, active: 2, count: 3)
  |> should.equal(Ok(MoveTo(0)))
  dropdown_menu.action(key: "ArrowUp", open: True, active: 0, count: 3)
  |> should.equal(Ok(MoveTo(2)))
  dropdown_menu.action(key: "Home", open: True, active: 1, count: 3)
  |> should.equal(Ok(MoveTo(0)))
  dropdown_menu.action(key: "End", open: True, active: 1, count: 3)
  |> should.equal(Ok(MoveTo(2)))
  dropdown_menu.action(key: "Escape", open: True, active: 1, count: 3)
  |> should.equal(Ok(Close))
  dropdown_menu.action(key: "Tab", open: True, active: 1, count: 3)
  |> should.equal(Ok(CloseAndLeave))
  // Enter on an item is the item's native click, not a menu action.
  dropdown_menu.action(key: "Enter", open: True, active: 1, count: 3)
  |> should.equal(Error(Nil))
}

pub fn danger_item_is_a_menuitem_with_the_danger_class_test() {
  let rendered =
    dropdown_menu.dropdown_menu(
      props: dropdown_menu.props(),
      attrs: [],
      id: "row",
      open: True,
      trigger: fn(attrs) { html.button(attrs, [html.text("Row")]) },
      items: [
        dropdown_menu.danger_item(attrs: [], content: [html.text("Delete")]),
      ],
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "gamut-menu__item--danger"))
  should.be_true(string.contains(rendered, "role=\"menuitem\""))
}
