//// Typed token overrides: theme gamut from Gleam instead of hand-written
//// CSS.
////
//// Every `--gamut-*` token has a constant here, typed by the kind of value
//// it holds. [`set`](#set) pairs a token with a value of the same kind, so
//// a length on a color token does not compile:
////
//// ```gleam
//// import gamut/tokens
////
//// let brand = [
////   tokens.set(tokens.primary, tokens.oklch(0.55, 0.16, 330.0)),
////   tokens.set(tokens.radius, tokens.rem(0.25)),
////   tokens.set(tokens.motion_duration_quick, tokens.ms(100)),
//// ]
//// // tokens.set(tokens.primary, tokens.rem(1.0))  -- a type error
//// ```
////
//// ## Where overrides go
////
//// - **Semantic tokens** (`primary`, `radius`, `space_m`, …): render
////   [`style_element`](#style_element) once in your document, or put
////   [`style`](#style) on `<html>`. Both are unlayered, so they beat the
////   `gamut.tokens` layer. On a wrapper element, `style` re-themes only
////   that subtree (see the Theming guide).
//// - **Component tokens** (`input_height`, `card_padding`, …): each
////   component declares its tokens on its own class, so set them on the
////   component itself, with [`style`](#style) in that component's `attrs`.
////   On an ancestor they have no effect.
////
//// The constants are generated from the stylesheets by
//// `tools/gen-tokens.mjs`, so every token that the CSS defines is here.

import gleam/float
import gleam/int
import gleam/list
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// A color: `oklch()`, hex, or a reference to another color token.
pub type Color

/// A length: `rem`, `px`, or a reference to another length token.
pub type Length

/// A duration in milliseconds.
pub type Duration

/// A timing function.
pub type Easing

/// A unitless number: opacity, z-index.
pub type Number

/// A percentage.
pub type Percent

/// A font-family stack.
pub type Font

/// A box-shadow list.
pub type Shadow

/// A gamut token whose value is of the given kind.
pub opaque type Token(kind) {
  Token(name: String)
}

/// A CSS value of the given kind.
pub opaque type Value(kind) {
  Value(css: String)
}

/// One token set to one value.
pub opaque type Override {
  Override(name: String, value: String)
}

/// The custom property name, for example `"--gamut-primary"`.
pub fn name(token: Token(kind)) -> String {
  token.name
}

/// Set a token to a value of the same kind.
pub fn set(token: Token(kind), value: Value(kind)) -> Override {
  Override(name: token.name, value: value.css)
}

/// A length in `rem`.
pub fn rem(amount: Float) -> Value(Length) {
  Value(float.to_string(amount) <> "rem")
}

/// A length in CSS pixels.
pub fn px(amount: Int) -> Value(Length) {
  Value(int.to_string(amount) <> "px")
}

/// A duration in milliseconds. Keep motion at or under 200ms (DESIGN.md).
pub fn ms(amount: Int) -> Value(Duration) {
  Value(int.to_string(amount) <> "ms")
}

/// An `oklch()` color: lightness 0–1, chroma, hue in degrees.
pub fn oklch(
  lightness lightness: Float,
  chroma chroma: Float,
  hue hue: Float,
) -> Value(Color) {
  Value(
    "oklch("
    <> float.to_string(lightness)
    <> " "
    <> float.to_string(chroma)
    <> " "
    <> float.to_string(hue)
    <> ")",
  )
}

/// A hex color. Pass the digits with or without the leading `#`.
pub fn hex(digits: String) -> Value(Color) {
  case digits {
    "#" <> _ -> Value(digits)
    _ -> Value("#" <> digits)
  }
}

/// A unitless number.
pub fn number(amount: Float) -> Value(Number) {
  Value(float.to_string(amount))
}

/// A percentage, for example `percent(12.0)` for `12.0%`.
pub fn percent(amount: Float) -> Value(Percent) {
  Value(float.to_string(amount) <> "%")
}

/// A `cubic-bezier()` timing function.
pub fn cubic_bezier(
  x1: Float,
  y1: Float,
  x2: Float,
  y2: Float,
) -> Value(Easing) {
  Value(
    "cubic-bezier("
    <> string.join(list.map([x1, y1, x2, y2], float.to_string), ", ")
    <> ")",
  )
}

/// A font stack. Family names that contain a space are quoted for you.
pub fn font_stack(families: List(String)) -> Value(Font) {
  families
  |> list.map(fn(family) {
    case string.contains(family, " ") {
      True -> "\"" <> family <> "\""
      False -> family
    }
  })
  |> string.join(", ")
  |> Value
}

