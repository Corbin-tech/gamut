import gamut/ui/table
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

fn render(sort: table.Sort) -> String {
  table.table(
    props: table.Props(density: table.Compact, striped: True),
    attrs: [],
    id: "invoices",
    caption: [html.text("Invoices")],
    head: [
      table.row([], [
        table.sort_header(attrs: [], sort: sort, on_sort: Nil, content: [
          html.text("Number"),
        ]),
        table.header([], [html.text("Amount")]),
      ]),
    ],
    body: [
      table.row([], [
        table.row_header([], [html.text("#0042")]),
        table.number_cell([], [html.text("1,200.00")]),
      ]),
    ],
  )
  |> element.to_string
}

pub fn table_has_caption_scopes_and_a_named_scroll_region_test() {
  let rendered = render(table.Unsorted)

  should.be_true(string.contains(rendered, "role=\"region\""))
  should.be_true(string.contains(
    rendered,
    "aria-labelledby=\"invoices-caption\"",
  ))
  should.be_true(string.contains(rendered, "<caption"))
  should.be_true(string.contains(rendered, "id=\"invoices-caption\""))
  should.be_true(string.contains(rendered, "scope=\"col\""))
  should.be_true(string.contains(rendered, "scope=\"row\""))
  should.be_true(string.contains(rendered, "gamut-table--compact"))
  should.be_true(string.contains(rendered, "gamut-table--striped"))
  should.be_true(string.contains(rendered, "gamut-table__number"))
}

pub fn sort_header_sets_aria_sort_only_when_sorted_test() {
  should.be_false(string.contains(render(table.Unsorted), "aria-sort"))
  should.be_true(string.contains(
    render(table.Ascending),
    "aria-sort=\"ascending\"",
  ))
  should.be_true(string.contains(
    render(table.Descending),
    "aria-sort=\"descending\"",
  ))
  should.be_true(string.contains(render(table.Ascending), "<button"))
  should.be_true(string.contains(
    render(table.Ascending),
    "gamut-table__sort-mark--ascending",
  ))
  should.be_true(string.contains(
    render(table.Unsorted),
    "gamut-table__sort-mark--none",
  ))
}
