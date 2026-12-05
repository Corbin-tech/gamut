import gamut/ui/avatar
import gleeunit/should
import gleam/string
import lustre/element

pub fn avatar_renders_image_with_alt_test() {
  let rendered =
    element.to_string(
      avatar.avatar(
        props: avatar.props(),
        attrs: [],
        src: "/img/corbin.png",
        alt: "Corbin Johnson",
        name: "Corbin Johnson",
      ),
    )

  should.be_true(string.contains(rendered, "gamut-avatar--md"))
  should.be_true(string.contains(rendered, "<img"))
  should.be_true(string.contains(rendered, "src=\"/img/corbin.png\""))
  should.be_true(string.contains(rendered, "alt=\"Corbin Johnson\""))
}

pub fn avatar_empty_src_renders_initials_fallback_test() {
  let rendered =
    element.to_string(
      avatar.avatar(
        props: avatar.props(),
        attrs: [],
        src: "",
        alt: "Corbin Johnson",
        name: "Corbin Johnson",
      ),
    )

  should.be_true(string.contains(rendered, ">CJ</span>"))
  should.be_true(string.contains(rendered, "role=\"img\""))
  should.be_true(string.contains(rendered, "aria-label=\"Corbin Johnson\""))
}

pub fn avatar_renders_size_classes_test() {
  let rendered =
    element.to_string(
      avatar.avatar(
        props: avatar.Props(size: avatar.Lg),
        attrs: [],
        src: "",
        alt: "",
        name: "Ada Lovelace",
      ),
    )

  should.be_true(string.contains(rendered, "gamut-avatar--lg"))
}

pub fn avatar_initials_take_first_two_words_test() {
  let rendered =
    element.to_string(
      avatar.avatar(
        props: avatar.props(),
        attrs: [],
        src: "",
        alt: "",
        name: "grace hopper murray",
      ),
    )

  should.be_true(string.contains(rendered, ">GH</span>"))
}

pub fn avatar_single_word_initial_test() {
  let rendered =
    element.to_string(
      avatar.avatar(
        props: avatar.props(),
        attrs: [],
        src: "",
        alt: "",
        name: "Madonna",
      ),
    )

  should.be_true(string.contains(rendered, ">M</span>"))
}

pub fn avatar_blank_name_renders_question_mark_test() {
  let rendered =
    element.to_string(
      avatar.avatar(
        props: avatar.props(),
        attrs: [],
        src: "",
        alt: "",
        name: "   ",
      ),
    )

  should.be_true(string.contains(rendered, ">?</span>"))
  // An empty aria-label would be invalid ARIA — none is emitted.
  should.be_false(string.contains(rendered, "aria-label"))
}
