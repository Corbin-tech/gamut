//// gamut showcase — every component, token, and icon on one page.
////
//// One lustre application. Theming follows the library's contract: it
//// lives on `<html>`, so the model keeps the mode and brand and the
//// toggles dispatch `theme.set` / `theme.set_brand` effects from `update`.
//// Each section exercises one area of the system with its documented
//// wiring recipe: tabs follow the tabs module's keyboard contract, the
//// accordion keeps its open set in the model, dialogs trap and release
//// focus from `update`.
////
//// Run it with:
////
//// ```sh
//// ./dev.sh
//// gleam run -m lustre/dev start
//// ```

import gamut
import gamut/brand as brand_preset
import gamut/theme
import gamut/tokens
import gamut/ui/accordion
import gamut/ui/alert
import gamut/ui/alert_dialog
import gamut/ui/avatar
import gamut/ui/badge
import gamut/ui/breadcrumb
import gamut/ui/button
import gamut/ui/card
import gamut/ui/checkbox
import gamut/ui/collapsible
import gamut/ui/combobox
import gamut/ui/command_palette
import gamut/ui/context_menu
import gamut/ui/date_picker
import gamut/ui/dialog
import gamut/ui/dropdown_menu
import gamut/ui/field
import gamut/ui/floating
import gamut/ui/hover_card
import gamut/ui/icons/actions
import gamut/ui/icons/catalog
import gamut/ui/icons/navigation
import gamut/ui/icons/status
import gamut/ui/input
import gamut/ui/kbd
import gamut/ui/label
import gamut/ui/navigation_menu
import gamut/ui/pagination
import gamut/ui/popover
import gamut/ui/progress
import gamut/ui/radio
import gamut/ui/resizable
import gamut/ui/scroll_area
import gamut/ui/select
import gamut/ui/separator
import gamut/ui/sheet
import gamut/ui/sidebar
import gamut/ui/skeleton
import gamut/ui/slider
import gamut/ui/spinner
import gamut/ui/switch
import gamut/ui/table
import gamut/ui/tabs
import gamut/ui/textarea
import gamut/ui/toast
import gamut/ui/toggle
import gamut/ui/toggle_group
import gamut/ui/tone
import gamut/ui/tooltip
import gleam/dynamic/decode
import gleam/int
import gleam/json
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/set.{type Set}
import gleam/string
import lustre
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element, text}
import lustre/element/html
import lustre/element/keyed
import lustre/event
import showcase/reference.{type Entry}

// ——— constants ——————————————————————————————————————————————————————————

const families = ["gray", "accent", "success", "warning", "danger", "info"]

const tab_count = 3

/// 1 through 12, the color-scale steps.
fn steps_1_to_12() -> List(Int) {
  list.reverse(int.range(1, 13, [], list.prepend))
}

// ——— model ——————————————————————————————————————————————————————————————

/// Which brand preset is active. `Default` maps to the library's empty
/// brand string, which clears `data-brand` and keeps the base accent scale.
pub type Brand {
  Default
  Tidewater
  Flare
  /// A preset generated live from the customizer's hue.
  Custom
}

/// Which page is showing. Component pages live at `#/components/<module>`;
/// any other hash, such as a section anchor, shows the overview.
pub type Route {
  Overview(anchor: String)
  ComponentIndex
  ComponentPage(slug: String)
}

/// The tokens a component page read from the component stylesheet.
pub type PageTokens {
  TokensLoading
  TokensLoaded(defined: List(String), read: List(String))
}

pub type Model {
  Model(
    mode: theme.Mode,
    brand: Brand,
    route: Route,
    active_section: String,
    hue: Int,
    radius_px: Int,
    page_tokens: PageTokens,
    // forms
    email: String,
    notes: String,
    receipt: Bool,
    shipping: String,
    autoplay: Bool,
    chart_options: Set(String),
    // disclosures
    tab: Int,
    open_items: Set(Int),
    release_notes_open: Bool,
    shortcuts_open: Bool,
    tooltip_dismissed: Bool,
    reviewer_dismissed: Bool,
    // dialogs
    dialog_open: Bool,
    alert_open: Bool,
    sheet_open: Bool,
    // feedback
    progress: Int,
    // overlays
    popover_open: Bool,
    menu_open: Bool,
    menu_active: Int,
    menu_last: String,
    size_open: Bool,
    size_active: Int,
    size: Option(Int),
    toasts: List(#(Int, tone.Tone, String)),
    next_toast: Int,
    volume: Int,
    sort: table.Sort,
    page: Int,
    bold: Bool,
    italic: Bool,
    // power patterns
    city_query: String,
    city_open: Bool,
    city_active: Option(Int),
    palette_open: Bool,
    palette_query: String,
    palette_active: Int,
    today: date_picker.Date,
    due_open: Bool,
    due_focused: date_picker.Date,
    due: Option(date_picker.Date),
    nav_open: Option(String),
    file_menu: Option(#(Int, Int)),
    file_active: Int,
    file_last: String,
    split: Int,
    sidebar_open: Bool,
  )
}

pub type Msg {
  RouteChanged(String)
  SectionSeen(String)
  Navigate(String)
  HueChanged(String)
  RadiusChanged(String)
  CustomReset
  CodeCopied(String)
  TokensRead(defined: String, read: String)
  SetMode(theme.Mode)
  SetBrand(Brand)
  EmailChanged(String)
  NotesChanged(String)
  ReceiptChanged(Bool)
  ShippingSelected(String)
  AutoplayChanged(Bool)
  ChartOptionToggled(String)
  TabClicked(Int)
  TabKeyed(String)
  AccordionToggled(Int)
  ReleaseNotesToggled
  ShortcutsToggled
  DialogOpened
  DialogClosed
  AlertDialogOpened
  AlertDialogClosed
  KeyDeleted
  SheetOpened
  SheetClosed
  ProgressStepped(Int)
  TooltipKeyed(String)
  TooltipShown
  ReviewerEscaped
  ReviewerLeft
  PopoverToggled
  PopoverDismissed
  PopoverEscaped
  MenuToggled
  MenuKeyed(dropdown_menu.Action)
  MenuDismissed
  MenuChose(String)
  SizeAction(select.Action)
  ToastShown(tone.Tone, String)
  ToastDismissed(Int)
  VolumeChanged(String)
  SortToggled
  BoldToggled
  ItalicToggled
  CityAction(combobox.Action)
  PaletteAction(command_palette.Action)
  DueAction(date_picker.Action)
  NavToggled(String)
  NavEscaped
  NavDismissed
  FileMenuOpened(Int, Int)
  FileMenuKeyed(dropdown_menu.Action)
  FileMenuDismissed
  FileMenuChose(String)
  SplitAction(resizable.Action)
  SidebarToggled
}

// ——— app ——————————————————————————————————————————————————————————————————

pub fn main() -> Nil {
  let assert Ok(_) =
    lustre.application(init, update, view)
    |> lustre.start(onto: "#app", with: Nil)
  Nil
}

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let route = parse_route(current_hash())
  // The head script already re-applied the remembered mode and brand
  // before the first paint (theme.restore_script); start the model there.
  let mode = option.unwrap(theme.saved_mode(), theme.Light)
  let brand = case theme.saved_brand() {
    "tidewater" -> Tidewater
    "flare" -> Flare
    _ -> Default
  }
  // Theming lives on <html> (the library's contract), so the initial mode
  // and brand are applied to the document root alongside the model.
  #(
    Model(
      mode: mode,
      brand: brand,
      route: route,
      active_section: "tokens",
      hue: 285,
      radius_px: 8,
      page_tokens: TokensLoading,
      email: "",
      notes: "Leave at the front desk if I'm out.",
      receipt: True,
      shipping: "standard",
      autoplay: False,
      chart_options: set.from_list(["grid"]),
      tab: 0,
      open_items: set.from_list([0]),
      release_notes_open: False,
      shortcuts_open: False,
      tooltip_dismissed: False,
      reviewer_dismissed: False,
      dialog_open: False,
      alert_open: False,
      sheet_open: False,
      progress: 40,
      popover_open: False,
      menu_open: False,
      menu_active: 0,
      menu_last: "",
      size_open: False,
      size_active: 0,
      size: None,
      toasts: [],
      next_toast: 0,
      volume: 60,
      sort: table.Ascending,
      page: page_from_hash(current_hash()),
      bold: True,
      italic: False,
      city_query: "",
      city_open: False,
      city_active: None,
      palette_open: False,
      palette_query: "",
      palette_active: 0,
      today: today(),
      due_open: False,
      due_focused: today(),
      due: None,
      nav_open: None,
      file_menu: None,
      file_active: 0,
      file_last: "",
      split: 35,
      sidebar_open: True,
    ),
    effect.batch([
      theme.set(mode),
      theme.set_brand(brand_name(brand)),
      effect.from(fn(dispatch) {
        on_hash_change(fn(hash) { dispatch(RouteChanged(hash)) })
      }),
      route_effect(route),
      command_palette.shortcut("k", PaletteAction(command_palette.Open)),
    ]),
  )
}

// ——— routing ———————————————————————————————————————————————————————————

fn parse_route(hash: String) -> Route {
  case hash {
    "#/components" | "#/components/" -> ComponentIndex
    "#/components/" <> slug -> ComponentPage(slug)
    "#overlays-page-" <> _ -> Overview("overlays")
    "#" <> anchor -> Overview(anchor)
    _ -> Overview("")
  }
}

/// After a route renders: a page moves focus to its heading and reads its
/// tokens; the overview scrolls to its anchor, if any.
fn route_effect(route: Route) -> Effect(Msg) {
  case route {
    // Before paint: the new view never shows a frame at the old scroll
    // position, which read as a flash.
    Overview(anchor) ->
      effect.before_paint(fn(dispatch, _) {
        scroll_to_anchor(anchor)
        observe_sections(fn(id) { dispatch(SectionSeen(id)) })
      })
    ComponentIndex -> effect.before_paint(fn(_, _) { focus_page_heading() })
    ComponentPage(slug) ->
      effect.batch([
        effect.before_paint(fn(_, _) { focus_page_heading() }),
        case reference.find(slug) {
          Ok(entry) ->
            effect.from(fn(dispatch) {
              fetch_tokens(entry.css, fn(defined, read) {
                dispatch(TokensRead(defined, read))
              })
            })
          Error(Nil) -> effect.none()
        },
      ])
  }
}

fn lines(text: String) -> List(String) {
  string.split(text, "\n") |> list.filter(fn(line) { line != "" })
}

@external(javascript, "./showcase/route.ffi.mjs", "currentHash")
fn current_hash() -> String

