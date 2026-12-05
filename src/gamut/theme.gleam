//// Theme mode and brand preset helpers.
////
//// Set these on `<html>`. Omitting the attribute entirely follows the OS
//// preference (`prefers-color-scheme`).

import lustre/attribute.{type Attribute}

/// Color mode. `System` (the default state) means "no data-theme attribute":
/// the stylesheet follows `prefers-color-scheme`.
pub type Mode {
  Light
  Dark
}

/// Force a color mode via `data-theme`.
pub fn mode(mode: Mode) -> Attribute(msg) {
  case mode {
    Light -> attribute.data("theme", "light")
    Dark -> attribute.data("theme", "dark")
  }
}

/// Activate a brand preset via `data-brand`.
///
/// Presets remap the primitive scales; semantic token names never change.
pub fn brand(brand: String) -> Attribute(msg) {
  attribute.data("brand", brand)
}
