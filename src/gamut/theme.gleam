//// Theme mode and brand preset helpers.
////
//// Theming lives on the `<html>` element, where every scope resolves:
//// `data-theme` forces the color mode, `data-brand` activates a preset.
//// Emit the attributes on the root element when you render the document
//// (SSR), or set them at runtime from a running Lustre app with the
//// [`set`](#set) / [`set_brand`](#set_brand) effects.
////
//// ## No flash on load
////
//// [`set`](#set) and [`set_brand`](#set_brand) remember the choice in
//// `localStorage`. Put [`restore`](#restore) and
//// [`color_scheme_meta`](#color_scheme_meta) in your document `<head>`,
//// before the stylesheet: the script re-applies the remembered mode and
//// brand before the first paint, and the meta tag paints the browser's
//// blank canvas in the right mode before any CSS arrives. Read the same
//// choice into your model with [`saved_mode`](#saved_mode) and
//// [`saved_brand`](#saved_brand), so the first render agrees.
////
//// A switch also never sends a color wave across the page: transitions
//// are off for the one frame in which the attribute changes.
////
//// > Theming applies at the document root on purpose: semantic tokens are
//// > `var()` chains, and CSS resolves those at the element where they are
//// > declared. A themed subtree is achievable by re-declaring the chains at
//// > a wrapper scope in your own unlayered CSS (the documented escape
//// > hatch), but gamut's contract is root-level theming.

import gleam/option.{type Option, None, Some}
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html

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

/// The JavaScript of [`restore`](#restore), for a templating setup that
/// writes the `<head>` itself. It is short and synchronous, and it never
/// throws, even when storage is blocked.
pub const restore_script =
  "try{var d=document.documentElement,t=localStorage.getItem(\"gamut-theme\"),b=localStorage.getItem(\"gamut-brand\");if(t){d.dataset.theme=t;d.style.colorScheme=t}if(b)d.dataset.brand=b}catch(e){}"

/// An inline `<script>` for the document `<head>` that re-applies the
/// remembered mode and brand before the first paint, so a dark-mode
/// visitor never sees a light frame on reload.
pub fn restore() -> Element(msg) {
  html.script([], restore_script)
}

/// `<meta name="color-scheme" content="light dark">`: the browser paints
/// its default canvas and scrollbars in the visitor's mode before the
/// stylesheet loads.
pub fn color_scheme_meta() -> Element(msg) {
  html.meta([
    attribute.name("color-scheme"),
    attribute.content("light dark"),
  ])
}

/// The mode remembered by the last [`set`](#set), if any. `None` on the
/// server and after [`follow_system`](#follow_system).
pub fn saved_mode() -> Option(Mode) {
  case ffi_saved_theme() {
    "light" -> Some(Light)
    "dark" -> Some(Dark)
    _ -> None
  }
}

/// The brand remembered by the last [`set_brand`](#set_brand), or `""`.
pub fn saved_brand() -> String {
  ffi_saved_brand()
}

@external(erlang, "gamut_theme_ffi", "saved_theme")
@external(javascript, "./theme.ffi.mjs", "savedTheme")
fn ffi_saved_theme() -> String

@external(erlang, "gamut_theme_ffi", "saved_brand")
@external(javascript, "./theme.ffi.mjs", "savedBrand")
fn ffi_saved_brand() -> String

@external(erlang, "gamut_theme_ffi", "set_theme")
@external(javascript, "./theme.ffi.mjs", "setTheme")
fn ffi_set_theme(value: String) -> Nil

@external(erlang, "gamut_theme_ffi", "set_brand")
@external(javascript, "./theme.ffi.mjs", "setBrand")
fn ffi_set_brand(value: String) -> Nil
