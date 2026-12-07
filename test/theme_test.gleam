import gamut/theme
import gleam/option.{None}
import gleam/string
import gleeunit/should
import lustre/element

pub fn restore_is_an_inline_script_that_never_throws_test() {
  let rendered = element.to_string(theme.restore())

  should.be_true(string.starts_with(rendered, "<script>try{"))
  should.be_true(string.contains(
    rendered,
    "localStorage.getItem(\"gamut-theme\")",
  ))
  should.be_true(string.contains(rendered, "catch(e){}</script>"))
}

pub fn color_scheme_meta_covers_both_modes_test() {
  let rendered = element.to_string(theme.color_scheme_meta())

  should.be_true(string.contains(rendered, "name=\"color-scheme\""))
  should.be_true(string.contains(rendered, "content=\"light dark\""))
}

pub fn nothing_is_saved_on_the_server_test() {
  theme.saved_mode() |> should.equal(None)
  theme.saved_brand() |> should.equal("")
}