/// The value of another token of the same kind: `var(--gamut-…)`.
pub fn ref(token: Token(kind)) -> Value(kind) {
  Value("var(" <> token.name <> ")")
}

/// Any CSS text, for values the constructors above do not cover, such as
/// `clamp()` or `color-mix()`. The kind is yours to get right.
pub fn raw(css: String) -> Value(kind) {
  Value(css)
}

/// The overrides as CSS declarations: `--gamut-radius: 0.25rem; …`.
/// When a token appears twice, the last value wins, as in CSS.
pub fn declarations(overrides: List(Override)) -> String {
  overrides
  |> list.map(fn(o) { o.name <> ": " <> o.value <> ";" })
  |> string.join(" ")
}

/// The overrides as an inline `style` attribute. Use it on `<html>`, on a
/// wrapper (semantic tokens), or on one component (its component tokens).
pub fn style(overrides: List(Override)) -> Attribute(msg) {
  attribute.attribute("style", declarations(overrides))
}

/// A CSS rule that sets the overrides on `selector`, for example
/// `stylesheet(":root", …)` or `stylesheet("[data-theme=\"dark\"]", …)`.
pub fn stylesheet(selector: String, overrides: List(Override)) -> String {
  selector <> " { " <> declarations(overrides) <> " }"
}

/// A `<style>` element that sets the overrides on `selector`. It is
/// unlayered, so it beats the `gamut.tokens` layer. Render it once, for
/// example in your document head.
pub fn style_element(
  selector: String,
  overrides: List(Override),
) -> Element(msg) {
  html.style([], stylesheet(selector, overrides))
}

// BEGIN GENERATED by tools/gen-tokens.mjs — do not edit by hand.

// ——— semantic tokens: set on :root or on a wrapper ———

/// `--gamut-bg-app`. Default: `var(--gamut-gray-1)`.
pub const bg_app: Token(Color) = Token("--gamut-bg-app")

/// `--gamut-bg-subtle`. Default: `var(--gamut-gray-2)`.
pub const bg_subtle: Token(Color) = Token("--gamut-bg-subtle")

/// `--gamut-surface`. Default: `#fff`.
pub const surface: Token(Color) = Token("--gamut-surface")

/// `--gamut-text`. Default: `var(--gamut-gray-12)`.
pub const text: Token(Color) = Token("--gamut-text")

/// `--gamut-text-muted`. Default: `var(--gamut-gray-11)`.
pub const text_muted: Token(Color) = Token("--gamut-text-muted")

/// `--gamut-bg-element`. Default: `var(--gamut-gray-3)`.
pub const bg_element: Token(Color) = Token("--gamut-bg-element")

/// `--gamut-bg-element-hover`. Default: `var(--gamut-gray-4)`.
pub const bg_element_hover: Token(Color) = Token("--gamut-bg-element-hover")

/// `--gamut-bg-element-active`. Default: `var(--gamut-gray-5)`.
pub const bg_element_active: Token(Color) = Token("--gamut-bg-element-active")

/// `--gamut-border-subtle`. Default: `var(--gamut-gray-6)`.
pub const border_subtle: Token(Color) = Token("--gamut-border-subtle")

/// `--gamut-border`. Default: `var(--gamut-gray-7)`.
pub const border: Token(Color) = Token("--gamut-border")

/// `--gamut-border-hover`. Default: `var(--gamut-gray-8)`.
pub const border_hover: Token(Color) = Token("--gamut-border-hover")

/// `--gamut-border-control`. Default: `var(--gamut-gray-8)`.
pub const border_control: Token(Color) = Token("--gamut-border-control")

/// `--gamut-border-control-hover`. Default: `color-mix(in oklch, var(--gamut-border-control) 70%, var(--gamut-text))`.
pub const border_control_hover: Token(Color) =
  Token("--gamut-border-control-hover")

/// `--gamut-primary`. Default: `var(--gamut-accent-9)`.
pub const primary: Token(Color) = Token("--gamut-primary")

/// `--gamut-primary-hover`. Default: `var(--gamut-accent-10)`.
pub const primary_hover: Token(Color) = Token("--gamut-primary-hover")

/// `--gamut-primary-active`. Default: `color-mix(in oklch, var(--gamut-primary-hover) 82%, black)`.
pub const primary_active: Token(Color) = Token("--gamut-primary-active")

/// `--gamut-primary-fg`. Default: `#fff`.
pub const primary_fg: Token(Color) = Token("--gamut-primary-fg")

/// `--gamut-primary-subtle`. Default: `var(--gamut-accent-3)`.
pub const primary_subtle: Token(Color) = Token("--gamut-primary-subtle")