@external(javascript, "./showcase/route.ffi.mjs", "onHashChange")
fn on_hash_change(callback: fn(String) -> Nil) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "focusPageHeading")
fn focus_page_heading() -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "scrollToAnchor")
fn scroll_to_anchor(anchor: String) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "setHash")
fn set_hash(hash: String) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "copyText")
fn copy_text(text: String) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "observeSections")
fn observe_sections(callback: fn(String) -> Nil) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "fetchTokens")
fn fetch_tokens(css: String, callback: fn(String, String) -> Nil) -> Nil

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    RouteChanged(hash) -> {
      let route = parse_route(hash)
      // An anchor inside the overview: the browser has already jumped
      // there and the scroll spy is running. Doing either again flashes.
      let fx = case model.route, route {
        Overview(_), Overview(_) -> effect.none()
        _, _ -> route_effect(route)
      }
      #(
        Model(
          ..model,
          route: route,
          page_tokens: TokensLoading,
          page: page_from_hash(hash),
        ),
        fx,
      )
    }
    SectionSeen(id) -> #(Model(..model, active_section: id), effect.none())
    // Set the URL; the hashchange listener then routes, as for a link.
    Navigate(hash) -> #(model, effect.from(fn(_) { set_hash(hash) }))

    // The customizer: gamut/brand builds a preset for the hue in the
    // browser, and gamut/tokens sets the radius driver.
    HueChanged(value) -> {
      let hue = result_or(int.parse(value), model.hue)
      let fx = case model.brand {
        Custom -> effect.none()
        _ -> theme.set_brand("custom")
      }
      #(Model(..model, hue: hue, brand: Custom), fx)
    }
    RadiusChanged(value) -> #(
      Model(..model, radius_px: result_or(int.parse(value), model.radius_px)),
      effect.none(),
    )
    CustomReset -> #(
      Model(..model, hue: 285, radius_px: 8, brand: Default),
      theme.set_brand(""),
    )
    CodeCopied(code) -> #(
      model,
      effect.from(fn(dispatch) {
        copy_text(code)
        dispatch(ToastShown(tone.Success, "Copied to the clipboard."))
      }),
    )
    TokensRead(defined, read) -> #(
      Model(..model, page_tokens: TokensLoaded(lines(defined), lines(read))),
      effect.none(),
    )

    // The toggles return the library's document-root effects: data-theme
    // and data-brand land on <html>, where every scope resolves.
    SetMode(mode) -> #(Model(..model, mode: mode), theme.set(mode))
    SetBrand(brand) -> #(
      Model(..model, brand: brand),
      theme.set_brand(brand_name(brand)),
    )

    EmailChanged(email) -> #(Model(..model, email: email), effect.none())
    NotesChanged(notes) -> #(Model(..model, notes: notes), effect.none())
    ReceiptChanged(receipt) -> #(
      Model(..model, receipt: receipt),
      effect.none(),
    )
    ShippingSelected(shipping) -> #(
      Model(..model, shipping: shipping),
      effect.none(),
    )
    AutoplayChanged(autoplay) -> #(
      Model(..model, autoplay: autoplay),
      effect.none(),
    )
    ChartOptionToggled(opt) -> {
      let chart_options = case set.contains(model.chart_options, opt) {
        True -> set.delete(model.chart_options, opt)
        False -> set.insert(model.chart_options, opt)
      }
      #(Model(..model, chart_options: chart_options), effect.none())
    }

    // The tabs module's keyboard recipe: arrows wrap, Home/End jump to the
    // ends. Selection follows the key (automatic activation), and
    // tabs.focus moves DOM focus to the newly selected tab.
    TabClicked(index) -> #(Model(..model, tab: index), effect.none())
    TabKeyed(key) -> {
      let tab = case key {
        "ArrowRight" | "ArrowDown" -> tabs.next_index(model.tab, tab_count)
        "ArrowLeft" | "ArrowUp" -> tabs.prev_index(model.tab, tab_count)
        "Home" -> 0
        "End" -> tab_count - 1
        _ -> model.tab
      }
      let fx = case tab == model.tab {
        True -> effect.none()
        False -> tabs.focus("deploy-tab-" <> int.to_string(tab))
      }
      #(Model(..model, tab: tab), fx)
    }

    AccordionToggled(index) -> {
      let open_items = case set.contains(model.open_items, index) {
        True -> set.delete(model.open_items, index)
        False -> set.insert(model.open_items, index)
      }
      #(Model(..model, open_items: open_items), effect.none())
    }
    ReleaseNotesToggled -> #(
      Model(..model, release_notes_open: !model.release_notes_open),
      effect.none(),
    )
    ShortcutsToggled -> #(
      Model(..model, shortcuts_open: !model.shortcuts_open),
      effect.none(),
    )

    // The dialog recipe: trap on every open path, release on every close one.
    DialogOpened -> #(Model(..model, dialog_open: True), dialog.trap("draft"))
    DialogClosed -> #(
      Model(..model, dialog_open: False),
      dialog.release("draft"),
    )
    AlertDialogOpened -> #(
      Model(..model, alert_open: True),
      dialog.trap("delete-key"),
    )
    AlertDialogClosed -> #(
      Model(..model, alert_open: False),
      dialog.release("delete-key"),
    )
    KeyDeleted -> #(
      Model(..model, alert_open: False),
      dialog.release("delete-key"),
    )
    SheetOpened -> #(Model(..model, sheet_open: True), dialog.trap("filters"))
    SheetClosed -> #(
      Model(..model, sheet_open: False),
      dialog.release("filters"),
    )

    ProgressStepped(delta) -> #(
      Model(..model, progress: int.clamp(model.progress + delta, 0, 100)),
      effect.none(),
    )

    // APG: Escape dismisses the tooltip. The trigger stays mounted.
    TooltipKeyed("Escape") -> #(
      Model(..model, tooltip_dismissed: True),
      effect.none(),
    )
    TooltipKeyed(_) -> #(model, effect.none())
    // Re-arm the tooltip once the pointer or focus leaves the trigger.
    TooltipShown -> #(Model(..model, tooltip_dismissed: False), effect.none())

    // The hover card: the same recipe.
    ReviewerEscaped -> #(
      Model(..model, reviewer_dismissed: True),
      effect.none(),
    )
    ReviewerLeft -> #(Model(..model, reviewer_dismissed: False), effect.none())

    // The popover recipe: outside presses dismiss it where it is; Escape
    // closes it and returns focus to the trigger.
    PopoverToggled ->
      case model.popover_open {
        True -> #(
          Model(..model, popover_open: False),
          floating.release("share"),
        )
        False -> #(
          Model(..model, popover_open: True),
          floating.dismiss("share", PopoverDismissed),
        )
      }
    PopoverDismissed -> #(Model(..model, popover_open: False), effect.none())
    PopoverEscaped -> #(
      Model(..model, popover_open: False),
      floating.return_focus("share"),
    )

    // The dropdown menu recipe: every key arrives as an Action.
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

    // The select recipe: one branch per Action.
    SizeAction(select.Open(index)) -> #(
      Model(..model, size_open: True, size_active: index),
      effect.batch([
        select.reveal("plan", index),
        select.dismiss("plan", SizeAction(select.Close)),
      ]),
    )
    SizeAction(select.Move(index)) -> #(
      Model(..model, size_active: index),
      select.reveal("plan", index),
    )
    SizeAction(select.Choose(index)) -> #(
      Model(..model, size_open: False, size: Some(index)),
      select.release("plan"),
    )
    SizeAction(select.Close) -> #(
      Model(..model, size_open: False),
      select.release("plan"),
    )

    // Errors stay until dismissed; everything else leaves after 6 seconds.
    ToastShown(t, message) -> {
      let id = model.next_toast
      let timer = case t {
        tone.Danger -> effect.none()
        _ -> toast.dismiss_after(6000, ToastDismissed(id))
      }
      #(
        Model(
          ..model,
          toasts: [#(id, t, message), ..model.toasts],
          next_toast: id + 1,
        ),
        timer,
      )
    }
    ToastDismissed(id) -> #(
      Model(
        ..model,
        toasts: list.filter(model.toasts, fn(entry) { entry.0 != id }),
      ),
      effect.none(),
    )

    VolumeChanged(value) -> #(
      Model(..model, volume: result_or(int.parse(value), model.volume)),
      effect.none(),
    )
    SortToggled -> #(
      Model(..model, sort: case model.sort {
        table.Ascending -> table.Descending
        _ -> table.Ascending
      }),
      effect.none(),
    )
    BoldToggled -> #(Model(..model, bold: !model.bold), effect.none())
    ItalicToggled -> #(Model(..model, italic: !model.italic), effect.none())

    // The combobox recipe: you own the query and the filtering.
    CityAction(combobox.Typed(query)) -> #(
      Model(..model, city_query: query, city_open: True, city_active: None),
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
      Model(..model, city_query: ""),
      effect.none(),
    )

    // The command palette recipe: trap on open, release on close.
    PaletteAction(command_palette.Open) -> #(
      Model(..model, palette_open: True, palette_query: "", palette_active: 0),
      dialog.trap("palette"),
    )
    PaletteAction(command_palette.Typed(query)) -> #(
      Model(..model, palette_query: query, palette_active: 0),
      effect.none(),
    )
    PaletteAction(command_palette.Move(index)) -> #(
      Model(..model, palette_active: index),
      command_palette.reveal("palette", index),
    )
    PaletteAction(command_palette.Choose(index)) -> {
      let closed = Model(..model, palette_open: False)
      case list.drop(palette_commands(model.palette_query), index) {
        [#(_, _, msg), ..] -> {
          let #(next, fx) = update(closed, msg)
          #(next, effect.batch([dialog.release("palette"), fx]))
        }
        [] -> #(closed, dialog.release("palette"))
      }
    }
    PaletteAction(command_palette.Close) -> #(
      Model(..model, palette_open: False),
      dialog.release("palette"),
    )

    // The date picker recipe.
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

    NavToggled(section) ->
      case model.nav_open == Some(section) {
        True -> #(
          Model(..model, nav_open: None),
          floating.release(navigation_menu.section_id("docs-nav", section)),
        )
        False -> #(
          Model(..model, nav_open: Some(section)),
          floating.dismiss(
            navigation_menu.section_id("docs-nav", section),
            NavDismissed,
          ),
        )
      }
    NavEscaped ->
      case model.nav_open {
        Some(section) -> #(
          Model(..model, nav_open: None),
          floating.return_focus(navigation_menu.section_id("docs-nav", section)),
        )
        None -> #(model, effect.none())
      }
    NavDismissed -> #(Model(..model, nav_open: None), effect.none())

    // The context menu reuses the dropdown menu's actions.
    FileMenuOpened(x, y) -> #(
      Model(..model, file_menu: Some(#(x, y)), file_active: 0),
      effect.batch([
        dropdown_menu.focus_item("file", 0),
        floating.dismiss("file", FileMenuDismissed),
      ]),
    )
    FileMenuKeyed(dropdown_menu.MoveTo(index))
    | FileMenuKeyed(dropdown_menu.OpenAt(index)) -> #(
      Model(..model, file_active: index),
      dropdown_menu.focus_item("file", index),
    )
    FileMenuKeyed(dropdown_menu.Close) -> #(
      Model(..model, file_menu: None),
      floating.return_focus("file"),
    )
    FileMenuKeyed(dropdown_menu.CloseAndLeave) -> #(
      Model(..model, file_menu: None),
      floating.release("file"),
    )
    FileMenuDismissed -> #(Model(..model, file_menu: None), effect.none())
    FileMenuChose(label) -> #(
      Model(..model, file_menu: None, file_last: label),
      floating.return_focus("file"),
    )

    SplitAction(resizable.Resize(size)) -> #(
      Model(..model, split: size),
      effect.none(),
    )
    SplitAction(resizable.DragStarted) -> #(
      model,
      resizable.drag("editor", resizable.props(), fn(size) {
        SplitAction(resizable.Resize(size))
      }),
    )
    SidebarToggled -> #(
      Model(..model, sidebar_open: !model.sidebar_open),
      effect.none(),
    )
  }
}

const cities = [
  "Amsterdam", "Athens", "Berlin", "Bern", "Bogotá", "Lagos", "Lisbon",
  "Montréal", "Nairobi", "Osaka", "Oslo", "Porto", "Seoul", "Tbilisi",
]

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

