//// Date picker — a calendar grid, alone or in a popup from a button.
////
//// Implements the WAI-ARIA APG Date Picker Dialog pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/examples/datepicker-dialog/>):
//// a `grid` of day buttons with one roving tab stop, a live month
//// heading, and labelled previous / next month buttons.
////
//// ## Keyboard contract (in the grid)
////
//// - Arrows: previous / next day, and the same day of the previous / next
////   week.
//// - `Home` / `End`: first / last day of the week.
//// - `Page Up` / `Page Down`: same day of the previous / next month;
////   with `Shift`, of the previous / next year.
//// - `Enter` / `Space`: choose the day (the button's native click).
//// - `Escape`: close the popup and return focus to the button.
//// - `Tab`: moves through the month buttons and the grid; leaving the
////   popup closes it (`Dismiss`).
////
//// The month on show is always the month of `focused`, so moving focus
//// past the end of a month turns the page.
////
//// ## Localization
////
//// Every string is a prop: month and weekday names, the button labels,
//// and `format`, which spells a date for the trigger and for each day's
//// accessible name. `week_start` picks Monday or Sunday.
////
//// ```gleam
//// DueAction(date_picker.Open) -> {
////   let focused = option.unwrap(model.due, model.today)
////   #(
////     Model(..model, due_open: True, due_focused: focused),
////     effect.batch([
////       date_picker.focus_day("due", focused),
////       floating.dismiss("due", DueAction(date_picker.Dismiss)),
////     ]),
////   )
//// }
//// DueAction(date_picker.Focus(date)) -> #(
////   Model(..model, due_focused: date),
////   date_picker.focus_day("due", date),
//// )
//// DueAction(date_picker.Navigate(date)) -> #(Model(..model, due_focused: date), effect.none())
//// DueAction(date_picker.Select(date)) -> #(
////   Model(..model, due: Some(date), due_open: False),
////   floating.return_focus("due"),
//// )
//// DueAction(date_picker.Close) -> #(Model(..model, due_open: False), floating.return_focus("due"))
//// // A press or focus outside: close, and leave focus where it went.
//// DueAction(date_picker.Dismiss) -> #(Model(..model, due_open: False), effect.none())
//// ```

import gamut/internal/attrs
import gamut/internal/focus
import gamut/ui/floating
import gamut/ui/icons/navigation
import gamut/ui/icons/time
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

// ——— dates ———————————————————————————————————————————————————————————

/// A calendar date. `month` is 1–12. Build one with [`date`](#date), which
/// clamps the day to the month.
pub type Date {
  Date(year: Int, month: Int, day: Int)
}

/// A valid date: the month is clamped to 1–12 and the day to the month.
pub fn date(year: Int, month: Int, day: Int) -> Date {
  let month = int.clamp(month, 1, 12)
  Date(year, month, int.clamp(day, 1, days_in_month(year, month)))
}

/// The number of days in `month` of `year`.
pub fn days_in_month(year: Int, month: Int) -> Int {
  case month {
    2 ->
      case leap_year(year) {
        True -> 29
        False -> 28
      }
    4 | 6 | 9 | 11 -> 30
    _ -> 31
  }
}

fn leap_year(year: Int) -> Bool {
  { year % 4 == 0 && year % 100 != 0 } || year % 400 == 0
}

/// Days since 1970-01-01 (Howard Hinnant's days_from_civil, for years ≥ 1).
fn to_days(date: Date) -> Int {
  let y = case date.month <= 2 {
    True -> date.year - 1
    False -> date.year
  }
  let era = y / 400
  let yoe = y - era * 400
  let mp = case date.month > 2 {
    True -> date.month - 3
    False -> date.month + 9
  }
  let doy = { 153 * mp + 2 } / 5 + date.day - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146_097 + doe - 719_468
}

