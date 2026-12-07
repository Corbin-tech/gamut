//// Dropdown menu — a button that opens a menu of actions.
////
//// Implements the WAI-ARIA APG Menu Button pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/menu-button/>) with an
//// action menu (<https://www.w3.org/WAI/ARIA/apg/patterns/menubar/>).
////
//// ## Keyboard contract
////
//// On the trigger:
//// - `Enter`, `Space`, `Down Arrow`: open and focus the first item.
//// - `Up Arrow`: open and focus the last item.
////
//// In the menu:
//// - `Down Arrow` / `Up Arrow`: next / previous item, wrapping.
//// - `Home` / `End`: first / last item.
//// - `Enter` / `Space`: activate the item. Items are buttons, so this is
////   their native click.
//// - `Escape`: close and return focus to the trigger.
//// - `Tab`: close, and let focus move on.
////
//// [`on_key`](#on_key) does all of this for you: it turns each key into an
//// [`Action`](#Action), and it prevents the default only for the keys it
//// handles, so arrows do not scroll the page.
////
//// ## Wiring it up
////
//// ```gleam
//// // model: menu_open: Bool, menu_active: Int
//// MenuKeyed(action) ->
////   case action {
////     dropdown_menu.OpenAt(index) | dropdown_menu.MoveTo(index) -> #(
////       Model(..model, menu_open: True, menu_active: index),
////       effect.batch([
////         dropdown_menu.focus_item("file-menu", index),
////         floating.dismiss("file-menu", MenuDismissed),
////       ]),
////     )
////     dropdown_menu.Close -> #(
////       Model(..model, menu_open: False),
////       dropdown_menu.return_focus("file-menu"),
////     )
////     dropdown_menu.CloseAndLeave -> #(
////       Model(..model, menu_open: False),
////       floating.release("file-menu"),
////     )
////   }
////
//// // view
//// dropdown_menu.dropdown_menu(
////   props: dropdown_menu.props(),
////   attrs: [dropdown_menu.on_key(model.menu_open, model.menu_active, 3, MenuKeyed)],
////   id: "file-menu",
////   open: model.menu_open,
////   trigger: fn(attrs) {
////     button.button(props: button.props(), attrs: [event.on_click(MenuToggled), ..attrs], content: [html.text("File")])
////   },
////   items: [
////     dropdown_menu.item(attrs: [event.on_click(Renamed)], content: [html.text("Rename")]),
////     dropdown_menu.separator(),
////     dropdown_menu.item(attrs: [event.on_click(Deleted)], content: [html.text("Delete")]),
////   ],
//// )
//// ```
////
//// Separators are not items: `count` and the indexes count items only.

import gamut/internal/attrs
import gamut/internal/focus
import gamut/ui/floating
import gleam/dynamic/decode
import gleam/int
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Typed, defaulted configuration for a dropdown menu.
pub type Props {
  Props(placement: floating.Placement)
}

/// Default configuration: below the trigger, start-aligned.
pub fn props() -> Props {
  Props(placement: floating.placement())
}

/// One entry in the menu: an item or a separator.
pub opaque type Entry(msg) {
  Item(attrs: List(Attribute(msg)), content: List(Element(msg)))
  Separator
}

/// What a key press asks the menu to do.
pub type Action {
  /// Open the menu with this item focused.
  OpenAt(index: Int)
  /// Move focus to this item.
  MoveTo(index: Int)
  /// Close and return focus to the trigger (`Escape`).
  Close
  /// Close and let focus move on (`Tab`).
  CloseAndLeave
}