/// The palette's commands, filtered by the query: label, group, message.
fn palette_commands(query: String) -> List(#(String, String, Msg)) {
  let all = [
    #("Go to Tokens", "Navigate", Navigate("#tokens")),
    #("Go to Overlays", "Navigate", Navigate("#overlays")),
    #("Go to Power patterns", "Navigate", Navigate("#power")),
    #("Open component pages", "Navigate", Navigate("#/components")),
    #("Switch to dark mode", "Theme", SetMode(theme.Dark)),
    #("Switch to light mode", "Theme", SetMode(theme.Light)),
    #("Use the Tidewater brand", "Theme", SetBrand(Tidewater)),
    #("Use the default brand", "Theme", SetBrand(Default)),
    #("Use the Flare brand", "Theme", SetBrand(Flare)),
  ]
  // Docs search: every component page is a command, in the last group.
  let pages =
    list.map(reference.all(), fn(entry) {
      #(
        entry.slug <> " — " <> entry.summary,
        "Components",
        Navigate("#/components/" <> entry.slug),
      )
    })
  let all = list.append(all, pages)
  let query = string.lowercase(query)
  list.filter(all, fn(command) {
    string.contains(string.lowercase(command.0), query)
  })
}

@external(javascript, "./showcase/route.ffi.mjs", "today")
fn today_parts() -> #(Int, Int, Int)

fn today() -> date_picker.Date {
  let #(year, month, day) = today_parts()
  date_picker.date(year, month, day)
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

fn result_or(result: Result(a, b), default: a) -> a {
  case result {
    Ok(value) -> value
    Error(_) -> default
  }
}

/// Pagination links in the demo are `#overlays-page-N`: the page lives in
/// the URL, as it would with real routing.
fn page_from_hash(hash: String) -> Int {
  case hash {
    "#overlays-page-" <> n -> result_or(int.parse(n), 1)
    _ -> 1
  }
}

// ——— view ——————————————————————————————————————————————————————————————————

pub fn view(model: Model) -> Element(Msg) {
  // No theme attributes here: the model drives <html> through the
  // theme.set / theme.set_brand effects returned from update.
  html.div([attribute.class("showcase")], [
    header(model),
    // Keyed by route: a new page mounts fresh (and plays its entrance),
    // while anchors inside the overview keep the same tree.
    keyed.div([attribute.class("showcase-route")], [
      #(route_key(model.route), case model.route {
        Overview(_) -> overview(model)
        ComponentIndex -> component_index()
        ComponentPage(slug) -> component_page(model, slug)
      }),
    ]),
    // Dialogs render nothing while closed; the trap/release effects in
    // update assume they mount at the moment of opening.
    dialog_view(model),
    alert_dialog_view(model),
    sheet_view(model),
    toast_region(model),
    palette_view(model),
    custom_styles(model),
  ])
}

/// The customizer's output: a generated brand preset and a radius
/// override, both unlayered, so they win over gamut's layers.
fn custom_styles(model: Model) -> Element(Msg) {
  let preset = case
    model.brand,
    brand_preset.css(name: "custom", hue: model.hue)
  {
    Custom, Ok(css) -> css
    _, _ -> ""
  }
  let radius = case model.radius_px {
    8 -> ""
    px -> tokens.stylesheet(":root", [tokens.set(tokens.radius, tokens.px(px))])
  }
  html.style([], preset <> radius)
}

fn route_key(route: Route) -> String {
  case route {
    Overview(_) -> "overview"
    ComponentIndex -> "index"
    ComponentPage(slug) -> "page-" <> slug
  }
}

fn overview(model: Model) -> Element(Msg) {
  html.main([attribute.class("showcase-main")], [
    tokens_section(model),
    typography_section(),
    buttons_section(),
    forms_section(model),
    data_section(),
    feedback_section(model),
    disclosures_section(model),
    dialogs_section(),
    overlays_section(model),
    power_section(model),
    icons_section(),
  ])
}

fn brand_name(brand: Brand) -> String {
  case brand {
    Default -> ""
    Tidewater -> "tidewater"
    Flare -> "flare"
    Custom -> "custom"
  }
}

// ——— header ————————————————————————————————————————————————————————————

fn header(model: Model) -> Element(Msg) {
  let section = fn(id: String, label: String) {
    nav_link("#" <> id, label, case model.route {
      Overview(_) -> model.active_section == id
      _ -> False
    })
  }
  let divider = fn() {
    html.li([attribute.class("showcase-nav-divider")], [
      separator.separator(
        props: separator.Props(orientation: separator.Vertical),
        attrs: [],
      ),
    ])
  }
  let on_pages = case model.route {
    Overview(_) -> False
    _ -> True
  }
  // The brandmark is the page heading on the overview; a component page
  // has its own h1.
  let brand_wrapper = case on_pages {
    True -> html.div
    False -> html.h1
  }
  html.header([attribute.class("showcase-header")], [
    brand_wrapper([attribute.class("showcase-brand")], [
      html.a([attribute.class("showcase-brandmark"), attribute.href("#")], [
        html.img([
          attribute.src("logo.svg"),
          attribute.alt(""),
          attribute.class("showcase-logo"),
          attribute.width(32),
          attribute.height(32),
        ]),
        html.span([attribute.class("showcase-title")], [text("gamut")]),
        badge.badge(
          props: badge.Props(
            variant: badge.Subtle,
            tone: tone.Primary,
            size: badge.Sm,
          ),
          attrs: [],
          content: [text("v" <> gamut.version)],
        ),
      ]),
    ]),
    html.div([attribute.class("showcase-header-controls")], [
      toggle_group.toggle_group(
        props: toggle_group.props(),
        attrs: [attribute.aria_label("Color mode")],
        content: [
          mode_toggle(model, theme.Light, "Light"),
          mode_toggle(model, theme.Dark, "Dark"),
        ],
      ),
      toggle_group.toggle_group(
        props: toggle_group.props(),
        attrs: [attribute.aria_label("Brand preset")],
        content: [
          brand_toggle(model, Default, "Default"),
          brand_toggle(model, Tidewater, "Tidewater"),
          brand_toggle(model, Flare, "Flare"),
        ],
      ),
      html.a(
        [
          attribute.class("showcase-source"),
          attribute.href("https://github.com/Corbin-tech/gamut-components"),
        ],
        [text("Source"), navigation.external_link([])],
      ),
    ]),
    html.nav(
      [attribute.class("showcase-nav"), attribute.aria_label("Sections")],
      [
        html.ul([attribute.class("showcase-nav-list")], [
          section("tokens", "Tokens"),
          section("typography", "Typography"),
          divider(),
          section("buttons", "Buttons"),
          section("forms", "Forms"),
          section("data", "Data display"),
          section("feedback", "Feedback"),
          section("disclosures", "Disclosures"),
          section("dialogs", "Dialogs"),
          section("overlays", "Overlays"),
          section("power", "Power patterns"),
          divider(),
          section("icons", "Icons"),
          divider(),
          nav_link("#/components", "Component pages", on_pages),
        ]),
      ],
    ),
  ])
}

fn mode_toggle(model: Model, mode: theme.Mode, label: String) -> Element(Msg) {
  toggle_group.toggle(
    props: toggle_group.ToggleProps(size: toggle_group.Sm),
    attrs: [event.on_click(SetMode(mode))],
    pressed: model.mode == mode,
    content: [text(label)],
  )
}

fn brand_toggle(model: Model, brand: Brand, label: String) -> Element(Msg) {
  toggle_group.toggle(
    props: toggle_group.ToggleProps(size: toggle_group.Sm),
    attrs: [event.on_click(SetBrand(brand))],
    pressed: model.brand == brand,
    content: [text(label)],
  )
}

fn nav_link(href: String, label: String, current: Bool) -> Element(Msg) {
  let current_attrs = case current {
    True -> [attribute.aria_current("true")]
    False -> []
  }
  html.li([], [html.a([attribute.href(href), ..current_attrs], [text(label)])])
}

// ——— shared section chrome ————————————————————————————————————————————

fn section(
  id id: String,
  title title: String,
  intro intro: String,
  content content: List(Element(Msg)),
) -> Element(Msg) {
  let pages = list.filter(reference.all(), fn(entry) { entry.group == id })
  let links = case pages {
    [] -> []
    _ -> [
      html.nav(
        [
          attribute.class("component-links"),
          attribute.aria_label(title <> " component pages"),
        ],
        [
          html.span([], [text("Component pages:")]),
          ..list.map(pages, fn(entry) {
            html.a([attribute.href("#/components/" <> entry.slug)], [
              html.code([], [text(entry.slug)]),
            ])
          })
        ],
      ),
    ]
  }
  html.section([attribute.id(id), attribute.class("showcase-section")], [
    html.h2([attribute.class("showcase-section-title")], [text(title)]),
    html.p([attribute.class("showcase-section-intro")], [text(intro)]),
    ..list.append(content, links)
  ])
}

fn demo_block(label: String, content: List(Element(Msg))) -> Element(Msg) {
  html.div([attribute.class("demo-block")], [
    html.p([attribute.class("demo-label")], [text(label)]),
    ..content
  ])
}

// A demo block whose first content is a heading: no label above it — a
// small label above a heading only competes with it, so the heading
// speaks for itself.
// A label, a control, and a help line: the same rhythm as a field, so
// demos side by side in a grid line up row for row.
fn demo_stack(
  label: String,
  control: List(Element(Msg)),
  help: String,
) -> Element(Msg) {
  html.div([attribute.class("demo-stack")], [
    html.p([attribute.class("demo-stack__label")], [text(label)]),
    html.div([attribute.class("demo-stack__control")], control),
    html.p([attribute.class("demo-stack__help")], [text(help)]),
  ])
}

fn demo_block_unlabelled(content: List(Element(Msg))) -> Element(Msg) {
  html.div([attribute.class("demo-block")], content)
}

// ——— 1. tokens ———————————————————————————————————————————————————————————

fn tokens_section(model: Model) -> Element(Msg) {
  section(
    id: "tokens",
    title: "Design tokens",
    intro: "Six color families × 12 steps, shown in both modes side by side; then radius, elevation, and the fluid type and space scales. Swap the mode in the header and every primitive on the page re-resolves.",
    content: [
      demo_block("Customize", [customizer(model)]),
      demo_block("Color scales", [
        html.div([attribute.class("scale-panels")], [
          scale_panel(theme.Light),
          scale_panel(theme.Dark),
        ]),
      ]),
      demo_block("Radius", [radius_row()]),
      demo_block("Elevation", [elevation_row()]),
      demo_block("Fluid type scale", [type_scale()]),
      demo_block("Fluid space scale", [space_scale()]),
    ],
  )
}

