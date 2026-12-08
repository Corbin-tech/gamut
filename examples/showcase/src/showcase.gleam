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
import gamut/ui/icons/icon
import gamut/ui/icons/navigation
import gamut/ui/icons/soft/catalog as soft_catalog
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
import showcase/icon_index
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
  Guides
}

/// The tokens a component page read from the component stylesheet.
pub type PageTokens {
  TokensLoading
  TokensLoaded(defined: List(String), read: List(String))
}

pub type Model {
  Model(
    // None follows the OS preference (the header's System toggle).
    mode: Option(theme.Mode),
    brand: Brand,
    controls_open: Bool,
    icon_query: String,
    index_query: String,
    route: Route,
    active_section: String,
    hue: Int,
    radius_px: Int,
    page_tokens: PageTokens,
    // forms
    email: String,
    email_touched: Bool,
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
    sheet_side: sheet.Side,
    // feedback
    progress: Int,
    notice_dismissed: Bool,
    // overlays
    popover_open: Bool,
    menu_open: Bool,
    menu_active: Int,
    menu_last: String,
    size_open: Bool,
    size_active: Int,
    size: Option(Int),
    toasts: List(ToastEntry),
    next_toast: Int,
    volume: Int,
    sort: table.Sort,
    page: Int,
    bold: Bool,
    italic: Bool,
    // power patterns
    city_query: String,
    city_selected: Option(String),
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
    // icons
    icon_style: IconStyle,
    icons_animated: Bool,
    icon_size: Int,
    // interactive state for toggle variant previews
    preview_toggles: Set(String),
  )
}

/// One notification in the showcase toast region. `count` is how many times
/// the same tone and message have arrived without stacking another card.
pub type ToastEntry {
  ToastEntry(id: Int, tone: tone.Tone, message: String, count: Int)
}

/// Which icon set the catalogue shows.
pub type IconStyle {
  Stroke
  Soft
}

pub type Msg {
  RouteChanged(String)
  SectionSeen(String)
  Navigate(String)
  HueChanged(String)
  RadiusChanged(String)
  CustomReset
  CodeCopied(String)
  CopyFinished(Bool)
  TokensRead(defined: String, read: String)
  SetMode(Option(theme.Mode))
  ControlsToggled
  SkippedToMain
  IconQueryChanged(String)
  IndexQueryChanged(String)
  SetBrand(Brand)
  EmailChanged(String)
  EmailBlurred
  NotesChanged(String)
  ReceiptChanged(Bool)
  ShippingSelected(String)
  AutoplayChanged(Bool)
  ChartOptionToggled(String)
  PreviewToggled(String)
  TabClicked(Int)
  TabKeyed(prefix: String, orientation: tabs.Orientation, key: String)
  AccordionToggled(Int)
  ReleaseNotesToggled
  ShortcutsToggled
  DialogOpened
  DialogClosed
  AlertDialogOpened
  AlertDialogClosed
  NoticeDismissed
  NoticeReset
  KeyDeleted
  SheetOpened
  SheetOpenedAt(sheet.Side)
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
  IconStyleSet(IconStyle)
  IconsAnimatedToggled
  IconSizeSet(Int)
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
  // No remembered mode means the visitor never chose one: follow the OS.
  let mode = theme.saved_mode()
  let brand = case theme.saved_brand() {
    "tidewater" -> Tidewater
    "flare" -> Flare
    "custom" -> Custom
    _ -> Default
  }
  // The customizer's hue and radius come back with the brand.
  let #(hue, radius_px) = case saved_custom() {
    #(hue, radius) if hue >= 0 && radius >= 0 -> #(hue, radius)
    _ -> #(285, 8)
  }
  // Theming lives on <html> (the library's contract), so the initial mode
  // and brand are applied to the document root alongside the model.
  #(
    Model(
      mode: mode,
      brand: brand,
      controls_open: False,
      icon_query: "",
      index_query: "",
      route: route,
      active_section: "start",
      hue: hue,
      radius_px: radius_px,
      page_tokens: TokensLoading,
      email: "",
      email_touched: False,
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
      sheet_side: sheet.Right,
      progress: 40,
      notice_dismissed: False,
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
      page: page_from_hash(current_hash(), 1),
      bold: True,
      italic: False,
      city_query: "",
      city_selected: None,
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
      icon_style: Stroke,
      icons_animated: False,
      icon_size: 24,
      preview_toggles: set.from_list([
        "toggle-sm",
        "tg-Small",
        "tg-Medium",
        "tg-Large",
      ]),
    ),
    effect.batch([
      mode_effect(mode),
      theme.set_brand(brand_name(brand)),
      effect.from(fn(dispatch) {
        on_hash_change(fn(hash) { dispatch(RouteChanged(hash)) })
      }),
      route_effect(route, False),
      command_palette.shortcut("k", PaletteAction(command_palette.Open)),
    ]),
  )
}

// ——— routing ———————————————————————————————————————————————————————————

fn trim_trailing_slash(value: String) -> String {
  case string.ends_with(value, "/") && value != "#/" {
    True -> string.drop_end(value, 1)
    False -> value
  }
}

fn parse_route(hash: String) -> Route {
  case trim_trailing_slash(hash) {
    "#/components" -> ComponentIndex
    "#/guides" -> Guides
    "#/components/pagination/page-" <> _ -> ComponentPage("pagination")
    "#/components/" <> slug -> ComponentPage(slug)
    "#data-page-" <> _ -> Overview("demo-pagination")
    "#" <> anchor -> Overview(anchor)
    _ -> Overview("")
  }
}

/// After a route renders: a client-side page move focuses its heading and
/// reads its tokens; the overview scrolls to its anchor, if any. The first
/// load does not move focus, so the skip link stays the first tab stop.
fn route_effect(route: Route, focus_page: Bool) -> Effect(Msg) {
  let title = effect.from(fn(_) { set_title(route_title(route)) })
  let stop_sections = effect.from(fn(_) { stop_observing_sections() })
  let page = case focus_page {
    True -> effect.before_paint(fn(_, _) { focus_page_heading() })
    False -> effect.none()
  }
  case route {
    // Before paint: the new view never shows a frame at the old scroll
    // position, which read as a flash.
    Overview(anchor) ->
      effect.batch([
        title,
        effect.before_paint(fn(dispatch, _) {
          scroll_to_anchor(anchor)
          case focus_page && anchor == "" {
            True -> focus_main()
            False -> Nil
          }
          observe_sections(fn(id) { dispatch(SectionSeen(id)) })
        }),
      ])
    ComponentIndex | Guides -> effect.batch([stop_sections, title, page])
    ComponentPage(slug) ->
      effect.batch([
        stop_sections,
        title,
        page,
        // The sidebar is a scroll box: bring the current page into it.
        effect.after_paint(fn(_, _) { reveal_current() }),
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

/// The document title: the page first, the site second.
fn route_title(route: Route) -> String {
  case route {
    Overview(_) -> "gamut — typed components and design tokens for Lustre"
    ComponentIndex -> "Components · gamut"
    Guides -> "Guides · gamut"
    ComponentPage(slug) ->
      case reference.find(slug) {
        Ok(entry) -> reference.title(entry.slug) <> " · gamut"
        Error(Nil) -> "Not found · gamut"
      }
  }
}

/// Some(mode) forces it; None hands the choice back to the OS.
fn mode_effect(mode: Option(theme.Mode)) -> Effect(Msg) {
  case mode {
    Some(mode) -> theme.set(mode)
    None -> theme.follow_system()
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

fn remember_custom(hue: Int, radius: Int) -> Effect(Msg) {
  effect.from(fn(_) { save_custom(hue, radius) })
}

@external(javascript, "./showcase/route.ffi.mjs", "saveCustom")
fn save_custom(hue: Int, radius: Int) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "clearCustom")
fn clear_custom() -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "savedCustom")
fn saved_custom() -> #(Int, Int)

@external(javascript, "./showcase/route.ffi.mjs", "focusMain")
fn focus_main() -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "setTitle")
fn set_title(title: String) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "revealCurrent")
fn reveal_current() -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "setHash")
fn set_hash(hash: String) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "copyText")
fn copy_text(text: String, callback: fn(Bool) -> Nil) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "observeSections")
fn observe_sections(callback: fn(String) -> Nil) -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "stopObservingSections")
fn stop_observing_sections() -> Nil

