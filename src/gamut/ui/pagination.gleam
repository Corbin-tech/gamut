//// Pagination — links to the pages of a long list.
////
//// The APG has no pagination pattern. This follows its landmark guidance
//// (<https://www.w3.org/WAI/ARIA/apg/practices/landmark-regions/>): a
//// `nav` landmark with its own label, a list of links, and
//// `aria-current="page"` on the current page. Disabled previous and next
//// edges render as `role="link"` with `aria-disabled="true"` (no `href`),
//// so assistive technology exposes them as unavailable links rather than
//// actionable anchors or dimmed text.
////
//// Pages are links built by `href`, so they work with full page loads and
//// with client-side routing alike. [`items`](#items) computes the window
//// of page numbers, with gaps, and is public for custom layouts.
////
//// ```gleam
//// pagination.pagination(
////   props: pagination.props(),
////   attrs: [],
////   current: model.page,
////   total: 24,
////   href: fn(page) { "/invoices?page=" <> int.to_string(page) },
//// )
//// ```
////
//// The labels are props, so they can be translated.

import gamut/internal/attrs
import gamut/ui/icons/actions
import gleam/int
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Typed, defaulted configuration for pagination. The labels are props so
/// that they can be translated; `page_label` builds each page link's name.
pub type Props {
  Props(
    siblings: Int,
    label: String,
    previous_label: String,
    next_label: String,
    page_label: fn(Int) -> String,
  )
}

/// Default configuration: one sibling on each side of the current page,
/// English labels.
pub fn props() -> Props {
  Props(
    siblings: 1,
    label: "Pagination",
    previous_label: "Previous",
    next_label: "Next",
    page_label: fn(page) { "Page " <> int.to_string(page) },
  )
}

/// One slot in the page window.
pub type Item {
  Page(Int)
  Gap
}

/// The pages to show, 1-based: always the first and last page, the
/// current page with `siblings` on each side, and a `Gap` where pages are
/// left out. A gap never stands for a single page: that page is shown.
pub fn items(current: Int, total: Int, siblings: Int) -> List(Item) {
  case total <= 0 {
    True -> []
    False -> {
      let current = int.clamp(current, 1, total)
      let low = int.max(current - siblings, 1)
      let high = int.min(current + siblings, total)
      let window =
        list.map(
          int.range(low, high + 1, [], list.prepend) |> list.reverse,
          Page,
        )
      let start = case low {
        1 -> []
        2 -> [Page(1)]
        3 -> [Page(1), Page(2)]
        _ -> [Page(1), Gap]
      }
      let end = case total - high {
        0 -> []
        1 -> [Page(total)]
        2 -> [Page(total - 1), Page(total)]
        _ -> [Gap, Page(total)]
      }
      list.flatten([start, window, end])
    }
  }
}

/// Render the pagination landmark.
pub fn pagination(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  current current: Int,
  total total: Int,
  href href: fn(Int) -> String,
) -> Element(msg) {
  // An out-of-range page still marks a current page and links in range.
  let current = int.clamp(current, 1, int.max(total, 1))
  let edge = fn(target: Int, label: String, rel: String, enabled: Bool) {
    html.li([], [
      case enabled {
        True ->
          html.a(
            [
              attribute.href(href(target)),
              attribute.rel(rel),
              attribute.class("gamut-pagination__link gamut-pagination__edge"),
            ],
            [html.text(label)],
          )
        False ->
          html.span(
            [
              // A link that leads nowhere at this end of the range: say so,
              // rather than leave dimmed text that reads as a label.
              attribute.role("link"),
              attribute.aria_disabled(True),
              attribute.class(
                "gamut-pagination__link gamut-pagination__edge gamut-pagination__link--disabled",
              ),
            ],
            [html.text(label)],
          )
      },
    ])
  }
  let pages =
    list.map(items(current, total, props.siblings), fn(item) {
      case item {
        Gap ->
          html.li([attribute.aria_hidden(True)], [
            html.span([attribute.class("gamut-pagination__gap")], [
              actions.more_horizontal([
                attribute.class("gamut-pagination__gap-icon"),
              ]),
            ]),
          ])
        Page(page) -> {
          let current_attrs = case page == current {
            True -> [attribute.aria_current("page")]
            False -> []
          }
          html.li([], [
            html.a(
              [
                attribute.href(href(page)),
                attribute.class("gamut-pagination__link"),
                attribute.aria_label(props.page_label(page)),
                ..current_attrs
              ],
              [html.text(int.to_string(page))],
            ),
          ])
        }
      }
    })
  html.nav(
    attrs.merge(
      [attribute.class("gamut-pagination"), attribute.aria_label(props.label)],
      attrs,
    ),
    [
      html.ul([attribute.class("gamut-pagination__list")], [
        edge(current - 1, props.previous_label, "prev", current > 1),
        ..list.append(pages, [
          edge(current + 1, props.next_label, "next", current < total),
        ])
      ]),
    ],
  )
}
