//// Table — a static data table with real table semantics.
////
//// Implements the WAI-ARIA APG Table pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/table/>) with native
//// elements: `<caption>` names the table, `th` cells carry `scope`, and a
//// sortable column header carries `aria-sort` and holds a button
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/table/examples/sortable-table/>).
//// It is not a grid: cells are not focusable, and Tab moves through the
//// interactive content inside them.
////
//// The table sits in a wrapper that scrolls sideways on narrow screens.
//// The wrapper is a focusable region named by the caption, so keyboard
//// users can scroll it too (WCAG 2.1.1).
////
//// ```gleam
//// table.table(
////   props: table.props(),
////   attrs: [],
////   id: "invoices",
////   caption: [html.text("Invoices, March")],
////   head: [
////     table.row([], [
////       table.sort_header(attrs: [], sort: model.sort, on_sort: SortByNumber, content: [html.text("Number")]),
////       table.header([], [html.text("Client")]),
////       table.header([attribute.class("gamut-table__number")], [html.text("Amount")]),
////     ]),
////   ],
////   body: list.map(model.invoices, fn(invoice) {
////     table.row([], [
////       table.row_header([], [html.text(invoice.number)]),
////       table.cell([], [html.text(invoice.client)]),
////       table.number_cell([], [html.text(invoice.amount)]),
////     ])
////   }),
//// )
//// ```

import gamut/internal/attrs
import gamut/ui/icons/navigation
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Row density.
pub type Density {
  Compact
  Comfortable
}

/// Typed, defaulted configuration for a table.
pub type Props {
  Props(density: Density, striped: Bool)
}

/// Default table configuration: comfortable, not striped.
pub fn props() -> Props {
  Props(density: Comfortable, striped: False)
}

/// The sort state of a sortable column.
pub type Sort {
  Unsorted
  Ascending
  Descending
}

/// Render the table. `head` and `body` are rows. The caption gets
/// `{id}-caption`, which names the scroll region.
pub fn table(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  caption caption: List(Element(msg)),
  head head: List(Element(msg)),
  body body: List(Element(msg)),
) -> Element(msg) {
  let density = case props.density {
    Compact -> " gamut-table--compact"
    Comfortable -> ""
  }
  let striped = case props.striped {
    True -> " gamut-table--striped"
    False -> ""
  }
  html.div(
    [
      attribute.class("gamut-table-scroll"),
      attribute.role("region"),
      attribute.aria_labelledby(id <> "-caption"),
      attribute.tabindex(0),
    ],
    [
      html.table(
        attrs.merge(
          [
            attribute.id(id),
            attribute.class("gamut-table" <> density <> striped),
          ],
          attrs,
        ),
        [
          html.caption(
            [
              attribute.id(id <> "-caption"),
              attribute.class("gamut-table__caption"),
            ],
            caption,
          ),
          html.thead([], head),
          html.tbody([], body),
        ],
      ),
    ],
  )
}

/// A table row.
pub fn row(
  attrs: List(Attribute(msg)),
  cells: List(Element(msg)),
) -> Element(msg) {
  html.tr(attrs, cells)
}

/// A column header: `th scope="col"`.
pub fn header(
  attrs: List(Attribute(msg)),
  content: List(Element(msg)),
) -> Element(msg) {
  html.th(
    attrs.merge(
      [attribute.scope("col"), attribute.class("gamut-table__header")],
      attrs,
    ),
    content,
  )
}

/// A sortable column header: `aria-sort` on the `th` (omitted while
/// unsorted), and a button inside that dispatches `on_sort`.
pub fn sort_header(
  attrs attrs: List(Attribute(msg)),
  sort sort: Sort,
  on_sort on_sort: msg,
  content content: List(Element(msg)),
) -> Element(msg) {
  let aria_sort = case sort {
    Unsorted -> []
    Ascending -> [attribute.aria_sort("ascending")]
    Descending -> [attribute.aria_sort("descending")]
  }
  let mark_attrs = [
    attribute.class(
      "gamut-table__sort-mark gamut-table__sort-mark--" <> sort_name(sort),
    ),
  ]
  let mark = case sort {
    Unsorted -> navigation.chevrons_up_down(mark_attrs)
    Ascending -> navigation.chevron_up(mark_attrs)
    Descending -> navigation.chevron_down(mark_attrs)
  }
  html.th(
    attrs.merge(
      [
        attribute.scope("col"),
        attribute.class("gamut-table__header gamut-table__header--sortable"),
        ..aria_sort
      ],
      attrs,
    ),
    [
      html.button(
        [
          attribute.type_("button"),
          attribute.class("gamut-table__sort"),
          event.on_click(on_sort),
        ],
        [element.fragment(content), mark],
      ),
    ],
  )
}

/// A row header: `th scope="row"`, usually the first cell of a row.
pub fn row_header(
  attrs: List(Attribute(msg)),
  content: List(Element(msg)),
) -> Element(msg) {
  html.th(
    attrs.merge(
      [attribute.scope("row"), attribute.class("gamut-table__row-header")],
      attrs,
    ),
    content,
  )
}

/// A data cell.
pub fn cell(
  attrs: List(Attribute(msg)),
  content: List(Element(msg)),
) -> Element(msg) {
  html.td(attrs.merge([attribute.class("gamut-table__cell")], attrs), content)
}

/// A numeric data cell: end-aligned with tabular figures, so digits line
/// up down the column.
pub fn number_cell(
  attrs: List(Attribute(msg)),
  content: List(Element(msg)),
) -> Element(msg) {
  html.td(
    attrs.merge(
      [attribute.class("gamut-table__cell gamut-table__number")],
      attrs,
    ),
    content,
  )
}

fn sort_name(sort: Sort) -> String {
  case sort {
    Unsorted -> "none"
    Ascending -> "ascending"
    Descending -> "descending"
  }
}
