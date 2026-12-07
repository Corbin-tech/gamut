//// Command palette — a modal search box that runs commands, opened with a
//// keyboard shortcut.
////
//// The palette is a modal dialog (the dialog core: focus trap, scroll
//// lock, `aria-modal`) that holds a combobox: an input with
//// `role="combobox"` whose listbox of commands is always shown. It follows
//// the WAI-ARIA APG Combobox pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/combobox/>) inside the
//// Dialog (Modal) pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/>). Groups are
//// listbox `group`s labelled by their heading.
////
//// ## Keyboard contract
////
//// - `Meta+K` / `Ctrl+K` anywhere: open, through [`shortcut`](#shortcut).
//// - Typing filters the commands (you do the filtering).
//// - `Down Arrow` / `Up Arrow`: next / previous command, wrapping.
//// - `Enter`: run the highlighted command.
//// - `Escape`: close, and focus returns to where it was.
////
//// ```gleam
//// // init: command_palette.shortcut("k", PaletteAction(command_palette.Open))
//// PaletteAction(command_palette.Open) -> #(
////   Model(..model, palette_open: True, query: "", active: 0),
////   dialog.trap("palette"),
//// )
//// PaletteAction(command_palette.Typed(query)) -> #(Model(..model, query: query, active: 0), effect.none())
//// PaletteAction(command_palette.Move(index)) -> #(
////   Model(..model, active: index),
////   command_palette.reveal("palette", index),
//// )
//// PaletteAction(command_palette.Choose(index)) -> run(model, index)
//// PaletteAction(command_palette.Close) -> #(Model(..model, palette_open: False), dialog.release("palette"))
//// ```

import gamut/internal/attrs
import gamut/internal/focus
import gamut/ui/dialog
import gamut/ui/icons/navigation
import gamut/ui/kbd
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/option.{None}
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// A command: its label, and an optional hint such as its shortcut.
pub type Command {
  Command(label: String, hint: String)
}

/// A labelled group of commands.
pub type Group {
  Group(label: String, commands: List(Command))
}