fn from_days(days: Int) -> Date {
  let z = days + 719_468
  let era = z / 146_097
  let doe = z - era * 146_097
  let yoe = { doe - doe / 1460 + doe / 36_524 - doe / 146_096 } / 365
  let doy = doe - { 365 * yoe + yoe / 4 - yoe / 100 }
  let mp = { 5 * doy + 2 } / 153
  let day = doy - { 153 * mp + 2 } / 5 + 1
  let month = case mp < 10 {
    True -> mp + 3
    False -> mp - 9
  }
  let year = yoe + era * 400
  case month <= 2 {
    True -> Date(year + 1, month, day)
    False -> Date(year, month, day)
  }
}

/// `date` moved by `days` (negative goes back).
pub fn add_days(date: Date, days: Int) -> Date {
  from_days(to_days(date) + days)
}

/// `date` moved by `months`, with the day clamped to the new month: one
/// month after 31 January is 28 or 29 February.
pub fn add_months(from: Date, months: Int) -> Date {
  let index = from.year * 12 + from.month - 1 + months
  let year = int.floor_divide(index, 12) |> result_or(0)
  let month = int.modulo(index, 12) |> result_or(0)
  date(year, month + 1, from.day)
}

/// The day of the week, 0 for Monday through 6 for Sunday.
pub fn weekday(date: Date) -> Int {
  int.modulo(to_days(date) + 3, 7) |> result_or(0)
}

/// ISO 8601: `"2026-12-07"`.
pub fn to_iso(date: Date) -> String {
  pad(date.year, 4) <> "-" <> pad(date.month, 2) <> "-" <> pad(date.day, 2)
}

fn pad(value: Int, width: Int) -> String {
  string.pad_start(int.to_string(value), to: width, with: "0")
}

fn result_or(result: Result(Int, a), default: Int) -> Int {
  case result {
    Ok(value) -> value
    Error(_) -> default
  }
}

// ——— props ———————————————————————————————————————————————————————————

/// The first day of the week.
pub type WeekStart {
  Monday
  Sunday
}

/// Typed, defaulted configuration. All strings are props, for
/// translation. `weekday_names` and `weekday_abbreviations` start on
/// Monday whatever `week_start` is.
pub type Props {
  Props(
    week_start: WeekStart,
    month_names: List(String),
    weekday_names: List(String),
    weekday_abbreviations: List(String),
    previous_month_label: String,
    next_month_label: String,
    dialog_label: String,
    placeholder: String,
    format: fn(Date) -> String,
    placement: floating.Placement,
  )
}

const english_months = [
  "January", "February", "March", "April", "May", "June", "July", "August",
  "September", "October", "November", "December",
]

/// Default configuration: English, weeks start on Monday, dates spelled
/// "7 December 2026".
pub fn props() -> Props {
  Props(
    week_start: Monday,
    month_names: english_months,
    weekday_names: [
      "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday",
      "Sunday",
    ],
    weekday_abbreviations: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"],
    previous_month_label: "Previous month",
    next_month_label: "Next month",
    dialog_label: "Choose date",
    placeholder: "Pick a date",
    format: fn(date) {
      int.to_string(date.day)
      <> " "
      <> at(english_months, date.month - 1)
      <> " "
      <> int.to_string(date.year)
    },
    placement: floating.placement(),
  )
}

fn at(items: List(String), index: Int) -> String {
  case list.drop(items, index) {
    [item, ..] -> item
    [] -> ""
  }
}

// ——— actions ———————————————————————————————————————————————————————————

/// What a click or key asks the date picker to do.
pub type Action {
  /// Open the popup (the trigger was pressed while closed).
  Open
  /// Move focus to this day: the keyboard. Return `focus_day`.
  Focus(Date)
  /// Show this day's month without moving focus: the month buttons.
  Navigate(Date)
  /// Choose this day.
  Select(Date)
  /// Close the popup and return focus to the trigger: `Escape`, or the
  /// trigger pressed while open.
  Close
  /// The user pressed or moved focus outside the popup: close it and leave
  /// focus where they put it. Give this to `floating.dismiss`.
  Dismiss
}

