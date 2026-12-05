//// Theme mode and brand preset helpers.
////
//// Theming lives on the `<html>` element, where every scope resolves:
//// `data-theme` forces the color mode, `data-brand` activates a preset.
//// Emit the attributes on the root element when you render the document
//// (SSR), or set them at runtime from a running Lustre app with the
//// [`set`](#set) / [`set_brand`](#set_brand) effects.
////
//// > Theming applies at the document root on purpose: semantic tokens are
//// > `var()` chains, and CSS resolves those at the element where they are
//// > declared. A themed subtree is achievable by re-declaring the chains at
//// > a wrapper scope in your own unlayered CSS (the documented escape
//// > hatch), but gamut's contract is root-level theming.

import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}

/// Color mode. Omit the attribute entirely (the default) and the stylesheet
/// follows the OS preference via `prefers-color-scheme`.
pub type Mode {
  Light
  Dark
}

/// An HTML attribute forcing the color mode via `data-theme`.
pub fn mode(mode: Mode) -> Attribute(msg) {
  case mode {
    Light -> attribute.data("theme", "light")
    Dark -> attribute.data("theme", "dark")
  }
}

/// An HTML attribute activating a brand preset via `data-brand`.
///
/// Presets remap the primitive scales; semantic token names never change.
pub fn brand(brand: String) -> Attribute(msg) {
  attribute.data("brand", brand)
}

/// Effect: force a color mode on the document root (`data-theme`).
/// Use in your update function on theme-change messages.
pub fn set(mode: Mode) -> Effect(msg) {
  effect.from(fn(_) {
    case mode {
      Light -> ffi_set_theme("light")
      Dark -> ffi_set_theme("dark")
    }
  })
}

/// Effect: stop forcing a color mode — the document follows the OS
/// preference again (removes `data-theme`).
pub fn follow_system() -> Effect(msg) {
  effect.from(fn(_) { ffi_set_theme("") })
}

/// Effect: activate a brand preset on the document root (`data-brand`).
/// An empty string clears the brand.
pub fn set_brand(brand: String) -> Effect(msg) {
  effect.from(fn(_) { ffi_set_brand(brand) })
}

@external(javascript, "./theme.ffi.mjs", "setTheme")
@external(erlang, "gamut_theme_ffi", "set_theme")
fn ffi_set_theme(value: String) -> Nil

@external(javascript, "./theme.ffi.mjs", "setBrand")
@external(erlang, "gamut_theme_ffi", "set_brand")
fn ffi_set_brand(value: String) -> Nil
