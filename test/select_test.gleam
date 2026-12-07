import gamut/ui/select.{Choose, Close, Move, Open}
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import gleeunit/should
import lustre/element

type Msg {
  Acted(select.Action)
}

fn render(open: Bool, selected) -> String {
  select.select(
    props: select.props(),
    attrs: [],
    id: "size",
    open: open,
    active: 1,
    selected: selected,
    options: ["Small", "Medium", "Large"],
    on_action: Acted,
  )
  |> element.to_string
}

pub fn closed_select_is_a_collapsed_combobox_test() {
  let rendered = render(False, None)

  should.be_true(string.contains(rendered, "role=\"combobox\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  should.be_true(string.contains(rendered, "aria-haspopup=\"listbox\""))
  should.be_true(string.contains(rendered, "aria-labelledby=\"size-label\""))
  should.be_true(string.contains(rendered, "tabindex=\"0\""))
  should.be_true(string.contains(rendered, "Select…"))
  should.be_false(string.contains(rendered, "role=\"listbox\""))
  should.be_false(string.contains(rendered, "aria-activedescendant"))
}

pub fn open_select_points_activedescendant_at_the_active_option_test() {
  let rendered = render(True, Some(2))

  should.be_true(string.contains(rendered, "role=\"listbox\""))
  should.be_true(string.contains(rendered, "tabindex=\"-1\""))
  // The combobox and the listbox both take the field label as their name.
  string.split(rendered, "aria-labelledby=\"size-label\"")
  |> list.length
  |> should.equal(3)
  should.be_true(string.contains(
    rendered,
    "aria-activedescendant=\"size-option-1\"",
  ))
  should.be_true(string.contains(rendered, "gamut-select__option--active"))
  // The selected option, not the active one, carries aria-selected.
  should.be_true(string.contains(
    rendered,
    "aria-selected=\"true\" class=\"gamut-select__option\" id=\"size-option-2\"",
  ))
  should.be_true(string.contains(rendered, ">Large</span>"))
}

pub fn closed_keys_open_on_the_selection_test() {
  select.action(
    key: "ArrowDown",
    open: False,
    active: 0,
    selected: Some(2),
    count: 3,
  )
  |> should.equal(Ok(Open(2)))
  select.action(key: " ", open: False, active: 0, selected: None, count: 3)
  |> should.equal(Ok(Open(0)))
  select.action(key: "End", open: False, active: 0, selected: None, count: 3)
  |> should.equal(Ok(Open(2)))
}

pub fn open_keys_move_without_wrapping_and_choose_test() {
  select.action(
    key: "ArrowDown",
    open: True,
    active: 2,
    selected: None,
    count: 3,
  )
  |> should.equal(Ok(Move(2)))
  select.action(key: "ArrowUp", open: True, active: 0, selected: None, count: 3)
  |> should.equal(Ok(Move(0)))
  select.action(key: "Enter", open: True, active: 1, selected: None, count: 3)
  |> should.equal(Ok(Choose(1)))
  select.action(key: "Tab", open: True, active: 1, selected: None, count: 3)
  |> should.equal(Ok(Choose(1)))
  select.action(key: "Escape", open: True, active: 1, selected: None, count: 3)
  |> should.equal(Ok(Close))
  select.action(key: "x", open: True, active: 1, selected: None, count: 3)
  |> should.equal(Error(Nil))
}

// An open select with no options has no active descendant.
pub fn open_select_without_options_has_no_activedescendant_test() {
  let rendered =
    select.select(
      props: select.props(),
      attrs: [],
      id: "size",
      open: True,
      active: 0,
      selected: None,
      options: [],
      on_action: Acted,
    )
    |> element.to_string

  should.be_false(string.contains(rendered, "aria-activedescendant"))
}

pub fn select_keys_with_no_options_close_on_escape_or_tab_test() {
  select.action(key: "Escape", open: True, active: 0, selected: None, count: 0)
  |> should.equal(Ok(Close))
  select.action(key: "Tab", open: True, active: 0, selected: None, count: 0)
  |> should.equal(Ok(Close))
  select.action(
    key: "ArrowDown",
    open: True,
    active: 0,
    selected: None,
    count: 0,
  )
  |> should.equal(Error(Nil))
  select.action(key: "Enter", open: True, active: 0, selected: None, count: 0)
  |> should.equal(Error(Nil))
  select.action(
    key: "ArrowDown",
    open: False,
    active: 0,
    selected: None,
    count: 0,
  )
  |> should.equal(Error(Nil))
}
