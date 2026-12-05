import gamut/ui/icons/actions
import gamut/ui/icons/navigation
import gleeunit/should
import gleam/string
import lustre/element

pub fn icon_renders_shared_root_test() {
  let rendered = element.to_string(navigation.chevron_right([]))
  should.be_true(string.contains(rendered, "viewBox=\"0 0 24 24\""))
  should.be_true(string.contains(rendered, "stroke=\"currentColor\""))
  should.be_true(string.contains(rendered, "aria-hidden=\"true\""))
  should.be_true(string.contains(rendered, "gamut-icon"))
}

pub fn icon_path_data_is_present_test() {
  let rendered = element.to_string(actions.check([]))
  should.be_true(string.contains(rendered, "<path"))
  should.be_true(string.contains(rendered, "d=\"M4.5 12.5l5 5L19.5 7\""))
}

pub fn alias_renders_the_same_glyph_test() {
  let rendered = element.to_string(navigation.close([]))
  should.be_true(string.contains(rendered, "d=\"M6 6l12 12M18 6L6 18\""))
}