/// `--gamut-primary-subtle-hover`. Default: `var(--gamut-accent-4)`.
pub const primary_subtle_hover: Token(Color) =
  Token("--gamut-primary-subtle-hover")

/// `--gamut-primary-text`. Default: `var(--gamut-accent-11)`.
pub const primary_text: Token(Color) = Token("--gamut-primary-text")

/// `--gamut-success`. Default: `var(--gamut-success-9)`.
pub const success: Token(Color) = Token("--gamut-success")

/// `--gamut-success-hover`. Default: `var(--gamut-success-10)`.
pub const success_hover: Token(Color) = Token("--gamut-success-hover")

/// `--gamut-success-fg`. Default: `#fff`.
pub const success_fg: Token(Color) = Token("--gamut-success-fg")

/// `--gamut-success-subtle`. Default: `var(--gamut-success-3)`.
pub const success_subtle: Token(Color) = Token("--gamut-success-subtle")

/// `--gamut-success-subtle-hover`. Default: `var(--gamut-success-4)`.
pub const success_subtle_hover: Token(Color) =
  Token("--gamut-success-subtle-hover")

/// `--gamut-success-text`. Default: `var(--gamut-success-11)`.
pub const success_text: Token(Color) = Token("--gamut-success-text")

/// `--gamut-warning`. Default: `var(--gamut-warning-9)`.
pub const warning: Token(Color) = Token("--gamut-warning")

/// `--gamut-warning-hover`. Default: `var(--gamut-warning-10)`.
pub const warning_hover: Token(Color) = Token("--gamut-warning-hover")

/// `--gamut-warning-fg`. Default: `#fff`.
pub const warning_fg: Token(Color) = Token("--gamut-warning-fg")

/// `--gamut-warning-subtle`. Default: `var(--gamut-warning-3)`.
pub const warning_subtle: Token(Color) = Token("--gamut-warning-subtle")

/// `--gamut-warning-subtle-hover`. Default: `var(--gamut-warning-4)`.
pub const warning_subtle_hover: Token(Color) =
  Token("--gamut-warning-subtle-hover")

/// `--gamut-warning-text`. Default: `var(--gamut-warning-11)`.
pub const warning_text: Token(Color) = Token("--gamut-warning-text")

/// `--gamut-danger`. Default: `var(--gamut-danger-9)`.
pub const danger: Token(Color) = Token("--gamut-danger")

/// `--gamut-danger-hover`. Default: `var(--gamut-danger-10)`.
pub const danger_hover: Token(Color) = Token("--gamut-danger-hover")

/// `--gamut-danger-active`. Default: `color-mix(in oklch, var(--gamut-danger-hover) 82%, black)`.
pub const danger_active: Token(Color) = Token("--gamut-danger-active")

/// `--gamut-danger-fg`. Default: `#fff`.
pub const danger_fg: Token(Color) = Token("--gamut-danger-fg")

/// `--gamut-danger-subtle`. Default: `var(--gamut-danger-3)`.
pub const danger_subtle: Token(Color) = Token("--gamut-danger-subtle")

/// `--gamut-danger-subtle-hover`. Default: `var(--gamut-danger-4)`.
pub const danger_subtle_hover: Token(Color) =
  Token("--gamut-danger-subtle-hover")

/// `--gamut-danger-text`. Default: `var(--gamut-danger-11)`.
pub const danger_text: Token(Color) = Token("--gamut-danger-text")

/// `--gamut-info`. Default: `var(--gamut-info-9)`.
pub const info: Token(Color) = Token("--gamut-info")

/// `--gamut-info-hover`. Default: `var(--gamut-info-10)`.
pub const info_hover: Token(Color) = Token("--gamut-info-hover")

/// `--gamut-info-fg`. Default: `#fff`.
pub const info_fg: Token(Color) = Token("--gamut-info-fg")

/// `--gamut-info-subtle`. Default: `var(--gamut-info-3)`.
pub const info_subtle: Token(Color) = Token("--gamut-info-subtle")

/// `--gamut-info-subtle-hover`. Default: `var(--gamut-info-4)`.
pub const info_subtle_hover: Token(Color) = Token("--gamut-info-subtle-hover")

/// `--gamut-info-text`. Default: `var(--gamut-info-11)`.
pub const info_text: Token(Color) = Token("--gamut-info-text")

/// `--gamut-ring-color`. Default: `var(--gamut-accent-9)`.
pub const ring_color: Token(Color) = Token("--gamut-ring-color")

