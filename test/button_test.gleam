import gamut/ui/button
import gleam/list
import gleam/string
import gleeunit/should
import lustre/attribute.{type Attribute}
import lustre/element
import lustre/element/html

fn render(props: button.Props, attrs: List(Attribute(msg))) {
  element.to_string(
    button.button(props: props, attrs: attrs, content: [html.text("Go")]),
  )
}

pub fn button_defaults_to_solid_md_test() {
  let rendered = render(button.props(), [])

  should.be_true(string.contains(rendered, "<button"))
  should.be_true(string.contains(
    rendered,
    "gamut-button gamut-button--solid gamut-button--md",
  ))
  should.be_true(string.contains(rendered, ">Go</button>"))
}

pub fn button_variant_size_class_matrix_test() {
  let variants = [
    #(button.Solid, "gamut-button--solid"),
    #(button.Outline, "gamut-button--outline"),
    #(button.Soft, "gamut-button--soft"),
    #(button.Ghost, "gamut-button--ghost"),
    #(button.Danger, "gamut-button--danger"),
  ]
  let sizes = [
    #(button.Sm, "gamut-button--sm"),
    #(button.Md, "gamut-button--md"),
    #(button.Lg, "gamut-button--lg"),
  ]

  list.each(variants, fn(v) {
    let #(variant, variant_class) = v
    list.each(sizes, fn(s) {
      let #(size, size_class) = s
      let rendered = render(button.Props(variant: variant, size: size), [])

      // Exactly this pair of modifiers, in library order, after the base class.
      should.be_true(string.contains(
        rendered,
        "gamut-button " <> variant_class <> " " <> size_class,
      ))
      // No other variant or size modifier leaks in.
      list.each(variants, fn(other) {
        let #(_, other_class) = other
        case other_class == variant_class {
          True -> Nil
          False -> should.be_false(string.contains(rendered, other_class))
        }
      })
      list.each(sizes, fn(other) {
        let #(_, other_class) = other
        case other_class == size_class {
          True -> Nil
          False -> should.be_false(string.contains(rendered, other_class))
        }
      })
    })
  })
}

pub fn button_merges_user_classes_after_library_classes_test() {
  let rendered =
    render(button.props(), [
      attribute.class("page-cta"),
      attribute.class("wide"),
    ])

  should.be_true(string.contains(
    rendered,
    "gamut-button gamut-button--solid gamut-button--md page-cta wide",
  ))
}

pub fn button_passes_user_attrs_through_test() {
  let rendered =
    render(button.props(), [
      attribute.type_("submit"),
      attribute.disabled(True),
      attribute.attribute("aria-label", "Deploy build"),
      attribute.id("deploy"),
    ])

  should.be_true(string.contains(rendered, "type=\"submit\""))
  should.be_true(string.contains(rendered, "disabled"))
  should.be_true(string.contains(rendered, "aria-label=\"Deploy build\""))
  should.be_true(string.contains(rendered, "id=\"deploy\""))
  // The library's own classes are untouched by the merge.
  should.be_true(string.contains(rendered, "gamut-button--solid"))
}

pub fn button_does_not_submit_unless_asked_test() {
  should.be_true(string.contains(render(button.props(), []), "type=\"button\""))

  let submit = render(button.props(), [attribute.type_("submit")])
  should.be_true(string.contains(submit, "type=\"submit\""))
  should.be_false(string.contains(submit, "type=\"button\""))
}

pub fn button_busy_sets_aria_busy_test() {
  let rendered = render(button.props(), [button.busy()])

  should.be_true(string.contains(rendered, "aria-busy=\"true\""))
}

pub fn button_icon_only_is_named_and_square_test() {
  let rendered = render(button.props(), button.icon_only(label: "Download"))

  should.be_true(string.contains(rendered, "gamut-button--icon"))
  should.be_true(string.contains(rendered, "aria-label=\"Download\""))
}
