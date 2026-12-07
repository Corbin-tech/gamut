//// The component reference: one entry per `gamut/ui` module. Each
//// component page pairs this data with the live demo from the showcase
//// and with the tokens that the page reads from the component's own
//// stylesheet at runtime, so the token list cannot go out of date.

import gleam/list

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
      group: "buttons",
      summary: "Four variants × three sizes, typed so that an invalid pair does not compile.",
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
      group: "forms",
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
      group: "data",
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
      group: "data",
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
      group: "data",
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
  content: [status.x_circle([]), html.text(\"The deploy failed.\")],
)",
    ),
    Entry(
      slug: "breadcrumb",
      group: "feedback",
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
      group: "disclosures",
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
      group: "disclosures",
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
      group: "disclosures",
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
      group: "disclosures",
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
      group: "dialogs",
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
      group: "dialogs",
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
      group: "dialogs",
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
  ]
}

pub fn find(slug: String) -> Result(Entry, Nil) {
  list.find(all(), fn(entry) { entry.slug == slug })
}
