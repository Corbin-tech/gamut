import gamut/ui/tooltip
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

pub fn tooltip_renders_wrapper_and_bubble_test() {
  let rendered =
    element.to_string(
      tooltip.tooltip(
        props: tooltip.props(),
        attrs: [],
        label: "Copies the invoice number to your clipboard",
        content: [html.button([], [html.text("Copy")])],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-tooltip"))
  should.be_true(string.contains(rendered, "gamut-tooltip--top"))
  should.be_true(string.contains(rendered, "gamut-tooltip__bubble"))
  should.be_true(string.contains(rendered, "role=\"tooltip\""))
  should.be_true(string.contains(
    rendered,
    "Copies the invoice number to your clipboard",
  ))
  // The user's trigger passes through inside the wrapper.
  should.be_true(string.contains(rendered, "<button"))
  should.be_true(string.contains(rendered, ">Copy</button>"))
}

pub fn bubble_id_renders_when_set_test() {
  let rendered =
    element.to_string(
      tooltip.tooltip(
        props: tooltip.Props(..tooltip.props(), id: "copy-tip"),
        attrs: [],
        label: "Copies to your clipboard",
        content: [html.button([], [html.text("Copy")])],
      ),
    )

  should.be_true(string.contains(rendered, "id=\"copy-tip\""))
}

pub fn bubble_has_no_id_by_default_test() {
  let rendered =
    element.to_string(
      tooltip.tooltip(
        props: tooltip.props(),
        attrs: [],
        label: "Copies to your clipboard",
        content: [html.button([], [html.text("Copy")])],
      ),
    )

  should.be_false(string.contains(rendered, "id=\""))
}

pub fn placement_bottom_modifier_test() {
  let rendered =
    element.to_string(
      tooltip.tooltip(
        props: tooltip.Props(..tooltip.props(), placement: tooltip.Bottom),
        attrs: [],
        label: "Copies to your clipboard",
        content: [html.button([], [html.text("Copy")])],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-tooltip--bottom"))
  should.be_false(string.contains(rendered, "gamut-tooltip--top"))
}

pub fn dismissed_tooltip_is_marked_and_keeps_its_trigger_test() {
  let render = fn(dismissed) {
    element.to_string(
      tooltip.tooltip(
        props: tooltip.Props(..tooltip.props(), dismissed: dismissed),
        attrs: [],
        label: "Copies to your clipboard",
        content: [html.button([], [html.text("Copy")])],
      ),
    )
  }

  should.be_false(string.contains(render(False), "data-dismissed"))
  // The trigger stays mounted, so it keeps focus; only the bubble hides.
  should.be_true(string.contains(render(True), "data-dismissed"))
  should.be_true(string.contains(render(True), ">Copy</button>"))
  should.be_true(string.contains(render(True), "role=\"tooltip\""))
}