fn customizer(model: Model) -> Element(Msg) {
  html.div([attribute.class("customizer")], [
    html.div([attribute.class("demo-stack")], [
      label.label(props: label.props(), attrs: [], for: "custom-hue", content: [
        text("Brand hue: " <> int.to_string(model.hue) <> "°"),
      ]),
      slider.slider(
        props: slider.props(),
        attrs: [
          attribute.id("custom-hue"),
          attribute.attribute(
            "aria-valuetext",
            int.to_string(model.hue) <> " degrees",
          ),
          event.on_input(HueChanged),
        ],
        min: 0,
        max: 359,
        step: 1,
        value: model.hue,
      ),
      html.p([attribute.class("demo-stack__help")], [
        text(
          "gamut/brand generates a full light and dark accent scale in the browser.",
        ),
      ]),
    ]),
    html.div([attribute.class("demo-stack")], [
      label.label(
        props: label.props(),
        attrs: [],
        for: "custom-radius",
        content: [
          text("Radius: " <> int.to_string(model.radius_px) <> "px"),
        ],
      ),
      slider.slider(
        props: slider.props(),
        attrs: [attribute.id("custom-radius"), event.on_input(RadiusChanged)],
        min: 0,
        max: 16,
        step: 1,
        value: model.radius_px,
      ),
      html.p([attribute.class("demo-stack__help")], [
        text("One driver, set with gamut/tokens; every derived radius follows."),
      ]),
    ]),
    html.div([attribute.class("customizer-preview")], [
      button.button(props: button.props(), attrs: [], content: [text("Deploy")]),
      button.button(
        props: button.Props(..button.props(), variant: button.Soft),
        attrs: [],
        content: [text("Preview")],
      ),
      badge.badge(
        props: badge.Props(..badge.props(), tone: tone.Primary),
        attrs: [],
        content: [text("Beta")],
      ),
      button.button(
        props: button.Props(..button.props(), variant: button.Ghost),
        attrs: [event.on_click(CustomReset)],
        content: [actions.minus([]), text("Reset")],
      ),
    ]),
  ])
}

fn scale_panel(mode: theme.Mode) -> Element(Msg) {
  let mode_name = case mode {
    theme.Light -> "Light"
    theme.Dark -> "Dark"
  }
  html.div(
    [
      // Subtree theming, scoped to the demo: primitives re-declare at any
      // scope, so each panel pins its own mode whatever the page is doing.
      // The panel chrome consumes primitives directly for the same reason —
      // semantic chains resolve at :root by design.
      theme.mode(mode),
      attribute.class("scale-panel"),
      attribute.styles([
        #("background", "var(--gamut-gray-1)"),
        #("color", "var(--gamut-gray-12)"),
      ]),
    ],
    [
      html.p([attribute.class("scale-panel-title")], [text(mode_name)]),
      ..list.map(families, family_row)
    ],
  )
}

fn family_row(family: String) -> Element(Msg) {
  html.div([attribute.class("scale-row")], [
    html.span([attribute.class("scale-family")], [text(family)]),
    html.div(
      [attribute.class("scale-grid")],
      list.map(steps_1_to_12(), fn(step) {
        html.div([attribute.class("scale-cell")], [
          html.div(
            [
              attribute.class("scale-swatch"),
              // The showcase is not a component: primitive vars are fair
              // game here.
              attribute.style(
                "background",
                "var(--gamut-" <> family <> "-" <> int.to_string(step) <> ")",
              ),
            ],
            [],
          ),
          html.span([attribute.class("scale-step")], [
            text(int.to_string(step)),
          ]),
        ])
      }),
    ),
  ])
}

fn radius_row() -> Element(Msg) {
  let steps = [
    #("--gamut-radius-sm", "radius-sm"),
    #("--gamut-radius-md", "radius-md"),
    #("--gamut-radius-lg", "radius-lg"),
    #("--gamut-radius-full", "radius-full"),
  ]
  html.div(
    [attribute.class("demo-row")],
    list.map(steps, fn(step) {
      html.div([attribute.class("radius-demo")], [
        html.div(
          [
            attribute.class("radius-shape"),
            attribute.style("border-radius", "var(" <> step.0 <> ")"),
          ],
          [],
        ),
        html.span([attribute.class("token-name")], [text(step.1)]),
      ])
    }),
  )
}

fn elevation_row() -> Element(Msg) {
  let shadows = [
    #("--gamut-shadow-sm", "shadow-sm"),
    #("--gamut-shadow-md", "shadow-md"),
    #("--gamut-shadow-lg", "shadow-lg"),
  ]
  html.div(
    [attribute.class("demo-row")],
    list.map(shadows, fn(shadow) {
      html.div(
        [
          attribute.class("elevation-demo"),
          attribute.style("box-shadow", "var(" <> shadow.0 <> ")"),
        ],
        [
          html.strong([], [text(shadow.1)]),
          html.span([attribute.class("token-name")], [text(shadow.0)]),
        ],
      )
    }),
  )
}

fn type_scale() -> Element(Msg) {
  let steps = [
    #("text-xs", "0.69–0.72rem"),
    #("text-sm", "0.83–0.90rem"),
    #("text-md", "1.00–1.13rem"),
    #("text-lg", "1.20–1.41rem"),
    #("text-xl", "1.44–1.76rem"),
    #("text-2xl", "1.73–2.20rem"),
    #("text-3xl", "2.07–2.75rem"),
    #("text-4xl", "2.49–3.43rem"),
  ]
  html.div(
    [attribute.class("demo-grid")],
    list.map(steps, fn(step) {
      html.div([attribute.class("type-scale-row")], [
        html.span([attribute.class("token-name")], [
          text("--gamut-" <> step.0),
        ]),
        html.span([attribute.class("token-name")], [text(step.1)]),
        html.span(
          [
            attribute.class("type-sample"),
            attribute.style("font-size", "var(--gamut-" <> step.0 <> ")"),
          ],
          [text("Ship the invoice")],
        ),
      ])
    }),
  )
}

fn space_scale() -> Element(Msg) {
  let steps = [
    "space-3xs", "space-2xs", "space-xs", "space-s", "space-m", "space-l",
    "space-xl", "space-2xl", "space-3xl", "space-s-m", "space-m-l", "space-l-xl",
  ]
  html.div(
    [attribute.class("demo-grid")],
    list.map(steps, fn(step) {
      html.div([attribute.class("space-row")], [
        html.span([attribute.class("token-name")], [
          text("--gamut-" <> step),
        ]),
        html.div([attribute.class("space-track")], [
          html.div(
            [
              attribute.class("space-bar"),
              attribute.style("width", "var(--gamut-" <> step <> ")"),
            ],
            [],
          ),
        ]),
      ])
    }),
  )
}

// ——— 2. typography —————————————————————————————————————————————————————

fn typography_section() -> Element(Msg) {
  section(
    id: "typography",
    title: "Typography",
    intro: "The type tokens rendered with the default face — Instrument Sans, a self-hosted variable grotesque (400–700) with the system stack beneath.",
    content: [
      html.div([attribute.class("specimen")], [
        html.h3([attribute.class("specimen-display")], [
          text("Ink on the page, not paint on the wall"),
        ]),
        html.p([attribute.class("specimen-lead")], [
          text(
            "Hierarchy comes from scale and weight. Color stays out of the prose: one accent at a time, carried by components.",
          ),
        ]),
        html.p([], [
          text(
            "Body copy sits at text-md and flows between 16px on a 320px viewport and 18px past 1240px. Every fluid token obeys max ≤ 2.5 × min, so 500% zoom still reaches 200% text.",
          ),
        ]),
        html.p([attribute.class("specimen-muted")], [
          text(
            "Muted text rides --gamut-text-muted, a designed scale step — never an opacity drip of the body color.",
          ),
        ]),
        html.p([attribute.class("specimen-mono")], [
          text(
            "--gamut-font-mono: ui-monospace, \"SF Mono\", \"Cascadia Code\", Menlo, Consolas, monospace",
          ),
        ]),
      ]),
    ],
  )
}

// ——— 3. buttons ————————————————————————————————————————————————————————

fn buttons_section() -> Element(Msg) {
  section(
    id: "buttons",
    title: "Buttons",
    intro: "Four variants × three sizes. The disabled row dims through --gamut-opacity-disabled and leaves the tab order.",
    content: buttons_demo(),
  )
}

fn buttons_demo() -> List(Element(Msg)) {
  [
    size_row(button.Sm, "Small"),
    size_row(button.Md, "Medium"),
    size_row(button.Lg, "Large"),
    demo_block("Disabled", [
      html.div([attribute.class("demo-row")], [
        variant_button(
          button.Md,
          button.Solid,
          [attribute.disabled(True)],
          "Deploy build",
        ),
        variant_button(
          button.Md,
          button.Outline,
          [attribute.disabled(True)],
          "Preview diff",
        ),
        variant_button(
          button.Md,
          button.Soft,
          [attribute.disabled(True)],
          "Request review",
        ),
        variant_button(
          button.Md,
          button.Ghost,
          [attribute.disabled(True)],
          "Not now",
        ),
      ]),
    ]),
  ]
}

fn size_row(size: button.Size, label: String) -> Element(Msg) {
  demo_block(label, [
    html.div([attribute.class("demo-row")], [
      variant_button(size, button.Solid, [], "Deploy build"),
      variant_button(size, button.Outline, [], "Preview diff"),
      variant_button(size, button.Soft, [], "Request review"),
      variant_button(size, button.Ghost, [], "Not now"),
    ]),
  ])
}

fn variant_button(
  size size: button.Size,
  variant variant: button.Variant,
  attrs attrs: List(Attribute(Msg)),
  label label: String,
) -> Element(Msg) {
  button.button(
    props: button.Props(variant: variant, size: size),
    attrs: attrs,
    content: [text(label)],
  )
}

// ——— 4. forms ———————————————————————————————————————————————————————————

fn forms_section(model: Model) -> Element(Msg) {
  section(
    id: "forms",
    title: "Form controls",
    intro: "Field wiring plus the native controls, all controlled by the model. Type in the email and watch the error follow the @ check.",
    content: [
      html.div([attribute.class("demo-grid demo-grid--2")], [
        html.div([attribute.class("demo-grid")], [
          email_field(model),
          notes_field(model),
          kbd_line(),
        ]),
        html.div([attribute.class("demo-grid")], [
          receipt_checkbox(model),
          shipping_group(model),
          autoplay_switch(model),
          chart_options(model),
        ]),
      ]),
    ],
  )
}

fn email_field(model: Model) -> Element(Msg) {
  field.field(
    props: field.props(),
    attrs: [],
    id: "email",
    label: [text("Email")],
    help: [text("We only use it to send the receipt.")],
    error: email_error(model.email),
    control: fn(attrs) {
      input.input(
        props: input.props(),
        attrs: list.append(attrs, [
          attribute.type_("email"),
          attribute.placeholder("name@studio.com"),
          attribute.property("value", json.string(model.email)),
          event.on_input(EmailChanged),
        ]),
      )
    },
  )
}

fn notes_field(model: Model) -> Element(Msg) {
  field.field(
    props: field.props(),
    attrs: [],
    id: "notes",
    label: [text("Delivery notes")],
    help: [text("Printed on the packing slip.")],
    error: None,
    control: fn(attrs) {
      textarea.textarea(
        props: textarea.props(),
        attrs: list.append(attrs, [
          attribute.rows(4),
          attribute.placeholder("Anything the courier should know"),
          event.on_input(NotesChanged),
        ]),
        value: model.notes,
      )
    },
  )
}

fn kbd_line() -> Element(Msg) {
  html.p([attribute.class("kbd-line")], [
    text("Press "),
    kbd.kbd([], [text("⌘")]),
    text(" "),
    kbd.kbd([], [text("K")]),
    text(" to open the palette."),
  ])
}

fn receipt_checkbox(model: Model) -> Element(Msg) {
  checkbox.labeled(
    props: checkbox.props(),
    attrs: [attribute.name("receipt"), event.on_check(ReceiptChanged)],
    checked: model.receipt,
    content: [text("Email me a receipt")],
  )
}

fn shipping_group(model: Model) -> Element(Msg) {
  radio.group(
    props: radio.group_props(),
    attrs: [],
    legend: [text("Shipping speed")],
    content: [
      shipping_radio(model, "standard", "Standard (5–7 days)"),
      shipping_radio(model, "express", "Express (2 days, $12)"),
      shipping_radio(model, "overnight", "Overnight (next morning, $24)"),
    ],
  )
}

