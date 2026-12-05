import gamut/ui/kbd
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn kbd_renders_chip_test() {
  let rendered = element.to_string(kbd.kbd([], [html.text("⌘")]))

  should.be_true(string.contains(rendered, "<kbd class=\"gamut-kbd"))
  should.be_true(string.contains(rendered, ">⌘</kbd>"))
}

pub fn kbd_merges_user_attrs_test() {
  let rendered =
    element.to_string(
      kbd.kbd(
        [attribute.class("palette-key"), attribute.id("key-k")],
        [html.text("K")],
      ),
    )

  // Library classes first, user classes after; other attrs pass through.
  should.be_true(string.contains(rendered, "class=\"gamut-kbd"))
  should.be_true(string.contains(rendered, "palette-key"))
  should.be_true(string.contains(rendered, "id=\"key-k\""))
}
