//// Select — pick one option from a list that opens below a button-like
//// control.
////
//// Implements the WAI-ARIA APG Select-Only Combobox pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/combobox/examples/combobox-select-only/>).
//// DOM focus stays on the combobox; `aria-activedescendant` points at the
//// highlighted option, and the selected option carries
//// `aria-selected="true"`.
////
//// ## Keyboard contract
////
//// Closed:
//// - `Down Arrow`, `Up Arrow`, `Enter`, `Space`: open on the selected
////   option (or the first).
//// - `Home` / `End`: open on the first / last option.
////
//// Open:
//// - `Down Arrow` / `Up Arrow`: next / previous option. No wrap.
//// - `Home` / `End`: first / last option.
//// - `Enter` / `Space`: choose the highlighted option and close.
//// - `Tab`: choose the highlighted option, close, and let focus move on.
//// - `Escape`: close without choosing.
////
//// Typing, open or closed: move to the next option that starts with the
//// typed characters, opening the list. Characters typed within half a
//// second match as one string.
////
//// ## Wiring it up
////
//// Every click and key arrives as one [`Action`](#Action) through
//// `on_action`, so `update` has one branch per action:
////
//// ```gleam
//// // model: size_open: Bool, size_active: Int, size: Option(Int)
//// SizeAction(select.Open(index)) -> #(
////   Model(..model, size_open: True, size_active: index),
////   effect.batch([
////     select.reveal("size", index),
////     select.dismiss("size", SizeAction(select.Close)),
////   ]),
//// )
//// SizeAction(select.Move(index)) -> #(
////   Model(..model, size_active: index),
////   select.reveal("size", index),
//// )
//// SizeAction(select.Choose(index)) -> #(
////   Model(..model, size_open: False, size: Some(index)),
////   select.release("size"),
//// )
//// SizeAction(select.Close) -> #(
////   Model(..model, size_open: False),
////   select.release("size"),
//// )
//// ```
////
//// Name the control: inside a `field`, the field's label names it (the
//// combobox points `aria-labelledby` at `{id}-label`); elsewhere, pass
//// `attribute.aria_label(…)` in `attrs`.

import gamut/internal/attrs
import gamut/internal/focus
import gamut/internal/typeahead
import gamut/ui/floating
import gamut/ui/icons/actions
import gamut/ui/icons/navigation
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Control size, matching the input heights.
pub type Size {
  Sm
  Md
  Lg
}

/// Typed, defaulted configuration for a select.
pub type Props {
  Props(size: Size, placement: floating.Placement, placeholder: String)
}

/// Default configuration: medium, opening below, placeholder "Select…".
pub fn props() -> Props {
  Props(size: Md, placement: floating.placement(), placeholder: "Select…")
}

/// What a click or key asks the select to do.
pub type Action {
  /// Open the listbox with this option highlighted.
  Open(active: Int)
  /// Highlight this option.
  Move(active: Int)
  /// Choose this option and close.
  Choose(index: Int)
  /// Close without choosing.
  Close
}

/// Render a select. `options` are the visible labels; your model maps an
/// index back to a value. The combobox gets `id`, the listbox
/// `{id}-listbox`, and option `i` gets `{id}-option-{i}`.
pub fn select(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  active active: Int,
  selected selected: Option(Int),
  options options: List(String),
  on_action on_action: fn(Action) -> msg,
) -> Element(msg) {
  let count = list.length(options)
  let value = case selected {
    Some(index) ->
      case list.drop(options, index) {
        [label, ..] ->
          html.span([attribute.class("gamut-select__value")], [
            html.text(label),
          ])
        [] -> placeholder(props)
      }
    None -> placeholder(props)
  }
  // With no options there is no option element to point at.
  let active_attrs = case open && count > 0 && active >= 0 && active < count {
    True -> [attribute.aria_activedescendant(option_id(id, active))]
    False -> []
  }
  let combobox =
    html.div(
      attrs.merge(
        [
          attribute.id(id),
          attribute.role("combobox"),
          attribute.tabindex(0),
          attribute.aria_haspopup("listbox"),
          attribute.aria_expanded(open),
          attribute.aria_controls(id <> "-listbox"),
          attribute.aria_labelledby(id <> "-label"),
          attribute.class("gamut-select " <> size_class(props.size)),
          event.on_click(
            on_action(case open {
              True -> Close
              False -> Open(option.unwrap(selected, 0))
            }),
          ),
          key_listener(open, active, selected, options, on_action),
          ..active_attrs
        ],
        attrs,
      ),
      [
        value,
        navigation.chevron_down([attribute.class("gamut-select__chevron")]),
      ],
    )
  let listbox = case open {
    False -> []
    True -> [
      html.div(
        [
          attribute.id(id <> "-listbox"),
          attribute.role("listbox"),
          // Named by the field label, like the combobox itself.
          attribute.aria_labelledby(id <> "-label"),
          // A scrollable list is a tab stop by default: focus stays on the
          // combobox, so Tab must pass over the list.
          attribute.tabindex(-1),
          attribute.class("gamut-select__listbox"),
          // Keep DOM focus on the combobox when an option is pressed.
          event.advanced(
            "mousedown",
            decode.success(event.handler(
              dispatch: on_action(Move(active)),
              prevent_default: True,
              stop_propagation: False,
            )),
          ),
          ..floating.panel(id <> "-anchor", props.placement)
        ],
        list.index_map(options, fn(label, index) {
          let chosen = selected == Some(index)
          let check = case chosen {
            True -> [actions.check([attribute.class("gamut-select__check")])]
            False -> []
          }
          html.div(
            [
              attribute.id(option_id(id, index)),
              attribute.role("option"),
              attribute.aria_selected(chosen),
              attribute.class(case index == active {
                True -> "gamut-select__option gamut-select__option--active"
                False -> "gamut-select__option"
              }),
              event.on_click(on_action(Choose(index))),
            ],
            [
              html.span([attribute.class("gamut-select__option-label")], [
                html.text(label),
              ]),
              ..check
            ],
          )
        }),
      ),
    ]
  }
  html.div([attribute.id(id <> "-anchor"), ..floating.anchor(id <> "-anchor")], [
    combobox,
    ..listbox
  ])
}

