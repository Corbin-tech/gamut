//// Theme mode and brand preset helpers.
////
//// Apply these to `<html>` for app-wide theming, or to any wrapper element
//// to theme a subtree (the stylesheet re-declares every scope so both work).
//// Omitting the attribute entirely follows the OS preference.

import lustre/attribute.{type Attribute}

/// Color mode. Omit the attribute entirely (the default) and the stylesheet
/// follows the OS preference via `prefers-color-scheme`.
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