fn autoplay_switch(model: Model) -> Element(Msg) {
  switch.labeled(
    props: switch.props(),
    attrs: [attribute.name("autoplay"), event.on_check(AutoplayChanged)],
    checked: model.autoplay,
    content: [text("Autoplay video previews")],
  )
}

fn chart_options(model: Model) -> Element(Msg) {
  demo_block("Chart options (multi-select)", [
    toggle_group.toggle_group(
      props: toggle_group.props(),
      attrs: [attribute.aria_label("Chart options")],
      content: [
        chart_toggle(model, "grid", "Grid lines"),
        chart_toggle(model, "labels", "Data labels"),
        chart_toggle(model, "legend", "Legend"),
      ],
    ),
  ])
}

fn email_error(email: String) -> Option(List(Element(Msg))) {
  case email == "" || string.contains(email, "@") {
    True -> None
    False -> Some([text("That address has no @.")])
  }
}

fn shipping_radio(model: Model, value: String, label: String) -> Element(Msg) {
  radio.labeled(
    props: radio.props(),
    attrs: [
      attribute.name("speed"),
      attribute.value(value),
      event.on_check(fn(_) { ShippingSelected(value) }),
    ],
    checked: model.shipping == value,
    content: [text(label)],
  )
}

fn chart_toggle(model: Model, opt: String, label: String) -> Element(Msg) {
  toggle_group.toggle(
    props: toggle_group.toggle_props(),
    attrs: [event.on_click(ChartOptionToggled(opt))],
    pressed: set.contains(model.chart_options, opt),
    content: [text(label)],
  )
}

// ——— 5. data display ———————————————————————————————————————————————————

fn data_section() -> Element(Msg) {
  section(
    id: "data",
    title: "Data display",
    intro: "Badges across every tone × variant, the compositional card, avatars with the initials fallback, separators, skeletons, and spinners.",
    content: [
      demo_block("Badges", [badge_grid()]),
      demo_block_unlabelled([demo_card()]),
      demo_block("Avatars", [avatar_row()]),
      demo_block("Separators", [separators_demo()]),
      demo_block("Skeleton", [skeleton_demo()]),
      demo_block("Spinner", [spinner_row()]),
    ],
  )
}

fn badge_grid() -> Element(Msg) {
  let tones = [
    #(tone.Neutral, "Draft"),
    #(tone.Primary, "Beta"),
    #(tone.Success, "Passing"),
    #(tone.Warning, "2 warnings"),
    #(tone.Danger, "Failing"),
    #(tone.Info, "New in 0.1"),
  ]
  html.div(
    [attribute.class("demo-row")],
    list.flat_map(tones, fn(tone_and_label) {
      [
        badge_chip(tone_and_label.0, tone_and_label.1, badge.Solid),
        badge_chip(tone_and_label.0, tone_and_label.1, badge.Subtle),
      ]
    }),
  )
}

fn badge_chip(
  t: tone.Tone,
  label: String,
  variant: badge.Variant,
) -> Element(Msg) {
  badge.badge(
    props: badge.Props(variant: variant, tone: t, size: badge.Md),
    attrs: [],
    content: [text(label)],
  )
}

fn demo_card() -> Element(Msg) {
  card.card(attrs: [attribute.class("demo-card")], content: [
    card.card_header(attrs: [], content: [
      html.h3([], [text("Usage this month")]),
      html.p([attribute.class("card-figure")], [text("4,182 of 5,000 renders")]),
    ]),
    card.card_content(attrs: [], content: [
      html.p([], [
        text(
          "Renders are counted per mounted component, not per page load. The counter resets on the first of the month; unused renders do not roll over.",
        ),
      ]),
    ]),
    card.card_footer(attrs: [], content: [
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: [],
        content: [text("View breakdown")],
      ),
      html.span([attribute.class("card-meta")], [
        text("Updated 2 minutes ago"),
      ]),
    ]),
  ])
}

fn avatar_row() -> Element(Msg) {
  html.div([attribute.class("demo-row")], [
    html.div([attribute.class("avatar-demo")], [
      avatar.avatar(
        props: avatar.Props(size: avatar.Lg),
        attrs: [],
        src: "avatar.svg",
        alt: "Ines Duarte",
        name: "Ines Duarte",
      ),
      html.span([attribute.class("avatar-name")], [text("Ines Duarte")]),
    ]),
    html.div([attribute.class("avatar-demo")], [
      avatar.avatar(
        props: avatar.props(),
        attrs: [],
        src: "",
        alt: "",
        name: "Mira Patel",
      ),
      html.span([attribute.class("avatar-name")], [text("Mira Patel")]),
    ]),
    html.div([attribute.class("avatar-demo")], [
      avatar.avatar(
        props: avatar.Props(size: avatar.Sm),
        attrs: [],
        src: "",
        alt: "",
        name: "Jules Okafor",
      ),
      html.span([attribute.class("avatar-name")], [text("Jules Okafor")]),
    ]),
  ])
}

fn separators_demo() -> Element(Msg) {
  html.div([attribute.class("demo-grid")], [
    html.p([], [
      text("The horizontal rule is a real <hr> — the native separator."),
    ]),
    separator.separator(props: separator.props(), attrs: []),
    html.p([], [
      text(
        "The vertical rule is a div with an explicit role; it stretches to the row's cross axis.",
      ),
    ]),
    html.div([attribute.class("separator-row")], [
      html.span([attribute.class("chip")], [text("Draft")]),
      separator.separator(
        props: separator.Props(orientation: separator.Vertical),
        attrs: [],
      ),
      html.span([attribute.class("chip")], [text("Review")]),
      separator.separator(
        props: separator.Props(orientation: separator.Vertical),
        attrs: [],
      ),
      html.span([attribute.class("chip")], [text("Shipped")]),
    ]),
  ])
}

fn skeleton_demo() -> Element(Msg) {
  // The placeholders are decoration; the parent live region carries the
  // announcement, and it exists in the DOM before it changes.
  html.div([attribute.role("status")], [
    html.span([attribute.class("visually-hidden")], [
      text("Loading profile…"),
    ]),
    html.div([attribute.class("skeleton-profile")], [
      skeleton.skeleton(
        props: skeleton.Props(shape: skeleton.Circle),
        attrs: [],
      ),
      html.div([attribute.class("skeleton-lines")], [
        skeleton.skeleton(props: skeleton.props(), attrs: []),
        skeleton.skeleton(props: skeleton.props(), attrs: []),
        skeleton.skeleton(
          props: skeleton.Props(shape: skeleton.Rect),
          attrs: [],
        ),
      ]),
    ]),
  ])
}

fn spinner_row() -> Element(Msg) {
  html.div([attribute.class("demo-row")], [
    spinner_demo(spinner.Sm, "sm"),
    spinner_demo(spinner.Md, "md"),
    spinner_demo(spinner.Lg, "lg"),
  ])
}

fn spinner_demo(size: spinner.Size, label: String) -> Element(Msg) {
  html.span([attribute.role("status"), attribute.class("spinner-demo")], [
    spinner.spinner(props: spinner.Props(size: size), attrs: []),
    html.span([attribute.class("visually-hidden")], [text("Saving…")]),
    text(label),
  ])
}

// ——— 6. feedback ——————————————————————————————————————————————————————

fn feedback_section(model: Model) -> Element(Msg) {
  section(
    id: "feedback",
    title: "Feedback",
    intro: "Alerts across all six tones, the breadcrumb trail, and progress: one bar wired to the model, one indeterminate.",
    content: [
      demo_block("Alerts", [
        html.div([attribute.class("demo-grid demo-grid--cards")], [
          alert_demo(
            tone.Neutral,
            status.bell([]),
            "The icon catalog grew by 40 glyphs this release.",
          ),
          alert_demo(
            tone.Primary,
            status.sparkles([]),
            "Instrument Sans is the default face — swap it through --gamut-font-ui.",
          ),
          alert_demo(
            tone.Success,
            status.check_circle([]),
            "Saved. A receipt is on its way.",
          ),
          alert_demo(
            tone.Warning,
            status.alert_triangle([]),
            "This text/bg pair fails AA below text-sm. Large type only.",
          ),
          alert_demo(
            tone.Danger,
            status.x_circle([]),
            "The deploy failed: three tokens resolved to empty strings.",
          ),
          alert_demo(
            tone.Info,
            status.info_circle([]),
            "Dark mode is a primitive swap, not a second stylesheet.",
          ),
        ]),
      ]),
      demo_block("Breadcrumb", [breadcrumb_demo()]),
      demo_block("Progress", [progress_demo(model)]),
    ],
  )
}

fn alert_demo(
  t: tone.Tone,
  icon: Element(Msg),
  message: String,
) -> Element(Msg) {
  alert.alert(props: alert.Props(tone: t), attrs: [], content: [
    icon,
    text(message),
  ])
}

fn breadcrumb_demo() -> Element(Msg) {
  breadcrumb.breadcrumb(props: breadcrumb.props(), attrs: [], items: [
    breadcrumb.CrumbLink([text("Home")], "#tokens"),
    breadcrumb.CrumbLink([text("Design systems")], "#/components"),
    breadcrumb.CrumbCurrent([text("Showcase")]),
  ])
}

fn progress_demo(model: Model) -> Element(Msg) {
  html.div([attribute.class("demo-grid")], [
    progress.progress(
      props: progress.props(),
      attrs: [attribute.aria_label("Uploading photos")],
      value: model.progress,
      max: 100,
    ),
    html.div([attribute.class("demo-row")], [
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: [
          event.on_click(ProgressStepped(-10)),
          attribute.aria_label("Upload less"),
        ],
        content: [actions.minus([]), text("10%")],
      ),
      html.span([attribute.class("card-meta")], [
        text(int.to_string(model.progress) <> "% of 80 photos"),
      ]),
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: [
          event.on_click(ProgressStepped(10)),
          attribute.aria_label("Upload more"),
        ],
        content: [actions.plus([]), text("10%")],
      ),
    ]),
    progress.progress(
      props: progress.Props(..progress.props(), mode: progress.Indeterminate),
      attrs: [attribute.aria_label("Loading results")],
      value: 0,
      max: 100,
    ),
  ])
}

// ——— 7. disclosures ————————————————————————————————————————————————————

fn disclosures_section(model: Model) -> Element(Msg) {
  section(
    id: "disclosures",
    title: "Disclosures",
    intro: "Tabs with the APG keyboard contract (arrows wrap, Home/End jump), an accordion with the open set in the model, collapsibles, and a tooltip that Escape dismisses.",
    content: [
      demo_block("Tabs", [tabs_demo(model)]),
      demo_block_unlabelled([accordion_demo(model)]),
      demo_block("Collapsible", [collapsibles_demo(model)]),
      demo_block("Tooltip", [tooltip_demo(model)]),
    ],
  )
}

