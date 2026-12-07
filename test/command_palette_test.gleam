import gamut/ui/command_palette.{Choose, Command, Group, Move}
import gleam/string
import gleeunit/should
import lustre/element

fn render(open: Bool, groups) -> String {
  command_palette.command_palette(
    props: command_palette.Props(..command_palette.props(), id: "palette"),
    attrs: [],
    open: open,
    query: "",
    active: 2,
    groups: groups,
    on_action: fn(a) { a },
  )
  |> element.to_string
}

const groups = [
  Group(
    "Navigate",
    [Command("Go to invoices", "G I"), Command("Go to clients", "")],
  ),
  Group("Theme", [Command("Switch to dark", "")]),
]

pub fn closed_palette_renders_nothing_test() {
  render(False, groups) |> should.equal("")
}

pub fn open_palette_is_a_modal_dialog_with_a_combobox_test() {
  let rendered = render(True, groups)

  should.be_true(string.contains(rendered, "role=\"dialog\""))
  should.be_true(string.contains(rendered, "aria-modal=\"true\""))
  should.be_true(string.contains(rendered, "role=\"combobox\""))
  should.be_true(string.contains(rendered, "aria-expanded=\"true\""))
  should.be_true(string.contains(rendered, "role=\"listbox\""))
  should.be_true(string.contains(rendered, "tabindex=\"-1\""))
  should.be_true(string.contains(rendered, "gamut-command-palette__search-icon"))
  should.be_true(string.contains(rendered, "gamut-command-palette__footer"))
  should.be_true(string.contains(rendered, "Esc"))
}

pub fn commands_are_indexed_across_groups_test() {
  let rendered = render(True, groups)

  // "Switch to dark" is index 2: after the two Navigate commands.
  should.be_true(string.contains(
    rendered,
    "aria-activedescendant=\"palette-command-2\"",
  ))
  should.be_true(string.contains(rendered, "id=\"palette-command-2\""))
  should.be_true(string.contains(rendered, "role=\"group\""))
  should.be_true(string.contains(rendered, "G I"))
}

pub fn empty_results_show_a_status_test() {
  let rendered = render(True, [Group("Navigate", [])])

  should.be_true(string.contains(rendered, "role=\"status\""))
  should.be_true(string.contains(rendered, "No results"))
}

pub fn arrows_wrap_and_enter_runs_test() {
  command_palette.action(key: "ArrowDown", active: 2, count: 3)
  |> should.equal(Ok(Move(0)))
  command_palette.action(key: "ArrowUp", active: 0, count: 3)
  |> should.equal(Ok(Move(2)))
  command_palette.action(key: "Enter", active: 1, count: 3)
  |> should.equal(Ok(Choose(1)))
  command_palette.action(key: "Enter", active: 0, count: 0)
  |> should.equal(Error(Nil))
}

// With no matching command there is no listbox to be expanded.
pub fn palette_without_results_is_collapsed_test() {
  let rendered = render(True, [])

  should.be_true(string.contains(rendered, "aria-expanded=\"false\""))
  should.be_false(string.contains(rendered, "role=\"listbox\""))
  should.be_false(string.contains(rendered, "aria-activedescendant"))
}

pub fn empty_keyboard_hints_omits_footer_test() {
  let rendered =
    command_palette.command_palette(
      props: command_palette.Props(
        ..command_palette.props(),
        id: "palette",
        keyboard_hints: [],
      ),
      attrs: [],
      open: True,
      query: "",
      active: 0,
      groups: groups,
      on_action: fn(a) { a },
    )
    |> element.to_string

  should.be_false(string.contains(rendered, "gamut-command-palette__footer"))
}

pub fn out_of_range_active_emits_no_activedescendant_test() {
  let rendered =
    command_palette.command_palette(
      props: command_palette.Props(..command_palette.props(), id: "palette"),
      attrs: [],
      open: True,
      query: "",
      active: 9,
      groups: groups,
      on_action: fn(a) { a },
    )
    |> element.to_string

  should.be_false(string.contains(rendered, "aria-activedescendant"))
}