/// Map a key in the grid to an action. Unhandled keys give `Error(Nil)`.
pub fn action(
  key key: String,
  shift shift: Bool,
  focused focused: Date,
  week_start week_start: WeekStart,
) -> Result(Action, Nil) {
  let column = column_of(focused, week_start)
  case key, shift {
    "ArrowRight", _ -> Ok(Focus(add_days(focused, 1)))
    "ArrowLeft", _ -> Ok(Focus(add_days(focused, -1)))
    "ArrowDown", _ -> Ok(Focus(add_days(focused, 7)))
    "ArrowUp", _ -> Ok(Focus(add_days(focused, -7)))
    "Home", _ -> Ok(Focus(add_days(focused, 0 - column)))
    "End", _ -> Ok(Focus(add_days(focused, 6 - column)))
    "PageUp", False -> Ok(Focus(add_months(focused, -1)))
    "PageDown", False -> Ok(Focus(add_months(focused, 1)))
    "PageUp", True -> Ok(Focus(add_months(focused, -12)))
    "PageDown", True -> Ok(Focus(add_months(focused, 12)))
    "Escape", _ -> Ok(Close)
    _, _ -> Error(Nil)
  }
}

/// The column of `date` in a week that starts on `week_start`: 0–6.
fn column_of(date: Date, week_start: WeekStart) -> Int {
  case week_start {
    Monday -> weekday(date)
    Sunday -> { weekday(date) + 1 } % 7
  }
}

// ——— view ——————————————————————————————————————————————————————————————

/// The DOM id of the button for `date` in the calendar `id`.
pub fn day_id(id: String, date: Date) -> String {
  id <> "-day-" <> to_iso(date)
}

/// Move DOM focus to the button for `date`. Return it with `Open` and
/// `Focus`.
pub fn focus_day(id: String, date: Date) -> Effect(msg) {
  focus.element(day_id(id, date))
}

/// The calendar alone: the month heading, the month buttons, and the grid.
pub fn calendar(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  focused focused: Date,
  selected selected: Option(Date),
  today today: Option(Date),
  on_action on_action: fn(Action) -> msg,
) -> Element(msg) {
  let heading_id = id <> "-heading"
  let first = Date(focused.year, focused.month, 1)
  let offset = column_of(first, props.week_start)
  let length = days_in_month(focused.year, focused.month)
  let cells =
    list.flatten([
      list.repeat(None, offset),
      list.map(int.range(1, length + 1, [], list.prepend) |> list.reverse, Some),
      list.repeat(None, { 7 - { offset + length } % 7 } % 7),
    ])
  let header_names = rotate(props.weekday_names, props.week_start)
  let header_abbreviations =
    rotate(props.weekday_abbreviations, props.week_start)

  html.div(attrs.merge([attribute.class("gamut-calendar")], attrs), [
    html.div([attribute.class("gamut-calendar__header")], [
      month_button(
        props.previous_month_label,
        navigation.chevron_left([]),
        on_action(Navigate(add_months(focused, -1))),
      ),
      html.h2(
        [
          attribute.id(heading_id),
          attribute.class("gamut-calendar__heading"),
          attribute.aria_live("polite"),
        ],
        [
          html.text(
            at(props.month_names, focused.month - 1)
            <> " "
            <> int.to_string(focused.year),
          ),
        ],
      ),
      month_button(
        props.next_month_label,
        navigation.chevron_right([]),
        on_action(Navigate(add_months(focused, 1))),
      ),
    ]),
    html.table(
      [
        attribute.role("grid"),
        attribute.aria_labelledby(heading_id),
        attribute.class("gamut-calendar__grid"),
        key_listener(focused, props.week_start, on_action),
      ],
      [
        html.thead([], [
          html.tr(
            [],
            list.zip(header_names, header_abbreviations)
              |> list.map(fn(pair) {
                html.th(
                  [
                    attribute.scope("col"),
                    attribute.attribute("abbr", pair.0),
                  ],
                  [html.text(pair.1)],
                )
              }),
          ),
        ]),
        html.tbody(
          [],
          list.sized_chunk(cells, 7)
            |> list.map(fn(week) {
              html.tr(
                [],
                list.map(week, fn(cell) {
                  case cell {
                    None -> html.td([], [])
                    Some(day) ->
                      day_cell(
                        props,
                        id,
                        Date(focused.year, focused.month, day),
                        focused,
                        selected,
                        today,
                        on_action,
                      )
                  }
                }),
              )
            }),
        ),
      ],
    ),
  ])
}

