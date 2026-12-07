import gamut/ui/combobox.{Choose, Clear, Close, Move, Open}
import gleam/option.{None, Some}
import gleam/string
import gleeunit/should
import lustre/element

fn render(open, active, query, options) {
  combobox.combobox(
    props: combobox.props(),
    attrs: [],
    id: "city",
    open: open,
    active: active,
    query: query,
    selected: None,
    options: options,
    on_action: fn(a) { a },
  )
  |> element.to_string
}

pub fn input_is_a_list_autocomplete_combobox_test() {
  let rendered = render(False, None, "", [])

  should.be_true(string.contains(rendered, "role=\"combobox\""))
  should.be_true(string.contains(rendered, "aria-autocomplete=\"list\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  should.be_true(string.contains(rendered, "autocomplete=\"off\""))
  should.be_true(string.contains(rendered, "placeholder=\"Search…\""))
  should.be_false(string.contains(rendered, "role=\"listbox\""))
}

pub fn open_with_matches_points_at_the_highlight_test() {
  let rendered = render(True, Some(1), "ber", ["Berlin", "Bern"])

  should.be_true(string.contains(rendered, "aria-expanded=\"true\""))
  should.be_true(string.contains(rendered, "role=\"listbox\""))
  should.be_true(string.contains(
    rendered,
    "aria-activedescendant=\"city-option-1\"",
  ))
}

pub fn open_without_matches_shows_a_status_not_a_listbox_test() {
  let rendered = render(True, None, "zzz", [])

  should.be_true(string.contains(rendered, "role=\"status\""))
  should.be_true(string.contains(rendered, "No matches"))
  should.be_false(string.contains(rendered, "role=\"listbox\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
}

pub fn keys_follow_the_list_autocomplete_contract_test() {
  combobox.action(key: "ArrowDown", open: False, active: None, count: 3)
  |> should.equal(Ok(Open(Some(0))))
  combobox.action(key: "ArrowDown", open: True, active: None, count: 3)
  |> should.equal(Ok(Move(0)))
  combobox.action(key: "ArrowDown", open: True, active: Some(2), count: 3)
  |> should.equal(Ok(Move(0)))
  combobox.action(key: "ArrowUp", open: True, active: None, count: 3)
  |> should.equal(Ok(Move(2)))
  combobox.action(key: "Enter", open: True, active: Some(1), count: 3)
  |> should.equal(Ok(Choose(1)))
  // Enter with nothing highlighted is left to the form.
  combobox.action(key: "Enter", open: True, active: None, count: 3)
  |> should.equal(Error(Nil))
  combobox.action(key: "Escape", open: True, active: None, count: 3)
  |> should.equal(Ok(Close))
  combobox.action(key: "Escape", open: False, active: None, count: 3)
  |> should.equal(Ok(Clear))
}

pub fn combobox_no_matches_keys_test() {
  combobox.action(key: "Escape", open: True, active: None, count: 0)
  |> should.equal(Ok(Close))
  combobox.action(key: "ArrowDown", open: False, active: None, count: 0)
  |> should.equal(Ok(Open(None)))
  combobox.action(key: "ArrowUp", open: False, active: None, count: 0)
  |> should.equal(Ok(Open(None)))
  combobox.action(key: "ArrowDown", open: True, active: None, count: 0)
  |> should.equal(Error(Nil))
  combobox.action(key: "Enter", open: True, active: Some(0), count: 0)
  |> should.equal(Error(Nil))
}

pub fn listbox_is_labelled_and_not_a_tab_stop_test() {
  let rendered = render(True, None, "a", ["Amsterdam", "Athens"])

  should.be_true(string.contains(rendered, "role=\"listbox\""))
  should.be_true(string.contains(rendered, "aria-labelledby=\"city-label\""))
  should.be_true(string.contains(rendered, "tabindex=\"-1\""))
}

pub fn stale_active_index_with_no_matches_emits_no_activedescendant_test() {
  let rendered = render(True, Some(0), "zzz", [])

  should.be_false(string.contains(rendered, "aria-activedescendant"))
  should.be_true(string.contains(rendered, "role=\"status\""))
}

pub fn out_of_range_active_index_emits_no_activedescendant_test() {
  let rendered = render(True, Some(5), "a", ["Amsterdam"])

  should.be_false(string.contains(rendered, "aria-activedescendant"))
}

pub fn active_highlight_is_not_a_committed_selection_test() {
  let rendered = render(True, Some(1), "ber", ["Berlin", "Bern"])

  should.be_true(string.contains(rendered, "gamut-select__option--active"))
  should.be_true(string.contains(rendered, "aria-selected=\"true\""))
  should.be_false(string.contains(rendered, "gamut-select__option--selected"))
}

pub fn committed_selection_gets_the_selected_mark_test() {
  let rendered =
    combobox.combobox(
      props: combobox.props(),
      attrs: [],
      id: "city",
      open: True,
      active: None,
      query: "Berlin",
      selected: Some("Berlin"),
      options: ["Berlin", "Bern"],
      on_action: fn(a) { a },
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "gamut-select__option--selected"))
  should.be_true(string.contains(rendered, "gamut-select__check"))
}
