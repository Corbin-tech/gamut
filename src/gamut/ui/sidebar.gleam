//// Sidebar — an application layout with a side navigation panel that the
//// user can hide.
////
//// - The sidebar is a labelled `aside` landmark beside the main content.
////   Hidden, it leaves the page entirely (the `hidden` attribute), so it
////   is out of the tab order and the accessibility tree.
//// - The toggle is a disclosure button
////   (<https://www.w3.org/WAI/ARIA/apg/patterns/disclosure/>): put
////   [`toggle_attrs`](#toggle_attrs) on any button.
//// - [`links`](#links) renders a list of navigation links with
////   `aria-current="page"` on the current one.
//// - Below 48rem, the sidebar stacks above the content instead of beside
////   it, so nothing is clipped at 320px (WCAG 1.4.10).
////
//// ```gleam
//// sidebar.layout(
////   props: sidebar.props(),
////   attrs: [],
////   id: "app-nav",
////   open: model.nav_open,
////   sidebar: [sidebar.links([
////     sidebar.Link("Overview", "/", True),
////     sidebar.Link("Invoices", "/invoices", False),
////   ])],
////   content: [page(model)],
//// )
//// button.button(
////   props: button.props(),
////   attrs: [event.on_click(NavToggled), ..sidebar.toggle_attrs("app-nav", model.nav_open)],
////   content: [html.text("Menu")],
//// )
//// ```

import gamut/internal/attrs
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Typed, defaulted configuration. `label` names the `aside` landmark.
pub type Props {
  Props(label: String)
}

/// Default configuration: the landmark is "Sidebar".
pub fn props() -> Props {
  Props(label: "Sidebar")
}

/// A navigation link in the sidebar.
pub type Link {
  Link(label: String, href: String, current: Bool)
}

/// Render the layout. The `aside` gets `id`.
pub fn layout(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  open open: Bool,
  sidebar sidebar: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(attrs.merge([attribute.class("gamut-sidebar-layout")], attrs), [
    html.aside(
      [
        attribute.id(id),
        attribute.class("gamut-sidebar"),
        attribute.aria_label(props.label),
        attribute.hidden(!open),
      ],
      sidebar,
    ),
    html.div([attribute.class("gamut-sidebar-layout__content")], content),
  ])
}

/// Attributes for the button that shows and hides the sidebar `id`.
pub fn toggle_attrs(id: String, open: Bool) -> List(Attribute(msg)) {
  [attribute.aria_expanded(open), attribute.aria_controls(id)]
}

/// A list of navigation links, the current one marked.
pub fn links(items: List(Link)) -> Element(msg) {
  html.ul(
    [attribute.class("gamut-sidebar__links")],
    list.map(items, fn(link) {
      let current = case link.current {
        True -> [attribute.aria_current("page")]
        False -> []
      }
      html.li([], [
        html.a(
          [
            attribute.href(link.href),
            attribute.class("gamut-sidebar__link"),
            ..current
          ],
          [html.text(link.label)],
        ),
      ])
    }),
  )
}