fn day_cell(
  props: Props,
  id: String,
  date: Date,
  focused: Date,
  selected: Option(Date),
  today: Option(Date),
  on_action: fn(Action) -> msg,
) -> Element(msg) {
  let is_selected = selected == Some(date)
  let current = case today == Some(date) {
    True -> [attribute.aria_current("date")]
    False -> []
  }
  html.td([attribute.aria_selected(is_selected)], [
    html.button(
      [
        attribute.id(day_id(id, date)),
        attribute.type_("button"),
        attribute.class("gamut-calendar__day"),
        attribute.tabindex(case date == focused {
          True -> 0
          False -> -1
        }),
        attribute.aria_label(props.format(date)),
        event.on_click(on_action(Select(date))),
        ..current
      ],
      [html.text(int.to_string(date.day))],
    ),
  ])
}

fn month_button(label: String, glyph: Element(msg), msg: msg) -> Element(msg) {
  html.button(
    [
      attribute.type_("button"),
      attribute.class("gamut-calendar__nav"),
      attribute.aria_label(label),
      event.on_click(msg),
    ],
    [glyph],
  )
}

fn rotate(monday_first: List(String), week_start: WeekStart) -> List(String) {
  case week_start {
    Monday -> monday_first
    Sunday ->
      list.append(list.drop(monday_first, 6), list.take(monday_first, 6))
  }
}

fn key_listener(
  focused: Date,
  week_start: WeekStart,
  on_action: fn(Action) -> msg,
) -> Attribute(msg) {
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    use shift <- decode.field("shiftKey", decode.bool)
    case action(key:, shift:, focused:, week_start:) {
      Ok(action) ->
        decode.success(event.handler(
          dispatch: on_action(action),
          prevent_default: True,
          stop_propagation: True,
        ))
      Error(Nil) ->
        decode.failure(event.handler(on_action(Close), False, False), "a key")
    }
  })
}

/// A button that shows the chosen date and opens the calendar in a
/// non-modal popup. The button gets `{id}-trigger`. Inside a `field` with
/// the same `id`, the field's label names it.
pub fn date_picker(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  focused focused: Date,
  selected selected: Option(Date),
  today today: Option(Date),
  on_action on_action: fn(Action) -> msg,
) -> Element(msg) {
  let label = case selected {
    Some(date) -> html.span([], [html.text(props.format(date))])
    None ->
      html.span([attribute.class("gamut-date-picker__placeholder")], [
        html.text(props.placeholder),
      ])
  }
  let panel = case open {
    False -> []
    True -> [
      html.div(
        [
          attribute.role("dialog"),
          attribute.aria_label(props.dialog_label),
          attribute.class("gamut-date-picker__panel"),
          ..floating.panel(id, props.placement)
        ],
        [
          calendar(
            props: props,
            attrs: [],
            id: id,
            focused: focused,
            selected: selected,
            today: today,
            on_action: on_action,
          ),
        ],
      ),
    ]
  }
  let #(control_attrs, wrapper_attrs) = attrs.split_control(attrs)
  let default_labelledby = case
    attrs.has(control_attrs, "aria-label")
    && !attrs.has(control_attrs, "aria-labelledby")
  {
    True -> []
    False -> [
      // Named by a field label, if any, then by the date it shows.
      attribute.aria_labelledby(id <> "-label " <> id <> "-trigger"),
    ]
  }
  html.div(
    attrs.merge([attribute.id(id), ..floating.anchor(id)], wrapper_attrs),
    [
      html.button(
        attrs.merge(
          [
            attribute.id(id <> "-trigger"),
            attribute.type_("button"),
            attribute.class("gamut-select gamut-date-picker__trigger"),
            attribute.aria_haspopup("dialog"),
            attribute.aria_expanded(open),
            event.on_click(
              on_action(case open {
                True -> Close
                False -> Open
              }),
            ),
            ..default_labelledby
          ],
          control_attrs,
        ),
        [label, time.calendar([attribute.class("gamut-date-picker__icon")])],
      ),
      ..panel
    ],
  )
}
