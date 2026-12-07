import gamut/ui/resizable
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

pub fn handle_is_a_window_splitter_test() {
  let rendered =
    resizable.resizable(
      props: resizable.props(),
      attrs: [],
      id: "editor",
      size: 40,
      first: [html.text("Files")],
      second: [html.text("Code")],
      on_action: fn(a) { a },
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "role=\"separator\""))
  should.be_true(string.contains(rendered, "aria-valuenow=\"40\""))
  should.be_true(string.contains(rendered, "aria-valuemin=\"15\""))
  should.be_true(string.contains(rendered, "aria-valuemax=\"85\""))
  should.be_true(string.contains(rendered, "aria-controls=\"editor-first\""))
  should.be_true(string.contains(rendered, "aria-orientation=\"vertical\""))
  should.be_true(string.contains(rendered, "--gamut-resizable-size:40%"))
}

pub fn size_is_clamped_when_rendered_test() {
  resizable.resizable(
    props: resizable.props(),
    attrs: [],
    id: "editor",
    size: 99,
    first: [],
    second: [],
    on_action: fn(a) { a },
  )
  |> element.to_string
  |> string.contains("aria-valuenow=\"85\"")
  |> should.be_true
}

pub fn keys_step_and_clamp_test() {
  let props = resizable.props()
  resizable.action(key: "ArrowRight", size: 40, props: props)
  |> should.equal(Ok(45))
  resizable.action(key: "ArrowLeft", size: 40, props: props)
  |> should.equal(Ok(35))
  resizable.action(key: "ArrowRight", size: 84, props: props)
  |> should.equal(Ok(85))
  resizable.action(key: "Home", size: 40, props: props)
  |> should.equal(Ok(15))
  resizable.action(key: "ArrowDown", size: 40, props: props)
  |> should.equal(Error(Nil))
  resizable.action(
    key: "ArrowDown",
    size: 40,
    props: resizable.Props(..props, orientation: resizable.Vertical),
  )
  |> should.equal(Ok(45))
}