/// `--gamut-ring-width`. Default: `2px`.
pub const ring_width: Token(Length) = Token("--gamut-ring-width")

/// `--gamut-ring-offset`. Default: `2px`.
pub const ring_offset: Token(Length) = Token("--gamut-ring-offset")

/// `--gamut-overlay`. Default: `color-mix(in oklab, oklch(0.25 0 0) 45%, transparent)`.
pub const overlay: Token(Color) = Token("--gamut-overlay")

/// `--gamut-z-popover`. Default: `30`.
pub const z_popover: Token(Number) = Token("--gamut-z-popover")

/// `--gamut-z-tooltip`. Default: `40`.
pub const z_tooltip: Token(Number) = Token("--gamut-z-tooltip")

/// `--gamut-z-overlay`. Default: `50`.
pub const z_overlay: Token(Number) = Token("--gamut-z-overlay")

/// `--gamut-z-toast`. Default: `60`.
pub const z_toast: Token(Number) = Token("--gamut-z-toast")

/// `--gamut-opacity-disabled`. Default: `0.5`.
pub const opacity_disabled: Token(Number) = Token("--gamut-opacity-disabled")

/// `--gamut-radius`. Default: `0.5rem`.
pub const radius: Token(Length) = Token("--gamut-radius")

/// `--gamut-radius-sm`. Default: `calc(var(--gamut-radius) - 2px)`.
pub const radius_sm: Token(Length) = Token("--gamut-radius-sm")

/// `--gamut-radius-md`. Default: `var(--gamut-radius)`.
pub const radius_md: Token(Length) = Token("--gamut-radius-md")

/// `--gamut-radius-lg`. Default: `calc(var(--gamut-radius) + 4px)`.
pub const radius_lg: Token(Length) = Token("--gamut-radius-lg")

/// `--gamut-radius-full`. Default: `9999px`.
pub const radius_full: Token(Length) = Token("--gamut-radius-full")

/// `--gamut-shadow-strength`. Default: `12%`.
pub const shadow_strength: Token(Percent) = Token("--gamut-shadow-strength")

/// `--gamut-shadow-color`. Default: `color-mix(in oklab, oklch(0 0 0) calc(var(--gamut-shadow-strength) * 2), transparent)`.
pub const shadow_color: Token(Color) = Token("--gamut-shadow-color")

/// `--gamut-shadow-sm`. Default: `0 1px 2px 0 var(--gamut-shadow-color)`.
pub const shadow_sm: Token(Shadow) = Token("--gamut-shadow-sm")

/// `--gamut-shadow-md`. Default: `0 2px 4px -1px var(--gamut-shadow-color), 0 1px 2px 0 var(--gamut-shadow-color)`.
pub const shadow_md: Token(Shadow) = Token("--gamut-shadow-md")

/// `--gamut-shadow-lg`. Default: `0 8px 24px -6px var(--gamut-shadow-color)`.
pub const shadow_lg: Token(Shadow) = Token("--gamut-shadow-lg")

/// `--gamut-font-ui`. Default: `"Instrument Sans", ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`.
pub const font_ui: Token(Font) = Token("--gamut-font-ui")

/// `--gamut-font-mono`. Default: `ui-monospace, "SF Mono", "Cascadia Code", Menlo, Consolas, monospace`.
pub const font_mono: Token(Font) = Token("--gamut-font-mono")

/// `--gamut-text-xs`. Default: `clamp(0.75rem, 0.7326rem + 0.0054vw, 0.8rem)`.
pub const text_xs: Token(Length) = Token("--gamut-text-xs")

/// `--gamut-text-sm`. Default: `clamp(0.8333rem, 0.8101rem + 0.1159vw, 0.9rem)`.
pub const text_sm: Token(Length) = Token("--gamut-text-sm")

/// `--gamut-text-md`. Default: `clamp(1rem, 0.9565rem + 0.2174vw, 1.125rem)`.
pub const text_md: Token(Length) = Token("--gamut-text-md")

/// `--gamut-text-lg`. Default: `clamp(1.2rem, 1.1283rem + 0.3587vw, 1.4063rem)`.
pub const text_lg: Token(Length) = Token("--gamut-text-lg")

/// `--gamut-text-xl`. Default: `clamp(1.44rem, 1.3295rem + 0.5527vw, 1.7578rem)`.
pub const text_xl: Token(Length) = Token("--gamut-text-xl")

/// `--gamut-text-2xl`. Default: `clamp(1.728rem, 1.5648rem + 0.8161vw, 2.1973rem)`.
pub const text_2xl: Token(Length) = Token("--gamut-text-2xl")

