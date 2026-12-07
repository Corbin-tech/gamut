//// Combobox — a text input that suggests options as you type.
////
//// Implements the WAI-ARIA APG Combobox pattern with list autocomplete
//// and manual selection
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/combobox/examples/combobox-autocomplete-list/>).
//// DOM focus stays in the input; `aria-activedescendant` points at the
//// highlighted suggestion, which carries `aria-selected="true"` as the APG
//// example does. The check mark is reserved for the committed label passed
//// as `selected`.
////
//// You own the query and the filtering: pass the suggestions that match
//// `query` as `options`. On `Choose`, set the query and selection to the
//// chosen label.
////
//// ## Keyboard contract
////
//// - Typing: updates the query (`Typed`) and opens the suggestions; none
////   is highlighted until an arrow key.
//// - `Down Arrow` / `Up Arrow`: open, or highlight the next / previous
////   suggestion, wrapping.
//// - `Enter`: choose the highlighted suggestion. With none highlighted,
////   Enter is left alone, so a form can submit.
//// - `Escape`: close the suggestions; when they are closed, clear the
////   input.
//// - `Tab`: moves on; `dismiss` then closes the suggestions, as it does
////   for a press outside.
////
//// ```gleam
//// CityAction(combobox.Typed(query)) -> #(
////   Model(..model, query: query, selected: None, open: True, active: None),
////   combobox.dismiss("city", CityAction(combobox.Close)),
//// )
//// CityAction(combobox.Open(active)) -> #(
////   Model(..model, open: True, active: active),
////   combobox.dismiss("city", CityAction(combobox.Close)),
//// )
//// CityAction(combobox.Move(index)) -> #(
////   Model(..model, active: Some(index)),
////   combobox.reveal("city", index),
//// )
//// CityAction(combobox.Choose(index)) -> #(
////   Model(..model, query: label_at(index), selected: Some(label_at(index)), open: False, active: None),
////   combobox.release("city"),
//// )
//// CityAction(combobox.Close) -> #(Model(..model, open: False, active: None), combobox.release("city"))
//// CityAction(combobox.Clear) -> #(Model(..model, query: "", selected: None), effect.none())
//// ```

import gamut/internal/attrs
import gamut/internal/focus
import gamut/ui/floating
import gamut/ui/icons/actions
import gamut/ui/icons/navigation
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Typed, defaulted configuration for a combobox. `empty_label` is shown
/// when the query matches nothing; set the strings to translate them.
pub type Props {
  Props(placement: floating.Placement, empty_label: String, placeholder: String)
}

/// Default configuration: suggestions below, "No matches" when empty.
pub fn props() -> Props {
  Props(
    placement: floating.placement(),
    empty_label: "No matches",
    placeholder: "Search…",
  )
}

/// What typing, a click, or a key asks the combobox to do.
pub type Action {
  /// The query changed.
  Typed(query: String)
  /// Open the suggestions, highlighting this one, if any.
  Open(active: Option(Int))
  /// Highlight this suggestion.
  Move(index: Int)
  /// Choose this suggestion.
  Choose(index: Int)
  /// Close the suggestions.
  Close
  /// Clear the query (`Escape` while closed).
  Clear
}