/// Typed, defaulted configuration. The strings are props, so that they
/// can be translated.
pub type Props {
  Props(
    id: String,
    label: String,
    placeholder: String,
    empty_label: String,
    keyboard_hints: List(#(String, String)),
  )
}

/// Default configuration. Set `id`: the focus trap targets it.
pub fn props() -> Props {
  Props(
    id: "",
    label: "Command palette",
    placeholder: "Type a command or search…",
    empty_label: "No results",
    keyboard_hints: [
      #("↑↓", "Move"),
      #("Enter", "Run"),
      #("Esc", "Close"),
    ],
  )
}

/// What typing, a click, a key, or the shortcut asks the palette to do.
pub type Action {
  /// Open the palette (the shortcut).
  Open
  /// The query changed.
  Typed(query: String)
  /// Highlight this command.
  Move(index: Int)
  /// Run this command.
  Choose(index: Int)
  /// Close the palette.
  Close
}

/// Render the palette. `active` indexes the commands across all groups,
/// in order. Command `i` gets `{id}-command-{i}`.
pub fn command_palette(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  open open: Bool,
  query query: String,
  active active: Int,
  groups groups: List(Group),
  on_action on_action: fn(Action) -> msg,
) -> Element(msg) {
  let id = props.id
  let groups = list.filter(groups, fn(group) { group.commands != [] })
  let count =
    list.fold(groups, 0, fn(total, group) {
      total + list.length(group.commands)
    })
  let active_attrs = case count > 0 && active >= 0 && active < count {
    True -> [attribute.aria_activedescendant(command_id(id, active))]
    False -> []
  }
  let input =
    html.input([
      attribute.type_("text"),
      attribute.role("combobox"),
      attribute.attribute("aria-autocomplete", "list"),
      // The listbox is only rendered when a command matches.
      attribute.aria_expanded(count > 0),
      attribute.aria_controls(id <> "-listbox"),
      attribute.aria_label(props.label),
      attribute.autocomplete("off"),
      attribute.placeholder(props.placeholder),
      attribute.class("gamut-command-palette__input"),
      attribute.value(query),
      event.on_input(fn(value) { on_action(Typed(value)) }),
      key_listener(active, count, on_action),
      ..active_attrs
    ])
  let input_row =
    html.div([attribute.class("gamut-command-palette__search")], [
      navigation.search([attribute.class("gamut-command-palette__search-icon")]),
      input,
    ])
  let results = case count {
    0 -> [
      html.p(
        [
          attribute.role("status"),
          attribute.class("gamut-command-palette__empty"),
        ],
        [html.text(props.empty_label)],
      ),
    ]
    _ -> [
      html.div(
        [
          attribute.id(id <> "-listbox"),
          attribute.role("listbox"),
          attribute.aria_label(props.label),
          // A scrollable list is a tab stop by default: focus stays in the
          // search input, so Tab must pass over the list.
          attribute.tabindex(-1),
          attribute.class("gamut-command-palette__list"),
          // Keep focus in the input when a command is pressed.
          event.advanced(
            "mousedown",
            decode.success(event.handler(
              dispatch: on_action(Move(active)),
              prevent_default: True,
              stop_propagation: False,
            )),
          ),
        ],
        render_groups(id, groups, active, on_action),
      ),
    ]
  }
  let footer = case props.keyboard_hints {
    [] -> []
    hints -> [
      html.div(
        [attribute.class("gamut-command-palette__footer")],
        list.map(hints, fn(hint) {
          let #(key, label) = hint
          html.span([attribute.class("gamut-command-palette__footer-hint")], [
            kbd.kbd([], [html.text(key)]),
            html.span([], [html.text(label)]),
          ])
        }),
      ),
    ]
  }
  dialog.view(
    props: dialog.Props(
      ..dialog.props(),
      id: id,
      show_close: False,
      on_close: None,
    ),
    attrs: attrs.merge([escape_listener(on_action)], attrs),
    open: open,
    role: dialog.Dialog,
    modifier: "gamut-command-palette",
    title: [html.text(props.label)],
    content: [input_row, ..list.append(results, footer)],
  )
}

fn render_groups(
  id: String,
  groups: List(Group),
  active: Int,
  on_action: fn(Action) -> msg,
) -> List(Element(msg)) {
  let #(_, rendered) =
    list.index_fold(groups, #(0, []), fn(acc, group, group_index) {
      let #(start, out) = acc
      let heading_id = id <> "-group-" <> int.to_string(group_index)
      let options =
        list.index_map(group.commands, fn(command, offset) {
          let index = start + offset
          let hint = case command.hint {
            "" -> []
            hint -> [
              html.span([attribute.class("gamut-command-palette__hint")], [
                html.text(hint),
              ]),
            ]
          }
          html.div(
            [
              attribute.id(command_id(id, index)),
              attribute.role("option"),
              attribute.aria_selected(index == active),
              attribute.class(case index == active {
                True ->
                  "gamut-command-palette__command gamut-command-palette__command--active"
                False -> "gamut-command-palette__command"
              }),
              event.on_click(on_action(Choose(index))),
            ],
            [html.span([], [html.text(command.label)]), ..hint],
          )
        })
      let element =
        html.div(
          [attribute.role("group"), attribute.aria_labelledby(heading_id)],
          [
            html.div(
              [
                attribute.id(heading_id),
                attribute.role("presentation"),
                attribute.class("gamut-command-palette__group"),
              ],
              [html.text(group.label)],
            ),
            ..options
          ],
        )
      #(start + list.length(group.commands), [element, ..out])
    })
  list.reverse(rendered)
}

/// The DOM id of command `index` in the palette `id`.
pub fn command_id(id: String, index: Int) -> String {
  id <> "-command-" <> int.to_string(index)
}

/// Map a key in the input to an action. Unhandled keys give `Error(Nil)`.
pub fn action(
  key key: String,
  active active: Int,
  count count: Int,
) -> Result(Action, Nil) {
  case key, count > 0 {
    "ArrowDown", True -> Ok(Move(focus.next(active, count)))
    "ArrowUp", True -> Ok(Move(focus.prev(active, count)))
    "Enter", True -> Ok(Choose(active))
    _, _ -> Error(Nil)
  }
}

fn key_listener(
  active: Int,
  count: Int,
  on_action: fn(Action) -> msg,
) -> Attribute(msg) {
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    case action(key:, active:, count:) {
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

fn escape_listener(on_action: fn(Action) -> msg) -> Attribute(msg) {
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    case key {
      "Escape" ->
        decode.success(event.handler(
          dispatch: on_action(Close),
          prevent_default: True,
          stop_propagation: False,
        ))
      _ ->
        decode.failure(event.handler(on_action(Close), False, False), "Escape")
    }
  })
}

/// Scroll command `index` into view. Return it with `Move`.
pub fn reveal(id: String, index: Int) -> Effect(msg) {
  focus.reveal(command_id(id, index))
}

/// A global shortcut: `Meta+key` or `Ctrl+key` anywhere in the document
/// dispatches `msg`. Return it once, from `init`. Installing it again for
/// the same key replaces the first listener. A no-op on the server.
pub fn shortcut(key: String, msg: msg) -> Effect(msg) {
  effect.from(fn(dispatch) { listen_shortcut(key, fn() { dispatch(msg) }) })
}

@external(erlang, "gamut_command_palette_ffi", "listen_shortcut")
@external(javascript, "../command_palette.ffi.mjs", "listenShortcut")
fn listen_shortcut(key: String, callback: fn() -> Nil) -> Nil
