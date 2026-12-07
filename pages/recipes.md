# Recipes

Copy-paste-ready wiring for the components most often wired incorrectly.
The fragments are real Gleam/Lustre shapes taken from the showcase. They
assume your application already defines `Model`, `Msg`, and the small
message constructors named in each fragment; rename those to fit your app.

Shared imports used across the fragments:

```gleam
import gamut/ui/button
import gamut/ui/combobox
import gamut/ui/date_picker
import gamut/ui/dialog
import gamut/ui/dropdown_menu
import gamut/ui/field
import gamut/ui/floating
import gamut/ui/input
import gamut/ui/toast
import gamut/ui/tone
import gleam/dynamic/decode
import gleam/int
import gleam/json
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element, text}
import lustre/element/html
import lustre/event
```

## Form validation

| Do | Don't |
|---|---|
| Validate on blur or submit. | Validate on the first keystroke. |
| Let `field` own `aria-describedby` and `aria-invalid`. | Reimplement those attributes on the control. |
| Put examples in the placeholder, requirements in help. | Use the placeholder as the label. |
| Let an error replace help while it is present. | Announce contradictory help and error text together. |

```gleam
fn email_error(touched: Bool, email: String) -> Option(List(Element(Msg))) {
  case touched && email != "" && !string.contains(email, "@") {
    True -> Some([text("That address has no @.")])
    False -> None
  }
}

fn email_field(model: Model) -> Element(Msg) {
  field.field(
    props: field.props(),
    attrs: [],
    id: "email",
    label: [text("Email")],
    help: [text("We only use it to send the receipt.")],
    error: email_error(model.email_touched, model.email),
    control: fn(attrs) {
      input.input(
        props: input.props(),
        attrs: list.append(attrs, [
          attribute.type_("email"),
          attribute.placeholder("Example: name@studio.com"),
          attribute.property("value", json.string(model.email)),
          event.on_input(EmailChanged),
          event.on_blur(EmailBlurred),
        ]),
      )
    },
  )
}
```

## Select or combobox

| Do | Don't |
|---|---|
| Use `select` for a short, fixed set of mutually exclusive choices. | Use a combobox when typing cannot narrow anything. |
| Use `combobox` when the person types to filter a larger set. | Move DOM focus into the combobox listbox. |
| Keep the committed value separate from the active suggestion. | Treat highlighting an option as choosing it. |
| Handle every `combobox.Action` or `select.Action`. | Only wire click handling and leave keyboard actions stale. |

The combobox recipe: your model owns the query and filtering; the library
owns the input/listbox semantics and focus.

```gleam
fn combobox_field(model: Model) -> Element(Msg) {
  field.field(
    props: field.props(),
    attrs: [],
    id: "city",
    label: [text("Ship from")],
    help: [text("Type part of a city name.")],
    error: None,
    control: fn(attrs) {
      combobox.combobox(
        props: combobox.props(),
        attrs: attrs,
        id: "city",
        open: model.city_open,
        active: model.city_active,
        query: model.city_query,
        selected: model.city_selected,
        options: matching_cities(model.city_query),
        on_action: CityAction,
      )
    },
  )
}

const cities = ["Amsterdam", "Lisbon", "London", "New York", "Porto", "Tokyo"]

fn matching_cities(query: String) -> List(String) {
  let query = string.lowercase(query)
  list.filter(cities, fn(city) {
    string.contains(string.lowercase(city), query)
  })
}

fn at_or(items: List(a), index: Int, default: a) -> a {
  case list.drop(items, index) {
    [item, ..] -> item
    [] -> default
  }
}
```

Handle the actions in `update`:

```gleam
CityAction(combobox.Typed(query)) -> #(
  Model(
    ..model,
    city_query: query,
    city_selected: None,
    city_open: True,
    city_active: None,
  ),
  combobox.dismiss("city", CityAction(combobox.Close)),
)
CityAction(combobox.Open(active)) -> #(
  Model(..model, city_open: True, city_active: active),
  combobox.dismiss("city", CityAction(combobox.Close)),
)
CityAction(combobox.Move(index)) -> #(
  Model(..model, city_active: Some(index)),
  combobox.reveal("city", index),
)
CityAction(combobox.Choose(index)) -> #(
  Model(
    ..model,
    city_query: at_or(matching_cities(model.city_query), index, ""),
    city_selected: Some(at_or(matching_cities(model.city_query), index, "")),
    city_open: False,
    city_active: None,
  ),
  combobox.release("city"),
)
CityAction(combobox.Close) -> #(
  Model(..model, city_open: False, city_active: None),
  combobox.release("city"),
)
CityAction(combobox.Clear) -> #(
  Model(..model, city_query: "", city_selected: None),
  effect.none(),
)
```

## Menus

