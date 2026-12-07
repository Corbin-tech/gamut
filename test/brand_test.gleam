import gamut/brand
import gleam/list
import gleam/string
import gleeunit/should

pub fn css_remaps_the_accent_scale_at_the_hue_test() {
  let assert Ok(css) = brand.css(name: "harbor", hue: 210)

  should.be_true(string.contains(css, ":root[data-brand=\"harbor\"]"))
  should.be_true(string.contains(
    css,
    "[data-theme=\"dark\"][data-brand=\"harbor\"]",
  ))
  // Light step 9 is the solid: L 0.500, C 0.185.
  should.be_true(string.contains(
    css,
    "--gamut-accent-9: oklch(0.500 0.185 210);",
  ))
  // 12 steps × light, automatic dark, forced dark.
  string.split(css, "--gamut-accent-")
  |> list.length
  |> should.equal(37)
}

pub fn css_rejects_names_that_are_not_kebab_case_test() {
  brand.css(name: "Harbor", hue: 210)
  |> should.equal(Error(brand.InvalidName("Harbor")))
  brand.css(name: "harbor-", hue: 210) |> should.be_error
  brand.css(name: "har--bor", hue: 210) |> should.be_error
  brand.css(name: "", hue: 210) |> should.be_error
  brand.css(name: "deep-sea-2", hue: 210) |> should.be_ok
}

pub fn css_rejects_hues_outside_0_to_359_test() {
  brand.css(name: "harbor", hue: 360)
  |> should.equal(Error(brand.InvalidHue("360")))
  brand.css(name: "harbor", hue: -1) |> should.be_error
  brand.css(name: "harbor", hue: 0) |> should.be_ok
}
