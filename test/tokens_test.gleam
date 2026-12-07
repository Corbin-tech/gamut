import gamut/tokens
import gamut/ui/input
import gleam/string
import gleeunit/should
import lustre/element

pub fn constants_name_the_css_property_test() {
  tokens.name(tokens.primary) |> should.equal("--gamut-primary")
  tokens.name(tokens.text_2xl) |> should.equal("--gamut-text-2xl")
  tokens.name(tokens.space_s_m) |> should.equal("--gamut-space-s-m")
  tokens.name(tokens.input_height) |> should.equal("--gamut-input-height")
}

pub fn value_constructors_render_css_test() {
  tokens.declarations([
    tokens.set(tokens.primary, tokens.oklch(0.55, 0.16, 330.0)),
    tokens.set(tokens.surface, tokens.hex("fafafa")),
    tokens.set(tokens.text, tokens.hex("#111")),
    tokens.set(tokens.radius, tokens.rem(0.25)),
    tokens.set(tokens.ring_width, tokens.px(3)),
    tokens.set(tokens.motion_duration_quick, tokens.ms(100)),
    tokens.set(tokens.opacity_disabled, tokens.number(0.4)),
    tokens.set(tokens.shadow_strength, tokens.percent(20.0)),
  ])
  |> should.equal(
    "--gamut-primary: oklch(0.55 0.16 330.0); "
    <> "--gamut-surface: #fafafa; "
    <> "--gamut-text: #111; "
    <> "--gamut-radius: 0.25rem; "
    <> "--gamut-ring-width: 3px; "
    <> "--gamut-motion-duration-quick: 100ms; "
    <> "--gamut-opacity-disabled: 0.4; "
    <> "--gamut-shadow-strength: 20.0%;",
  )
}

pub fn easing_font_ref_and_raw_render_css_test() {
  tokens.declarations([
    tokens.set(
      tokens.motion_easing_standard,
      tokens.cubic_bezier(0.2, 0.0, 0.0, 1.0),
    ),
    tokens.set(tokens.font_ui, tokens.font_stack(["Inter Tight", "sans-serif"])),
    tokens.set(tokens.ring_color, tokens.ref(tokens.danger)),
    tokens.set(tokens.space_m, tokens.raw("clamp(1rem, 2vw, 2rem)")),
  ])
  |> should.equal(
    "--gamut-motion-easing-standard: cubic-bezier(0.2, 0.0, 0.0, 1.0); "
    <> "--gamut-font-ui: \"Inter Tight\", sans-serif; "
    <> "--gamut-ring-color: var(--gamut-danger); "
    <> "--gamut-space-m: clamp(1rem, 2vw, 2rem);",
  )
}

pub fn stylesheet_and_style_element_wrap_a_selector_test() {
  let overrides = [tokens.set(tokens.radius, tokens.rem(0.0))]

  tokens.stylesheet(":root", overrides)
  |> should.equal(":root { --gamut-radius: 0.0rem; }")

  tokens.style_element("[data-theme=\"dark\"]", overrides)
  |> element.to_string
  |> should.equal(
    "<style>[data-theme=\"dark\"] { --gamut-radius: 0.0rem; }</style>",
  )
}

pub fn style_sets_component_tokens_on_the_component_test() {
  let rendered =
    input.input(props: input.props(), attrs: [
      tokens.style([tokens.set(tokens.input_height, tokens.rem(3.5))]),
    ])
    |> element.to_string

  should.be_true(string.contains(
    rendered,
    "style=\"--gamut-input-height: 3.5rem;\"",
  ))
}