fn placeholder(props: Props) -> Element(msg) {
  html.span([attribute.class("gamut-select__placeholder")], [
    html.text(props.placeholder),
  ])
}

/// The DOM id of option `index` in the select `id`.
pub fn option_id(id: String, index: Int) -> String {
  id <> "-option-" <> int.to_string(index)
}

/// Map a key to an action. Unhandled keys give `Error(Nil)`.
pub fn action(
  key key: String,
  open open: Bool,
  active active: Int,
  selected selected: Option(Int),
  count count: Int,
) -> Result(Action, Nil) {
  let last = int.max(count - 1, 0)
  case open, key {
    False, _ if count == 0 -> Error(Nil)
    False, "ArrowDown" | False, "ArrowUp" | False, "Enter" | False, " " ->
      Ok(Open(option.unwrap(selected, 0)))
    False, "Home" -> Ok(Open(0))
    False, "End" -> Ok(Open(last))
    False, _ -> Error(Nil)
    True, "Escape" -> Ok(Close)
    True, "Tab" if count == 0 -> Ok(Close)
    True, _ if count == 0 -> Error(Nil)
    True, "ArrowDown" -> Ok(Move(int.min(active + 1, last)))
    True, "ArrowUp" -> Ok(Move(int.max(active - 1, 0)))
    True, "Home" -> Ok(Move(0))
    True, "End" -> Ok(Move(last))
    True, "Enter" | True, " " | True, "Tab" -> Ok(Choose(active))
    True, _ -> Error(Nil)
  }
}

fn key_listener(
  open: Bool,
  active: Int,
  selected: Option(Int),
  options: List(String),
  on_action: fn(Action) -> msg,
) -> Attribute(msg) {
  let count = list.length(options)
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    use ctrl <- decode.field("ctrlKey", decode.bool)
    use alt <- decode.field("altKey", decode.bool)
    use meta <- decode.field("metaKey", decode.bool)
    let keyed = case action(key:, open:, active:, selected:, count:) {
      // Typing moves to the option that starts with it, opening the list.
      Error(Nil) -> {
        let from = case open {
          True -> active
          False -> option.unwrap(selected, -1)
        }
        typeahead.on_key(
          key:,
          modified: ctrl || alt || meta,
          labels: options,
          active: from,
        )
        |> result.map(fn(index) {
          case open {
            True -> Move(index)
            False -> Open(index)
          }
        })
      }
      Ok(_) as keyed -> {
        typeahead.reset()
        keyed
      }
    }
    case keyed {
      Ok(action) ->
        decode.success(event.handler(
          dispatch: on_action(action),
          // Tab keeps its native move.
          prevent_default: key != "Tab",
          stop_propagation: False,
        ))
      Error(Nil) ->
        decode.failure(event.handler(on_action(Close), False, False), "a key")
    }
  })
}

/// Scroll option `index` into view inside the listbox. Return it with
/// `Open` and `Move`, since focus does not move to the option.
pub fn reveal(id: String, index: Int) -> Effect(msg) {
  focus.reveal(option_id(id, index))
}

/// Light dismiss: a pointer press outside the select (the control and its
/// listbox) dispatches `on_dismiss`, once. Return it with `Open`.
pub fn dismiss(id: String, on_dismiss: msg) -> Effect(msg) {
  floating.dismiss(id <> "-anchor", on_dismiss)
}

/// Stop watching for an outside press. Return it with `Choose` and
/// `Close`.
pub fn release(id: String) -> Effect(msg) {
  floating.release(id <> "-anchor")
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-select--sm"
    Md -> "gamut-select--md"
    Lg -> "gamut-select--lg"
  }
}
