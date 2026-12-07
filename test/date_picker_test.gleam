import gamut/ui/date_picker.{Close, Date, Focus}
import gamut/ui/field
import gleam/option.{None, Some}
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn days_in_month_knows_leap_years_test() {
  date_picker.days_in_month(2024, 2) |> should.equal(29)
  date_picker.days_in_month(2026, 2) |> should.equal(28)
  date_picker.days_in_month(1900, 2) |> should.equal(28)
  date_picker.days_in_month(2000, 2) |> should.equal(29)
  date_picker.days_in_month(2026, 4) |> should.equal(30)
}

pub fn add_days_crosses_months_and_years_test() {
  date_picker.add_days(Date(2026, 12, 31), 1) |> should.equal(Date(2027, 1, 1))
  date_picker.add_days(Date(2024, 2, 28), 1) |> should.equal(Date(2024, 2, 29))
  date_picker.add_days(Date(2026, 3, 1), -1) |> should.equal(Date(2026, 2, 28))
  date_picker.add_days(Date(2026, 12, 7), 365)
  |> should.equal(Date(2027, 12, 7))
}

pub fn add_months_clamps_the_day_test() {
  date_picker.add_months(Date(2026, 1, 31), 1)
  |> should.equal(Date(2026, 2, 28))
  date_picker.add_months(Date(2026, 12, 15), 1)
  |> should.equal(Date(2027, 1, 15))
  date_picker.add_months(Date(2026, 1, 15), -1)
  |> should.equal(Date(2025, 12, 15))
  date_picker.add_months(Date(2024, 2, 29), 12)
  |> should.equal(Date(2025, 2, 28))
}

pub fn weekday_is_monday_based_test() {
  // 7 December 2026 is a Monday; 1 January 1970 was a Thursday.
  date_picker.weekday(Date(2026, 12, 7)) |> should.equal(0)
  date_picker.weekday(Date(1970, 1, 1)) |> should.equal(3)
  date_picker.weekday(Date(2000, 2, 29)) |> should.equal(1)
}

pub fn to_iso_pads_test() {
  date_picker.to_iso(Date(2026, 3, 7)) |> should.equal("2026-03-07")
}

pub fn keys_move_by_day_week_month_and_year_test() {
  let today = Date(2026, 12, 9)
  let key = fn(k, shift) {
    date_picker.action(
      key: k,
      shift: shift,
      focused: today,
      week_start: date_picker.Monday,
    )
  }
  key("ArrowRight", False) |> should.equal(Ok(Focus(Date(2026, 12, 10))))
  key("ArrowUp", False) |> should.equal(Ok(Focus(Date(2026, 12, 2))))
  // Wednesday 9th: the week runs Monday 7th to Sunday 13th.
  key("Home", False) |> should.equal(Ok(Focus(Date(2026, 12, 7))))
  key("End", False) |> should.equal(Ok(Focus(Date(2026, 12, 13))))
  key("PageDown", False) |> should.equal(Ok(Focus(Date(2027, 1, 9))))
  key("PageUp", True) |> should.equal(Ok(Focus(Date(2025, 12, 9))))
  key("Escape", False) |> should.equal(Ok(Close))
  key("x", False) |> should.equal(Error(Nil))
}

pub fn sunday_start_moves_home_to_sunday_test() {
  date_picker.action(
    key: "Home",
    shift: False,
    focused: Date(2026, 12, 9),
    week_start: date_picker.Sunday,
  )
  |> should.equal(Ok(Focus(Date(2026, 12, 6))))
}

pub fn calendar_grid_has_one_tab_stop_and_marks_state_test() {
  let rendered =
    date_picker.calendar(
      props: date_picker.props(),
      attrs: [],
      id: "due",
      focused: Date(2026, 12, 9),
      selected: Some(Date(2026, 12, 24)),
      today: Some(Date(2026, 12, 7)),
      on_action: fn(a) { a },
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "role=\"grid\""))
  should.be_true(string.contains(rendered, "December 2026"))
  should.be_true(string.contains(rendered, "aria-live=\"polite\""))
  should.be_true(string.contains(rendered, "aria-label=\"9 December 2026\""))
  should.be_true(string.contains(rendered, "aria-current=\"date\""))
  should.be_true(string.contains(rendered, "aria-selected=\"true\""))
  should.be_true(string.contains(rendered, "abbr=\"Monday\""))
  // Exactly one day button is in the tab order.
  string.split(rendered, "tabindex=\"0\"")
  |> fn(parts) { should.equal(list_length(parts), 2) }
}

fn list_length(items: List(a)) -> Int {
  case items {
    [] -> 0
    [_, ..rest] -> 1 + list_length(rest)
  }
}

pub fn date_picker_trigger_shows_selection_or_placeholder_test() {
  let render = fn(selected) {
    date_picker.date_picker(
      props: date_picker.props(),
      attrs: [],
      id: "due",
      open: False,
      focused: Date(2026, 12, 9),
      selected: selected,
      today: None,
      on_action: fn(a) { a },
    )
    |> element.to_string
  }
  should.be_true(string.contains(render(None), "Pick a date"))
  should.be_true(string.contains(
    render(Some(Date(2026, 12, 24))),
    "24 December 2026",
  ))
  should.be_true(string.contains(render(None), "aria-haspopup=\"dialog\""))
  // A field label (due-label) names the trigger, then the date it shows.
  should.be_true(string.contains(
    render(None),
    "aria-labelledby=\"due-label due-trigger\"",
  ))
}

pub fn date_picker_routes_field_control_attrs_to_trigger_test() {
  let rendered =
    field.field(
      props: field.Props(disabled: True),
      attrs: [],
      id: "due",
      label: [html.text("Due date")],
      help: [html.text("Pick a weekday.")],
      error: Some([html.text("Date is required.")]),
      control: fn(attrs) {
        date_picker.date_picker(
          props: date_picker.props(),
          attrs: [attribute.class("extra"), ..attrs],
          id: "due",
          open: False,
          focused: Date(2026, 12, 9),
          selected: None,
          today: None,
          on_action: fn(a) { a },
        )
      },
    )
    |> element.to_string

  // Wrapper keeps wrapper class and id; trigger receives disabled, aria-invalid, aria-describedby.
  let assert [wrapper, trigger_and_rest] = string.split(rendered, "<button ")
  should.be_true(string.contains(wrapper, "extra"))
  should.be_false(string.contains(wrapper, "aria-invalid"))
  should.be_false(string.contains(wrapper, "aria-describedby"))
  should.be_true(string.contains(trigger_and_rest, "gamut-date-picker__trigger"))
  should.be_true(string.contains(trigger_and_rest, "id=\"due-trigger\""))
  should.be_true(string.contains(trigger_and_rest, "disabled"))
  should.be_true(string.contains(trigger_and_rest, "aria-invalid=\"true\""))
  should.be_true(string.contains(
    trigger_and_rest,
    "aria-describedby=\"due-error\"",
  ))
}

pub fn date_picker_standalone_aria_label_replaces_default_labelledby_test() {
  let rendered =
    date_picker.date_picker(
      props: date_picker.props(),
      attrs: [attribute.aria_label("Start date")],
      id: "start",
      open: False,
      focused: Date(2026, 12, 9),
      selected: None,
      today: None,
      on_action: fn(a) { a },
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "aria-label=\"Start date\""))
  should.be_false(string.contains(rendered, "aria-labelledby"))
}