@external(javascript, "./showcase/route.ffi.mjs", "fetchTokens")
fn fetch_tokens(css: String, callback: fn(String, String) -> Nil) -> Nil

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    RouteChanged(hash) -> {
      let route = parse_route(hash)
      let same_page = case model.route, route {
        Overview(_), Overview(_) -> True
        ComponentPage(a), ComponentPage(b) if a == b -> True
        _, _ -> False
      }
      // An anchor inside the overview or a page change inside pagination:
      // keep the page in place without re-focusing or flashing.
      let fx = case same_page {
        True -> effect.none()
        False -> route_effect(route, True)
      }
      let next_tokens = case same_page {
        True -> model.page_tokens
        False -> TokensLoading
      }
      let release_fx = case same_page {
        True -> effect.none()
        False ->
          effect.batch([
            floating.release("filters"),
            floating.release("file-menu"),
            select.release("size"),
            combobox.release("city"),
            floating.release("due"),
            floating.release("file"),
            case model.nav_open {
              Some(section) ->
                floating.release(navigation_menu.section_id("docs-nav", section))
              None -> effect.none()
            },
          ])
      }
      let next_model = case same_page {
        True ->
          Model(..model, route: route, page: page_from_hash(hash, model.page))
        False ->
          Model(
            ..model,
            route: route,
            controls_open: False,
            popover_open: False,
            menu_open: False,
            size_open: False,
            city_open: False,
            due_open: False,
            nav_open: None,
            file_menu: None,
            page_tokens: next_tokens,
            page: page_from_hash(hash, model.page),
          )
      }
      #(next_model, effect.batch([release_fx, fx]))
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
      #(
        Model(..model, hue: hue, brand: Custom),
        effect.batch([fx, remember_custom(hue, model.radius_px)]),
      )
    }
    RadiusChanged(value) -> {
      let radius = result_or(int.parse(value), model.radius_px)
      #(Model(..model, radius_px: radius), remember_custom(model.hue, radius))
    }
    CustomReset -> #(
      Model(..model, hue: 285, radius_px: 8, brand: Default),
      effect.batch([
        theme.set_brand(""),
        effect.from(fn(_) { clear_custom() }),
      ]),
    )
    CodeCopied(code) -> #(
      model,
      effect.from(fn(dispatch) {
        copy_text(code, fn(copied) { dispatch(CopyFinished(copied)) })
      }),
    )
    CopyFinished(copied) -> #(
      model,
      effect.from(fn(dispatch) {
        case copied {
          True -> dispatch(ToastShown(tone.Success, "Copied to the clipboard."))
          False ->
            dispatch(ToastShown(
              tone.Danger,
              "Copy failed. Select and copy the text manually.",
            ))
        }
      }),
    )
    TokensRead(defined, read) -> #(
      Model(..model, page_tokens: TokensLoaded(lines(defined), lines(read))),
      effect.none(),
    )

    // The toggles return the library's document-root effects: data-theme
    // and data-brand land on <html>, where every scope resolves.
    SetMode(mode) -> #(Model(..model, mode: mode), mode_effect(mode))
    ControlsToggled -> #(
      Model(..model, controls_open: !model.controls_open),
      effect.none(),
    )
    SkippedToMain -> #(model, effect.from(fn(_) { focus_main() }))
    IconQueryChanged(query) -> #(
      Model(..model, icon_query: query),
      effect.none(),
    )
    IndexQueryChanged(query) -> #(
      Model(..model, index_query: query),
      effect.none(),
    )
    SetBrand(brand) -> #(
      Model(..model, brand: brand),
      theme.set_brand(brand_name(brand)),
    )

    EmailChanged(email) -> #(Model(..model, email: email), effect.none())
    EmailBlurred -> #(Model(..model, email_touched: True), effect.none())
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
    PreviewToggled(key) -> {
      let preview_toggles = case set.contains(model.preview_toggles, key) {
        True -> set.delete(model.preview_toggles, key)
        False -> set.insert(model.preview_toggles, key)
      }
      #(Model(..model, preview_toggles: preview_toggles), effect.none())
    }

    // The tabs module's keyboard recipe: arrows wrap, Home/End jump to the
    // ends. Selection follows the key (automatic activation), and
    // tabs.focus moves DOM focus to the newly selected tab.
    TabClicked(index) -> #(Model(..model, tab: index), effect.none())
    TabKeyed(prefix, orientation, key) -> {
      let tab = case orientation, key {
        tabs.Horizontal, "ArrowRight" | tabs.Vertical, "ArrowDown" ->
          tabs.next_index(model.tab, tab_count)
        tabs.Horizontal, "ArrowLeft" | tabs.Vertical, "ArrowUp" ->
          tabs.prev_index(model.tab, tab_count)
        _, "Home" -> 0
        _, "End" -> tab_count - 1
        _, _ -> model.tab
      }
      let fx = case tab == model.tab {
        True -> effect.none()
        False -> tabs.focus(prefix <> int.to_string(tab))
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
    NoticeDismissed -> #(Model(..model, notice_dismissed: True), effect.none())
    NoticeReset -> #(Model(..model, notice_dismissed: False), effect.none())
    SheetOpened -> #(
      Model(..model, sheet_open: True, sheet_side: sheet.Right),
      dialog.trap("filters"),
    )
    SheetOpenedAt(side) -> #(
      Model(..model, sheet_open: True, sheet_side: side),
      dialog.trap("filters"),
    )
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
    // Repeats collapse into the existing card instead of stacking duplicates.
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
          // restarts the time the reader has to read it. Update in place
          // so keyboard focus on another toast's dismiss button never shifts.
          let id = model.next_toast
          let updated =
            ToastEntry(..existing, id: id, count: existing.count + 1)
          #(
            Model(
              ..model,
              toasts: list.map(model.toasts, fn(entry) {
                case entry.id == existing.id {
                  True -> updated
                  False -> entry
                }
              }),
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
    IconStyleSet(style) -> #(Model(..model, icon_style: style), effect.none())
    IconsAnimatedToggled -> #(
      Model(..model, icons_animated: !model.icons_animated),
      effect.none(),
    )
    IconSizeSet(size) -> #(Model(..model, icon_size: size), effect.none())
    ItalicToggled -> #(Model(..model, italic: !model.italic), effect.none())

    // The combobox recipe: you own the query and the filtering.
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
      case model.nav_open {
        Some(prev) if prev == section -> #(
          Model(..model, nav_open: None),
          floating.release(navigation_menu.section_id("docs-nav", section)),
        )
        Some(prev) -> #(
          Model(..model, nav_open: Some(section)),
          effect.batch([
            floating.release(navigation_menu.section_id("docs-nav", prev)),
            floating.dismiss(
              navigation_menu.section_id("docs-nav", section),
              NavDismissed,
            ),
          ]),
        )
        None -> #(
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
    #("Go to Forms", "Navigate", Navigate("#forms")),
    #("Go to Overlays", "Navigate", Navigate("#overlays")),
    #("Go to Icons", "Navigate", Navigate("#icons")),
    #("Open the component index", "Navigate", Navigate("#/components")),
    #("Open the guides", "Navigate", Navigate("#/guides")),
    #("Switch to dark mode", "Theme", SetMode(Some(theme.Dark))),
    #("Switch to light mode", "Theme", SetMode(Some(theme.Light))),
    #("Follow the system color mode", "Theme", SetMode(None)),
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

/// Pagination links in the demo carry the page in the URL, as they would
/// with real routing: `#data-page-N` on the overview and
/// `#/components/pagination/page-N` on the component page.
fn page_from_hash(hash: String, current: Int) -> Int {
  case trim_trailing_slash(hash) {
    "#data-page-" <> n | "#/components/pagination/page-" <> n ->
      result_or(int.parse(n), current)
    _ -> current
  }
}

// ——— view ——————————————————————————————————————————————————————————————————

pub fn view(model: Model) -> Element(Msg) {
  // No theme attributes here: the model drives <html> through the
  // theme.set / theme.set_brand effects returned from update.
  html.div([attribute.class("showcase")], [
    // The first Tab stop. A plain #main link would change the route (the
    // site routes on the hash), so the press moves focus instead.
    html.a(
      [
        attribute.class("skip-link"),
        attribute.href("#main"),
        event.on_click(SkippedToMain) |> event.prevent_default,
      ],
      [text("Skip to content")],
    ),
    header(model),
    // Keyed by route: a new page mounts fresh (and plays its entrance),
    // while anchors inside the overview keep the same tree.
    keyed.div([attribute.class("showcase-route")], [
      #(route_key(model.route), case model.route {
        Overview(_) -> overview(model)
        ComponentIndex -> component_index(model)
        ComponentPage(slug) -> component_page(model, slug)
        Guides -> guides_page()
      }),
    ]),
    footer(),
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
    Guides -> "guides"
  }
}

fn main_attrs(class: String) -> List(Attribute(Msg)) {
  // tabindex -1: the skip link moves focus here.
  [attribute.id("main"), attribute.tabindex(-1), attribute.class(class)]
}

