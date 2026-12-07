//// Tabs — a tab list where each tab labels and reveals one panel.
////
//// Implements the WAI-ARIA APG Tabs pattern:
//// <https://www.w3.org/WAI/ARIA/apg/patterns/tabs/>
////
//// gamut tabs are controlled: your model owns the selected index, this
//// module renders the correct roles and states (`role="tablist"`,
//// `role="tab"`, `role="tabpanel"`, `aria-selected`, `aria-controls`,
//// `aria-labelledby`, and the roving `tabindex`), and you wire the events.
//// Compose it from three parts: [`tablist`](#tablist) containing
//// [`tab`](#tab) elements, with [`panel`](#panel) elements as siblings
//// after it.
////
//// ## Keyboard contract
////
//// - `Tab` moves focus into the tab list onto the **selected** tab (roving
////   `tabindex`: `0` on the selected tab, `-1` on the rest) and, pressed
////   on a tab, on to the panel — every panel carries `tabindex="0"` so it
////   is reachable, which the pattern asks for when panel content is not
////   itself focusable.
//// - `Right Arrow` (horizontal) / `Down Arrow` (vertical tab list) selects
////   the next tab, wrapping from the last tab to the first. Use
////   [`next_index`](#next_index).
//// - `Left Arrow` (horizontal) / `Up Arrow` (vertical tab list) selects
////   the previous tab, wrapping from the first tab to the last. Use
////   [`prev_index`](#prev_index).
//// - `Home` selects the first tab (index `0`); `End` selects the last
////   tab (index `count - 1`).
//// - With automatic activation, DOM focus follows the selection: return
////   [`focus`](#focus) with the newly selected tab's `id` from your
////   `update` whenever a key changes the selection, and the arrow keys
////   visibly walk focus across the strip, as the APG expects.
//// - `Space` / `Enter` activates the focused tab — only needed for manual
////   activation; the example uses automatic activation (selection follows
////   the arrow keys), which the pattern recommends when panels render
////   without noticeable latency.
//// - In a horizontal tab list, `Up`/`Down` are not captured, so they keep
////   their normal page-scrolling behavior.
////
//// ## Example
////
//// A controlled three-tab widget. Arrow keys move the selection through
//// the helpers, `Home`/`End` jump to the ends, and clicks select directly:
////
//// ```gleam
//// import gamut/ui/tabs
//// import gleam/int
//// import gleam/list
//// import lustre/effect.{type Effect}
//// import lustre/element.{type Element, text}
//// import lustre/element/html
//// import lustre/event
////
//// const tab_count = 3
////
//// pub type Model {
////   Model(selected: Int)
//// }
////
//// pub type Msg {
////   TabClicked(Int)
////   TabKeyed(String)
//// }
////
//// pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
////   case msg {
////     TabClicked(index) -> #(Model(selected: index), effect.none())
////     TabKeyed(key) -> {
////       let selected = case key {
////         "ArrowRight" | "ArrowDown" ->
////           tabs.next_index(model.selected, tab_count)
////         "ArrowLeft" | "ArrowUp" ->
////           tabs.prev_index(model.selected, tab_count)
////         "Home" -> 0
////         "End" -> tab_count - 1
////         _ -> model.selected
////       }
////       // Automatic activation: focus follows the selection.
////       #(
////         Model(selected: selected),
////         tabs.focus("invoice-tab-" <> int.to_string(selected)),
////       )
////     }
////   }
//// }
////
//// pub fn view(model: Model) -> Element(Msg) {
////   let tab_id = fn(index: Int) -> String {
////     "invoice-tab-" <> int.to_string(index)
////   }
////
////   let strip =
////     list.index_map(["Overview", "Line items", "History"], fn(label, index) {
////       tabs.tab(
////         props: tabs.props(),
////         attrs: [event.on_click(TabClicked(index))],
////         id: tab_id(index),
////         controls: "invoice-panel-" <> int.to_string(index),
////         selected: model.selected == index,
////         content: [text(label)],
////       )
////     })
////
////   let panel = fn(index: Int, body: String) -> Element(Msg) {
////     tabs.panel(
////       props: tabs.props(),
////       attrs: [attribute.id("invoice-panel-" <> int.to_string(index))],
////       labelled_by: tab_id(index),
////       active: model.selected == index,
////       content: [text(body)],
////     )
////   }
////
////   html.div([], [
////     tabs.tablist(
////       props: tabs.props(),
////       attrs: [event.on_keydown(TabKeyed)],
////       content: strip,
////     ),
////     panel(0, "One invoice: #0042, due net 30."),
////     panel(1, "Two line items, one booked, one pending."),
////     panel(2, "Paid late once, in 2019. We don't talk about it."),
////   ])
//// }
//// ```
////
//// The roving `tabindex` means `Tab` from outside lands on the selected
//// tab, and `Tab` inside the strip moves on to the panel — the keydown
//// handler deliberately does NOT wrap the listener in
//// `event.prevent_default`, so `Tab` keeps its native behavior. The
//// trade-off: `Home`/`End` may also scroll the page; a future version may
//// prevent default only for the keys the pattern handles.
////
//// Selection changes move DOM focus too, via [`focus`](#focus) — automatic
//// activation without focus-follow leaves keyboard users stranded on a tab
//// that is no longer selected.

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html