fn tabs_demo(model: Model) -> Element(Msg) {
  let tab_id = fn(index: Int) -> String {
    "deploy-tab-" <> int.to_string(index)
  }
  let strip =
    list.index_map(["Overview", "Logs", "History"], fn(label, index) {
      tabs.tab(
        props: tabs.props(),
        attrs: [event.on_click(TabClicked(index))],
        id: tab_id(index),
        controls: "deploy-panel-" <> int.to_string(index),
        selected: model.tab == index,
        content: [text(label)],
      )
    })
  let panel = fn(index: Int, body: String) -> Element(Msg) {
    tabs.panel(
      props: tabs.props(),
      // The panel has no id argument — it arrives through attrs so each
      // tab's aria-controls resolves to a real element.
      attrs: [attribute.id("deploy-panel-" <> int.to_string(index))],
      labelled_by: tab_id(index),
      active: model.tab == index,
      content: [text(body)],
    )
  }
  html.div([attribute.class("demo-grid")], [
    tabs.tablist(
      props: tabs.props(),
      attrs: [event.on_keydown(TabKeyed)],
      content: strip,
    ),
    panel(
      0,
      "Deploy #128 went out in 42 seconds. Three instances, all healthy.",
    ),
    panel(
      1,
      "No warnings. One notice: the font preload now ships with the CSS, not the HTML.",
    ),
    panel(
      2,
      "Rolled back twice this quarter — both times a missing token, never a bug.",
    ),
  ])
}

fn accordion_demo(model: Model) -> Element(Msg) {
  let item = fn(index: Int, id: String, title: String, body: String) {
    accordion.item(
      props: accordion.props(),
      attrs: [event.on_click(AccordionToggled(index))],
      id: id,
      open: set.contains(model.open_items, index),
      summary: [text(title)],
      content: [html.p([], [text(body)])],
    )
  }
  accordion.accordion(props: accordion.props(), attrs: [], content: [
    item(
      0,
      "faq-semantic",
      "What does a semantic token buy me?",
      "A name for the role, not the color. Buttons read --gamut-primary; you retheme by setting the value, never by editing a component.",
    ),
    item(
      1,
      "faq-brand",
      "Can I ship my own brand?",
      "Yes. Link a preset after gamut.css and set data-brand on any scope — the accent family remaps and the semantics follow.",
    ),
    item(
      2,
      "faq-breaking",
      "What breaks in a major version?",
      "Renaming or removing a token. Values are yours; names are semver'd API. The empty gamut.overrides layer always wins, so every tier keeps an escape hatch.",
    ),
  ])
}

fn collapsibles_demo(model: Model) -> Element(Msg) {
  html.div([attribute.class("demo-grid")], [
    collapsible.collapsible(
      props: collapsible.props(),
      attrs: [event.on_click(ReleaseNotesToggled)],
      id: "release-notes",
      open: model.release_notes_open,
      summary: [text("Release notes")],
      content: [
        html.p([], [
          text(
            "v0.1.0 — first public cut: 25 components, 105 icons, the locked token contract, and this showcase.",
          ),
        ]),
      ],
    ),
    collapsible.collapsible(
      props: collapsible.Props(marker: collapsible.Plus),
      attrs: [event.on_click(ShortcutsToggled)],
      id: "keyboard-shortcuts",
      open: model.shortcuts_open,
      summary: [text("Keyboard shortcuts")],
      content: [
        html.p([attribute.class("kbd-line")], [
          kbd.kbd([], [text("Space")]),
          text(" toggles switches; "),
          kbd.kbd([], [text("←")]),
          kbd.kbd([], [text("→")]),
          text(" walk the tabs above."),
        ]),
      ],
    ),
  ])
}

fn tooltip_demo(model: Model) -> Element(Msg) {
  let trigger =
    button.button(
      props: button.Props(variant: button.Outline, size: button.Sm),
      attrs: [
        attribute.type_("button"),
        attribute.attribute("aria-describedby", "copy-tip"),
        event.on_keydown(TooltipKeyed),
        event.on("blur", decode.success(TooltipShown)),
      ],
      content: [text("Copy invoice number")],
    )
  tooltip.tooltip(
    props: tooltip.Props(
      ..tooltip.props(),
      id: "copy-tip",
      dismissed: model.tooltip_dismissed,
    ),
    // Re-arm on the way out, not the way in: a mouseenter re-arm would
    // undo the dismissal under a cursor that has not moved.
    attrs: [event.on("mouseleave", decode.success(TooltipShown))],
    label: "Copies #0042 to your clipboard",
    content: [trigger],
  )
}

// ——— 8. dialogs ————————————————————————————————————————————————————————

fn dialogs_section() -> Element(Msg) {
  section(
    id: "dialogs",
    title: "Dialogs",
    intro: "All three presets of the dialog family, wired with the module recipe: focus lands inside on open, Tab cycles within the panel, Escape closes, and focus returns to the invoker.",
    content: [
      html.div([attribute.class("demo-row")], [
        open_button(DialogOpened, "Open dialog"),
        open_button(AlertDialogOpened, "Open alert dialog"),
        open_button(SheetOpened, "Open sheet"),
      ]),
    ],
  )
}

fn demo_row(content: List(Element(Msg))) -> Element(Msg) {
  html.div([attribute.class("demo-row")], content)
}

fn open_button(msg: Msg, label: String) -> Element(Msg) {
  button.button(props: button.props(), attrs: [event.on_click(msg)], content: [
    text(label),
  ])
}

// Escape closes; any other key fails the decoder and is silently ignored.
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
      html.p([], [
        text(
          "The last edit was three minutes ago. Discarding cannot be undone.",
        ),
      ]),
      html.div([attribute.class("dialog-actions")], [
        button.button(
          props: button.Props(variant: button.Outline, size: button.Md),
          attrs: [event.on_click(DialogClosed)],
          content: [text("Keep editing")],
        ),
        button.button(
          props: button.props(),
          attrs: [event.on_click(DialogClosed)],
          content: [text("Discard")],
        ),
      ]),
    ],
  )
}

fn alert_dialog_view(model: Model) -> Element(Msg) {
  alert_dialog.alert_dialog(
    props: alert_dialog.Props(..alert_dialog.props(), id: "delete-key"),
    attrs: [on_escape(AlertDialogClosed)],
    open: model.alert_open,
    title: [text("Delete the API key?")],
    content: [
      html.p([], [
        text(
          "Requests signed with staging-key-4 start failing immediately. This cannot be undone.",
        ),
      ]),
      // Least destructive first: the trap lands focus on Cancel.
      html.div([attribute.class("dialog-actions")], [
        button.button(
          props: button.Props(variant: button.Outline, size: button.Md),
          attrs: [event.on_click(AlertDialogClosed)],
          content: [text("Cancel")],
        ),
        button.button(
          props: button.props(),
          attrs: [event.on_click(KeyDeleted)],
          content: [text("Delete key")],
        ),
      ]),
    ],
  )
}

fn sheet_view(model: Model) -> Element(Msg) {
  sheet.sheet(
    props: sheet.Props(
      ..sheet.props(),
      id: "filters",
      on_close: Some(SheetClosed),
    ),
    attrs: [on_escape(SheetClosed)],
    open: model.sheet_open,
    side: sheet.Right,
    title: [text("Filters")],
    content: [
      html.p([], [
        text(
          "Scope the render counter by component, tone, or release. Filters combine with OR inside a group and AND across groups.",
        ),
      ]),
      button.button(
        props: button.props(),
        attrs: [event.on_click(SheetClosed)],
        content: [text("Apply filters")],
      ),
    ],
  )
}

// ——— 9. overlays (v0.2) ————————————————————————————————————————————

fn overlays_section(model: Model) -> Element(Msg) {
  section(
    id: "overlays",
    title: "Overlays",
    intro: "Anchored panels that flip at the viewport edge, a menu and a select with the full APG keyboard contracts, toasts in a live region, and the v0.2 data and form pieces.",
    content: [
      html.div([attribute.class("demo-grid demo-grid--2")], [
        demo_block("Popover", [
          demo_stack(
            "Share this invoice",
            [popover_demo(model)],
            "Escape closes it; a press outside dismisses it.",
          ),
        ]),
        demo_block("Dropdown menu", [
          demo_stack(
            "Row actions",
            [menu_demo(model)],
            "Arrow keys move; Escape returns focus to the button.",
          ),
        ]),
        demo_block("Select", [select_demo(model)]),
        demo_block("Toast", [
          demo_stack(
            "Notifications",
            [toast_demo()],
            "Errors stay until dismissed; the rest leave after 6 seconds.",
          ),
        ]),
        demo_block("Slider", [slider_demo(model)]),
        demo_block("Toggle", [
          demo_stack(
            "Formatting",
            [toggle_demo(model)],
            "Each toggle keeps its own pressed state.",
          ),
        ]),
        demo_block("Label", [label_demo()]),
      ]),
      demo_block("Table", [table_demo(model)]),
      demo_block("Pagination", [pagination_demo(model)]),
    ],
  )
}

fn popover_demo(model: Model) -> Element(Msg) {
  popover.popover(
    props: popover.Props(..popover.props(), label: "Share link"),
    attrs: [floating.on_escape(PopoverEscaped)],
    id: "share",
    open: model.popover_open,
    trigger: fn(attrs) {
      button.button(
        props: button.Props(..button.props(), variant: button.Outline),
        attrs: [event.on_click(PopoverToggled), ..attrs],
        content: [actions.share([]), text("Share")],
      )
    },
    content: [
      html.div([attribute.class("demo-grid")], [
        label.label(props: label.props(), attrs: [], for: "share-url", content: [
          text("Anyone with the link can view"),
        ]),
        input.input(props: input.props(), attrs: [
          attribute.id("share-url"),
          attribute.readonly(True),
          attribute.value("gamut.dev/s/0042"),
        ]),
      ]),
    ],
  )
}

const menu_items = ["Rename", "Duplicate", "Archive"]

fn menu_demo(model: Model) -> Element(Msg) {
  let item = fn(label: String) {
    dropdown_menu.item(attrs: [event.on_click(MenuChose(label))], content: [
      text(label),
    ])
  }
  html.div([attribute.class("demo-row")], [
    dropdown_menu.dropdown_menu(
      props: dropdown_menu.props(),
      attrs: [
        dropdown_menu.on_key(
          open: model.menu_open,
          active: model.menu_active,
          labels: menu_items,
          to_msg: MenuKeyed,
        ),
      ],
      id: "row-actions",
      open: model.menu_open,
      trigger: fn(attrs) {
        button.button(
          props: button.Props(..button.props(), variant: button.Outline),
          attrs: [event.on_click(MenuToggled), ..attrs],
          content: [text("Invoice actions"), actions.more_horizontal([])],
        )
      },
      items: [
        item("Rename"),
        item("Duplicate"),
        dropdown_menu.separator(),
        item("Archive"),
      ],
    ),
    html.span([attribute.class("card-meta"), attribute.role("status")], [
      text(case model.menu_last {
        "" -> "No action yet."
        label -> "Last action: " <> label
      }),
    ]),
  ])
}

const plans = ["Hobby — free", "Studio — $12 / seat", "Agency — $40 / seat"]

fn select_demo(model: Model) -> Element(Msg) {
  field.field(
    props: field.props(),
    attrs: [],
    id: "plan",
    label: [text("Plan")],
    help: [text("Billed monthly. Change it any time.")],
    error: None,
    control: fn(attrs) {
      select.select(
        props: select.props(),
        attrs: attrs,
        id: "plan",
        open: model.size_open,
        active: model.size_active,
        selected: model.size,
        options: plans,
        on_action: SizeAction,
      )
    },
  )
}

fn toast_demo() -> Element(Msg) {
  html.div([attribute.class("demo-row")], [
    button.button(
      props: button.Props(..button.props(), variant: button.Outline),
      attrs: [event.on_click(ToastShown(tone.Success, "Draft saved."))],
      content: [text("Save draft")],
    ),
    button.button(
      props: button.Props(..button.props(), variant: button.Outline),
      attrs: [
        event.on_click(ToastShown(
          tone.Danger,
          "Upload failed: the file is over 25 MB.",
        )),
      ],
      content: [text("Upload a large file")],
    ),
  ])
}