/// `--gamut-text-3xl`. Default: `clamp(2.0736rem, 1.8395rem + 1.1704vw, 2.7466rem)`.
pub const text_3xl: Token(Length) = Token("--gamut-text-3xl")

/// `--gamut-text-4xl`. Default: `clamp(2.4883rem, 2.1597rem + 1.6433vw, 3.4332rem)`.
pub const text_4xl: Token(Length) = Token("--gamut-text-4xl")

/// `--gamut-space-3xs`. Default: `clamp(0.25rem, 0.2283rem + 0.1087vw, 0.3125rem)`.
pub const space_3xs: Token(Length) = Token("--gamut-space-3xs")

/// `--gamut-space-2xs`. Default: `clamp(0.5rem, 0.4565rem + 0.2174vw, 0.625rem)`.
pub const space_2xs: Token(Length) = Token("--gamut-space-2xs")

/// `--gamut-space-xs`. Default: `clamp(0.75rem, 0.6848rem + 0.3261vw, 0.9375rem)`.
pub const space_xs: Token(Length) = Token("--gamut-space-xs")

/// `--gamut-space-s`. Default: `clamp(1rem, 0.913rem + 0.4348vw, 1.25rem)`.
pub const space_s: Token(Length) = Token("--gamut-space-s")

/// `--gamut-space-m`. Default: `clamp(1.5rem, 1.3696rem + 0.6522vw, 1.875rem)`.
pub const space_m: Token(Length) = Token("--gamut-space-m")

/// `--gamut-space-l`. Default: `clamp(2rem, 1.8261rem + 0.8696vw, 2.5rem)`.
pub const space_l: Token(Length) = Token("--gamut-space-l")

/// `--gamut-space-xl`. Default: `clamp(3rem, 2.7391rem + 1.3043vw, 3.75rem)`.
pub const space_xl: Token(Length) = Token("--gamut-space-xl")

/// `--gamut-space-2xl`. Default: `clamp(4rem, 3.6522rem + 1.7391vw, 5rem)`.
pub const space_2xl: Token(Length) = Token("--gamut-space-2xl")

/// `--gamut-space-3xl`. Default: `clamp(6rem, 5.4783rem + 2.6087vw, 7.5rem)`.
pub const space_3xl: Token(Length) = Token("--gamut-space-3xl")

/// `--gamut-space-s-m`. Default: `clamp(1rem, 0.6957rem + 1.5217vw, 1.875rem)`.
pub const space_s_m: Token(Length) = Token("--gamut-space-s-m")

/// `--gamut-space-m-l`. Default: `clamp(1.5rem, 1.1522rem + 1.7391vw, 2.5rem)`.
pub const space_m_l: Token(Length) = Token("--gamut-space-m-l")

/// `--gamut-space-l-xl`. Default: `clamp(2rem, 1.3913rem + 3.0435vw, 3.75rem)`.
pub const space_l_xl: Token(Length) = Token("--gamut-space-l-xl")

/// `--gamut-icon-stroke`. Default: `2`.
pub const icon_stroke: Token(Number) = Token("--gamut-icon-stroke")

/// `--gamut-icon-tone`. Default: `color-mix(in oklch, currentColor 62%, var(--gamut-bg-app))`.
pub const icon_tone: Token(Color) = Token("--gamut-icon-tone")

/// `--gamut-motion-duration-instant`. Default: `50ms`.
pub const motion_duration_instant: Token(Duration) =
  Token("--gamut-motion-duration-instant")

/// `--gamut-motion-duration-quick`. Default: `120ms`.
pub const motion_duration_quick: Token(Duration) =
  Token("--gamut-motion-duration-quick")

/// `--gamut-motion-duration-moderate`. Default: `200ms`.
pub const motion_duration_moderate: Token(Duration) =
  Token("--gamut-motion-duration-moderate")

/// `--gamut-motion-duration-slow`. Default: `350ms`.
pub const motion_duration_slow: Token(Duration) =
  Token("--gamut-motion-duration-slow")

/// `--gamut-motion-easing-standard`. Default: `cubic-bezier(0.2, 0, 0, 1)`.
pub const motion_easing_standard: Token(Easing) =
  Token("--gamut-motion-easing-standard")

/// `--gamut-motion-easing-in`. Default: `cubic-bezier(0.4, 0, 1, 1)`.
pub const motion_easing_in: Token(Easing) = Token("--gamut-motion-easing-in")

/// `--gamut-motion-easing-out`. Default: `cubic-bezier(0, 0, 0.2, 1)`.
pub const motion_easing_out: Token(Easing) = Token("--gamut-motion-easing-out")

