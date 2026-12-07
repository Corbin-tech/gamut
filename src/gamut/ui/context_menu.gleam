//// Context menu — a menu of actions for a region, opened with a right
//// click, or from the keyboard with `Shift+F10` or the Menu key.
////
//// The menu is the same `role="menu"` as `dropdown_menu` and follows the
//// WAI-ARIA APG Menu pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/menubar/>) once open. The
//// browser fires one `contextmenu` event for the pointer and for both
//// keys, so the region needs nothing else.
////
//// - The target region is focusable (`tabindex="0"`) and named by
////   `props.label`, so keyboard users can reach it and open the menu.
//// - A right click opens the menu at the pointer. A keyboard open places
////   it below the region.
//// - In the menu, arrows, `Home`, `End`, `Escape`, and `Tab` work as in
////   `dropdown_menu`; wire `dropdown_menu.on_key` actions the same way.
//// - Every function the browser's own context menu offers must also be
////   reachable another way. The custom menu replaces it in this region.
////
//// ```gleam
//// FileMenuOpened(x, y) -> #(
////   Model(..model, file_menu: Some(#(x, y)), file_active: 0),
////   effect.batch([
////     dropdown_menu.focus_item("file", 0),
////     floating.dismiss("file", FileMenuClosed),
////   ]),
//// )
//// ```

import gamut/internal/attrs
import gamut/ui/dropdown_menu
import gamut/ui/floating
import gleam/dynamic/decode
import gleam/float
import gleam/int
import gleam/option.{type Option, None, Some}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Typed, defaulted configuration. `label` names the target region.
pub type Props {
  Props(label: String)
}

/// Default configuration. Set `label`.
pub fn props() -> Props {
  Props(label: "")
}

/// Render the target region and, while `open` holds a position, its menu.
/// `open` is the pointer position in viewport pixels, or `#(0, 0)` for a
/// keyboard open. The region gets `{id}-trigger` and item `i` gets
/// `{id}-item-{i}`, as in `dropdown_menu`.
pub fn context_menu(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Option(#(Int, Int)),
  target target: List(Element(msg)),
  items items: List(dropdown_menu.Entry(msg)),
  on_open on_open: fn(Int, Int) -> msg,
) -> Element(msg) {
  let menu = case open {
    None -> []
    // Keyboard open: no pointer position, so anchor below the region.
    Some(#(0, 0)) -> [
      dropdown_menu.menu(id, items, floating.panel(id, floating.placement())),
    ]
    // The layer covers the viewport, so the stylesheet can keep the menu
    // inside it; the menu is placed at the pointer through the two
    // custom properties.
    Some(#(x, y)) -> [
      html.div([attribute.class("gamut-context-menu__layer")], [
        dropdown_menu.menu(id, items, [
          attribute.class("gamut-floating gamut-context-menu"),
          attribute.style("--gamut-context-menu-x", int.to_string(x) <> "px"),
          attribute.style("--gamut-context-menu-y", int.to_string(y) <> "px"),
        ]),
      ]),
    ]
  }
  html.div(attrs.merge([attribute.id(id), ..floating.anchor(id)], attrs), [
    html.div(
      [
        attribute.id(id <> "-trigger"),
        attribute.class("gamut-context-menu__target"),
        attribute.role("region"),
        attribute.aria_label(props.label),
        attribute.tabindex(0),
        event.advanced("contextmenu", {
          use x <- decode.field("clientX", number())
          use y <- decode.field("clientY", number())
          decode.success(event.handler(
            dispatch: on_open(x, y),
            prevent_default: True,
            stop_propagation: False,
          ))
        }),
      ],
      target,
    ),
    ..menu
  ])
}

// clientX can arrive as an integer or a float, depending on the browser.
fn number() -> decode.Decoder(Int) {
  decode.one_of(decode.int, [decode.map(decode.float, float.round)])
}