| Do | Don't |
|---|---|
| Use menu items for actions that affect the current object. | Use a menu as site navigation. |
| Put destructive actions last, after a separator. | Hide destructive actions without a confirming step when irreversible. |
| Return focus after choosing or pressing Escape. | Leave focus on a removed menu item. |
| Use `CloseAndLeave` for Tab. | Trap Tab inside a non-modal menu. |

```gleam
fn menu_button(model: Model) -> Element(Msg) {
  let item = fn(label: String) {
    dropdown_menu.item(attrs: [event.on_click(MenuChose(label))], content: [
      text(label),
    ])
  }
  dropdown_menu.dropdown_menu(
    props: dropdown_menu.props(),
    attrs: [
      dropdown_menu.on_key(
        open: model.menu_open,
        active: model.menu_active,
        labels: ["Rename", "Duplicate", "Archive", "Delete"],
        to_msg: MenuKeyed,
      ),
    ],
    id: "row-actions",
    open: model.menu_open,
    trigger: fn(attrs) {
      button.button(
        props: button.Props(..button.props(), variant: button.Outline),
        attrs: [event.on_click(MenuToggled), ..attrs],
        content: [text("Invoice actions")],
      )
    },
    items: [
      item("Rename"),
      item("Duplicate"),
      item("Archive"),
      dropdown_menu.separator(),
      dropdown_menu.danger_item(
        attrs: [event.on_click(MenuChose("Delete"))],
        content: [text("Delete")],
      ),
    ],
  )
}

fn open_menu(model: Model, index: Int) -> #(Model, Effect(Msg)) {
  #(
    Model(..model, menu_open: True, menu_active: index),
    effect.batch([
      dropdown_menu.focus_item("row-actions", index),
      floating.dismiss("row-actions", MenuDismissed),
    ]),
  )
}
```

Handle the menu actions in `update`:

```gleam
MenuToggled ->
  case model.menu_open {
    True -> #(
      Model(..model, menu_open: False),
      floating.return_focus("row-actions"),
    )
    False -> open_menu(model, 0)
  }
MenuKeyed(dropdown_menu.OpenAt(index)) -> open_menu(model, index)
MenuKeyed(dropdown_menu.MoveTo(index)) -> #(
  Model(..model, menu_active: index),
  dropdown_menu.focus_item("row-actions", index),
)
MenuKeyed(dropdown_menu.Close) -> #(
  Model(..model, menu_open: False),
  floating.return_focus("row-actions"),
)
MenuKeyed(dropdown_menu.CloseAndLeave) -> #(
  Model(..model, menu_open: False),
  floating.release("row-actions"),
)
MenuDismissed -> #(Model(..model, menu_open: False), effect.none())
MenuChose(label) -> #(
  Model(..model, menu_open: False, menu_last: label),
  floating.return_focus("row-actions"),
)
```

## Dialogs and the command palette

| Do | Don't |
|---|---|
| Trap focus when a modal opens and release it when it closes. | Only hide the modal visually. |
| Put the least destructive action first in an alert dialog. | Make the destructive action the initial focus. |
| Use `alert_dialog` for a decision that blocks progress. | Use a modal for ordinary passive information. |
| Let nested modals form a stack. | Release a lower modal while one above it is open. |

The dialog module's focus trap needs a real close message. This helper
turns only Escape into that message:

```gleam
fn on_escape(close: Msg) -> Attribute(Msg) {
  event.on("keydown", {
    use key <- decode.field("key", decode.string)
    case key {
      "Escape" -> decode.success(close)
      _ -> decode.failure(close, "Escape")
    }
  })
}

fn dialog_view(model: Model) -> Element(Msg) {
  dialog.dialog(
    props: dialog.Props(
      ..dialog.props(),
      id: "draft",
      on_close: Some(DialogClosed),
    ),
    attrs: [on_escape(DialogClosed)],
    open: model.dialog_open,
    title: [text("Discard draft?")],
    content: [
      html.p([], [text("Discarding cannot be undone.")]),
      html.div([attribute.class("dialog-actions")], [
        button.button(
          props: button.Props(variant: button.Outline, size: button.Md),
          attrs: [event.on_click(DialogClosed)],
          content: [text("Keep editing")],
        ),
        button.button(
          props: button.Props(..button.props(), variant: button.Danger),
          attrs: [event.on_click(DialogClosed)],
          content: [text("Discard")],
        ),
      ]),
    ],
  )
}
```

Pair every open with `dialog.trap` and every close with `dialog.release`
using the same id:

```gleam
DialogOpened -> #(
  Model(..model, dialog_open: True),
  dialog.trap("draft"),
)
DialogClosed -> #(
  Model(..model, dialog_open: False),
  dialog.release("draft"),
)
```

A command palette uses the same contract because it is a modal dialog:
`dialog.trap("palette")` on open and `dialog.release("palette")` on close,
including the close path after a command runs.

## Date picker