/// `--gamut-motion-easing-overshoot`. Default: `cubic-bezier(0.34, 1.4, 0.64, 1)`.
pub const motion_easing_overshoot: Token(Easing) =
  Token("--gamut-motion-easing-overshoot")

// ——— alert: set in the component's own attrs ———

/// `--gamut-alert-padding`. A alert override point. Default: `var(--gamut-space-m)`.
pub const alert_padding: Token(Length) = Token("--gamut-alert-padding")

/// `--gamut-alert-gap`. A alert override point. Default: `var(--gamut-space-2xs)`.
pub const alert_gap: Token(Length) = Token("--gamut-alert-gap")

/// `--gamut-alert-radius`. A alert override point. Default: `var(--gamut-radius-md)`.
pub const alert_radius: Token(Length) = Token("--gamut-alert-radius")

/// `--gamut-alert-border-color`. A alert override point. Default: `var(--gamut-border-subtle)`.
pub const alert_border_color: Token(Color) = Token("--gamut-alert-border-color")

/// `--gamut-alert-accent`. A alert override point. Default: `var(--gamut-text)`.
pub const alert_accent: Token(Color) = Token("--gamut-alert-accent")

/// `--gamut-alert-dismiss-hover`. A alert override point. Default: `var(--gamut-bg-element)`.
pub const alert_dismiss_hover: Token(Color) =
  Token("--gamut-alert-dismiss-hover")

// ——— avatar: set in the component's own attrs ———

/// `--gamut-avatar-size`. A avatar override point. Default: `2.5rem`.
pub const avatar_size: Token(Length) = Token("--gamut-avatar-size")

/// `--gamut-avatar-font-size`. A avatar override point. Default: `var(--gamut-text-sm)`.
pub const avatar_font_size: Token(Length) = Token("--gamut-avatar-font-size")

// ——— badge: set in the component's own attrs ———

/// `--gamut-badge-height`. A badge override point. Default: `1.5rem`.
pub const badge_height: Token(Length) = Token("--gamut-badge-height")

/// `--gamut-badge-padding-inline`. A badge override point. Default: `var(--gamut-space-2xs)`.
pub const badge_padding_inline: Token(Length) =
  Token("--gamut-badge-padding-inline")

// ——— breadcrumb: set in the component's own attrs ———

/// `--gamut-breadcrumb-separator-gap`. A breadcrumb override point. Default: `var(--gamut-space-2xs)`.
pub const breadcrumb_separator_gap: Token(Length) =
  Token("--gamut-breadcrumb-separator-gap")

// ——— calendar: set in the component's own attrs ———

/// `--gamut-calendar-cell`. A calendar override point. Default: `2.25rem`.
pub const calendar_cell: Token(Length) = Token("--gamut-calendar-cell")

// ——— card: set in the component's own attrs ———

/// `--gamut-card-padding`. A card override point. Default: `var(--gamut-space-m)`.
pub const card_padding: Token(Length) = Token("--gamut-card-padding")

// ——— checkbox: set in the component's own attrs ———

/// `--gamut-checkbox-box`. A checkbox override point. Default: `1.25rem`.
pub const checkbox_box: Token(Length) = Token("--gamut-checkbox-box")

/// `--gamut-checkbox-hit`. A checkbox override point. Default: `max(var(--gamut-checkbox-box), 1.5rem)`.
pub const checkbox_hit: Token(Length) = Token("--gamut-checkbox-hit")

// ——— command-palette: set in the component's own attrs ———

/// `--gamut-command-palette-width`. A command-palette override point. Default: `36rem`.
pub const command_palette_width: Token(Length) =
  Token("--gamut-command-palette-width")

// ——— dialog: set in the component's own attrs ———

/// `--gamut-alert-dialog-accent`. A dialog override point. Default: `var(--gamut-danger)`.
pub const alert_dialog_accent: Token(Color) =
  Token("--gamut-alert-dialog-accent")

// ——— field: set in the component's own attrs ———

/// `--gamut-field-gap`. A field override point. Default: `var(--gamut-space-2xs)`.
pub const field_gap: Token(Length) = Token("--gamut-field-gap")

// ——— floating: set in the component's own attrs ———

/// `--gamut-floating-offset`. A floating override point. Default: `var(--gamut-space-3xs)`.
pub const floating_offset: Token(Length) = Token("--gamut-floating-offset")

// ——— hover-card: set in the component's own attrs ———

/// `--gamut-hover-card-show-delay`. A hover-card override point. Default: `500ms`.
pub const hover_card_show_delay: Token(Duration) =
  Token("--gamut-hover-card-show-delay")