fn toast_region(model: Model) -> Element(Msg) {
  toast.region(
    props: toast.region_props(),
    attrs: [],
    content: list.map(model.toasts, fn(entry) {
      let #(id, t, message) = entry
      toast.toast(
        props: toast.Props(..toast.props(), tone: t),
        attrs: [],
        title: [text(message)],
        description: [],
        on_dismiss: Some(ToastDismissed(id)),
      )
    }),
  )
}

fn slider_demo(model: Model) -> Element(Msg) {
  html.div([attribute.class("demo-stack")], [
    label.label(props: label.props(), attrs: [], for: "volume", content: [
      text("Preview volume: " <> int.to_string(model.volume) <> "%"),
    ]),
    slider.slider(
      props: slider.props(),
      attrs: [attribute.id("volume"), event.on_input(VolumeChanged)],
      min: 0,
      max: 100,
      step: 5,
      value: model.volume,
    ),
    html.p([attribute.class("demo-stack__help")], [
      text("Arrow keys step by 5%; Home and End jump to the ends."),
    ]),
  ])
}

fn toggle_demo(model: Model) -> Element(Msg) {
  html.div(
    [
      attribute.class("demo-row"),
      attribute.role("toolbar"),
      attribute.aria_label("Text formatting"),
    ],
    [
      toggle.toggle(
        props: toggle.Props(..toggle.props(), variant: toggle.Ghost),
        attrs: [event.on_click(BoldToggled)],
        pressed: model.bold,
        content: [html.strong([], [text("Bold")])],
      ),
      toggle.toggle(
        props: toggle.Props(..toggle.props(), variant: toggle.Ghost),
        attrs: [event.on_click(ItalicToggled)],
        pressed: model.italic,
        content: [html.em([], [text("Italic")])],
      ),
    ],
  )
}

fn label_demo() -> Element(Msg) {
  html.div([attribute.class("demo-stack")], [
    label.label(
      props: label.Props(..label.props(), required: True),
      attrs: [],
      for: "project-name",
      content: [text("Project name")],
    ),
    input.input(props: input.props(), attrs: [
      attribute.id("project-name"),
      attribute.required(True),
      attribute.placeholder("Spring catalog"),
    ]),
    html.p([attribute.class("demo-stack__help")], [
      text("Screen readers announce “required”, not the asterisk."),
    ]),
  ])
}

const invoices = [
  #("#0039", "Harbor & Pine", "1,200.00"),
  #("#0040", "Mira Patel Studio", "480.00"),
  #("#0041", "Okafor Print", "2,915.50"),
  #("#0042", "Northwind Books", "75.00"),
]

fn table_demo(model: Model) -> Element(Msg) {
  let rows = case model.sort {
    table.Descending -> list.reverse(invoices)
    _ -> invoices
  }
  table.table(
    props: table.props(),
    attrs: [],
    id: "invoices",
    caption: [text("Invoices, March")],
    head: [
      table.row([], [
        table.sort_header(
          attrs: [],
          sort: model.sort,
          on_sort: SortToggled,
          content: [text("Number")],
        ),
        table.header([], [text("Client")]),
        table.header([attribute.class("gamut-table__number")], [
          text("Amount"),
        ]),
      ]),
    ],
    body: list.map(rows, fn(row) {
      let #(number, client, amount) = row
      table.row([], [
        table.row_header([], [text(number)]),
        table.cell([], [text(client)]),
        table.number_cell([], [text("$" <> amount)]),
      ])
    }),
  )
}

fn pagination_demo(model: Model) -> Element(Msg) {
  html.div([attribute.class("demo-grid")], [
    pagination.pagination(
      props: pagination.props(),
      attrs: [],
      current: model.page,
      total: 24,
      href: fn(page) { "#overlays-page-" <> int.to_string(page) },
    ),
    html.p([attribute.class("card-meta")], [
      text("Showing page " <> int.to_string(model.page) <> " of 24."),
    ]),
  ])
}

// ——— 10. power patterns (v0.3) ——————————————————————————————————————

fn power_section(model: Model) -> Element(Msg) {
  section(
    id: "power",
    title: "Power patterns",
    intro: "Search-as-you-type, a command palette on ⌘K / Ctrl+K, a keyboard-first calendar, disclosure navigation, a context menu, previews on hover, and layout pieces that resize and scroll.",
    content: [
      html.div([attribute.class("demo-grid demo-grid--2")], [
        demo_block("Combobox", [combobox_demo(model)]),
        demo_block("Command palette", [
          demo_stack(
            "Run a command",
            [palette_demo()],
            "Or press the shortcut anywhere on the page.",
          ),
        ]),
        demo_block("Date picker", [date_picker_demo(model)]),
        demo_block("Hover card", [
          demo_stack(
            "Reviewer",
            [hover_card_demo(model)],
            "Hover or focus the name for a preview.",
          ),
        ]),
      ]),
      demo_block("Navigation menu", [navigation_demo(model)]),
      demo_block("Context menu", [context_menu_demo(model)]),
      demo_block("Resizable panels", [resizable_demo(model)]),
      demo_block("Scroll area", [scroll_area_demo()]),
      demo_block("Sidebar", [sidebar_demo(model)]),
    ],
  )
}

fn combobox_demo(model: Model) -> Element(Msg) {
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
        options: matching_cities(model.city_query),
        on_action: CityAction,
      )
    },
  )
}

fn palette_demo() -> Element(Msg) {
  html.div([attribute.class("demo-row")], [
    button.button(
      props: button.Props(..button.props(), variant: button.Outline),
      attrs: [event.on_click(PaletteAction(command_palette.Open))],
      content: [text("Open the palette")],
    ),
    html.span([attribute.class("kbd-line")], [
      kbd.kbd([], [text("⌘")]),
      kbd.kbd([], [text("K")]),
    ]),
  ])
}

fn palette_view(model: Model) -> Element(Msg) {
  let commands = palette_commands(model.palette_query)
  let group = fn(name: String) {
    command_palette.Group(
      label: name,
      commands: list.filter_map(commands, fn(command) {
        case command.1 == name {
          True -> Ok(command_palette.Command(label: command.0, hint: ""))
          False -> Error(Nil)
        }
      }),
    )
  }
  command_palette.command_palette(
    props: command_palette.Props(..command_palette.props(), id: "palette"),
    attrs: [],
    open: model.palette_open,
    query: model.palette_query,
    active: model.palette_active,
    groups: [group("Navigate"), group("Theme"), group("Components")],
    on_action: PaletteAction,
  )
}