/// Render the combobox. The input gets `id`, the listbox `{id}-listbox`,
/// and suggestion `i` gets `{id}-option-{i}`. `selected` is the committed
/// label, if the combobox is being used as a single-value search-select.
/// Keep labels unique when using it; every matching label is marked.
pub fn combobox(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  active active: Option(Int),
  query query: String,
  selected selected: Option(String),
  options options: List(String),
  on_action on_action: fn(Action) -> msg,
) -> Element(msg) {
  let count = list.length(options)
  let showing = open && query != ""
  let active_attrs = case showing && count > 0, active {
    True, Some(index) if index >= 0 && index < count -> [
      attribute.aria_activedescendant(option_id(id, index)),
    ]
    _, _ -> []
  }
  let input =
    html.input(attrs.merge(
      [
        attribute.id(id),
        attribute.type_("text"),
        attribute.role("combobox"),
        attribute.attribute("aria-autocomplete", "list"),
        attribute.aria_expanded(showing && count > 0),
        attribute.aria_controls(id <> "-listbox"),
        attribute.aria_labelledby(id <> "-label"),
        attribute.autocomplete("off"),
        attribute.class("gamut-input gamut-combobox__input"),
        attribute.placeholder(props.placeholder),
        attribute.value(query),
        event.on_input(fn(value) { on_action(Typed(value)) }),
        // Keys act on what the user can see, not on `open` alone.
        key_listener(showing, active, count, on_action),
        ..active_attrs
      ],
      attrs,
    ))
  let popup = case showing, options {
    False, _ -> []
    True, [] -> [
      html.div(
        [
          attribute.role("status"),
          attribute.class("gamut-combobox__empty"),
          ..floating.panel(id <> "-anchor", props.placement)
        ],
        [html.text(props.empty_label)],
      ),
    ]
    True, _ -> [
      html.div(
        [
          attribute.id(id <> "-listbox"),
          attribute.role("listbox"),
          // Named by the field label, matching the combobox itself.
          attribute.aria_labelledby(id <> "-label"),
          // A scrollable list is a tab stop by default: focus belongs to
          // the input, so Tab must pass over the list.
          attribute.tabindex(-1),
          attribute.class("gamut-select__listbox"),
          // Keep DOM focus in the input when a suggestion is pressed.
          event.advanced(
            "mousedown",
            decode.success(event.handler(
              dispatch: on_action(Open(active)),
              prevent_default: True,
              stop_propagation: False,
            )),
          ),
          ..floating.panel(id <> "-anchor", props.placement)
        ],
        list.index_map(options, fn(label, index) {
          let highlighted = active == Some(index)
          let chosen = selected == Some(label)
          let class = case highlighted, chosen {
            True, True ->
              "gamut-select__option gamut-select__option--active gamut-select__option--selected"
            True, False -> "gamut-select__option gamut-select__option--active"
            False, True -> "gamut-select__option gamut-select__option--selected"
            False, False -> "gamut-select__option"
          }
          let check = case chosen {
            True -> [actions.check([attribute.class("gamut-select__check")])]
            False -> []
          }
          html.div(
            [
              attribute.id(option_id(id, index)),
              attribute.role("option"),
              attribute.aria_selected(highlighted),
              attribute.class(class),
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
  html.div(
    [
      attribute.id(id <> "-anchor"),
      attribute.class("gamut-combobox"),
      ..floating.anchor(id <> "-anchor")
    ],
    [
      input,
      navigation.chevron_down([attribute.class("gamut-combobox__chevron")]),
      ..popup
    ],
  )
}

/// The DOM id of suggestion `index` in the combobox `id`.
pub fn option_id(id: String, index: Int) -> String {
  id <> "-option-" <> int.to_string(index)
}

/// Map a key to an action. Unhandled keys give `Error(Nil)`.
pub fn action(
  key key: String,
  open open: Bool,
  active active: Option(Int),
  count count: Int,
) -> Result(Action, Nil) {
  let last = int.max(count - 1, 0)
  case open, key, active {
    False, "ArrowDown", _ if count > 0 -> Ok(Open(Some(0)))
    False, "ArrowUp", _ if count > 0 -> Ok(Open(Some(last)))
    False, "ArrowDown", _ | False, "ArrowUp", _ -> Ok(Open(None))
    False, "Escape", _ -> Ok(Clear)
    True, "Escape", _ -> Ok(Close)
    // Open on "No matches": there is nothing to move to or choose.
    True, _, _ if count == 0 -> Error(Nil)
    True, "ArrowDown", None -> Ok(Move(0))
    True, "ArrowDown", Some(index) -> Ok(Move(focus.next(index, count)))
    True, "ArrowUp", None -> Ok(Move(last))
    True, "ArrowUp", Some(index) -> Ok(Move(focus.prev(index, count)))
    True, "Enter", Some(index) -> Ok(Choose(index))
    _, _, _ -> Error(Nil)
  }
}

fn key_listener(
  open: Bool,
  active: Option(Int),
  count: Int,
  on_action: fn(Action) -> msg,
) -> Attribute(msg) {
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    case action(key:, open:, active:, count:) {
      Ok(action) ->
        decode.success(event.handler(
          dispatch: on_action(action),
          prevent_default: True,
          stop_propagation: False,
        ))
      Error(Nil) ->
        decode.failure(event.handler(on_action(Close), False, False), "a key")
    }
  })
}

/// Scroll suggestion `index` into view. Return it with `Move`.
pub fn reveal(id: String, index: Int) -> Effect(msg) {
  focus.reveal(option_id(id, index))
}

/// Light dismiss: a pointer press outside the combobox dispatches
/// `on_dismiss`, once.
pub fn dismiss(id: String, on_dismiss: msg) -> Effect(msg) {
  floating.dismiss(id <> "-anchor", on_dismiss)
}

/// Stop watching for an outside press.
pub fn release(id: String) -> Effect(msg) {
  floating.release(id <> "-anchor")
}
