import gamut/ui/icons/actions
import gamut/ui/icons/icon
import gamut/ui/icons/navigation
import gamut/ui/icons/soft/actions as soft_actions
import gleam/string
import gleeunit/should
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