| Do | Don't |
|---|---|
| Wrap it in `field` so the trigger is labelled. | Label only the calendar grid. |
| Keep one day button as the grid tab stop. | Make every day a separate tab stop. |
| Return focus on Enter/Escape. | Pull focus back when the user clicked outside. |
| Localize month, weekday, and navigation strings through props. | Hard-code a second copy of the calendar strings. |

```gleam
fn due_date_field(model: Model) -> Element(Msg) {
  field.field(
    props: field.props(),
    attrs: [],
    id: "due",
    label: [text("Due date")],
    help: [text("Arrow keys move by day; Page Up and Down by month.")],
    error: None,
    control: fn(attrs) {
      date_picker.date_picker(
        props: date_picker.props(),
        attrs: [floating.on_escape(DueAction(date_picker.Close)), ..attrs],
        id: "due",
        open: model.due_open,
        focused: model.due_focused,
        selected: model.due,
        today: Some(model.today),
        on_action: DueAction,
      )
    },
  )
}
```

```gleam
DueAction(date_picker.Open) -> {
  let focused = option.unwrap(model.due, model.today)
  #(
    Model(..model, due_open: True, due_focused: focused),
    effect.batch([
      date_picker.focus_day("due", focused),
      floating.dismiss("due", DueAction(date_picker.Dismiss)),
    ]),
  )
}
DueAction(date_picker.Focus(date)) -> #(
  Model(..model, due_focused: date),
  date_picker.focus_day("due", date),
)
DueAction(date_picker.Navigate(date)) -> #(
  Model(..model, due_focused: date),
  effect.none(),
)
DueAction(date_picker.Select(date)) -> #(
  Model(..model, due: Some(date), due_open: False),
  floating.return_focus("due"),
)
DueAction(date_picker.Close) -> #(
  Model(..model, due_open: False),
  floating.return_focus("due"),
)
// A press or focus outside: leave focus where the user put it.
DueAction(date_picker.Dismiss) -> #(
  Model(..model, due_open: False),
  effect.none(),
)
```

## Toasts

| Do | Don't |
|---|---|
| Keep danger toasts until dismissed. | Auto-hide an error before it can be read. |
| Collapse repeats into a count. | Stack duplicate notifications. |
| Render the region even when empty. | Create the live region only when the first toast appears. |
| Use the toast's dismiss button for removal. | Make the whole notification a large invisible click target. |

```gleam
pub type ToastEntry {
  ToastEntry(id: Int, tone: tone.Tone, message: String, count: Int)
}

fn toast_region(model: Model) -> Element(Msg) {
  toast.region(
    props: toast.region_props(),
    attrs: [],
    content: list.map(model.toasts, fn(entry) {
      let message = case entry.count {
        1 -> entry.message
        count -> entry.message <> " (" <> int.to_string(count) <> ")"
      }
      toast.toast(
        props: toast.Props(..toast.props(), tone: entry.tone),
        attrs: [],
        title: [text(message)],
        description: [],
        on_dismiss: Some(ToastDismissed(entry.id)),
      )
    }),
  )
}
```

The timing rule is small: danger is persistent; everything else gets a
timer. Repeats update the existing entry instead of prepending a copy:

```gleam
ToastShown(t, message) -> {
  let timer_for = fn(id) {
    case t {
      tone.Danger -> effect.none()
      _ -> toast.dismiss_after(6000, ToastDismissed(id))
    }
  }
  case
    list.find(model.toasts, fn(entry) {
      entry.tone == t && entry.message == message
    })
  {
    Ok(existing) -> {
      // A fresh id invalidates the previous timer, so the repeat also
      // restarts the time the reader has to read it.
      let id = model.next_toast
      let updated = ToastEntry(..existing, id: id, count: existing.count + 1)
      #(
        Model(
          ..model,
          toasts: [
            updated,
            ..list.filter(model.toasts, fn(entry) { entry.id != existing.id })
          ],
          next_toast: id + 1,
        ),
        timer_for(id),
      )
    }
    Error(Nil) -> {
      let id = model.next_toast
      #(
        Model(
          ..model,
          toasts: [
            ToastEntry(id: id, tone: t, message: message, count: 1),
            ..model.toasts
          ],
          next_toast: id + 1,
        ),
        timer_for(id),
      )
    }
  }
}
ToastDismissed(id) -> #(
  Model(
    ..model,
    toasts: list.filter(model.toasts, fn(entry) { entry.id != id }),
  ),
  effect.none(),
)
```

## Before shipping a screen

- Tab through the whole flow once; no focus should disappear when a panel
  closes.
- Repeat the flow with only a keyboard: open, use, cancel, and confirm.
- Turn on reduced motion and confirm state changes remain immediate and
  understandable.
- Cause one error and confirm it is announced, visible, and persistent
  long enough to read.
- Compare the behavior with the matching component page and the contract
  in [Accessibility](accessibility.html).
