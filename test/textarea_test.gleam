import gamut/ui/textarea
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element

pub fn textarea_renders_default_classes_test() {
  let rendered =
    element.to_string(
      textarea.textarea(
        props: textarea.props(),
        attrs: [],
        value: "Ships on Friday",
      ),
    )

  should.be_true(string.contains(rendered, "gamut-textarea"))
  should.be_true(string.contains(rendered, "gamut-textarea--md"))
  should.be_true(string.contains(rendered, ">Ships on Friday</textarea>"))
}

pub fn textarea_renders_size_classes_test() {
  let sm =
    element.to_string(
      textarea.textarea(
        props: textarea.Props(size: textarea.Sm),
        attrs: [],
        value: "",
      ),
    )
  let lg =
    element.to_string(
      textarea.textarea(
        props: textarea.Props(size: textarea.Lg),
        attrs: [],
        value: "",
      ),
    )

  should.be_true(string.contains(sm, "gamut-textarea--sm"))
  should.be_true(string.contains(lg, "gamut-textarea--lg"))
}

pub fn textarea_passes_attrs_and_value_through_test() {
  let rendered =
    element.to_string(
      textarea.textarea(
        props: textarea.props(),
        attrs: [
          attribute.rows(4),
          attribute.placeholder("Add a note"),
          attribute.name("note"),
          attribute.disabled(True),
          attribute.aria_invalid("true"),
        ],
        value: "Ships on Friday",
      ),
    )

  should.be_true(string.contains(rendered, "rows=\"4\""))
  should.be_true(string.contains(rendered, "placeholder=\"Add a note\""))
  should.be_true(string.contains(rendered, "name=\"note\""))
  should.be_true(string.contains(rendered, " disabled"))
  should.be_true(string.contains(rendered, "aria-invalid=\"true\""))
  should.be_true(string.contains(rendered, ">Ships on Friday</textarea>"))
}

pub fn textarea_merges_user_classes_test() {
  let rendered =
    element.to_string(
      textarea.textarea(
        props: textarea.props(),
        attrs: [attribute.class("row-field")],
        value: "",
      ),
    )

  // Library classes first, user classes after.
  should.be_true(string.contains(rendered, "class=\"gamut-textarea"))
  should.be_true(string.contains(rendered, "gamut-textarea--md"))
  should.be_true(string.contains(rendered, "row-field"))
}
