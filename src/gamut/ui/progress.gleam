//// Typed progress bar: a known value, or indeterminate activity.
////
//// Renders a track `<div role="progressbar">` with an inner fill. The
//// `progressbar` role follows the WAI-ARIA guidance the APG Meter pattern
//// (https://www.w3.org/WAI/ARIA/apg/patterns/meter/) points to for progress:
//// a meter shows a *static* quantity, while `progressbar` communicates task
//// completion. The role requires an accessible name — pass
//// `attribute.aria_label("Uploading photos")` (or `aria-labelledby`) in
//// `attrs`. `aria-valuenow` is omitted in `Indeterminate` mode, which is how
//// the role signals "working, duration unknown"; pass
//// `attribute.aria_valuetext("3 of 8 files")` when a bare percentage would
//// mislead.
////
//// Deviation from the library's `(props, attrs, content)` call shape: the
//// content is the numeric `value`/`max` pair — the bar has no child content.
////
//// ```gleam
//// progress.progress(
////   props: progress.Props(..progress.props(), mode: progress.Indeterminate),
////   attrs: [attribute.aria_label("Loading results")],
////   value: 0,
////   max: 100,
//// )
//// ```
////
//// Tokens consumed (scoped as `--gamut-progress-*` inside the component
//// class): `--gamut-progress-track` (`--gamut-bg-element-active`),
//// `--gamut-primary` (fill), `--gamut-radius-full`, and the fill width
//// transition reads `--gamut-motion-duration-quick` +
//// `--gamut-motion-easing-standard`. The indeterminate loop is a
//// transform-only `translateX` animation, stopped outright under
//// `prefers-reduced-motion: reduce`.

import gamut/internal/attrs
import gleam/int
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Whether the bar shows a known value or indeterminate activity.
pub type Mode {
  /// The fill is sized to `value`/`max`. The default.
  Determinate
  /// The fill loops across the track; `value` is ignored and
  /// `aria-valuenow` is omitted.
  Indeterminate
}

/// Bar thickness.
pub type Size {
  Sm
  Md
}

/// Typed, defaulted configuration for a progress bar.
pub type Props {
  Props(mode: Mode, size: Size)
}

/// Default progress configuration: determinate, medium.
pub fn props() -> Props {
  Props(mode: Determinate, size: Md)
}

fn mode_class(mode: Mode) -> String {
  case mode {
    Determinate -> "gamut-progress--determinate"
    Indeterminate -> "gamut-progress--indeterminate"
  }
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-progress--sm"
    Md -> "gamut-progress--md"
  }
}

/// Render a progress bar.
///
/// All four arguments are labelled. `max` is clamped to a minimum of 1 (so
/// the range is always valid) and `value` to `0..max`; the fill width is the
/// resulting percentage, computed here and set as an inline style — dynamic
/// values belong on the element, not in a stylesheet. Use record-update on
/// `props()` to switch to `Indeterminate` or `Sm`. The progressbar role
/// requires an accessible name: pass `attribute.aria_label` or
/// `aria-labelledby` in `attrs`.
pub fn progress(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  value value: Int,
  max max: Int,
) -> Element(msg) {
  // A max below 1 leaves no valid range (aria-valuemax must exceed the
  // minimum), so the widest valid range is 0..1; a degenerate max renders an
  // empty bar rather than a falsely complete one.
  let range = int.max(max, 1)
  let shown = case max < 1 {
    True -> 0
    False -> int.clamp(value, 0, range)
  }
  let aria_valuenow = case props.mode {
    Determinate -> [attribute.aria_valuenow(int.to_string(shown))]
    Indeterminate -> []
  }
  let fill_attrs = case props.mode {
    Determinate -> [
      attribute.class("gamut-progress-fill"),
      attribute.style("width", percent_string(shown, range)),
    ]
    Indeterminate -> [attribute.class("gamut-progress-fill")]
  }
  html.div(
    attrs.merge(
      [
        attribute.class(
          "gamut-progress "
          <> mode_class(props.mode)
          <> " "
          <> size_class(props.size),
        ),
        attribute.role("progressbar"),
        attribute.aria_valuemin("0"),
        attribute.aria_valuemax(int.to_string(range)),
      ]
        |> list.append(aria_valuenow),
      attrs,
    ),
    [html.div(fill_attrs, [])],
  )
}

/// Percentage of `value` over `max`, at most two decimals, trailing zeros
/// trimmed. Integer math keeps the string identical on Erlang and JavaScript.
fn percent_string(value: Int, max: Int) -> String {
  let basis_points = value * 10_000 / max
  let whole = basis_points / 100
  let frac = basis_points % 100
  case frac {
    0 -> int.to_string(whole) <> "%"
    _ -> {
      let frac_digits = case frac % 10 {
        0 -> int.to_string(frac / 10)
        _ -> int.to_string(frac)
      }
      int.to_string(whole) <> "." <> frac_digits <> "%"
    }
  }
}
