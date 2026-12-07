//// Navigation menu — site navigation whose sections open panels of
//// links.
////
//// Implements the WAI-ARIA APG Disclosure Navigation Menu
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/disclosure/examples/disclosure-navigation/>):
//// a labelled `nav` landmark, plain links for pages, and disclosure
//// buttons (`aria-expanded`, `aria-controls`) for sections. It is not an
//// ARIA `menu`: links stay links, and `Tab` moves through them.
////
//// - One section is open at a time; your model holds its id.
//// - `Escape` closes the open section and returns focus to its button:
////   wire `floating.on_escape` and return `floating.return_focus` with
////   [`section_id`](#section_id).
//// - A pointer press outside closes it: `floating.dismiss(section_id(…), …)`.
//// - The current page carries `aria-current="page"`.
////
//// ```gleam
//// navigation_menu.navigation_menu(
////   props: navigation_menu.props(),
////   attrs: [floating.on_escape(NavEscaped)],
////   id: "site",
////   open: model.nav_open,
////   items: [
////     navigation_menu.Page(navigation_menu.Link("Home", "/", True, "")),
////     navigation_menu.Section("docs", "Docs", [
////       navigation_menu.Link("Theming", "/docs/theming", False, "Tokens, brands, modes"),
////     ]),
////   ],
////   on_toggle: NavToggled,
//// )
//// ```

import gamut/internal/attrs
import gamut/ui/floating
import gleam/list
import gleam/option.{type Option}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// A link: its label, its URL, whether it is the current page, and an
/// optional one-line description shown under it in a section panel.
pub type Link {
  Link(label: String, href: String, current: Bool, description: String)
}

/// A top-level entry: a page link, or a section that opens a panel.
pub type Item {
  Page(Link)
  Section(id: String, label: String, links: List(Link))
}

/// Typed, defaulted configuration. `label` names the landmark.
pub type Props {
  Props(label: String, placement: floating.Placement)
}

/// Default configuration: the landmark is "Main", panels open below.
pub fn props() -> Props {
  Props(label: "Main", placement: floating.placement())
}

/// The anchor id of section `section` in the menu `id`: pass it to
/// `floating.dismiss` and `floating.return_focus`.
pub fn section_id(id: String, section: String) -> String {
  id <> "-" <> section
}

/// Render the navigation menu. `open` is the id of the open section.
pub fn navigation_menu(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Option(String),
  items items: List(Item),
  on_toggle on_toggle: fn(String) -> msg,
) -> Element(msg) {
  html.nav(
    attrs.merge(
      [attribute.class("gamut-nav-menu"), attribute.aria_label(props.label)],
      attrs,
    ),
    [
      html.ul(
        [attribute.class("gamut-nav-menu__list")],
        list.map(items, fn(item) {
          case item {
            Page(link) -> html.li([], [link_view(link, "gamut-nav-menu__link")])
            Section(section, label, links) ->
              section_view(props, id, section, label, links, open, on_toggle)
          }
        }),
      ),
    ],
  )
}

fn section_view(
  props: Props,
  id: String,
  section: String,
  label: String,
  links: List(Link),
  open: Option(String),
  on_toggle: fn(String) -> msg,
) -> Element(msg) {
  let anchor = section_id(id, section)
  let is_open = open == option.Some(section)
  let panel = case is_open {
    False -> []
    True -> [
      html.ul(
        [
          attribute.id(anchor <> "-panel"),
          attribute.class("gamut-nav-menu__panel"),
          ..floating.panel(anchor, props.placement)
        ],
        list.map(links, fn(link) {
          html.li([], [link_view(link, "gamut-nav-menu__panel-link")])
        }),
      ),
    ]
  }
  html.li([attribute.id(anchor), ..floating.anchor(anchor)], [
    html.button(
      [
        attribute.id(anchor <> "-trigger"),
        attribute.type_("button"),
        attribute.class("gamut-nav-menu__link gamut-nav-menu__trigger"),
        attribute.aria_expanded(is_open),
        attribute.aria_controls(anchor <> "-panel"),
        event.on_click(on_toggle(section)),
      ],
      [html.text(label)],
    ),
    ..panel
  ])
}

fn link_view(link: Link, class: String) -> Element(msg) {
  let current = case link.current {
    True -> [attribute.aria_current("page")]
    False -> []
  }
  let description = case link.description {
    "" -> []
    text -> [
      html.span([attribute.class("gamut-nav-menu__description")], [
        html.text(text),
      ]),
    ]
  }
  html.a([attribute.href(link.href), attribute.class(class), ..current], [
    html.span([], [html.text(link.label)]),
    ..description
  ])
}