fn overview(model: Model) -> Element(Msg) {
  html.main(main_attrs("showcase-main"), [
    intro_section(),
    tokens_section(model),
    typography_section(),
    actions_section(),
    forms_section(model),
    data_section(model),
    feedback_section(model),
    overlays_section(model),
    navigation_section(model),
    layout_section(model),
    icons_section(model),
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

const repo_url = "https://github.com/Corbin-tech/gamut"

/// The overview's sections, in page order: id, label.
const overview_sections = [
  #("start", "Start"),
  #("tokens", "Tokens"),
  #("typography", "Typography"),
  #("actions", "Actions"),
  #("forms", "Forms"),
  #("data", "Data display"),
  #("feedback", "Feedback"),
  #("overlays", "Overlays"),
  #("navigation", "Navigation"),
  #("layout", "Layout"),
  #("icons", "Icons"),
]

fn header(model: Model) -> Element(Msg) {
  let on_overview = case model.route {
    Overview(_) -> True
    _ -> False
  }
  // Second row, on the overview only: the sections of this page.
  let sections = case on_overview {
    False -> []
    True -> [
      html.nav(
        [
          attribute.class("showcase-nav"),
          attribute.aria_label("On this page"),
        ],
        [
          html.ul(
            [attribute.class("showcase-nav-list")],
            list.map(overview_sections, fn(pair) {
              nav_link(
                "#" <> pair.0,
                pair.1,
                case model.active_section == pair.0 {
                  True -> "true"
                  False -> ""
                },
              )
            }),
          ),
        ],
      ),
    ]
  }
  let page = fn(current: Bool) {
    case current {
      True -> "page"
      False -> ""
    }
  }
  html.header([attribute.class("showcase-header")], [
    html.div([attribute.class("showcase-header-inner")], [
      html.div([attribute.class("showcase-brand")], [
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
      // First row: the three places a visitor can be. Always in view, at
      // every width.
      html.nav(
        [attribute.class("showcase-primary"), attribute.aria_label("Site")],
        [
          html.ul([attribute.class("showcase-primary-list")], [
            nav_link("#", "Overview", page(on_overview)),
            nav_link(
              "#/components",
              "Components",
              page(case model.route {
                ComponentIndex | ComponentPage(_) -> True
                _ -> False
              }),
            ),
            nav_link("#/guides", "Guides", page(model.route == Guides)),
          ]),
        ],
      ),
      // On a phone the theme controls sit behind this button.
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: [
          attribute.class("showcase-controls-toggle"),
          attribute.aria_expanded(model.controls_open),
          attribute.aria_controls("theme-controls"),
          event.on_click(ControlsToggled),
        ],
        content: [text("Theme")],
      ),
      html.div(
        [
          attribute.id("theme-controls"),
          attribute.class("showcase-header-controls"),
          attribute.attribute("data-open", case model.controls_open {
            True -> "true"
            False -> "false"
          }),
        ],
        [
          toggle_group.toggle_group(
            props: toggle_group.props(),
            attrs: [attribute.aria_label("Color mode")],
            content: [
              mode_toggle(model, None, "System"),
              mode_toggle(model, Some(theme.Light), "Light"),
              mode_toggle(model, Some(theme.Dark), "Dark"),
            ],
          ),
          toggle_group.toggle_group(
            props: toggle_group.props(),
            attrs: [attribute.aria_label("Brand preset")],
            content: list.append(
              [
                brand_toggle(model, Default, "Default"),
                brand_toggle(model, Tidewater, "Tidewater"),
                brand_toggle(model, Flare, "Flare"),
              ],
              // A hue from the customizer is a fourth brand while it lasts.
              case model.brand {
                Custom -> [brand_toggle(model, Custom, "Custom")]
                _ -> []
              },
            ),
          ),
          html.a(
            [attribute.class("showcase-source"), attribute.href(repo_url)],
            [
              text("GitHub"),
              navigation.external_link([]),
            ],
          ),
        ],
      ),
      ..sections
    ]),
  ])
}

fn footer() -> Element(Msg) {
  let link = fn(href: String, label: String) {
    html.li([], [html.a([attribute.href(href)], [text(label)])])
  }
  html.footer([attribute.class("showcase-footer")], [
    html.div([attribute.class("showcase-footer-inner")], [
      html.p([], [
        text("gamut v" <> gamut.version <> " · MIT · built with "),
        html.a([attribute.href("https://gleam.run")], [text("Gleam")]),
        text(" and "),
        html.a([attribute.href("https://lustre.build")], [text("Lustre")]),
      ]),
      html.ul([attribute.class("showcase-footer-links")], [
        link(repo_url, "GitHub"),
        link("https://hex.pm/packages/gamut", "Hex"),
        link("https://hexdocs.pm/gamut/", "API docs"),
        link(repo_url <> "/blob/main/CHANGELOG.md", "Changelog"),
        link("#/guides", "Guides"),
      ]),
    ]),
  ])
}

fn mode_toggle(
  model: Model,
  mode: Option(theme.Mode),
  label: String,
) -> Element(Msg) {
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

/// `current` is the aria-current value, or "" for none.
fn nav_link(href: String, label: String, current: String) -> Element(Msg) {
  let current_attrs = case current {
    "" -> []
    value -> [attribute.aria_current(value)]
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
  // A plain list, not a landmark: eleven "nav"s on one page say nothing.
  let links = case reference.in_group(id) {
    [] -> []
    pages -> [
      html.div([attribute.class("component-links")], [
        html.span([attribute.id(id <> "-pages")], [text("Component pages")]),
        html.ul(
          [attribute.aria_labelledby(id <> "-pages")],
          list.map(pages, fn(entry) {
            html.li([], [
              html.a([attribute.href("#/components/" <> entry.slug)], [
                text(reference.title(entry.slug)),
              ]),
            ])
          }),
        ),
      ]),
    ]
  }
  html.section([attribute.id(id), attribute.class("showcase-section")], [
    html.h2([attribute.class("showcase-section-title")], [text(title)]),
    html.p([attribute.class("showcase-section-intro")], [text(intro)]),
    ..list.append(content, links)
  ])
}

/// A demo under its component's name. The name is a heading with an id,
/// so it is in the outline and can be linked to.
fn demo_block(label: String, content: List(Element(Msg))) -> Element(Msg) {
  let id = "demo-" <> string.replace(string.lowercase(label), " ", "-")
  html.div([attribute.class("demo-block")], [
    html.h3([attribute.id(id), attribute.class("demo-label")], [
      html.a([attribute.href("#" <> id)], [text(label)]),
    ]),
    ..content
  ])
}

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

// ——— 1. tokens ———————————————————————————————————————————————————————————

fn tokens_section(model: Model) -> Element(Msg) {
  section(
    id: "tokens",
    title: "Design tokens",
    intro: "Every color, radius, shadow, size and gap in gamut is a token. Components read the semantic tokens; the semantic tokens point at twelve-step color scales that swap between light and dark. Change the brand in the header, or a hue below, and the page follows.",
    content: [
      demo_block("Customize", [customizer(model)]),
      demo_block("Color scales", [
        html.div([attribute.class("scale-panels")], [
          scale_panel(model, theme.Light),
          scale_panel(model, theme.Dark),
        ]),
      ]),
      demo_block("Semantic tokens", [semantic_tokens()]),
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
    html.div(
      [
        attribute.class("customizer-preview"),
        attribute.role("group"),
        attribute.aria_label("Preview"),
      ],
      [
        html.span([attribute.class("customizer-preview-label")], [
          text("Preview"),
        ]),
        button.button(props: button.props(), attrs: [], content: [
          text("Deploy"),
        ]),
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
      ],
    ),
    html.div([attribute.class("customizer-actions")], [
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: [event.on_click(CustomReset)],
        content: [navigation.refresh_cw([]), text("Reset to defaults")],
      ),
      html.span([attribute.class("card-meta")], [
        text("Your hue and radius are remembered in this browser."),
      ]),
    ]),
  ])
}

fn scale_panel(model: Model, mode: theme.Mode) -> Element(Msg) {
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
      // The brand too, so the accent row is the accent in use.
      theme.brand(brand_name(model.brand)),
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

/// The tokens components read, each with what it maps to and what it is
/// for. The swatch is the live value in the page's mode and brand.
fn semantic_tokens() -> Element(Msg) {
  let rows = [
    #("bg-app", "gray 1", "The page background"),
    #("bg-subtle", "gray 2", "Quiet regions: sidebars, code, striped rows"),
    #("surface", "white / gray 2", "Cards, inputs, panels, menus"),
    #("bg-element", "gray 3", "Neutral fills: soft buttons, chips"),
    #("border-subtle", "gray 6", "Dividers and card outlines"),
    #("border", "gray 7", "Decorative borders"),
    #("border-control", "gray 8", "The edge of a control: 3:1 on every surface"),
    #("text", "gray 12", "Body text and headings"),
    #("text-muted", "gray 11", "Secondary text; still AA"),
    #("primary", "accent 9", "Solid buttons, checked controls"),
    #("primary-hover", "accent 10", "The hovered solid"),
    #(
      "primary-subtle",
      "accent 3",
      "Tinted backgrounds: soft buttons, current items",
    ),
    #("primary-text", "accent 11", "Accent-colored text and links"),
    #("success", "green 9", "Positive status"),
    #("warning", "amber 9", "Caution"),
    #("danger", "red 9", "Errors and destructive actions"),
    #("info", "blue 9", "Neutral information"),
    #("ring-color", "accent 9", "The focus ring"),
  ]
  table.table(
    props: table.Props(density: table.Compact, striped: False),
    attrs: [],
    id: "semantic-tokens",
    caption: [
      text(
        "The semantic color tokens. Each tone (success, warning, danger, info) also has -hover, -subtle, -text and -fg.",
      ),
    ],
    head: [
      table.row([], [
        table.header([], [text("Token")]),
        table.header([], [text("Maps to")]),
        table.header([], [text("Use")]),
      ]),
    ],
    body: list.map(rows, fn(row) {
      let #(name, maps, use_) = row
      table.row([], [
        table.row_header([], [
          html.span([attribute.class("token-cell")], [
            html.span(
              [
                attribute.class("token-swatch"),
                attribute.style("background", "var(--gamut-" <> name <> ")"),
              ],
              [],
            ),
            html.code([], [text("--gamut-" <> name)]),
          ]),
        ]),
        table.cell([], [text(maps)]),
        table.cell([], [text(use_)]),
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
    [attribute.class("demo-row elevation-panel")],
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
        variant_button(
          button.Md,
          button.Danger,
          [attribute.disabled(True)],
          "Delete build",
        ),
      ]),
    ]),
    button_states(),
  ]
}

fn size_row(size: button.Size, label: String) -> Element(Msg) {
  demo_block(label, [
    html.div([attribute.class("demo-row")], [
      variant_button(size, button.Solid, [], "Deploy build"),
      variant_button(size, button.Outline, [], "Preview diff"),
      variant_button(size, button.Soft, [], "Request review"),
      variant_button(size, button.Ghost, [], "Not now"),
      variant_button(size, button.Danger, [], "Delete build"),
    ]),
  ])
}

/// Busy and icon-only: the two states a toolbar or a form needs.
fn button_states() -> Element(Msg) {
  demo_block("Busy and icon-only", [
    html.div([attribute.class("demo-row")], [
      variant_button(button.Md, button.Solid, [button.busy()], "Deploying…"),
      variant_button(button.Md, button.Outline, [button.busy()], "Saving…"),
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: button.icon_only(label: "Copy link"),
        content: [actions.link([])],
      ),
      button.button(
        props: button.Props(variant: button.Outline, size: button.Md),
        attrs: button.icon_only(label: "Download"),
        content: [actions.download([])],
      ),
      button.button(
        props: button.Props(variant: button.Ghost, size: button.Lg),
        attrs: button.icon_only(label: "More actions"),
        content: [actions.more_horizontal([])],
      ),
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

fn email_field(model: Model) -> Element(Msg) {
  field.field(
    props: field.props(),
    attrs: [],
    id: "email",
    label: [text("Email")],
    help: [text("We only use it to send the receipt.")],
    error: email_error(model),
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

fn input_state_field(
  id: String,
  label: String,
  size: input.Size,
  field_props: field.Props,
  control_attrs: List(Attribute(Msg)),
  error: Option(List(Element(Msg))),
) -> Element(Msg) {
  field.field(
    props: field_props,
    attrs: [],
    id: id,
    label: [text(label)],
    help: [],
    error: error,
    control: fn(attrs) {
      input.input(
        props: input.Props(size: size),
        attrs: list.append(attrs, control_attrs),
      )
    },
  )
}

fn input_states_demo() -> Element(Msg) {
  demo_stack(
    "Sizes and states",
    [
      html.div([attribute.class("demo-grid demo-grid--2")], [
        input_state_field(
          "input-sm",
          "Small",
          input.Sm,
          field.props(),
          [attribute.placeholder("Small input")],
          None,
        ),
        input_state_field(
          "input-md",
          "Medium",
          input.Md,
          field.props(),
          [attribute.placeholder("Medium input")],
          None,
        ),
        input_state_field(
          "input-lg",
          "Large",
          input.Lg,
          field.props(),
          [attribute.placeholder("Large input")],
          None,
        ),
        input_state_field(
          "input-disabled",
          "Disabled",
          input.Md,
          field.Props(disabled: True),
          [attribute.value("Can't edit this")],
          None,
        ),
        input_state_field(
          "input-readonly",
          "Read-only",
          input.Md,
          field.props(),
          [attribute.readonly(True), attribute.value("Read, don't edit")],
          None,
        ),
        input_state_field(
          "input-invalid",
          "Invalid",
          input.Md,
          field.props(),
          [attribute.value("missing-at")],
          Some([text("That address has no @.")]),
        ),
      ]),
    ],
    "Disabled is wired by the field; read-only and invalid stay native input states.",
  )
}

fn textarea_state_field(
  id: String,
  label: String,
  size: textarea.Size,
  field_props: field.Props,
  control_attrs: List(Attribute(Msg)),
  value: String,
  error: Option(List(Element(Msg))),
) -> Element(Msg) {
  field.field(
    props: field_props,
    attrs: [],
    id: id,
    label: [text(label)],
    help: [],
    error: error,
    control: fn(attrs) {
      textarea.textarea(
        props: textarea.Props(size: size),
        attrs: list.append(attrs, control_attrs),
        value: value,
      )
    },
  )
}

fn textarea_states_demo() -> Element(Msg) {
  demo_stack(
    "Sizes and states",
    [
      html.div([attribute.class("demo-grid demo-grid--2")], [
        textarea_state_field(
          "textarea-sm",
          "Small",
          textarea.Sm,
          field.props(),
          [attribute.rows(2), attribute.placeholder("Small textarea")],
          "",
          None,
        ),
        textarea_state_field(
          "textarea-md",
          "Medium",
          textarea.Md,
          field.props(),
          [attribute.rows(3), attribute.placeholder("Medium textarea")],
          "",
          None,
        ),
        textarea_state_field(
          "textarea-lg",
          "Large",
          textarea.Lg,
          field.props(),
          [attribute.rows(4), attribute.placeholder("Large textarea")],
          "",
          None,
        ),
        textarea_state_field(
          "textarea-disabled",
          "Disabled",
          textarea.Md,
          field.Props(disabled: True),
          [attribute.rows(3)],
          "Can't edit this.",
          None,
        ),
        textarea_state_field(
          "textarea-readonly",
          "Read-only",
          textarea.Md,
          field.props(),
          [attribute.rows(3), attribute.readonly(True)],
          "Read, don't edit.",
          None,
        ),
        textarea_state_field(
          "textarea-invalid",
          "Invalid",
          textarea.Md,
          field.props(),
          [attribute.rows(3)],
          "Too short",
          Some([text("Add a short note for the courier.")]),
        ),
      ]),
    ],
    "Rows still control the visible height; size sets the minimum and text scale.",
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
  demo_block("Toggle group", [
    toggle_group.toggle_group(
      props: toggle_group.props(),
      attrs: [attribute.aria_label("Chart options")],
      content: [
        chart_toggle(model, "grid", "Grid"),
        chart_toggle(model, "labels", "Labels"),
        chart_toggle(model, "legend", "Legend"),
      ],
    ),
  ])
}

fn email_error(model: Model) -> Option(List(Element(Msg))) {
  case
    model.email_touched
    && model.email != ""
    && !string.contains(model.email, "@")
  {
    True -> Some([text("That address has no @.")])
    False -> None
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
        attrs: [event.on_click(ProgressStepped(-10))],
        content: [actions.minus([]), text("Upload 10% less")],
      ),
      html.span([attribute.class("card-meta")], [
        text(int.to_string(model.progress) <> "% of 80 photos"),
      ]),
      button.button(
        props: button.Props(variant: button.Outline, size: button.Sm),
        attrs: [event.on_click(ProgressStepped(10))],
        content: [actions.plus([]), text("Upload 10% more")],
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
      attrs: [
        event.on_keydown(fn(key) {
          TabKeyed("deploy-tab-", tabs.Horizontal, key)
        }),
      ],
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
      "Yes. Link a preset after gamut.min.css and set data-brand on <html> — the accent family remaps and the semantics follow.",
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
            "v0.3.0 — 43 components, 132 stroke + 24 soft icons, the locked token contract, and this showcase.",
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
          props: button.Props(..button.props(), variant: button.Danger),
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
          props: button.Props(..button.props(), variant: button.Danger),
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
    side: model.sheet_side,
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

const menu_items = ["Rename", "Duplicate", "Archive", "Delete"]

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
        item("Archive"),
        dropdown_menu.separator(),
        dropdown_menu.danger_item(
          attrs: [event.on_click(MenuChose("Delete"))],
          content: [text("Delete")],
        ),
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
  let prefix = case model.route {
    ComponentPage("pagination") -> "#/components/pagination/page-"
    _ -> "#data-page-"
  }
  html.div([attribute.class("demo-grid")], [
    pagination.pagination(
      props: pagination.props(),
      attrs: [],
      current: model.page,
      total: 24,
      href: fn(page) { prefix <> int.to_string(page) },
    ),
    html.p([attribute.class("card-meta")], [
      text("Showing page " <> int.to_string(model.page) <> " of 24."),
    ]),
  ])
}

// ——— 10. power patterns (v0.3) ——————————————————————————————————————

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
        selected: model.city_selected,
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
      navigation_menu.Page(navigation_menu.Link("Overview", "#start", True, "")),
      navigation_menu.Section("guides", "Guides", [
        navigation_menu.Link(
          "Theming",
          "#tokens",
          False,
          "Tokens, brands, and modes",
        ),
        navigation_menu.Link(
          "Motion",
          "#/guides",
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
        sidebar.Link("showcase.gleam", "#layout", True),
        sidebar.Link("reference.gleam", "#navigation", False),
        sidebar.Link("route.ffi.mjs", "#forms", False),
      ]),
    ],
    second: [
      html.pre(
        [
          attribute.class("code-block resizable-code"),
          // It scrolls, so the keyboard has to be able to reach it.
          attribute.tabindex(0),
          attribute.role("region"),
          attribute.aria_label("showcase.gleam"),
        ],
        [
          html.code([], [
            text("pub fn main() {\n  lustre.application(init, update, view)\n}"),
          ]),
        ],
      ),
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
        ..sidebar.toggle_attrs("project-sidebar", model.sidebar_open)
      ],
      content: [actions.sliders([]), text("Sidebar")],
    ),
    sidebar.layout(
      props: sidebar.Props(label: "Project"),
      attrs: [attribute.class("sidebar-demo")],
      id: "project-sidebar",
      open: model.sidebar_open,
      sidebar: [
        sidebar.links([
          sidebar.Link("Overview", "#start", True),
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

/// Previous / next component links at the foot of a page.
fn page_pager(slug: String) -> Element(Msg) {
  // The sidebar's order: group by group, by name inside each.
  let slugs =
    list.flat_map(reference.groups, fn(group) {
      list.map(reference.in_group(group.0), fn(entry) { entry.slug })
    })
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
            html.strong([], [text(reference.title(target))]),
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
      html.a([attribute.class("back-link"), attribute.href(url)], [
        text("WAI-ARIA APG: " <> name),
      ])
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
    "input" -> [email_field(model), input_states_demo()]
    "textarea" -> [notes_field(model), textarea_states_demo()]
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
      alerts_demo(model),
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

// ——— sections of the overview ———————————————————————————————————————

fn intro_section() -> Element(Msg) {
  let install = "gleam add gamut"
  let link_css = "<link rel=\"stylesheet\" href=\"/gamut.min.css\">"
  let quick =
    "import gamut/ui/button
import lustre/element/html
import lustre/event

button.button(
  props: button.Props(variant: button.Solid, size: button.Md),
  attrs: [event.on_click(Saved)],
  content: [html.text(\"Save\")],
)"
  html.section([attribute.id("start"), attribute.class("showcase-section")], [
    html.div([attribute.class("intro")], [
      html.h1([attribute.class("intro-lead")], [
        text(
          "Typed UI components and a design-token system for Gleam and Lustre.",
        ),
      ]),
      html.p([attribute.class("intro-body")], [
        text(
          int.to_string(
            list.length(
              list.filter(reference.all(), fn(entry) {
                entry.slug != "floating"
              }),
            ),
          )
          <> " accessible components, "
          <> int.to_string(list.length(icon_index.all()))
          <> " icons, and one token contract. Variants and sizes are types, so a wrong one does not compile. Everything on this site is the library itself, running.",
        ),
      ]),
      html.div([attribute.class("demo-row")], [
        html.a(
          [
            attribute.class("gamut-button gamut-button--solid gamut-button--md"),
            attribute.href("#/components"),
          ],
          [text("Browse components")],
        ),
        html.a(
          [
            attribute.class(
              "gamut-button gamut-button--outline gamut-button--md",
            ),
            attribute.href(repo_url),
          ],
          [text("GitHub"), navigation.external_link([])],
        ),
      ]),
    ]),
    html.div([attribute.class("demo-grid demo-grid--2")], [
      html.div([attribute.class("intro-step")], [
        html.h2([attribute.class("intro-step-title")], [text("1. Install")]),
        code_block(install, "the install command"),
        html.p([attribute.class("card-meta")], [
          text("Then serve one stylesheet from the package's priv/static:"),
        ]),
        code_block(link_css, "the stylesheet link"),
      ]),
      html.div([attribute.class("intro-step")], [
        html.h2([attribute.class("intro-step-title")], [
          text("2. Render a component"),
        ]),
        code_block(quick, "the quick start"),
      ]),
    ]),
    html.p([attribute.class("card-meta")], [
      text("Next: "),
      html.a([attribute.href("#tokens")], [text("the tokens")]),
      text(", "),
      html.a([attribute.href("#/components")], [text("every component")]),
      text(", or "),
      html.a([attribute.href("#/guides")], [
        text("theming, accessibility and motion"),
      ]),
      text("."),
    ]),
  ])
}

/// A code sample with a copy button above its corner, never over the code.
fn code_block(code: String, name: String) -> Element(Msg) {
  html.div([attribute.class("code-wrap")], [
    html.pre([attribute.class("code-block"), attribute.tabindex(0)], [
      html.code([], [text(code)]),
    ]),
    button.button(
      props: button.Props(variant: button.Outline, size: button.Sm),
      attrs: [
        attribute.class("code-copy"),
        attribute.aria_label("Copy " <> name),
        event.on_click(CodeCopied(code)),
      ],
      content: [actions.copy([]), text("Copy")],
    ),
  ])
}

fn actions_section() -> Element(Msg) {
  section(
    id: "actions",
    title: "Actions",
    intro: "Buttons start something: save, delete, open. Use one Solid per view, Danger for the confirming step of a destructive choice, and the quieter variants for everything else. Five variants × three sizes, all typed.",
    content: buttons_demo(),
  )
}

fn forms_section(model: Model) -> Element(Msg) {
  section(
    id: "forms",
    title: "Forms",
    intro: "Everything that collects input. A field wires its label, help and error to the control for you; type an address without an @ and leave the field to see the error replace the help line.",
    content: [
      html.div([attribute.class("demo-grid demo-grid--2")], [
        demo_block("Field and input", [email_field(model)]),
        demo_block("Textarea", [notes_field(model)]),
        demo_block("Label", [label_demo()]),
        demo_block("Select", [select_demo(model)]),
        demo_block("Combobox", [combobox_demo(model)]),
        demo_block("Date picker", [date_picker_demo(model)]),
        demo_block("Checkbox", [receipt_checkbox(model)]),
        demo_block("Switch", [autoplay_switch(model)]),
        demo_block("Radio", [shipping_group(model)]),
        demo_block("Slider", [slider_demo(model)]),
        demo_block("Toggle", [
          demo_stack(
            "Formatting",
            [toggle_demo(model)],
            "Each toggle keeps its own pressed state.",
          ),
        ]),
        chart_options(model),
      ]),
    ],
  )
}

fn data_section(model: Model) -> Element(Msg) {
  section(
    id: "data",
    title: "Data display",
    intro: "Components that show what is already there: status chips, people, rows of records, and the keys that act on them.",
    content: [
      demo_block("Badge", [badge_grid()]),
      demo_block("Card", [demo_card()]),
      demo_block("Avatar", [avatar_row()]),
      demo_block("Table", [table_demo(model)]),
      demo_block("Pagination", [pagination_demo(model)]),
      demo_block("Kbd", [kbd_line()]),
    ],
  )
}

fn alert_demo(
  t: tone.Tone,
  icon: Element(Msg),
  title: String,
  message: String,
) -> Element(Msg) {
  alert.alert(props: alert.Props(tone: t), attrs: [], content: [
    icon,
    alert.body(title: [text(title)], content: [text(message)]),
  ])
}

fn success_alert() -> Element(Msg) {
  alert.alert(props: alert.Props(tone: tone.Success), attrs: [], content: [
    status.check_circle([]),
    alert.body(title: [text("Saved")], content: [
      text("A receipt is on its way to your inbox."),
      alert.actions(attrs: [], content: [
        button.button(
          props: button.Props(variant: button.Outline, size: button.Sm),
          attrs: [
            event.on_click(ToastShown(tone.Info, "Receipt opened.")),
          ],
          content: [text("View receipt")],
        ),
      ]),
    ]),
  ])
}

fn warning_alert(model: Model) -> Element(Msg) {
  case model.notice_dismissed {
    True ->
      alert.alert(props: alert.Props(tone: tone.Neutral), attrs: [], content: [
        status.bell([]),
        alert.body(title: [text("Warning dismissed")], content: [
          text("The contrast warning is hidden."),
          alert.actions(attrs: [], content: [
            button.button(
              props: button.Props(variant: button.Outline, size: button.Sm),
              attrs: [event.on_click(NoticeReset)],
              content: [text("Show it again")],
            ),
          ]),
        ]),
      ])
    False ->
      alert.alert(props: alert.Props(tone: tone.Warning), attrs: [], content: [
        status.alert_triangle([]),
        alert.body(title: [text("Check the contrast")], content: [
          text("This text and background pair fails AA below text-sm."),
        ]),
        alert.dismiss(
          attrs: [],
          label: "Dismiss contrast warning",
          on_press: NoticeDismissed,
        ),
      ])
  }
}

fn alerts_demo(model: Model) -> Element(Msg) {
  html.div([attribute.class("demo-grid demo-grid--cards")], [
    alert_demo(
      tone.Neutral,
      status.bell([]),
      "Heads up",
      "The icon catalog grew by 40 glyphs this release.",
    ),
    alert_demo(
      tone.Primary,
      status.sparkles([]),
      "New default face",
      "Instrument Sans ships by default. Swap it through --gamut-font-ui.",
    ),
    success_alert(),
    warning_alert(model),
    alert_demo(
      tone.Danger,
      status.x_circle([]),
      "Deploy failed",
      "Three tokens resolved to empty strings.",
    ),
    alert_demo(
      tone.Info,
      status.info_circle([]),
      "Good to know",
      "Dark mode swaps the primitive scales. There is no second stylesheet.",
    ),
  ])
}

fn feedback_section(model: Model) -> Element(Msg) {
  section(
    id: "feedback",
    title: "Feedback",
    intro: "Tell people what happened and what is happening: alerts for messages that stay, toasts for ones that pass, and progress, spinners and skeletons while they wait.",
    content: [
      demo_block("Alert", [alerts_demo(model)]),
      html.div([attribute.class("demo-grid demo-grid--2")], [
        demo_block("Toast", [
          demo_stack(
            "Notifications",
            [toast_demo()],
            "Errors stay until dismissed; the rest leave after 6 seconds.",
          ),
        ]),
        demo_block("Progress", [progress_demo(model)]),
        demo_block("Spinner", [spinner_row()]),
        demo_block("Skeleton", [skeleton_demo()]),
      ]),
    ],
  )
}

fn overlays_section(model: Model) -> Element(Msg) {
  section(
    id: "overlays",
    title: "Overlays",
    intro: "Content that appears above the page. Dialogs and sheets hold focus until they close; popovers, menus, tooltips and hover cards are anchored to their trigger and flip at the viewport edge.",
    content: [
      demo_block("Dialog, alert dialog and sheet", [
        html.div([attribute.class("demo-row")], [
          open_button(DialogOpened, "Open dialog"),
          open_button(AlertDialogOpened, "Open alert dialog"),
          open_button(SheetOpened, "Open sheet"),
        ]),
      ]),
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
        demo_block("Tooltip", [tooltip_demo(model)]),
        demo_block("Hover card", [
          demo_stack(
            "Reviewer",
            [hover_card_demo(model)],
            "Hover or focus the name for a preview.",
          ),
        ]),
        demo_block("Command palette", [
          demo_stack(
            "Run a command",
            [palette_demo()],
            "Or press ⌘K / Ctrl+K anywhere on the site.",
          ),
        ]),
      ]),
      demo_block("Context menu", [context_menu_demo(model)]),
    ],
  )
}

fn navigation_section(model: Model) -> Element(Msg) {
  section(
    id: "navigation",
    title: "Navigation",
    intro: "Ways to move between views and show where you are: tabs inside a page, a breadcrumb above it, a menu bar across the site, and a sidebar beside it.",
    content: [
      demo_block("Tabs", [tabs_demo(model)]),
      demo_block("Breadcrumb", [breadcrumb_demo()]),
      demo_block("Navigation menu", [navigation_demo(model)]),
      demo_block("Sidebar", [sidebar_demo(model)]),
    ],
  )
}

fn layout_section(model: Model) -> Element(Msg) {
  section(
    id: "layout",
    title: "Layout",
    intro: "Structure for a page: sections that open and close, dividers, panels the reader can resize, and regions that scroll on their own.",
    content: [
      demo_block("Accordion", [accordion_demo(model)]),
      demo_block("Collapsible", [collapsibles_demo(model)]),
      demo_block("Separator", [separators_demo()]),
      demo_block("Resizable", [resizable_demo(model)]),
      demo_block("Scroll area", [scroll_area_demo()]),
    ],
  )
}

// ——— icons ————————————————————————————————————————————————————————————

/// The catalogue: one button per icon, grouped by category module. A
/// press copies the call, `category.name([])`. Stroke is the full set;
/// Soft is the piloted companion style. Animate is opt-in because motion
/// is a prop, not a default.
fn icons_section(model: Model) -> Element(Msg) {
  let query = string.lowercase(string.trim(model.icon_query))
  let stroke_entries =
    list.map(list.zip(icon_index.all(), catalog.all()), fn(pair) {
      let #(#(category, name, function, has_motion), icon) = pair
      #(category, name, function, has_motion, icon.render)
    })
  let soft_entries =
    list.map(list.zip(icon_index.soft_all(), soft_catalog.all()), fn(pair) {
      let #(#(category, name, function, has_motion), icon) = pair
      #(category, name, function, has_motion, icon.render)
    })
  let entries = case model.icon_style {
    Stroke -> stroke_entries
    Soft -> soft_entries
  }
  let module_base = case model.icon_style {
    Stroke -> "gamut/ui/icons/"
    Soft -> "gamut/ui/icons/soft/"
  }
  let matches =
    list.filter(entries, fn(entry) {
      let #(category, name, _, _, _) = entry
      query == ""
      || string.contains(name, query)
      || string.contains(category, query)
    })
  let groups =
    list.chunk(matches, fn(entry) {
      let #(category, _, _, _, _) = entry
      category
    })
  let motion_attrs = case model.icons_animated {
    True -> [icon.animated()]
    False -> []
  }
  let icon_attrs = [
    attribute.style("font-size", int.to_string(model.icon_size) <> "px"),
    ..motion_attrs
  ]
  let cell = fn(
    entry: #(
      String,
      String,
      String,
      Bool,
      fn(List(Attribute(Msg))) -> Element(Msg),
    ),
  ) {
    let #(category, name, function, has_motion, render) = entry
    let args = case model.icons_animated && has_motion {
      True -> "[icon.animated()]"
      False -> "[]"
    }
    let call = category <> "." <> function <> "(" <> args <> ")"
    html.li([], [
      html.button(
        [
          attribute.type_("button"),
          attribute.class("icon-cell"),
          attribute.title("Copy " <> call),
          event.on_click(CodeCopied(call)),
        ],
        [
          render(icon_attrs),
          html.span([attribute.class("icon-name")], [text(name)]),
        ],
      ),
    ])
  }
  let count = list.length(matches)
  let total = list.length(entries)
  let style_name = case model.icon_style {
    Stroke -> "stroke"
    Soft -> "soft pilot"
  }
  section(
    id: "icons",
    title: "Icons",
    intro: int.to_string(total)
      <> " "
      <> style_name
      <> " icons, drawn on one 24 px grid. An icon is a 1em square in the text color. Press one to copy its call; import its module from "
      <> module_base
      <> ". Soft is a piloted second tone style; Animate opts in to the icons that carry a motion. Preview them at 16, 20 or 24 px.",
    content: [
      html.div([attribute.class("filter-row")], [
        label.label(
          props: label.props(),
          attrs: [],
          for: "icon-filter",
          content: [
            text("Filter icons"),
          ],
        ),
        input.input(props: input.props(), attrs: [
          attribute.id("icon-filter"),
          attribute.type_("search"),
          attribute.placeholder("Name or category, such as arrow or media"),
          attribute.value(model.icon_query),
          event.on_input(IconQueryChanged),
        ]),
        html.p([attribute.class("card-meta"), attribute.role("status")], [
          text(case count {
            0 -> "No icon matches. Try a category name, such as status."
            1 -> "1 icon"
            n -> int.to_string(n) <> " icons"
          }),
        ]),
      ]),
      html.div([attribute.class("icon-controls")], [
        toggle_group.toggle_group(
          props: toggle_group.props(),
          attrs: [attribute.aria_label("Icon style")],
          content: [
            icon_style_toggle(model, Stroke, "Stroke"),
            icon_style_toggle(model, Soft, "Soft pilot"),
          ],
        ),
        toggle_group.toggle_group(
          props: toggle_group.props(),
          attrs: [attribute.aria_label("Icon preview size")],
          content: [
            icon_size_toggle(model, 16),
            icon_size_toggle(model, 20),
            icon_size_toggle(model, 24),
          ],
        ),
        toggle.toggle(
          props: toggle.Props(..toggle.props(), size: toggle.Sm),
          attrs: [event.on_click(IconsAnimatedToggled)],
          pressed: model.icons_animated,
          content: [text("Animate")],
        ),
      ]),
      ..list.map(groups, fn(group) {
        let category = case group {
          [#(category, _, _, _, _), ..] -> category
          [] -> ""
        }
        html.div([attribute.class("icon-group")], [
          html.h3([attribute.class("icon-group-title")], [
            text(string.capitalise(category)),
            html.code([], [text(module_base <> category)]),
          ]),
          html.ul([attribute.class("icon-grid")], list.map(group, cell)),
        ])
      })
    ],
  )
}

fn icon_size_toggle(model: Model, size: Int) -> Element(Msg) {
  toggle_group.toggle(
    props: toggle_group.ToggleProps(size: toggle_group.Sm),
    attrs: [event.on_click(IconSizeSet(size))],
    pressed: model.icon_size == size,
    content: [text(int.to_string(size) <> " px")],
  )
}

fn icon_style_toggle(
  model: Model,
  style: IconStyle,
  label: String,
) -> Element(Msg) {
  toggle_group.toggle(
    props: toggle_group.ToggleProps(size: toggle_group.Sm),
    attrs: [event.on_click(IconStyleSet(style))],
    pressed: model.icon_style == style,
    content: [text(label)],
  )
}

// ——— guides ———————————————————————————————————————————————————————————

const guides = [
  #(
    "theming",
    "Theming",
    "Light and dark modes, the System default, brand presets, and building your own brand from one hue.",
  ),
  #(
    "accessibility",
    "Accessibility",
    "What each component does for keyboard and screen-reader users, and what stays your job.",
  ),
  #(
    "motion",
    "Motion",
    "The duration and easing tokens, when a component may animate, and how reduced motion is honored.",
  ),
  #(
    "icons",
    "Icons",
    "The drawing grammar, the category modules, sizing and color, and how to add an icon.",
  ),
  #(
    "recipes",
    "Recipes",
    "Do/don't guidance and copy-paste-ready wiring for validation, comboboxes, menus, dialogs, date pickers, and toasts.",
  ),
  #(
    "stability",
    "Stability",
    "What is covered by semantic versioning: module APIs, class names, and token names.",
  ),
]

fn guides_page() -> Element(Msg) {
  html.main(main_attrs("showcase-main page-enter"), [
    html.section([attribute.class("showcase-section")], [
      page_heading("Guides"),
      html.p([attribute.class("showcase-section-intro")], [
        text(
          "The written documentation. Each guide opens on GitHub; the contract behind all of them is DESIGN.md.",
        ),
      ]),
      html.ul(
        [attribute.class("guide-list")],
        list.append(
          list.map(guides, fn(guide) {
            let #(file, title, summary) = guide
            guide_card(
              repo_url <> "/blob/main/pages/" <> file <> ".md",
              title,
              summary,
            )
          }),
          [
            guide_card(
              repo_url <> "/blob/main/DESIGN.md",
              "Design contract",
              "The token layers, the color scales, the type and space scales, and the gates every change must pass.",
            ),
            guide_card(
              "https://hexdocs.pm/gamut/",
              "API reference",
              "Every module, type and function, generated from the source.",
            ),
          ],
        ),
      ),
    ]),
  ])
}

fn guide_card(href: String, title: String, summary: String) -> Element(Msg) {
  html.li([], [
    html.a([attribute.class("guide-card"), attribute.href(href)], [
      html.span([attribute.class("guide-card-title")], [
        text(title),
        navigation.external_link([]),
      ]),
      html.span([attribute.class("card-meta")], [text(summary)]),
    ]),
  ])
}

// ——— component index and pages ————————————————————————————————————————

fn component_index(model: Model) -> Element(Msg) {
  let query = string.lowercase(string.trim(model.index_query))
  let matches = fn(entry: Entry) {
    query == ""
    || string.contains(string.lowercase(reference.title(entry.slug)), query)
    || string.contains(entry.slug, query)
    || string.contains(string.lowercase(entry.summary), query)
  }
  let groups =
    list.filter_map(reference.groups, fn(group) {
      case list.filter(reference.in_group(group.0), matches) {
        [] -> Error(Nil)
        entries -> Ok(#(group, entries))
      }
    })
  html.main(main_attrs("showcase-main page-enter"), [
    html.section([attribute.class("showcase-section")], [
      page_heading("Components"),
      html.p([attribute.class("showcase-section-intro")], [
        text(
          "One page per component: live demos of every variant and state, the code, the options, the keyboard contract, and the tokens it reads.",
        ),
      ]),
      html.div([attribute.class("filter-row")], [
        label.label(
          props: label.props(),
          attrs: [],
          for: "index-filter",
          content: [
            text("Filter components"),
          ],
        ),
        input.input(props: input.props(), attrs: [
          attribute.id("index-filter"),
          attribute.type_("search"),
          attribute.placeholder("Name or purpose, such as menu or date"),
          attribute.value(model.index_query),
          event.on_input(IndexQueryChanged),
        ]),
        html.p([attribute.class("card-meta"), attribute.role("status")], [
          text(case groups {
            [] -> "No component matches “" <> model.index_query <> "”."
            _ -> ""
          }),
        ]),
      ]),
      ..list.map(groups, fn(pair) {
        let #(#(id, title), entries) = pair
        html.section([attribute.class("index-group")], [
          html.h2([attribute.id("index-" <> id)], [text(title)]),
          html.ul(
            [attribute.class("component-index")],
            list.map(entries, fn(entry) {
              html.li([], [
                html.a(
                  [
                    attribute.class("index-card"),
                    attribute.href("#/components/" <> entry.slug),
                  ],
                  [
                    html.span([attribute.class("index-card-title")], [
                      text(reference.title(entry.slug)),
                    ]),
                    html.span([attribute.class("card-meta")], [
                      text(entry.summary),
                    ]),
                  ],
                ),
              ])
            }),
          ),
        ])
      })
    ]),
  ])
}

fn component_page(model: Model, slug: String) -> Element(Msg) {
  // An unknown module has no neighbors: no pager.
  let body = case reference.find(slug) {
    Ok(entry) ->
      list.append(component_page_body(model, entry), [page_pager(slug)])
    Error(Nil) -> [
      page_heading("No such component"),
      html.p([], [
        text("There is no gamut/ui/" <> slug <> " module. "),
        html.a([attribute.href("#/components")], [text("See every component.")]),
      ]),
    ]
  }
  html.main(main_attrs("showcase-main page-enter"), [
    // Below the sidebar's breakpoint this menu is the component nav.
    html.div([attribute.class("page-jump")], [
      label.label(props: label.props(), attrs: [], for: "page-jump", content: [
        text("Component"),
      ]),
      html.select(
        [
          attribute.id("page-jump"),
          attribute.class("gamut-input gamut-input--md"),
          event.on_change(fn(value) { Navigate("#/components/" <> value) }),
        ],
        list.map(reference.groups, fn(group) {
          html.optgroup(
            [attribute.attribute("label", group.1)],
            list.map(reference.in_group(group.0), fn(entry) {
              html.option(
                [
                  attribute.value(entry.slug),
                  attribute.selected(entry.slug == slug),
                ],
                reference.title(entry.slug),
              )
            }),
          )
        }),
      ),
    ]),
    sidebar.layout(
      props: sidebar.Props(label: "Components"),
      attrs: [attribute.class("page-layout")],
      id: "component-nav",
      open: True,
      sidebar: list.flat_map(reference.groups, fn(group) {
        [
          html.p([attribute.class("sidebar-group")], [text(group.1)]),
          sidebar.links(
            list.map(reference.in_group(group.0), fn(entry) {
              sidebar.Link(
                reference.title(entry.slug),
                "#/components/" <> entry.slug,
                entry.slug == slug,
              )
            }),
          ),
        ]
      }),
      content: [
        html.article([attribute.class("showcase-section component-page")], body),
      ],
    ),
  ])
}

fn component_page_body(model: Model, entry: Entry) -> List(Element(Msg)) {
  let variants = case variants_demo(model, entry.slug) {
    [] -> []
    blocks -> [
      html.section([attribute.class("page-part")], [
        html.h2([], [text("Variants and states")]),
        html.div([attribute.class("page-demo")], blocks),
      ]),
    ]
  }
  let options = case reference.options(entry.slug) {
    [] -> []
    rows -> [
      html.section([attribute.class("page-part")], [
        html.h2([], [text("Options")]),
        table.table(
          props: table.Props(density: table.Compact, striped: False),
          attrs: [],
          id: "options-" <> entry.slug,
          caption: [
            text(
              "Typed options of "
              <> entry.slug
              <> ". Everything else goes through attrs.",
            ),
          ],
          head: [
            table.row([], [
              table.header([], [text("Option")]),
              table.header([], [text("Values")]),
              table.header([], [text("Default")]),
            ]),
          ],
          body: list.map(rows, fn(row) {
            table.row([], [
              table.row_header([], [html.code([], [text(row.0)])]),
              table.cell([], [text(row.1)]),
              table.cell([], [text(row.2)]),
            ])
          }),
        ),
      ]),
    ]
  }
  list.flatten([
    [
      html.a([attribute.class("back-link"), attribute.href("#/components")], [
        navigation.arrow_left([]),
        text("All components"),
      ]),
      page_heading(reference.title(entry.slug)),
      html.p([attribute.class("showcase-section-intro")], [text(entry.summary)]),
      html.dl([attribute.class("component-meta")], [
        html.dt([], [text("Module")]),
        html.dd([], [html.code([], [text("gamut/ui/" <> entry.slug)])]),
        html.dt([], [text("Pattern")]),
        html.dd([], [pattern_view(entry.pattern)]),
        html.dt([], [text("Stylesheet")]),
        html.dd([], [
          html.code([], [text("components/" <> entry.css <> ".css")]),
        ]),
      ]),
      html.section([attribute.class("page-part")], [
        html.h2([], [text("Demo")]),
        html.div(
          [attribute.class("page-demo")],
          component_demo(model, entry.slug),
        ),
      ]),
    ],
    variants,
    [
      html.section([attribute.class("page-part")], [
        html.h2([], [text("Usage")]),
        code_block("import gamut/ui/" <> entry.slug, "the import line"),
        code_block(entry.code, "the " <> entry.slug <> " example"),
      ]),
    ],
    options,
    [
      html.section([attribute.class("page-part")], [
        html.h2([], [text("Keyboard")]),
        keys_view(entry.slug),
      ]),
      html.section([attribute.class("page-part")], [
        html.h2([], [text("Tokens")]),
        tokens_view(model.page_tokens),
      ]),
    ],
  ])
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
            // One cap per key: "Enter, Space" is two keys.
            table.row_header(
              [],
              string.split(pair.0, ", ")
                |> list.map(fn(key) { kbd.kbd([], [text(key)]) })
                |> list.intersperse(text(" ")),
            ),
            table.cell([], [text(pair.1)]),
          ])
        }),
      )
  }
}

/// The options the main demo does not show: every size, orientation and
/// state a module ships. Static, so each page can show them all at once.
fn variants_demo(model: Model, slug: String) -> List(Element(Msg)) {
  let row = fn(content: List(Element(Msg))) {
    html.div([attribute.class("demo-row")], content)
  }
  let stack = fn(content: List(Element(Msg))) {
    html.div([attribute.class("demo-grid variant-stack")], content)
  }
  case slug {
    "field" -> [
      demo_block("Disabled", [
        field.field(
          props: field.Props(disabled: True),
          attrs: [],
          id: "field-disabled",
          label: [text("Workspace name")],
          help: [text("Only an owner can rename the workspace.")],
          error: None,
          control: fn(attrs) {
            input.input(
              props: input.props(),
              attrs: list.append(attrs, [attribute.value("Northwind")]),
            )
          },
        ),
      ]),
      demo_block("Invalid", [
        field.field(
          props: field.props(),
          attrs: [],
          id: "field-invalid",
          label: [text("Team size")],
          help: [text("A whole number.")],
          error: Some([text("Enter a number between 1 and 500.")]),
          control: fn(attrs) {
            input.input(
              props: input.props(),
              attrs: list.append(attrs, [attribute.value("many")]),
            )
          },
        ),
      ]),
    ]
    "label" -> [
      demo_block("Disabled", [
        html.div([attribute.class("demo-stack")], [
          label.label(
            props: label.Props(..label.props(), disabled: True),
            attrs: [],
            for: "label-disabled",
            content: [text("Billing email")],
          ),
          input.input(props: input.props(), attrs: [
            attribute.id("label-disabled"),
            attribute.disabled(True),
            attribute.value("billing@northwind.example"),
          ]),
        ]),
      ]),
    ]
    "checkbox" -> [
      demo_block("Sizes", [
        row([
          static_checkbox(checkbox.Sm, True, False, "Small"),
          static_checkbox(checkbox.Md, True, False, "Medium"),
          static_checkbox(checkbox.Lg, True, False, "Large"),
        ]),
      ]),
      demo_block("States", [
        row([
          static_checkbox(checkbox.Md, False, False, "Unchecked"),
          static_checkbox(checkbox.Md, True, False, "Checked"),
          static_checkbox(checkbox.Md, False, True, "Disabled"),
          static_checkbox(checkbox.Md, True, True, "Disabled, checked"),
        ]),
      ]),
    ]
    "switch" -> [
      demo_block("Sizes", [
        row([
          static_switch(switch.Sm, True, False, "Small"),
          static_switch(switch.Md, True, False, "Medium"),
          static_switch(switch.Lg, True, False, "Large"),
        ]),
      ]),
      demo_block("States", [
        row([
          static_switch(switch.Md, False, False, "Off"),
          static_switch(switch.Md, True, False, "On"),
          static_switch(switch.Md, False, True, "Disabled"),
          static_switch(switch.Md, True, True, "Disabled, on"),
        ]),
      ]),
    ]
    "radio" -> [
      demo_block("Inline, three sizes", [
        radio.group(
          props: radio.GroupProps(orientation: radio.Inline),
          attrs: [],
          legend: [text("Density")],
          content: [
            static_radio("static-density", radio.Sm, True, False, "Small"),
            static_radio("static-density", radio.Md, False, False, "Medium"),
            static_radio("static-density", radio.Lg, False, False, "Large"),
          ],
        ),
      ]),
      demo_block("Disabled", [
        radio.group(
          props: radio.GroupProps(orientation: radio.Inline),
          attrs: [],
          legend: [text("Plan (locked)")],
          content: [
            static_radio("static-plan", radio.Md, True, True, "Team"),
            static_radio("static-plan", radio.Md, False, True, "Business"),
          ],
        ),
      ]),
    ]
    "toggle" -> [
      demo_block("Outline, three sizes", [
        row([
          preview_toggle(
            model,
            "toggle-sm",
            toggle.Outline,
            toggle.Sm,
            False,
            "Small",
          ),
          preview_toggle(
            model,
            "toggle-md",
            toggle.Outline,
            toggle.Md,
            False,
            "Medium",
          ),
          preview_toggle(
            model,
            "toggle-lg",
            toggle.Outline,
            toggle.Lg,
            False,
            "Large",
          ),
          preview_toggle(
            model,
            "toggle-dis",
            toggle.Outline,
            toggle.Md,
            True,
            "Disabled",
          ),
        ]),
      ]),
    ]
    "toggle_group" -> [
      demo_block("Stacked", [
        toggle_group.toggle_group(
          props: toggle_group.Props(orientation: toggle_group.Stacked),
          attrs: [attribute.aria_label("Chart options, stacked")],
          content: [
            chart_toggle(model, "grid", "Grid"),
            chart_toggle(model, "labels", "Labels"),
            chart_toggle(model, "legend", "Legend"),
          ],
        ),
      ]),
      demo_block("Sizes", [
        row(
          list.map(
            [
              #(toggle_group.Sm, "Small"),
              #(toggle_group.Md, "Medium"),
              #(toggle_group.Lg, "Large"),
            ],
            fn(pair) {
              let on_key = "tg-" <> pair.1
              let off_key = "tg-off-" <> pair.1
              toggle_group.toggle_group(
                props: toggle_group.props(),
                attrs: [attribute.aria_label(pair.1 <> " toggle group")],
                content: [
                  toggle_group.toggle(
                    props: toggle_group.ToggleProps(size: pair.0),
                    attrs: [event.on_click(PreviewToggled(on_key))],
                    pressed: set.contains(model.preview_toggles, on_key),
                    content: [text(pair.1)],
                  ),
                  toggle_group.toggle(
                    props: toggle_group.ToggleProps(size: pair.0),
                    attrs: [event.on_click(PreviewToggled(off_key))],
                    pressed: set.contains(model.preview_toggles, off_key),
                    content: [text("Off")],
                  ),
                ],
              )
            },
          ),
        ),
      ]),
    ]
    "slider" -> [
      demo_block("Disabled", [
        slider.slider(
          props: slider.props(),
          attrs: [
            attribute.aria_label("Locked volume"),
            attribute.disabled(True),
          ],
          min: 0,
          max: 100,
          step: 5,
          value: 30,
        ),
      ]),
    ]
    "progress" -> [
      demo_block("Small", [
        stack([
          progress.progress(
            props: progress.Props(..progress.props(), size: progress.Sm),
            attrs: [attribute.aria_label("Storage used")],
            value: 65,
            max: 100,
          ),
          progress.progress(
            props: progress.Props(
              mode: progress.Indeterminate,
              size: progress.Sm,
            ),
            attrs: [attribute.aria_label("Syncing")],
            value: 0,
            max: 100,
          ),
        ]),
      ]),
    ]
    "table" -> [
      demo_block("Compact and striped", [
        table.table(
          props: table.Props(density: table.Compact, striped: True),
          attrs: [],
          id: "invoices-compact",
          caption: [text("Invoices, March (compact)")],
          head: [
            table.row([], [
              table.header([], [text("Number")]),
              table.header([], [text("Client")]),
              table.header([attribute.class("gamut-table__number")], [
                text("Amount"),
              ]),
            ]),
          ],
          body: list.map(invoices, fn(invoice) {
            let #(number, client, amount) = invoice
            table.row([], [
              table.row_header([], [text(number)]),
              table.cell([], [text(client)]),
              table.number_cell([], [text("$" <> amount)]),
            ])
          }),
        ),
      ]),
    ]
    "tooltip" -> [
      demo_block("Bottom", [
        tooltip.tooltip(
          props: tooltip.Props(
            id: "tip-bottom",
            placement: tooltip.Bottom,
            dismissed: False,
          ),
          attrs: [],
          label: "Opens below when there is no room above",
          content: [
            button.button(
              props: button.Props(variant: button.Outline, size: button.Sm),
              attrs: [attribute.attribute("aria-describedby", "tip-bottom")],
              content: [text("Hover or focus me")],
            ),
          ],
        ),
      ]),
    ]
    "sheet" -> [
      demo_block("Sides", [
        row([
          open_button(SheetOpenedAt(sheet.Left), "Open on the left"),
          open_button(SheetOpenedAt(sheet.Right), "Open on the right"),
          open_button(SheetOpenedAt(sheet.Bottom), "Open at the bottom"),
        ]),
      ]),
    ]
    "tabs" -> [demo_block("Vertical", [vertical_tabs(model)])]
    "badge" -> [
      demo_block("Small", [
        row(
          list.map(
            [tone.Neutral, tone.Primary, tone.Success, tone.Danger],
            fn(t) {
              badge.badge(
                props: badge.Props(
                  variant: badge.Subtle,
                  tone: t,
                  size: badge.Sm,
                ),
                attrs: [],
                content: [text("Small")],
              )
            },
          ),
        ),
      ]),
    ]
    _ -> []
  }
}

fn static_checkbox(
  size: checkbox.Size,
  checked: Bool,
  disabled: Bool,
  label: String,
) -> Element(Msg) {
  checkbox.labeled(
    props: checkbox.Props(size: size),
    attrs: [attribute.disabled(disabled)],
    checked: checked,
    content: [text(label)],
  )
}

fn static_switch(
  size: switch.Size,
  checked: Bool,
  disabled: Bool,
  label: String,
) -> Element(Msg) {
  switch.labeled(
    props: switch.Props(size: size),
    attrs: [attribute.disabled(disabled)],
    checked: checked,
    content: [text(label)],
  )
}

fn static_radio(
  group_name: String,
  size: radio.Size,
  checked: Bool,
  disabled: Bool,
  label: String,
) -> Element(Msg) {
  radio.labeled(
    props: radio.Props(size: size),
    attrs: [
      attribute.name(group_name),
      attribute.disabled(disabled),
    ],
    checked: checked,
    content: [text(label)],
  )
}

fn preview_toggle(
  model: Model,
  key: String,
  variant: toggle.Variant,
  size: toggle.Size,
  disabled: Bool,
  label: String,
) -> Element(Msg) {
  let pressed = case disabled {
    True -> True
    False -> set.contains(model.preview_toggles, key)
  }
  toggle.toggle(
    props: toggle.Props(variant: variant, size: size),
    attrs: [
      attribute.disabled(disabled),
      event.on_click(PreviewToggled(key)),
    ],
    pressed: pressed,
    content: [text(label)],
  )
}

/// The tabs demo again, vertical: the same model, so both stay in step.
fn vertical_tabs(model: Model) -> Element(Msg) {
  let props = tabs.Props(orientation: tabs.Vertical)
  let id = fn(index: Int) { "side-tab-" <> int.to_string(index) }
  let panel_id = fn(index: Int) { "side-panel-" <> int.to_string(index) }
  html.div([attribute.class("vertical-tabs")], [
    tabs.tablist(
      props: props,
      attrs: [
        event.on_keydown(fn(key) { TabKeyed("side-tab-", tabs.Vertical, key) }),
      ],
      content: list.index_map(["Overview", "Logs", "History"], fn(label, index) {
        tabs.tab(
          props: props,
          attrs: [event.on_click(TabClicked(index))],
          id: id(index),
          controls: panel_id(index),
          selected: model.tab == index,
          content: [text(label)],
        )
      }),
    ),
    ..list.index_map(
      [
        "Three instances, all healthy.",
        "No warnings in the last deploy.",
        "Rolled back twice this quarter.",
      ],
      fn(body, index) {
        tabs.panel(
          props: props,
          attrs: [attribute.id(panel_id(index))],
          labelled_by: id(index),
          active: model.tab == index,
          content: [text(body)],
        )
      },
    )
  ])
}