/// Which edge of the panels the tab strip runs along. A vertical tab list
/// swaps the arrow keys per the pattern (`Up`/`Down` instead of
/// `Left`/`Right`).
pub type Orientation {
  Horizontal
  Vertical
}

/// Typed, defaulted configuration for a tabs widget. All three part
/// functions take it so a tab list and its tabs and panels cannot drift
/// apart.
pub type Props {
  Props(orientation: Orientation)
}

/// Default tabs configuration: horizontal.
pub fn props() -> Props {
  Props(orientation: Horizontal)
}

/// The tab strip: a `div` with `role="tablist"` and `aria-orientation`.
/// Render your [`tab`](#tab) elements as its content and the
/// [`panel`](#panel) elements as its siblings.
pub fn tablist(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge(
      [
        attribute.class(
          "gamut-tabs__list " <> orientation_class(props.orientation),
        ),
        attribute.attribute("role", "tablist"),
        attribute.attribute(
          "aria-orientation",
          orientation_name(props.orientation),
        ),
      ],
      attrs,
    ),
    content,
  )
}

/// A single tab: a `button` with `role="tab"`, `aria-selected`,
/// `aria-controls`, and the roving `tabindex` — `0` when selected, `-1`
/// otherwise. Its `id` must be the `labelled_by` of the matching
/// [`panel`](#panel), and `controls` must be that panel's `id`.
pub fn tab(
  props _props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  controls controls: String,
  selected selected: Bool,
  content content: List(Element(msg)),
) -> Element(msg) {
  html.button(
    attrs.merge(
      [
        attribute.class("gamut-tabs__tab"),
        attribute.id(id),
        attribute.attribute("role", "tab"),
        attribute.attribute("aria-selected", bool_name(selected)),
        attribute.attribute("aria-controls", controls),
        attribute.tabindex(case selected {
          True -> 0
          False -> -1
        }),
        attribute.attribute("type", "button"),
      ],
      attrs,
    ),
    content,
  )
}

/// A content section: a `div` with `role="tabpanel"`, `aria-labelledby`
/// pointing at its tab's `id`, and `tabindex="0"` so it is reachable with
/// `Tab`. Inactive panels get the HTML `hidden` attribute, which also
/// removes them from the accessibility tree.
pub fn panel(
  props _props: Props,
  attrs attrs: List(Attribute(msg)),
  labelled_by labelled_by: String,
  active active: Bool,
  content content: List(Element(msg)),
) -> Element(msg) {
  let hidden = case active {
    True -> []
    False -> [attribute.hidden(True)]
  }
  html.div(
    attrs.merge(
      [
        attribute.class("gamut-tabs__panel"),
        attribute.attribute("role", "tabpanel"),
        attribute.attribute("aria-labelledby", labelled_by),
        attribute.tabindex(0),
        ..hidden
      ],
      attrs,
    ),
    content,
  )
}

/// Index for `Right Arrow` (horizontal) or `Down Arrow` (vertical):
/// the tab after `selected`, wrapping from the last tab back to the
/// first. `count` is the number of tabs; an empty tab list stays at `0`.
pub fn next_index(selected: Int, count: Int) -> Int {
  case count <= 0 {
    True -> 0
    False -> { selected + 1 } % count
  }
}

/// Index for `Left Arrow` (horizontal) or `Up Arrow` (vertical):
/// the tab before `selected`, wrapping from the first tab back to the
/// last. `count` is the number of tabs; an empty tab list stays at `0`.
pub fn prev_index(selected: Int, count: Int) -> Int {
  case count <= 0 {
    True -> 0
    False -> { selected - 1 + count } % count
  }
}

/// Focus-follow effect for automatic activation: moves DOM focus to the
/// tab with `id`, once the updated DOM is in place (before the browser
/// paints). Return this from your `update` whenever an arrow key, `Home`,
/// or `End` changes the selection, so focus tracks `aria-selected` as the
/// APG's automatic-activation pattern expects. Clicking a tab already
/// focuses it natively, so clicks need no effect.
pub fn focus(id: String) -> Effect(msg) {
  effect.before_paint(fn(_dispatch, _root) { focus_tab(id) })
}

@external(erlang, "gamut_tabs_ffi", "focus_tab")
@external(javascript, "../tabs.ffi.mjs", "focusTab")
fn focus_tab(id: String) -> Nil

fn orientation_class(orientation: Orientation) -> String {
  case orientation {
    Horizontal -> "gamut-tabs__list--horizontal"
    Vertical -> "gamut-tabs__list--vertical"
  }
}

fn orientation_name(orientation: Orientation) -> String {
  case orientation {
    Horizontal -> "horizontal"
    Vertical -> "vertical"
  }
}

fn bool_name(value: Bool) -> String {
  case value {
    True -> "true"
    False -> "false"
  }
}
