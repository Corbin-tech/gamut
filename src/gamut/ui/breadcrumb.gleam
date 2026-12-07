//// Typed breadcrumb trail: a `nav` landmark wrapping an ordered list of links.
////
//// Per the WAI-ARIA APG Breadcrumb pattern
//// (https://www.w3.org/WAI/ARIA/apg/patterns/breadcrumb/), the trail lives in
//// a navigation landmark labelled via `aria-label` (this module defaults it
//// to `"Breadcrumb"`; pass your own `attribute.aria_label("You are here")`
//// in `attrs` to override), and the current page is marked
//// `aria-current="page"`. Keyboard interaction is none beyond ordinary link
//// navigation — every ancestor item is a plain link.
////
//// Deviation from the library's `(props, attrs, content)` call shape: the
//// content is the typed `items` list, since a trail is a list of one of two
//// kinds of item, not free content. `Props` is deliberately empty — it exists
//// only so every gamut component shares one call shape; extend it by
//// record-update if the component grows options.
////
//// ```gleam
//// breadcrumb.breadcrumb(
////   props: breadcrumb.props(),
////   attrs: [],
////   items: [
////     breadcrumb.CrumbLink([html.text("Home")], "/"),
////     breadcrumb.CrumbLink([html.text("Projects")], "/projects"),
////     breadcrumb.CrumbCurrent([html.text("ui-components")]),
////   ],
//// )
//// ```
////
//// Tokens consumed (scoped as `--gamut-breadcrumb-*` inside the component
//// class): `--gamut-text-muted` (links and separators), `--gamut-text`
//// (current page), `--gamut-space-2xs` (separator spacing), and the link
//// color transition reads `--gamut-motion-duration-quick` +
//// `--gamut-motion-easing-standard`. Separators are decorative chevron icons.

import gamut/internal/attrs
import gamut/ui/icons/navigation
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// One step in the trail: a link to an ancestor page, or the current page.
pub type Crumb(msg) {
  /// A link to an ancestor page.
  CrumbLink(label: List(Element(msg)), href: String)
  /// The current page — plain text marked `aria-current="page"`, never a link.
  CrumbCurrent(label: List(Element(msg)))
}

/// Deliberately empty: kept so every gamut component shares one call shape.
pub type Props {
  /// `label` names the landmark (default `"Breadcrumb"`); set it to
  /// translate.
  Props(label: String)
}

/// Default breadcrumb configuration (nothing to configure yet).
pub fn props() -> Props {
  Props(label: "Breadcrumb")
}

/// Render a breadcrumb trail inside a `nav` landmark.
///
/// All three arguments are labelled. The landmark is labelled
/// `aria-label="Breadcrumb"` by default — override it via `attrs`. Links
/// render between items: every `CrumbLink` is an `<a href>`; the
/// `CrumbCurrent` item renders as text with `aria-current="page"` and no
/// link.
pub fn breadcrumb(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  items items: List(Crumb(msg)),
) -> Element(msg) {
  html.nav(
    attrs.merge(
      [
        attribute.class("gamut-breadcrumb"),
        attribute.aria_label(props.label),
      ],
      attrs,
    ),
    [
      html.ol(
        [attribute.class("gamut-breadcrumb-list")],
        list.index_map(items, crumb_item),
      ),
    ],
  )
}

fn crumb_item(crumb: Crumb(msg), index: Int) -> Element(msg) {
  let separator = case index {
    0 -> []
    _ -> [
      navigation.chevron_right([
        attribute.class("gamut-breadcrumb-separator"),
      ]),
    ]
  }
  case crumb {
    CrumbLink(label: label, href: href) ->
      html.li(
        [attribute.class("gamut-breadcrumb-item")],
        list.append(separator, [
          html.a(
            [attribute.class("gamut-breadcrumb-link"), attribute.href(href)],
            label,
          ),
        ]),
      )
    CrumbCurrent(label: label) ->
      html.li(
        [attribute.class("gamut-breadcrumb-item")],
        list.append(separator, [
          html.span(
            [
              attribute.class("gamut-breadcrumb-current"),
              attribute.aria_current("page"),
            ],
            label,
          ),
        ]),
      )
  }
}