/// `--gamut-hover-card-width`. A hover-card override point. Default: `18rem`.
pub const hover_card_width: Token(Length) = Token("--gamut-hover-card-width")

// ——— icon-motion: set in the component's own attrs ———

/// `--gamut-icon-lift`. A icon-motion override point. Default: `2px`.
pub const icon_lift: Token(Length) = Token("--gamut-icon-lift")

/// `--gamut-icon-bounce`. A icon-motion override point. Default: `2px`.
pub const icon_bounce: Token(Length) = Token("--gamut-icon-bounce")

/// `--gamut-icon-swing`. A icon-motion override point. Default: `10`.
pub const icon_swing: Token(Number) = Token("--gamut-icon-swing")

/// `--gamut-icon-pulse`. A icon-motion override point. Default: `1.12`.
pub const icon_pulse: Token(Number) = Token("--gamut-icon-pulse")

// ——— input: set in the component's own attrs ———

/// `--gamut-input-height`. A input override point. Default: `2.5rem`.
pub const input_height: Token(Length) = Token("--gamut-input-height")

// ——— menu: set in the component's own attrs ———

/// `--gamut-menu-padding`. A menu override point. Default: `var(--gamut-space-3xs)`.
pub const menu_padding: Token(Length) = Token("--gamut-menu-padding")

// ——— navigation-menu: set in the component's own attrs ———

/// `--gamut-nav-menu-panel-width`. A navigation-menu override point. Default: `20rem`.
pub const nav_menu_panel_width: Token(Length) =
  Token("--gamut-nav-menu-panel-width")

// ——— popover: set in the component's own attrs ———

/// `--gamut-popover-padding`. A popover override point. Default: `var(--gamut-space-s)`.
pub const popover_padding: Token(Length) = Token("--gamut-popover-padding")

/// `--gamut-popover-width`. A popover override point. Default: `18rem`.
pub const popover_width: Token(Length) = Token("--gamut-popover-width")

// ——— progress: set in the component's own attrs ———

/// `--gamut-progress-track-height`. A progress override point. Default: `0.5rem`.
pub const progress_track_height: Token(Length) =
  Token("--gamut-progress-track-height")

/// `--gamut-progress-track`. A progress override point. Default: `var(--gamut-bg-element-active)`.
pub const progress_track: Token(Color) = Token("--gamut-progress-track")

// ——— radio: set in the component's own attrs ———

/// `--gamut-radio-box`. A radio override point. Default: `1.25rem`.
pub const radio_box: Token(Length) = Token("--gamut-radio-box")

/// `--gamut-radio-hit`. A radio override point. Default: `max(var(--gamut-radio-box), 1.5rem)`.
pub const radio_hit: Token(Length) = Token("--gamut-radio-hit")

// ——— resizable: set in the component's own attrs ———

/// `--gamut-resizable-size`. A resizable override point. Default: `50%`.
pub const resizable_size: Token(Percent) = Token("--gamut-resizable-size")

/// `--gamut-resizable-handle`. A resizable override point. Default: `0.5rem`.
pub const resizable_handle: Token(Length) = Token("--gamut-resizable-handle")

// ——— scroll-area: set in the component's own attrs ———

/// `--gamut-scroll-area-max-height`. A scroll-area override point. Default: `16rem`.
pub const scroll_area_max_height: Token(Length) =
  Token("--gamut-scroll-area-max-height")

// ——— select: set in the component's own attrs ———

/// `--gamut-select-height`. A select override point. Default: `2.5rem`.
pub const select_height: Token(Length) = Token("--gamut-select-height")

/// `--gamut-select-listbox-max-height`. A select override point. Default: `16rem`.
pub const select_listbox_max_height: Token(Length) =
  Token("--gamut-select-listbox-max-height")

// ——— separator: set in the component's own attrs ———

/// `--gamut-separator-thickness`. A separator override point. Default: `1px`.
pub const separator_thickness: Token(Length) =
  Token("--gamut-separator-thickness")

/// `--gamut-separator-color`. A separator override point. Default: `var(--gamut-border-subtle)`.
pub const separator_color: Token(Color) = Token("--gamut-separator-color")

// ——— sidebar: set in the component's own attrs ———

/// `--gamut-sidebar-width`. A sidebar override point. Default: `16rem`.
pub const sidebar_width: Token(Length) = Token("--gamut-sidebar-width")

// ——— skeleton: set in the component's own attrs ———

/// `--gamut-skeleton-pulse-duration`. A skeleton override point. Default: `1.5s`.
pub const skeleton_pulse_duration: Token(Duration) =
  Token("--gamut-skeleton-pulse-duration")

