import gamut/ui/progress
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element

pub fn progress_determinate_renders_role_and_value_test() {
  let rendered =
    element.to_string(progress.progress(
      props: progress.props(),
      attrs: [attribute.aria_label("Uploading photos")],
      value: 42,
      max: 100,
    ))

  should.be_true(string.contains(rendered, "role=\"progressbar\""))
  should.be_true(string.contains(rendered, "aria-label=\"Uploading photos\""))
  should.be_true(string.contains(rendered, "aria-valuemin=\"0\""))
  should.be_true(string.contains(rendered, "aria-valuemax=\"100\""))
  should.be_true(string.contains(rendered, "aria-valuenow=\"42\""))
  should.be_true(string.contains(rendered, "gamut-progress--determinate"))
  should.be_true(string.contains(rendered, "gamut-progress--md"))
  should.be_true(string.contains(rendered, "gamut-progress-fill"))
  should.be_true(string.contains(rendered, "width:42%"))
}

pub fn progress_indeterminate_omits_valuenow_and_width_test() {
  let rendered =
    element.to_string(progress.progress(
      props: progress.Props(mode: progress.Indeterminate, size: progress.Sm),
      attrs: [],
      value: 42,
      max: 100,
    ))

  should.be_true(string.contains(rendered, "gamut-progress--indeterminate"))
  should.be_true(string.contains(rendered, "gamut-progress--sm"))
  should.be_false(string.contains(rendered, "aria-valuenow"))
  should.be_false(string.contains(rendered, "style="))
}

pub fn progress_clamps_out_of_range_values_test() {
  let above =
    element.to_string(progress.progress(
      props: progress.props(),
      attrs: [],
      value: 250,
      max: 100,
    ))
  should.be_true(string.contains(above, "aria-valuenow=\"100\""))
  should.be_true(string.contains(above, "width:100%"))

  let below =
    element.to_string(progress.progress(
      props: progress.props(),
      attrs: [],
      value: -5,
      max: 100,
    ))
  should.be_true(string.contains(below, "aria-valuenow=\"0\""))
  should.be_true(string.contains(below, "width:0%"))
}

pub fn progress_degenerate_max_renders_empty_bar_test() {
  let rendered =
    element.to_string(progress.progress(
      props: progress.props(),
      attrs: [],
      value: 3,
      max: 0,
    ))

  should.be_true(string.contains(rendered, "aria-valuemax=\"1\""))
  should.be_true(string.contains(rendered, "aria-valuenow=\"0\""))
  should.be_true(string.contains(rendered, "width:0%"))
}

pub fn progress_percentage_rounds_to_two_decimals_test() {
  let rendered =
    element.to_string(progress.progress(
      props: progress.props(),
      attrs: [],
      value: 1,
      max: 3,
    ))

  should.be_true(string.contains(rendered, "width:33.33%"))

  let quarter =
    element.to_string(progress.progress(
      props: progress.props(),
      attrs: [],
      value: 1,
      max: 8,
    ))
  should.be_true(string.contains(quarter, "width:12.5%"))
}
