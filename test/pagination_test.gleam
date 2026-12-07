import gamut/ui/pagination.{Gap, Page}
import gleam/int
import gleam/string
import gleeunit/should
import lustre/element

pub fn items_show_ends_window_and_gaps_test() {
  pagination.items(1, 1, 1) |> should.equal([Page(1)])
  pagination.items(1, 5, 1)
  |> should.equal([Page(1), Page(2), Gap, Page(5)])
  pagination.items(3, 5, 1)
  |> should.equal([Page(1), Page(2), Page(3), Page(4), Page(5)])
  pagination.items(10, 20, 1)
  |> should.equal([Page(1), Gap, Page(9), Page(10), Page(11), Gap, Page(20)])
  pagination.items(1, 20, 1)
  |> should.equal([Page(1), Page(2), Gap, Page(20)])
  pagination.items(20, 20, 1)
  |> should.equal([Page(1), Gap, Page(19), Page(20)])
}

pub fn a_gap_never_hides_a_single_page_test() {
  // 1 2 3 4 5 6 7: current 4 with one sibling shows pages 2 and 6, not gaps.
  pagination.items(4, 7, 1)
  |> should.equal([
    Page(1),
    Page(2),
    Page(3),
    Page(4),
    Page(5),
    Page(6),
    Page(7),
  ])
}

pub fn items_clamp_out_of_range_input_test() {
  pagination.items(99, 3, 1) |> should.equal([Page(1), Page(2), Page(3)])
  pagination.items(1, 0, 1) |> should.equal([])
}

pub fn pagination_marks_the_current_page_and_disables_the_ends_test() {
  let rendered =
    pagination.pagination(
      props: pagination.props(),
      attrs: [],
      current: 1,
      total: 20,
      href: fn(page) { "?page=" <> int.to_string(page) },
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "<nav"))
  should.be_true(string.contains(rendered, "aria-label=\"Pagination\""))
  should.be_true(string.contains(rendered, "aria-current=\"page\""))
  should.be_true(string.contains(rendered, "aria-label=\"Page 2\""))
  should.be_true(string.contains(rendered, "href=\"?page=2\" rel=\"next\""))
  // On page 1, Previous is a disabled link (`role="link"`, `aria-disabled="true"`).
  should.be_true(string.contains(rendered, "gamut-pagination__link--disabled"))
  should.be_true(string.contains(rendered, "role=\"link\""))
  should.be_true(string.contains(rendered, "gamut-pagination__gap-icon"))
  should.be_true(string.contains(rendered, "aria-disabled=\"true\""))
  should.be_false(string.contains(rendered, "rel=\"prev\""))
}

// A current page past the end is clamped, as `items` already does.
pub fn out_of_range_current_page_is_clamped_test() {
  let rendered =
    pagination.pagination(
      props: pagination.props(),
      attrs: [],
      current: 9,
      total: 5,
      href: fn(page) { "?page=" <> int.to_string(page) },
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "aria-current=\"page\""))
  should.be_true(string.contains(rendered, "href=\"?page=4\" rel=\"prev\""))
  should.be_false(string.contains(rendered, "?page=8"))
}