fn date_picker_demo(model: Model) -> Element(Msg) {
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

fn hover_card_demo(model: Model) -> Element(Msg) {
  html.p([], [
    text("Reviewed by "),
    hover_card.hover_card(
      props: hover_card.Props(
        ..hover_card.props(),
        dismissed: model.reviewer_dismissed,
      ),
      attrs: [
        floating.on_escape(ReviewerEscaped),
        event.on("mouseleave", decode.success(ReviewerLeft)),
        event.on("focusout", decode.success(ReviewerLeft)),
      ],
      id: "reviewer",
      trigger: html.a([attribute.href("#/components/hover_card")], [
        text("Mira Patel"),
      ]),
      content: [
        html.strong([], [text("Mira Patel")]),
        html.p([attribute.class("card-meta")], [
          text("Design systems, Lisbon. 214 reviews this year."),
        ]),
      ],
    ),
    text(" on Tuesday."),
  ])
}

fn navigation_demo(model: Model) -> Element(Msg) {
  navigation_menu.navigation_menu(
    props: navigation_menu.Props(..navigation_menu.props(), label: "Docs"),
    attrs: [floating.on_escape(NavEscaped)],
    id: "docs-nav",
    open: model.nav_open,
    items: [
      navigation_menu.Page(navigation_menu.Link("Overview", "#power", True, "")),
      navigation_menu.Section("guides", "Guides", [
        navigation_menu.Link(
          "Theming",
          "#tokens",
          False,
          "Tokens, brands, and modes",
        ),
        navigation_menu.Link(
          "Motion",
          "#disclosures",
          False,
          "Durations under 200ms",
        ),
      ]),
      navigation_menu.Section("components", "Components", [
        navigation_menu.Link(
          "Overlays",
          "#overlays",
          False,
          "Anchored panels that flip",
        ),
        navigation_menu.Link(
          "All component pages",
          "#/components",
          False,
          "Demo, code, pattern, tokens",
        ),
      ]),
    ],
    on_toggle: NavToggled,
  )
}

const file_actions = ["Open", "Rename", "Move to trash"]

fn context_menu_demo(model: Model) -> Element(Msg) {
  let item = fn(label: String) {
    dropdown_menu.item(attrs: [event.on_click(FileMenuChose(label))], content: [
      text(label),
    ])
  }
  let keys = case model.file_menu {
    Some(_) -> [
      dropdown_menu.on_key(
        open: True,
        active: model.file_active,
        labels: file_actions,
        to_msg: FileMenuKeyed,
      ),
    ]
    None -> []
  }
  html.div([attribute.class("demo-grid")], [
    context_menu.context_menu(
      props: context_menu.Props(label: "quarterly-report.pdf"),
      attrs: [attribute.class("context-demo"), ..keys],
      id: "file",
      open: model.file_menu,
      target: [
        actions.paperclip([]),
        text(
          " quarterly-report.pdf — right-click, or focus and press Shift+F10",
        ),
      ],
      items: [
        item("Open"),
        item("Rename"),
        dropdown_menu.separator(),
        item("Move to trash"),
      ],
      on_open: FileMenuOpened,
    ),
    html.p([attribute.class("card-meta"), attribute.role("status")], [
      text(case model.file_last {
        "" -> "No action yet."
        label -> "Last action: " <> label
      }),
    ]),
  ])
}

fn resizable_demo(model: Model) -> Element(Msg) {
  resizable.resizable(
    props: resizable.Props(..resizable.props(), label: "Resize the file list"),
    attrs: [attribute.class("resizable-demo")],
    id: "editor",
    size: model.split,
    first: [
      sidebar.links([
        sidebar.Link("showcase.gleam", "#power", True),
        sidebar.Link("reference.gleam", "#power", False),
        sidebar.Link("route.ffi.mjs", "#power", False),
      ]),
    ],
    second: [
      html.pre([attribute.class("code-block resizable-code")], [
        html.code([], [
          text("pub fn main() {\n  lustre.application(init, update, view)\n}"),
        ]),
      ]),
    ],
    on_action: SplitAction,
  )
}

fn scroll_area_demo() -> Element(Msg) {
  scroll_area.scroll_area(
    props: scroll_area.Props(..scroll_area.props(), label: "Release notes"),
    attrs: [attribute.class("scroll-demo")],
    content: list.map(
      [
        "0.3.0 — Combobox, command palette, date picker, navigation menu.",
        "0.3.0 — Context menu, hover card, scroll area, resizable panels, sidebar.",
        "0.3.0 — Every built-in string is a prop, ready for translation.",
        "0.2.0 — Anchor positioning that flips at the viewport edge.",
        "0.2.0 — Popover, dropdown menu, select, toast, slider, table.",
        "0.2.0 — Pagination, toggle, and label.",
        "0.1.0 — The token contract, 25 components, and 105 icons.",
      ],
      fn(line) { html.p([attribute.class("scroll-line")], [text(line)]) },
    ),
  )
}

fn sidebar_demo(model: Model) -> Element(Msg) {
  html.div([attribute.class("demo-grid")], [
    button.button(
      props: button.Props(variant: button.Outline, size: button.Sm),
      attrs: [
        event.on_click(SidebarToggled),
        ..sidebar.toggle_attrs("demo-sidebar", model.sidebar_open)
      ],
      content: [actions.sliders([]), text("Sidebar")],
    ),
    sidebar.layout(
      props: sidebar.Props(label: "Project"),
      attrs: [attribute.class("sidebar-demo")],
      id: "demo-sidebar",
      open: model.sidebar_open,
      sidebar: [
        sidebar.links([
          sidebar.Link("Overview", "#power", True),
          sidebar.Link("Invoices", "#overlays", False),
          sidebar.Link("Settings", "#forms", False),
        ]),
      ],
      content: [
        html.p([], [
          text(
            "The sidebar is a labelled aside. Hidden, it leaves the tab order and the accessibility tree. Below 48rem it stacks above this text.",
          ),
        ]),
      ],
    ),
  ])
}

// ——— 11. icons ——————————————————————————————————————————————————————————

fn icons_section() -> Element(Msg) {
  section(
    id: "icons",
    title: "Icons",
    intro: "Every icon in the set — 105 masters across 13 category modules, rendered straight from the library's own icon catalog. Icons are 1em squares that inherit the text color.",
    content: [
      html.div(
        [attribute.class("icon-grid")],
        list.map(catalog.all(), fn(icon) {
          html.figure([attribute.class("icon-cell")], [
            icon.render([]),
            html.figcaption([attribute.class("icon-name")], [
              text(icon.name),
            ]),
          ])
        }),
      ),
    ],
  )
}

// ——— component pages ——————————————————————————————————————————————————

fn page_heading(title: String) -> Element(Msg) {
  // tabindex -1: the route effect moves focus here, so a screen reader
  // announces the new page. It is not in the Tab order.
  html.h1(
    [
      attribute.class("page-title"),
      attribute.attribute("data-page-heading", ""),
      attribute.tabindex(-1),
    ],
    [text(title)],
  )
}

fn component_index() -> Element(Msg) {
  html.main([attribute.class("showcase-main page-enter")], [
    html.section([attribute.class("showcase-section")], [
      page_heading("Component pages"),
      html.p([attribute.class("showcase-section-intro")], [
        text(
          "One page per module: the live demo, the code that renders it, the accessibility pattern it follows, and the tokens it reads.",
        ),
      ]),
      html.ul(
        [attribute.class("component-index")],
        list.map(reference.all(), fn(entry) {
          html.li([], [
            html.a([attribute.href("#/components/" <> entry.slug)], [
              html.code([], [text(entry.slug)]),
            ]),
            html.span([], [text(entry.summary)]),
          ])
        }),
      ),
    ]),
  ])
}

fn component_page(model: Model, slug: String) -> Element(Msg) {
  let body = case reference.find(slug) {
    Ok(entry) -> component_page_body(model, entry)
    Error(Nil) -> [
      page_heading("No such component"),
      html.p([], [
        text("There is no gamut/ui/" <> slug <> " module. "),
        html.a([attribute.href("#/components")], [text("See every component.")]),
      ]),
    ]
  }
  html.main([attribute.class("showcase-main page-enter")], [
    sidebar.layout(
      props: sidebar.Props(label: "Components"),
      attrs: [attribute.class("page-layout")],
      id: "component-nav",
      open: True,
      sidebar: [
        sidebar.links(
          list.map(reference.all(), fn(entry) {
            sidebar.Link(
              entry.slug,
              "#/components/" <> entry.slug,
              entry.slug == slug,
            )
          }),
        ),
      ],
      content: [
        html.article(
          [attribute.class("showcase-section component-page")],
          list.append(body, [page_pager(slug)]),
        ),
      ],
    ),
  ])
}

fn component_page_body(model: Model, entry: Entry) -> List(Element(Msg)) {
  [
    html.a([attribute.class("back-link"), attribute.href("#/components")], [
      text("← All component pages"),
    ]),
    page_heading(entry.slug),
    html.p([attribute.class("showcase-section-intro")], [text(entry.summary)]),
    html.dl([attribute.class("component-meta")], [
      html.dt([], [text("Module")]),
      html.dd([], [html.code([], [text("gamut/ui/" <> entry.slug)])]),
      html.dt([], [text("Pattern")]),
      html.dd([], [pattern_view(entry.pattern)]),
      html.dt([], [text("Stylesheet")]),
      html.dd([], [html.code([], [text("components/" <> entry.css <> ".css")])]),
    ]),
    html.section([attribute.class("page-part")], [
      html.h2([], [text("Demo")]),
      html.div(
        [attribute.class("page-demo")],
        component_demo(model, entry.slug),
      ),
    ]),
    html.section([attribute.class("page-part")], [
      html.h2([], [text("Usage")]),
      html.pre([attribute.class("code-block")], [
        html.code([], [text("import gamut/ui/" <> entry.slug)]),
      ]),
      html.div([attribute.class("code-wrap")], [
        // Long lines scroll sideways: the keyboard must reach them.
        html.pre([attribute.class("code-block"), attribute.tabindex(0)], [
          html.code([], [text(entry.code)]),
        ]),
        button.button(
          props: button.Props(variant: button.Outline, size: button.Sm),
          attrs: [
            attribute.class("code-copy"),
            attribute.aria_label("Copy the " <> entry.slug <> " example"),
            event.on_click(CodeCopied(entry.code)),
          ],
          content: [actions.copy([]), text("Copy")],
        ),
      ]),
    ]),
    html.section([attribute.class("page-part")], [
      html.h2([], [text("Keyboard")]),
      keys_view(entry.slug),
    ]),
    html.section([attribute.class("page-part")], [
      html.h2([], [text("Tokens")]),
      tokens_view(model.page_tokens),
    ]),
  ]
}

fn keys_view(slug: String) -> Element(Msg) {
  case reference.keys(slug) {
    [] ->
      html.p([attribute.class("card-meta")], [
        text(
          "No keys of its own: it is static, or the native element supplies them.",
        ),
      ])
    keys ->
      table.table(
        props: table.Props(density: table.Compact, striped: False),
        attrs: [],
        id: "keys-" <> slug,
        caption: [text("Keys the " <> slug <> " handles")],
        head: [
          table.row([], [
            table.header([], [text("Key")]),
            table.header([], [text("Action")]),
          ]),
        ],
        body: list.map(keys, fn(pair) {
          table.row([], [
            table.row_header([], [kbd.kbd([], [text(pair.0)])]),
            table.cell([], [text(pair.1)]),
          ])
        }),
      )
  }
}

/// Previous / next component links at the foot of a page.
fn page_pager(slug: String) -> Element(Msg) {
  let slugs = list.map(reference.all(), fn(entry) { entry.slug })
  let #(before, after) = list.split_while(slugs, fn(s) { s != slug })
  let previous = list.last(before)
  let next = case after {
    [_, next, ..] -> Ok(next)
    _ -> Error(Nil)
  }
  let link = fn(target: Result(String, Nil), label: String, class: String) {
    case target {
      Ok(target) ->
        html.a(
          [
            attribute.class("pager-link " <> class),
            attribute.href("#/components/" <> target),
          ],
          [
            html.span([attribute.class("card-meta")], [text(label)]),
            html.code([], [text(target)]),
          ],
        )
      Error(Nil) -> html.span([], [])
    }
  }
  html.nav([attribute.class("pager"), attribute.aria_label("Component pages")], [
    link(previous, "Previous", "pager-link--previous"),
    link(next, "Next", "pager-link--next"),
  ])
}

fn pattern_view(pattern: reference.Pattern) -> Element(Msg) {
  case pattern {
    reference.Apg(name, url) ->
      html.a([attribute.href(url)], [text("WAI-ARIA APG: " <> name)])
    reference.Native(element) ->
      html.span([], [
        text("Native "),
        html.code([], [text(element)]),
        text(" element"),
      ])
    reference.NoPattern(note) -> text("No APG pattern. " <> note)
  }
}

fn tokens_view(tokens: PageTokens) -> Element(Msg) {
  case tokens {
    TokensLoading ->
      html.p([attribute.role("status")], [text("Reading the stylesheet…")])
    TokensLoaded(defined, read) ->
      html.div([attribute.class("demo-grid demo-grid--2")], [
        token_list(
          "Override points",
          "Set these to restyle only this component.",
          defined,
        ),
        token_list(
          "Reads",
          "Semantic tokens that the component consumes.",
          read,
        ),
      ])
  }
}

fn token_list(
  title: String,
  note: String,
  tokens: List(String),
) -> Element(Msg) {
  html.div([], [
    html.h3([], [text(title)]),
    html.p([attribute.class("card-meta")], [text(note)]),
    case tokens {
      [] -> html.p([], [text("None.")])
      _ ->
        html.ul(
          [attribute.class("token-list")],
          list.map(tokens, fn(token) {
            html.li([], [html.code([], [text(token)])])
          }),
        )
    },
  ])
}

/// The live demo for one component page, reusing the overview demos.
fn component_demo(model: Model, slug: String) -> List(Element(Msg)) {
  case slug {
    "button" -> buttons_demo()
    "field" -> [email_field(model)]
    "input" -> [email_field(model)]
    "textarea" -> [notes_field(model)]
    "kbd" -> [kbd_line()]
    "checkbox" -> [receipt_checkbox(model)]
    "radio" -> [shipping_group(model)]
    "switch" -> [autoplay_switch(model)]
    "toggle_group" -> [chart_options(model)]
    "badge" -> [badge_grid()]
    "card" -> [demo_card()]
    "avatar" -> [avatar_row()]
    "separator" -> [separators_demo()]
    "skeleton" -> [skeleton_demo()]
    "spinner" -> [spinner_row()]
    "alert" -> [
      alert_demo(
        tone.Danger,
        status.x_circle([]),
        "The deploy failed: three tokens resolved to empty strings.",
      ),
      alert_demo(
        tone.Success,
        status.check_circle([]),
        "Saved. A receipt is on its way.",
      ),
    ]
    "breadcrumb" -> [breadcrumb_demo()]
    "progress" -> [progress_demo(model)]
    "tabs" -> [tabs_demo(model)]
    "accordion" -> [accordion_demo(model)]
    "collapsible" -> [collapsibles_demo(model)]
    "tooltip" -> [tooltip_demo(model)]
    "dialog" -> [demo_row([open_button(DialogOpened, "Open dialog")])]
    "alert_dialog" -> [
      demo_row([open_button(AlertDialogOpened, "Open alert dialog")]),
    ]
    "sheet" -> [demo_row([open_button(SheetOpened, "Open sheet")])]
    "floating" -> [popover_demo(model)]
    "popover" -> [popover_demo(model)]
    "dropdown_menu" -> [menu_demo(model)]
    "select" -> [select_demo(model)]
    "toast" -> [toast_demo()]
    "slider" -> [slider_demo(model)]
    "table" -> [table_demo(model)]
    "pagination" -> [pagination_demo(model)]
    "toggle" -> [toggle_demo(model)]
    "label" -> [label_demo()]
    "combobox" -> [combobox_demo(model)]
    "command_palette" -> [palette_demo()]
    "date_picker" -> [date_picker_demo(model)]
    "navigation_menu" -> [navigation_demo(model)]
    "context_menu" -> [context_menu_demo(model)]
    "hover_card" -> [hover_card_demo(model)]
    "scroll_area" -> [scroll_area_demo()]
    "resizable" -> [resizable_demo(model)]
    "sidebar" -> [sidebar_demo(model)]
    _ -> [text("No demo yet.")]
  }
}
