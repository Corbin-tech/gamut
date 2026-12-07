import gamut/ui/icons/actions
import gamut/ui/icons/icon
import gamut/ui/icons/navigation
import gamut/ui/icons/soft/actions as soft_actions
import gamut/ui/icons/status
import gleam/string
import gleeunit/should
import lustre/attribute
import lustre/element

pub fn motion_is_declared_but_not_opted_in_test() {
  let rendered = element.to_string(actions.trash([]))
  should.be_true(string.contains(rendered, "data-motion=\"lift\""))
  should.be_true(string.contains(rendered, "gamut-icon__move"))
  should.be_false(string.contains(rendered, "gamut-icon--animated"))
}

pub fn animated_opts_in_test() {
  let rendered = element.to_string(actions.trash([icon.animated()]))
  should.be_true(string.contains(rendered, "gamut-icon--animated"))
  should.be_true(string.contains(rendered, "gamut-icon"))
}

pub fn rotate_carries_its_symmetry_period_test() {
  let rendered = element.to_string(navigation.refresh_cw([]))
  should.be_true(string.contains(rendered, "data-motion=\"rotate\""))
  should.be_true(string.contains(rendered, "--gamut-icon-turn:180deg"))
}

pub fn draw_normalizes_the_path_length_test() {
  let rendered = element.to_string(actions.check([]))
  should.be_true(string.contains(rendered, "pathLength=\"1\""))
}

pub fn an_icon_without_motion_is_unchanged_test() {
  let rendered = element.to_string(actions.filter([icon.animated()]))
  should.be_false(string.contains(rendered, "data-motion"))
}

pub fn soft_style_shares_names_and_root_test() {
  let rendered = element.to_string(soft_actions.trash([]))
  should.be_true(string.contains(rendered, "gamut-icon"))
  should.be_true(string.contains(rendered, "viewBox=\"0 0 24 24\""))
  should.be_true(string.contains(rendered, "data-tone=\"light\""))
  should.be_true(string.contains(rendered, "data-motion=\"lift\""))
}

pub fn play_and_labeled_helpers_emit_expected_attributes_test() {
  let played = element.to_string(actions.trash([icon.animated(), icon.play()]))
  should.be_true(string.contains(played, "gamut-icon--animated"))
  should.be_true(string.contains(played, "data-play"))

  let labeled = element.to_string(status.help_circle(icon.labeled("Help")))
  should.be_true(string.contains(labeled, "aria-hidden=\"false\""))
  should.be_true(string.contains(labeled, "role=\"img\""))
  should.be_true(string.contains(labeled, "aria-label=\"Help\""))
}

pub fn empty_preset_omits_data_motion_test() {
  let rendered =
    element.to_string(icon.motion("", "", [], [icon.glyph("M5 12h14")]))
  should.be_false(string.contains(rendered, "data-motion"))
}

pub fn nudge_and_swing_carry_vector_and_pivot_test() {
  let nudged = element.to_string(actions.download([]))
  should.be_true(string.contains(nudged, "data-motion=\"nudge\""))
  should.be_true(string.contains(nudged, "--gamut-icon-dx:0px"))
  should.be_true(string.contains(nudged, "--gamut-icon-dy:2px"))

  let swung = element.to_string(status.bell([]))
  should.be_true(string.contains(swung, "data-motion=\"swing\""))
  should.be_true(string.contains(swung, "transform-origin:12px 3px"))
}

pub fn rotate_merges_user_style_attribute_test() {
  let rendered =
    element.to_string(navigation.refresh_cw([attribute.style("color", "red")]))
  should.be_true(string.contains(rendered, "--gamut-icon-turn:180deg"))
  should.be_true(string.contains(rendered, "color:red"))
}
