//// The component reference: one entry per `gamut/ui` module. Each
//// component page pairs this data with the live demo from the showcase
//// and with the tokens that the page reads from the component's own
//// stylesheet at runtime, so the token list cannot go out of date.

import gleam/list
import gleam/string

/// The accessibility basis of a component.
pub type Pattern {
  /// A WAI-ARIA Authoring Practices pattern.
  Apg(name: String, url: String)
  /// A native HTML element supplies the semantics.
  Native(element: String)
  /// No APG pattern applies.
  NoPattern(note: String)
}

pub type Entry {
  Entry(
    /// The module name under `gamut/ui/`, and the page's route.
    slug: String,
    /// The section of the overview page that holds the demo.
    group: String,
    summary: String,
    pattern: Pattern,
    /// The stylesheet under `priv/static/components/`.
    css: String,
    code: String,
  )
}

const apg = "https://www.w3.org/WAI/ARIA/apg/patterns/"

pub fn all() -> List(Entry) {
  [
    Entry(
      slug: "button",
      group: "actions",
      summary: "Five variants × three sizes, typed so that an invalid pair does not compile.",
      pattern: Native("<button>"),
      css: "button",
      code: "button.button(
  props: button.Props(variant: button.Outline, size: button.Sm),
  attrs: [event.on_click(Saved)],
  content: [html.text(\"Save\")],
)",
    ),
    Entry(
      slug: "field",
      group: "forms",
      summary: "Label, help, and error wiring around any control, through a control callback.",
      pattern: Apg(
        "Names and Descriptions",
        "https://www.w3.org/WAI/ARIA/apg/practices/names-and-descriptions/",
      ),
      css: "field",
      code: "field.field(
  props: field.props(),
  attrs: [],
  id: \"email\",
  label: [html.text(\"Email\")],
  help: [html.text(\"We only use it to send the receipt.\")],
  error: None,
  control: fn(attrs) { input.input(props: input.props(), attrs: attrs) },
)",
    ),
    Entry(
      slug: "input",
      group: "forms",
      summary: "A native text input that reads the semantic tokens.",
      pattern: Native("<input>"),
      css: "input",
      code: "input.input(
  props: input.props(),
  attrs: [attribute.type_(\"email\"), event.on_input(EmailChanged)],
)",
    ),
    Entry(
      slug: "textarea",
      group: "forms",
      summary: "A native multi-line input with a controlled value.",
      pattern: Native("<textarea>"),
      css: "textarea",
      code: "textarea.textarea(
  props: textarea.props(),
  attrs: [attribute.rows(4), event.on_input(NotesChanged)],
  value: model.notes,
)",
    ),
    Entry(
      slug: "kbd",
      group: "data",
      summary: "A keyboard key, for shortcut hints in running text.",
      pattern: Native("<kbd>"),
      css: "kbd",
      code: "html.p([], [
  html.text(\"Press \"),
  kbd.kbd([], [html.text(\"⌘\")]),
  kbd.kbd([], [html.text(\"K\")]),
])",
    ),
    Entry(
      slug: "checkbox",
      group: "forms",
      summary: "A native dual-state checkbox, with an optional label wrapper.",
      pattern: Apg("Checkbox", apg <> "checkbox/"),
      css: "checkbox",
      code: "checkbox.labeled(
  props: checkbox.props(),
  attrs: [event.on_check(ReceiptChanged)],
  checked: model.receipt,
  content: [html.text(\"Email me a receipt\")],
)",
    ),
    Entry(
      slug: "radio",
      group: "forms",
      summary: "Native radios that share a name, grouped by a fieldset and legend.",
      pattern: Apg("Radio Group", apg <> "radio/"),
      css: "radio",
      code: "radio.group(
  props: radio.group_props(),
  attrs: [],
  legend: [html.text(\"Shipping speed\")],
  content: [
    radio.labeled(
      props: radio.props(),
      attrs: [attribute.name(\"speed\"), attribute.value(\"express\")],
      checked: model.shipping == \"express\",
      content: [html.text(\"Express\")],
    ),
  ],
)",
    ),
    Entry(
      slug: "switch",
      group: "forms",
      summary: "An on/off control: a native checkbox with role=\"switch\".",
      pattern: Apg("Switch", apg <> "switch/"),
      css: "switch",
      code: "switch.labeled(
  props: switch.props(),
  attrs: [event.on_check(AutoplayChanged)],
  checked: model.autoplay,
  content: [html.text(\"Autoplay video previews\")],
)",
    ),
    Entry(
      slug: "toggle_group",
      group: "forms",
      summary: "Toggle buttons with aria-pressed, single or multiple selection.",
      pattern: Apg("Button (toggle)", apg <> "button/"),
      css: "toggle-group",
      code: "toggle_group.toggle_group(
  props: toggle_group.props(),
  attrs: [attribute.aria_label(\"Chart options\")],
  content: [
    toggle_group.toggle(
      props: toggle_group.toggle_props(),
      attrs: [event.on_click(GridToggled)],
      pressed: model.grid,
      content: [html.text(\"Grid lines\")],
    ),
  ],
)",
    ),
    Entry(
      slug: "badge",
      group: "data",
      summary: "A static status chip in six tones and two variants.",
      pattern: NoPattern(
        "The text carries the status. The tone only reinforces it.",
      ),
      css: "badge",
      code: "badge.badge(
  props: badge.Props(..badge.props(), tone: tone.Success),
  attrs: [],
  content: [html.text(\"Passing\")],
)",
    ),
    Entry(
      slug: "card",
      group: "data",
      summary: "A grouping surface with header, content, and footer parts.",
      pattern: NoPattern(
        "A grouping, not a widget. Give the header a real heading.",
      ),
      css: "card",
      code: "card.card(attrs: [], content: [
  card.card_header(attrs: [], content: [html.h3([], [html.text(\"Usage\")])]),
  card.card_content(attrs: [], content: [html.text(\"4,182 renders\")]),
  card.card_footer(attrs: [], content: []),
])",
    ),
    Entry(
      slug: "avatar",
      group: "data",
      summary: "An image with an initials fallback that is never blank.",
      pattern: NoPattern(
        "An img with alt, or role=\"img\" initials with a label.",
      ),
      css: "avatar",
      code: "avatar.avatar(
  props: avatar.Props(size: avatar.Lg),
  attrs: [],
  src: \"/people/mira.jpg\",
  alt: \"Mira Patel\",
  name: \"Mira Patel\",
)",
    ),
    Entry(
      slug: "separator",
      group: "layout",
      summary: "A horizontal <hr> or a vertical role=\"separator\" divider.",
      pattern: Native("<hr>"),
      css: "separator",
      code: "separator.separator(
  props: separator.Props(orientation: separator.Vertical),
  attrs: [],
)",
    ),
    Entry(
      slug: "skeleton",
      group: "feedback",
      summary: "A loading placeholder. It is hidden from assistive technology.",
      pattern: NoPattern(
        "Announce loading from a parent role=\"status\" region.",
      ),
      css: "skeleton",
      code: "html.div([attribute.role(\"status\")], [
  html.span([attribute.class(\"visually-hidden\")], [html.text(\"Loading…\")]),
  skeleton.skeleton(props: skeleton.props(), attrs: []),
])",
    ),
    Entry(
      slug: "spinner",
      group: "feedback",
      summary: "An activity indicator that stops under reduced motion.",
      pattern: NoPattern(
        "Announce activity from a parent role=\"status\" region.",
      ),
      css: "spinner",
      code: "spinner.spinner(props: spinner.Props(size: spinner.Sm), attrs: [])",
    ),
    Entry(
      slug: "alert",
      group: "feedback",
      summary: "A static message region in six tones.",
      pattern: Apg("Alert", apg <> "alert/"),
      css: "alert",
      code: "alert.alert(
  props: alert.Props(tone: tone.Danger),
  attrs: [attribute.role(\"alert\")],
  content: [
    status.x_circle([]),
    alert.body(title: [html.text(\"Deploy failed\")], content: [
      html.text(\"Three tokens resolved to empty strings.\"),
      alert.actions(attrs: [], content: [retry_button]),
    ]),
    alert.dismiss(attrs: [], label: \"Dismiss deploy failure\", on_press: Dismissed),
  ],
)",
    ),
    Entry(
      slug: "breadcrumb",
      group: "navigation",
      summary: "A trail of links in a nav landmark, with the current page marked.",
      pattern: Apg("Breadcrumb", apg <> "breadcrumb/"),
      css: "breadcrumb",
      code: "breadcrumb.breadcrumb(
  props: breadcrumb.props(),
  attrs: [],
  items: [
    breadcrumb.CrumbLink([html.text(\"Home\")], \"/\"),
    breadcrumb.CrumbCurrent([html.text(\"Showcase\")]),
  ],
)",
    ),
    Entry(
      slug: "progress",
      group: "feedback",
      summary: "A determinate or indeterminate progress bar.",
      pattern: Apg("Meter (progressbar role)", apg <> "meter/"),
      css: "progress",
      code: "progress.progress(
  props: progress.props(),
  attrs: [attribute.aria_label(\"Uploading photos\")],
  value: model.uploaded,
  max: 100,
)",
    ),
    Entry(
      slug: "tabs",
      group: "navigation",
      summary: "A tab list with roving tabindex. Focus follows the selection.",
      pattern: Apg("Tabs", apg <> "tabs/"),
      css: "tabs",
      code: "tabs.tablist(props: tabs.props(), attrs: [event.on_keydown(TabKeyed)], content: [
  tabs.tab(
    props: tabs.props(),
    attrs: [event.on_click(TabClicked(0))],
    id: \"tab-0\",
    controls: \"panel-0\",
    selected: model.tab == 0,
    content: [html.text(\"Overview\")],
  ),
])",
    ),
    Entry(
      slug: "accordion",
      group: "layout",
      summary: "Stacked disclosure headers in headings. The open set lives in your model.",
      pattern: Apg("Accordion", apg <> "accordion/"),
      css: "accordion",
      code: "accordion.accordion(props: accordion.props(), attrs: [], content: [
  accordion.item(
    props: accordion.props(),
    attrs: [event.on_click(Toggled(0))],
    id: \"faq-0\",
    open: set.contains(model.open, 0),
    summary: [html.text(\"What is a semantic token?\")],
    content: [html.text(\"A name for the role, not the color.\")],
  ),
])",
    ),
    Entry(
      slug: "collapsible",
      group: "layout",
      summary: "One disclosure button and its content, with a height transition.",
      pattern: Apg("Disclosure", apg <> "disclosure/"),
      css: "collapsible",
      code: "collapsible.collapsible(
  props: collapsible.props(),
  attrs: [event.on_click(NotesToggled)],
  id: \"release-notes\",
  open: model.notes_open,
  summary: [html.text(\"Release notes\")],
  content: [html.text(\"v0.1.0 — first public cut.\")],
)",
    ),
    Entry(
      slug: "tooltip",
      group: "overlays",
      summary: "A CSS-only description that shows on hover and focus.",
      pattern: Apg("Tooltip", apg <> "tooltip/"),
      css: "tooltip",
      code: "tooltip.tooltip(
  props: tooltip.Props(..tooltip.props(), id: \"copy-tip\"),
  attrs: [],
  label: \"Copies #0042 to your clipboard\",
  content: [copy_button([attribute.aria_describedby(\"copy-tip\")])],
)",
    ),
    Entry(
      slug: "dialog",
      group: "overlays",
      summary: "A controlled modal dialog. The trap and release effects own focus.",
      pattern: Apg("Dialog (Modal)", apg <> "dialog-modal/"),
      css: "dialog",
      code: "// update: DialogOpened -> #(Model(..model, open: True), dialog.trap(\"draft\"))
dialog.dialog(
  props: dialog.Props(..dialog.props(), id: \"draft\", on_close: Some(Closed)),
  attrs: [],
  open: model.open,
  title: [html.text(\"Discard draft?\")],
  content: [html.text(\"Discarding cannot be undone.\")],
)",
    ),
    Entry(
      slug: "alert_dialog",
      group: "overlays",
      summary: "A dialog that interrupts to confirm a destructive action.",
      pattern: Apg("Alert Dialog", apg <> "alertdialog/"),
      css: "dialog",
      code: "alert_dialog.alert_dialog(
  props: alert_dialog.Props(..alert_dialog.props(), id: \"delete-key\"),
  attrs: [],
  open: model.confirming,
  title: [html.text(\"Delete the API key?\")],
  content: [cancel_button, delete_button],
)",
    ),
    Entry(
      slug: "sheet",
      group: "overlays",
      summary: "A modal dialog anchored to one edge of the viewport.",
      pattern: Apg("Dialog (Modal)", apg <> "dialog-modal/"),
      css: "dialog",
      code: "sheet.sheet(
  props: sheet.Props(..sheet.props(), id: \"filters\", on_close: Some(Closed)),
  attrs: [],
  open: model.filters_open,
  side: sheet.Right,
  title: [html.text(\"Filters\")],
  content: [filter_form],
)",
    ),
    Entry(
      slug: "floating",
      group: "overlays",
      summary: "The positioning engine: CSS anchor positioning that flips at the viewport edge, with an absolute fallback.",
      pattern: NoPattern(
        "Positioning only. The overlays that use it follow their own patterns.",
      ),
      css: "floating",
      code: "// Light dismiss: the next press outside the anchor closes it.
MenuOpened -> #(
  Model(..model, menu_open: True),
  floating.dismiss(\"file-menu\", MenuClosed),
)

// Placement, before any flip:
popover.Props(..popover.props(), placement: floating.Placement(floating.Top, floating.End))",
    ),
    Entry(
      slug: "popover",
      group: "overlays",
      summary: "A non-modal panel of interactive content, anchored to its trigger.",
      pattern: Apg("Disclosure (non-modal dialog)", apg <> "disclosure/"),
      css: "popover",
      code: "popover.popover(
  props: popover.Props(..popover.props(), label: \"Share link\"),
  attrs: [floating.on_escape(Escaped)],
  id: \"share\",
  open: model.share_open,
  trigger: fn(attrs) {
    button.button(props: button.props(), attrs: [event.on_click(Toggled), ..attrs], content: [html.text(\"Share\")])
  },
  content: [share_form],
)",
    ),
    Entry(
      slug: "dropdown_menu",
      group: "overlays",
      summary: "A menu button. on_key turns every key into an Action and prevents the default only for the keys it handles.",
      pattern: Apg("Menu Button", apg <> "menu-button/"),
      css: "menu",
      code: "dropdown_menu.dropdown_menu(
  props: dropdown_menu.props(),
  attrs: [dropdown_menu.on_key(open: model.open, active: model.active, labels: [\"Rename\", \"Archive\"], to_msg: MenuKeyed)],
  id: \"row-actions\",
  open: model.open,
  trigger: fn(attrs) { button.button(props: button.props(), attrs: [event.on_click(Toggled), ..attrs], content: [html.text(\"Actions\")]) },
  items: [
    dropdown_menu.item(attrs: [event.on_click(Renamed)], content: [html.text(\"Rename\")]),
    dropdown_menu.separator(),
    dropdown_menu.item(attrs: [event.on_click(Archived)], content: [html.text(\"Archive\")]),
  ],
)",
    ),
    Entry(
      slug: "select",
      group: "forms",
      summary: "A select-only combobox. Focus stays on the control; aria-activedescendant tracks the highlighted option.",
      pattern: Apg(
        "Select-Only Combobox",
        apg <> "combobox/examples/combobox-select-only/",
      ),
      css: "select",
      code: "select.select(
  props: select.props(),
  attrs: attrs, // from field.field's control callback
  id: \"plan\",
  open: model.plan_open,
  active: model.plan_active,
  selected: model.plan,
  options: [\"Hobby\", \"Studio\", \"Agency\"],
  on_action: PlanAction,
)",
    ),
    Entry(
      slug: "toast",
      group: "feedback",
      summary: "Notifications in a polite live region. Errors are alerts and never time out.",
      pattern: Apg("Alert (live regions)", apg <> "alert/"),
      css: "toast",
      code: "// update: Saved -> #(model, toast.dismiss_after(6000, ToastDismissed(id)))
toast.region(props: toast.region_props(), attrs: [], content: [
  toast.toast(
    props: toast.Props(..toast.props(), tone: tone.Success),
    attrs: [],
    title: [html.text(\"Draft saved.\")],
    description: [],
    on_dismiss: Some(ToastDismissed(id)),
  ),
])",
    ),
    Entry(
      slug: "slider",
      group: "forms",
      summary: "A native range input, painted with accent-color.",
      pattern: Apg("Slider", apg <> "slider/"),
      css: "slider",
      code: "slider.slider(
  props: slider.props(),
  attrs: [attribute.aria_label(\"Volume\"), event.on_input(VolumeChanged)],
  min: 0,
  max: 100,
  step: 5,
  value: model.volume,
)",
    ),
    Entry(
      slug: "table",
      group: "data",
      summary: "A data table with a caption, header scopes, sortable columns, and a keyboard-scrollable wrapper.",
      pattern: Apg("Table", apg <> "table/"),
      css: "table",
      code: "table.table(
  props: table.props(),
  attrs: [],
  id: \"invoices\",
  caption: [html.text(\"Invoices, March\")],
  head: [table.row([], [
    table.sort_header(attrs: [], sort: model.sort, on_sort: SortToggled, content: [html.text(\"Number\")]),
    table.header([], [html.text(\"Client\")]),
  ])],
  body: list.map(model.invoices, invoice_row),
)",
    ),
    Entry(
      slug: "pagination",
      group: "data",
      summary: "Page links in a labelled nav landmark, with the current page marked.",
      pattern: NoPattern(
        "A labelled nav landmark of links, aria-current on the current page.",
      ),
      css: "pagination",
      code: "pagination.pagination(
  props: pagination.props(),
  attrs: [],
  current: model.page,
  total: 24,
  href: fn(page) { \"/invoices?page=\" <> int.to_string(page) },
)",
    ),
    Entry(
      slug: "toggle",
      group: "forms",
      summary: "One on/off button with aria-pressed, in outline or ghost style.",
      pattern: Apg("Button (toggle)", apg <> "button/"),
      css: "toggle-group",
      code: "toggle.toggle(
  props: toggle.Props(..toggle.props(), variant: toggle.Ghost),
  attrs: [event.on_click(BoldToggled)],
  pressed: model.bold,
  content: [html.text(\"Bold\")],
)",
    ),
    Entry(
      slug: "label",
      group: "forms",
      summary: "A native label with an optional required mark that assistive technology skips.",
      pattern: Native("<label>"),
      css: "label",
      code: "label.label(
  props: label.Props(..label.props(), required: True),
  attrs: [],
  for: \"project-name\",
  content: [html.text(\"Project name\")],
)",
    ),
    Entry(
      slug: "combobox",
      group: "forms",
      summary: "A text input that suggests options as you type. You own the query and the filtering.",
      pattern: Apg(
        "Combobox (list autocomplete)",
        apg <> "combobox/examples/combobox-autocomplete-list/",
      ),
      css: "combobox",
      code: "combobox.combobox(
  props: combobox.props(),
  attrs: attrs, // from field.field's control callback
  id: \"city\",
  open: model.city_open,
  active: model.city_active,
  query: model.query,
  selected: model.selected_city,
  options: list.filter(cities, string.contains(_, model.query)),
  on_action: CityAction,
)",
    ),
    Entry(
      slug: "command_palette",
      group: "overlays",
      summary: "A modal search box of commands, opened with Meta+K or Ctrl+K.",
      pattern: Apg("Combobox in a modal Dialog", apg <> "combobox/"),
      css: "command-palette",
      code: "// init: command_palette.shortcut(\"k\", PaletteAction(command_palette.Open))
command_palette.command_palette(
  props: command_palette.Props(..command_palette.props(), id: \"palette\"),
  attrs: [],
  open: model.palette_open,
  query: model.query,
  active: model.active,
  groups: [command_palette.Group(\"Navigate\", [command_palette.Command(\"Go to invoices\", \"G I\")])],
  on_action: PaletteAction,
)",
    ),
    Entry(
      slug: "date_picker",
      group: "forms",
      summary: "A calendar grid with one tab stop and the full keyboard contract; every string is a prop.",
      pattern: Apg(
        "Date Picker Dialog",
        apg <> "dialog-modal/examples/datepicker-dialog/",
      ),
      css: "calendar",
      code: "date_picker.date_picker(
  props: date_picker.Props(..date_picker.props(), week_start: date_picker.Sunday),
  attrs: [floating.on_escape(DueAction(date_picker.Close))],
  id: \"due\",
  open: model.due_open,
  focused: model.due_focused,
  selected: model.due,
  today: Some(model.today),
  on_action: DueAction,
)",
    ),
    Entry(
      slug: "navigation_menu",
      group: "navigation",
      summary: "Site navigation: page links and disclosure sections in a labelled nav landmark.",
      pattern: Apg(
        "Disclosure Navigation Menu",
        apg <> "disclosure/examples/disclosure-navigation/",
      ),
      css: "navigation-menu",
      code: "navigation_menu.navigation_menu(
  props: navigation_menu.props(),
  attrs: [floating.on_escape(NavEscaped)],
  id: \"site\",
  open: model.nav_open,
  items: [
    navigation_menu.Page(navigation_menu.Link(\"Home\", \"/\", True, \"\")),
    navigation_menu.Section(\"docs\", \"Docs\", [navigation_menu.Link(\"Theming\", \"/docs/theming\", False, \"\")]),
  ],
  on_toggle: NavToggled,
)",
    ),
    Entry(
      slug: "context_menu",
      group: "overlays",
      summary: "A menu for a region, from a right click, Shift+F10, or the Menu key.",
      pattern: Apg("Menu", apg <> "menubar/"),
      css: "menu",
      code: "context_menu.context_menu(
  props: context_menu.Props(label: \"quarterly-report.pdf\"),
  attrs: [],
  id: \"file\",
  open: model.file_menu, // Some(#(x, y)), or Some(#(0, 0)) from the keyboard
  target: [html.text(\"quarterly-report.pdf\")],
  items: [dropdown_menu.item(attrs: [event.on_click(Renamed)], content: [html.text(\"Rename\")])],
  on_open: FileMenuOpened,
)",
    ),
    Entry(
      slug: "hover_card",
      group: "overlays",
      summary: "A CSS-only preview of a link's destination, on hover or focus, after a delay.",
      pattern: NoPattern(
        "Tooltip timing and WCAG 1.4.13; exposed while visible and dismissible with Escape.",
      ),
      css: "hover-card",
      code: "hover_card.hover_card(
  props: hover_card.props(),
  attrs: [],
  id: \"author\",
  trigger: html.a([attribute.href(\"/people/mira\")], [html.text(\"Mira Patel\")]),
  content: [profile_preview()],
)",
    ),
    Entry(
      slug: "scroll_area",
      group: "layout",
      summary: "A named, focusable region with quiet native scrollbars.",
      pattern: NoPattern(
        "A focusable region, so keyboard users can scroll it (WCAG 2.1.1).",
      ),
      css: "scroll-area",
      code: "scroll_area.scroll_area(
  props: scroll_area.Props(..scroll_area.props(), label: \"Release notes\"),
  attrs: [],
  content: notes,
)",
    ),
    Entry(
      slug: "resizable",
      group: "layout",
      summary: "Two panels and a window-splitter handle: drag it, or move it with the arrow keys.",
      pattern: Apg("Window Splitter", apg <> "windowsplitter/"),
      css: "resizable",
      code: "// update: SplitAction(resizable.DragStarted) -> #(model, resizable.drag(\"editor\", props, fn(n) { SplitAction(resizable.Resize(n)) }))
resizable.resizable(
  props: resizable.props(),
  attrs: [],
  id: \"editor\",
  size: model.split,
  first: [file_list],
  second: [editor],
  on_action: SplitAction,
)",
    ),
    Entry(
      slug: "sidebar",
      group: "navigation",
      summary: "An app layout with a labelled aside that the user can hide; it stacks on narrow screens.",
      pattern: Apg("Disclosure (the toggle)", apg <> "disclosure/"),
      css: "sidebar",
      code: "sidebar.layout(
  props: sidebar.props(),
  attrs: [],
  id: \"app-nav\",
  open: model.nav_open,
  sidebar: [sidebar.links([sidebar.Link(\"Overview\", \"/\", True)])],
  content: [page(model)],
)",
    ),
  ]
}

pub fn find(slug: String) -> Result(Entry, Nil) {
  list.find(all(), fn(entry) { entry.slug == slug })
}

/// The keys a component handles itself, as (key, what it does). Empty
/// when the native element supplies all of it, or there is nothing to do.
pub fn keys(slug: String) -> List(#(String, String)) {
  case slug {
    "button" | "toggle" -> [#("Enter, Space", "Activate")]
    "checkbox" | "switch" -> [#("Space", "Toggle")]
    "radio" -> [
      #("Arrow keys", "Move to and select the next radio"),
      #("Space", "Select the focused radio"),
    ]
    "toggle_group" -> [
      #("Tab", "Move between toggles"),
      #("Enter, Space", "Toggle the focused one"),
    ]
    "slider" -> [
      #("Arrow keys", "Step the value"),
      #("Page Up, Page Down", "Jump by a larger step"),
      #("Home, End", "Minimum, maximum"),
    ]
    "tabs" -> [
      #("Left, Right", "Previous, next tab (wraps); focus follows"),
      #("Home, End", "First, last tab"),
      #("Tab", "Into the panel"),
    ]
    "accordion" | "collapsible" -> [#("Enter, Space", "Expand or collapse")]
    "tooltip" | "hover_card" -> [#("Focus", "Show"), #("Escape", "Dismiss")]
    "dialog" | "alert_dialog" | "sheet" -> [
      #("Tab, Shift+Tab", "Cycle inside the panel"),
      #("Escape", "Close; focus returns to the opener"),
    ]
    "popover" -> [
      #("Enter, Space", "Open or close (on the trigger)"),
      #("Escape", "Close; focus returns to the trigger"),
    ]
    "dropdown_menu" | "context_menu" -> [
      #("Enter, Space, Down", "Open, first item focused"),
      #("Up", "Open, last item focused"),
      #("Down, Up", "Next, previous item (wraps)"),
      #("Home, End", "First, last item"),
      #("Escape", "Close; focus returns"),
      #("Tab", "Close and move on"),
    ]
    "select" -> [
      #("Down, Up, Enter, Space", "Open on the selection"),
      #("Down, Up", "Next, previous option"),
      #("Home, End", "First, last option"),
      #("Enter, Space, Tab", "Choose and close"),
      #("Escape", "Close without choosing"),
    ]
    "combobox" -> [
      #("Typing", "Filter the suggestions"),
      #("Down, Up", "Highlight the next, previous (wraps)"),
      #("Enter", "Choose the highlighted one"),
      #("Escape", "Close; again to clear"),
    ]
    "command_palette" -> [
      #("Meta+K, Ctrl+K", "Open from anywhere"),
      #("Down, Up", "Next, previous command (wraps)"),
      #("Enter", "Run it"),
      #("Escape", "Close"),
    ]
    "date_picker" -> [
      #("Arrow keys", "Previous, next day; same day of the week before, after"),
      #("Home, End", "Start, end of the week"),
      #("Page Up, Page Down", "Previous, next month"),
      #("Shift + Page Up, Page Down", "Previous, next year"),
      #("Enter, Space", "Choose the day"),
      #("Escape", "Close"),
    ]
    "navigation_menu" -> [
      #("Enter, Space", "Open or close a section"),
      #("Escape", "Close; focus returns to its button"),
    ]
    "resizable" -> [
      #("Left, Right (Up, Down stacked)", "Shrink, grow the first panel"),
      #("Home, End", "Minimum, maximum size"),
    ]
    "table" -> [
      #("Tab", "Into the scroll region, then the sort buttons"),
      #("Enter, Space", "Sort by the column"),
    ]
    "scroll_area" -> [#("Arrow keys, Page Up, Page Down", "Scroll the region")]
    _ -> []
  }
}

/// The overview sections that hold components, in page order: id, title.
pub const groups = [
  #("actions", "Actions"),
  #("forms", "Forms"),
  #("data", "Data display"),
  #("feedback", "Feedback"),
  #("overlays", "Overlays"),
  #("navigation", "Navigation"),
  #("layout", "Layout"),
]

/// A module name as a reader says it: `alert_dialog` is "Alert dialog".
pub fn title(slug: String) -> String {
  case string.split(slug, "_") {
    [first, ..rest] -> string.join([string.capitalise(first), ..rest], " ")
    [] -> slug
  }
}

/// Every entry of a group, by name.
pub fn in_group(group: String) -> List(Entry) {
  all()
  |> list.filter(fn(entry) { entry.group == group })
  |> list.sort(fn(a, b) { string.compare(a.slug, b.slug) })
}

/// The typed options of a module: name, values, default. Everything else
/// (events, ids, native attributes) goes through `attrs`.
pub fn options(slug: String) -> List(#(String, String, String)) {
  let size = #("size", "Sm · Md · Lg", "Md")
  let placement = #(
    "placement",
    "floating.Placement(side, align)",
    "Bottom, Start",
  )
  let dialog = [
    #("id", "String", "\"\""),
    #("show_close", "Bool", "True"),
    #("close_label", "String", "\"Close\""),
    #("on_close", "Option(msg)", "None"),
  ]
  case slug {
    "button" -> [
      #("variant", "Solid · Outline · Soft · Ghost · Danger", "Solid"),
      size,
      #("button.busy()", "attribute: a ring before the label", "—"),
      #("button.icon_only(label:)", "attributes: a square, named button", "—"),
    ]
    "toggle" -> [#("variant", "Outline · Ghost", "Outline"), size]
    "toggle_group" -> [
      #("orientation", "Inline · Stacked", "Inline"),
      #("ToggleProps.size", "Sm · Md · Lg", "Md"),
    ]
    "input" | "textarea" | "checkbox" | "switch" | "spinner" | "avatar" -> [
      size,
    ]
    "radio" -> [size, #("group orientation", "Stacked · Inline", "Stacked")]
    "select" -> [size, placement, #("placeholder", "String", "\"Select…\"")]
    "field" -> [#("disabled", "Bool", "False")]
    "label" -> [
      #("required", "Bool", "False"),
      #("disabled", "Bool", "False"),
    ]
    "badge" -> [
      #("variant", "Solid · Subtle", "Solid"),
      #(
        "tone",
        "Neutral · Primary · Success · Warning · Danger · Info",
        "Neutral",
      ),
      #("size", "Sm · Md", "Md"),
    ]
    "alert" -> [
      #(
        "tone",
        "Neutral · Primary · Success · Warning · Danger · Info",
        "Neutral",
      ),
      #("alert.body(title:, content:)", "a title in the tone color", "—"),
      #("alert.actions(attrs:, content:)", "action-row slot", "—"),
      #("alert.dismiss(attrs:, label:, on_press:)", "named close button", "—"),
    ]
    "toast" -> [
      #(
        "tone",
        "Neutral · Primary · Success · Warning · Danger · Info",
        "Neutral",
      ),
      #("dismiss_label", "String", "\"Dismiss\""),
      #("tone icon", "decorative status icon", "automatic"),
    ]
    "progress" -> [
      #("mode", "Determinate · Indeterminate", "Determinate"),
      #("size", "Sm · Md", "Md"),
    ]
    "skeleton" -> [#("shape", "Line · Circle · Rect", "Line")]
    "table" -> [
      #("density", "Compact · Comfortable", "Comfortable"),
      #("striped", "Bool", "False"),
    ]
    "tabs" -> [#("orientation", "Horizontal · Vertical", "Horizontal")]
    "separator" -> [#("orientation", "Horizontal · Vertical", "Horizontal")]
    "accordion" -> [
      #("separators", "Hairline · Gap", "Hairline"),
      #("level", "H2 · H3 · H4 · H5 · H6", "H3"),
    ]
    "collapsible" -> [#("marker", "Chevron · Plus", "Chevron")]
    "tooltip" -> [
      #("id", "String", "\"\""),
      #("placement", "Top · Bottom", "Top"),
      #("dismissed", "Bool", "False"),
    ]
    "dialog" -> dialog
    "alert_dialog" -> [
      #("id", "String", "\"\""),
      #("show_close", "Bool", "False"),
      #("close_label", "String", "\"Close\""),
      #("on_close", "Option(msg)", "None"),
    ]
    "sheet" -> [#("side (argument)", "Left · Right · Bottom", "—"), ..dialog]
    "popover" -> [placement, #("label", "String", "\"\"")]
    "dropdown_menu" -> [
      placement,
      #("dropdown_menu.danger_item", "a destructive entry", "—"),
    ]
    "hover_card" -> [placement, #("dismissed", "Bool", "False")]
    "combobox" -> [
      placement,
      #("empty_label", "String", "\"No matches\""),
      #("placeholder", "String", "\"Search…\""),
    ]
    "navigation_menu" -> [#("label", "String", "\"Main\""), placement]
    "context_menu" -> [#("label", "String", "\"\"")]
    "command_palette" -> [
      #("id", "String", "\"\""),
      #("label", "String", "\"Command palette\""),
      #("placeholder", "String", "\"Type a command or search…\""),
      #("empty_label", "String", "\"No results\""),
      #("keyboard_hints", "List(#(String, String))", "↑↓ / Enter / Esc"),
    ]
    "date_picker" -> [
      #("week_start", "Monday · Sunday", "Monday"),
      #(
        "month_names, weekday_names, weekday_abbreviations",
        "List(String)",
        "English",
      ),
      #(
        "previous_month_label, next_month_label, dialog_label",
        "String",
        "English",
      ),
      #("placeholder", "String", "English"),
      #("format", "fn(Date) -> String", "\"7 December 2026\""),
      placement,
    ]
    "pagination" -> [
      #("siblings", "Int", "1"),
      #("label, previous_label, next_label", "String", "English"),
      #("page_label", "fn(Int) -> String", "\"Page N\""),
    ]
    "resizable" -> [
      #("orientation", "Horizontal · Vertical", "Horizontal"),
      #("min, max, step", "Int (percent)", "15, 85, 5"),
      #("label", "String", "\"Resize\""),
    ]
    "scroll_area" -> [
      #("orientation", "Vertical · Horizontal · Both", "Vertical"),
      #("label", "String", "\"\""),
    ]
    "sidebar" -> [#("label", "String", "\"Sidebar\"")]
    "breadcrumb" -> [#("label", "String", "\"Breadcrumb\"")]
    "floating" -> [
      #("side", "Top · Bottom · Left · Right", "Bottom"),
      #("align", "Start · Center · End", "Start"),
    ]
    _ -> []
  }
}