/// A menu item: a `button` with `role="menuitem"`. Wire activation with
/// `event.on_click` in `attrs`.
pub fn item(
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Entry(msg) {
  Item(attrs, content)
}

/// A visual and semantic divider between groups of items.
pub fn separator() -> Entry(msg) {
  Separator
}

/// Render the menu button and, while `open`, its menu. The trigger gets
/// `{id}-trigger`, the menu `{id}-menu`, and item `i` gets
/// `{id}-item-{i}`.
pub fn dropdown_menu(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  trigger trigger: fn(List(Attribute(msg))) -> Element(msg),
  items items: List(Entry(msg)),
) -> Element(msg) {
  let trigger_attrs = [
    attribute.id(id <> "-trigger"),
    attribute.aria_haspopup("menu"),
    attribute.aria_expanded(open),
    attribute.aria_controls(id <> "-menu"),
  ]
  let menu = case open {
    False -> []
    True -> [
      html.div(
        [
          attribute.id(id <> "-menu"),
          attribute.role("menu"),
          attribute.aria_labelledby(id <> "-trigger"),
          attribute.class("gamut-menu"),
          ..floating.panel(id, props.placement)
        ],
        render_entries(id, items),
      ),
    ]
  }
  html.div(attrs.merge([attribute.id(id), ..floating.anchor(id)], attrs), [
    trigger(trigger_attrs),
    ..menu
  ])
}

fn render_entries(id: String, entries: List(Entry(msg))) -> List(Element(msg)) {
  let #(_, rendered) =
    list.fold(entries, #(0, []), fn(acc, entry) {
      let #(index, out) = acc
      case entry {
        Separator -> #(index, [
          html.div(
            [
              attribute.role("separator"),
              attribute.class("gamut-menu__separator"),
            ],
            [],
          ),
          ..out
        ])
        Item(attrs: item_attrs, content: content) -> #(index + 1, [
          html.button(
            attrs.merge(
              [
                attribute.id(item_id(id, index)),
                attribute.role("menuitem"),
                attribute.tabindex(-1),
                attribute.type_("button"),
                attribute.class("gamut-menu__item"),
              ],
              item_attrs,
            ),
            content,
          ),
          ..out
        ])
      }
    })
  list.reverse(rendered)
}

/// The DOM id of item `index` in the menu `id`.
pub fn item_id(id: String, index: Int) -> String {
  id <> "-item-" <> int.to_string(index)
}

/// Map a key to an action, given whether the menu is `open`, which item
/// is `active`, and how many items there are. Unhandled keys give
/// `Error(Nil)`.
pub fn action(
  key key: String,
  open open: Bool,
  active active: Int,
  count count: Int,
) -> Result(Action, Nil) {
  case open, key {
    False, "Enter" | False, " " | False, "ArrowDown" -> Ok(OpenAt(0))
    False, "ArrowUp" -> Ok(OpenAt(int.max(count - 1, 0)))
    False, _ -> Error(Nil)
    True, "ArrowDown" -> Ok(MoveTo(focus.next(active, count)))
    True, "ArrowUp" -> Ok(MoveTo(focus.prev(active, count)))
    True, "Home" -> Ok(MoveTo(0))
    True, "End" -> Ok(MoveTo(int.max(count - 1, 0)))
    True, "Escape" -> Ok(Close)
    True, "Tab" -> Ok(CloseAndLeave)
    True, _ -> Error(Nil)
  }
}

/// A keydown listener for the whole menu button: put it in the
/// dropdown's `attrs`. It dispatches `to_msg(action)` for the keys the
/// pattern handles and prevents their default, except `Tab`.
pub fn on_key(
  open open: Bool,
  active active: Int,
  count count: Int,
  to_msg to_msg: fn(Action) -> msg,
) -> Attribute(msg) {
  event.advanced("keydown", {
    use key <- decode.field("key", decode.string)
    case action(key: key, open: open, active: active, count: count) {
      Ok(action) ->
        decode.success(event.handler(
          dispatch: to_msg(action),
          prevent_default: action != CloseAndLeave,
          stop_propagation: False,
        ))
      Error(Nil) ->
        decode.failure(event.handler(to_msg(Close), False, False), "a menu key")
    }
  })
}

/// Move DOM focus to item `index` of the menu `id`.
pub fn focus_item(id: String, index: Int) -> Effect(msg) {
  focus.element(item_id(id, index))
}

/// Close-by-keyboard effect: stop the outside-press watcher and move focus
/// back to the trigger.
pub fn return_focus(id: String) -> Effect(msg) {
  effect.batch([floating.release(id), focus.element(id <> "-trigger")])
}