/// `--gamut-skeleton-pulse-min-opacity`. A skeleton override point. Default: `0.55`.
pub const skeleton_pulse_min_opacity: Token(Number) =
  Token("--gamut-skeleton-pulse-min-opacity")

/// `--gamut-skeleton-fill`. A skeleton override point. Default: `var(--gamut-bg-element-active)`.
pub const skeleton_fill: Token(Color) = Token("--gamut-skeleton-fill")

// ——— spinner: set in the component's own attrs ———

/// `--gamut-spinner-size`. A spinner override point. Default: `1.5rem`.
pub const spinner_size: Token(Length) = Token("--gamut-spinner-size")

/// `--gamut-spinner-thickness`. A spinner override point. Default: `2px`.
pub const spinner_thickness: Token(Length) = Token("--gamut-spinner-thickness")

/// `--gamut-spinner-duration`. A spinner override point. Default: `0.75s`.
pub const spinner_duration: Token(Duration) = Token("--gamut-spinner-duration")

// ——— switch: set in the component's own attrs ———

/// `--gamut-switch-track-width`. A switch override point. Default: `2.5rem`.
pub const switch_track_width: Token(Length) = Token("--gamut-switch-track-width")

/// `--gamut-switch-track-height`. A switch override point. Default: `1.5rem`.
pub const switch_track_height: Token(Length) =
  Token("--gamut-switch-track-height")

/// `--gamut-switch-knob`. A switch override point. Default: `1.125rem`.
pub const switch_knob: Token(Length) = Token("--gamut-switch-knob")

/// `--gamut-switch-hit`. A switch override point. Default: `max(var(--gamut-switch-track-height), 1.5rem)`.
pub const switch_hit: Token(Length) = Token("--gamut-switch-hit")

/// `--gamut-switch-track-off`. A switch override point. Default: `var(--gamut-border-control)`.
pub const switch_track_off: Token(Color) = Token("--gamut-switch-track-off")

/// `--gamut-switch-track-off-hover`. A switch override point. Default: `var(--gamut-border-control-hover)`.
pub const switch_track_off_hover: Token(Color) =
  Token("--gamut-switch-track-off-hover")

/// `--gamut-switch-travel`. A switch override point. Default: `calc(var(--gamut-switch-track-width) - var(--gamut-switch-track-height))`.
pub const switch_travel: Token(Length) = Token("--gamut-switch-travel")

// ——— table: set in the component's own attrs ———

/// `--gamut-table-cell-padding-block`. A table override point. Default: `var(--gamut-space-2xs)`.
pub const table_cell_padding_block: Token(Length) =
  Token("--gamut-table-cell-padding-block")

/// `--gamut-table-cell-padding-inline`. A table override point. Default: `var(--gamut-space-s)`.
pub const table_cell_padding_inline: Token(Length) =
  Token("--gamut-table-cell-padding-inline")

// ——— tabs: set in the component's own attrs ———

/// `--gamut-tabs-underline-width`. A tabs override point. Default: `2px`.
pub const tabs_underline_width: Token(Length) =
  Token("--gamut-tabs-underline-width")

// ——— textarea: set in the component's own attrs ———

/// `--gamut-textarea-min-height`. A textarea override point. Default: `2.5rem`.
pub const textarea_min_height: Token(Length) =
  Token("--gamut-textarea-min-height")

// ——— toast: set in the component's own attrs ———

/// `--gamut-toast-width`. A toast override point. Default: `22rem`.
pub const toast_width: Token(Length) = Token("--gamut-toast-width")

/// `--gamut-toast-accent`. A toast override point. Default: `var(--gamut-border)`.
pub const toast_accent: Token(Color) = Token("--gamut-toast-accent")

/// `--gamut-toast-icon`. A toast override point. Default: `var(--gamut-text-muted)`.
pub const toast_icon: Token(Color) = Token("--gamut-toast-icon")

// ——— tooltip: set in the component's own attrs ———

/// `--gamut-tooltip-show-delay`. A tooltip override point. Default: `400ms`.
pub const tooltip_show_delay: Token(Duration) =
  Token("--gamut-tooltip-show-delay")

/// `--gamut-tooltip-bg`. A tooltip override point. Default: `var(--gamut-text)`.
pub const tooltip_bg: Token(Color) = Token("--gamut-tooltip-bg")

/// `--gamut-tooltip-fg`. A tooltip override point. Default: `var(--gamut-bg-app)`.
pub const tooltip_fg: Token(Color) = Token("--gamut-tooltip-fg")
// END GENERATED
