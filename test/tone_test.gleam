import gamut/ui/tone
import gleam/list
import gleeunit/should

pub fn tone_name_covers_every_tone_test() {
  let cases = [
    #(tone.Neutral, "neutral"),
    #(tone.Primary, "primary"),
    #(tone.Success, "success"),
    #(tone.Warning, "warning"),
    #(tone.Danger, "danger"),
    #(tone.Info, "info"),
  ]

  list.each(cases, fn(c) {
    let #(t, expected) = c
    should.equal(tone.name(t), expected)
  })
}

pub fn tone_names_are_unique_test() {
  let all = [
    tone.name(tone.Neutral),
    tone.name(tone.Primary),
    tone.name(tone.Success),
    tone.name(tone.Warning),
    tone.name(tone.Danger),
    tone.name(tone.Info),
  ]

  should.equal(list.unique(all) |> list.length, list.length(all))
}
