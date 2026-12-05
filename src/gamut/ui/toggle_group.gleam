//// Toggle group: a set of toggle buttons, and the buttons themselves.
////
//// `toggle_group` renders a `<div role="group">` that lays out the toggles
//// and gives them a group container for labelling (`attribute.aria_label`,
//// or `attribute.aria_labelledby`, goes in `attrs`). `toggle` renders a
//// native `<button type="button">` with `aria-pressed` — the global focus
//// ring, Enter/Space activation, and button semantics all come free.
////
//// Implements the WAI-ARIA APG Button pattern's toggle-button variant:
//// https://www.w3.org/WAI/ARIA/apg/patterns/button/
//// Per APG, "a toggle button is a two-state button that can be either off
//// (not pressed) or on (pressed). To tell assistive technologies that a button
//// is a toggle button, specify a value for the attribute `aria-pressed`."
//// The keyboard contract is the native button one: both Enter and Space
//// activate the focused toggle.
////
//// Selection semantics are yours, exactly as in the APG toggle-button
//// pattern: the group imposes no selection logic. For a single-choice set
//// keep one pressed value in your model; for a multi-choice set keep a set
//// of pressed values; wire `event.on_click` per toggle and re-render with the
//// new `pressed` state. Pressed styling is CSS-only, via the `aria-pressed`
//// attribute — no state classes, no JS.
////
//// This module hosts two components, so it carries two prop types: `Props`
//// configures the group, `ToggleProps` the individual toggle.
////
//// Tokens consumed (toggle-group.css): `--gamut-text`, `--gamut-text-sm`,
//// `--gamut-text-xs`, `--gamut-text-md`, `--gamut-bg-subtle`,
//// `--gamut-primary-subtle`, `--gamut-primary-subtle-hover`,
//// `--gamut-primary-text`, `--gamut-primary`, `--gamut-border`,
//// `--gamut-border-hover`, `--gamut-radius-sm`, `--gamut-space-s`,
//// `--gamut-space-m`, `--gamut-space-l`, `--gamut-space-2xs`,
//// `--gamut-motion-duration-quick`, `--gamut-motion-easing-standard`,
//// `--gamut-opacity-disabled`.
////
//// ```gleam
//// toggle_group.toggle_group(
////   props: toggle_group.props(),
////   attrs: [attribute.aria_label("Text style")],
////   content: [
////     toggle_group.toggle(
////       props: toggle_group.toggle_props(),
////       attrs: [event.on_click(Toggle("bold"))],
////       pressed: model.style == "bold",
////       content: [html.text("Bold")],
////     ),
////   ],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Layout of the group.
pub type Orientation {
  /// Toggles flow on one row. The default.
  Inline
  /// Toggles stack vertically, e.g. for a sidebar of icon toggles.
  Stacked
}

/// Typed, defaulted configuration for the group.
pub type Props {
  Props(orientation: Orientation)
}

/// Default group configuration: inline.
pub fn props() -> Props {
  Props(orientation: Inline)
}

/// Control size of an individual toggle.
pub type Size {
  /// 2rem height, for text-xs contexts.
  Sm
  /// 2.5rem height. The default.
  Md
  /// 3rem height, for text-md contexts.
  Lg
}

/// Typed, defaulted configuration for an individual toggle.
pub type ToggleProps {
  ToggleProps(size: Size)
}

/// Default toggle configuration: medium.
pub fn toggle_props() -> ToggleProps {
  ToggleProps(size: Md)
}

fn orientation_class(orientation: Orientation) -> String {
  case orientation {
    Inline -> "gamut-toggle-group--inline"
    Stacked -> "gamut-toggle-group--stacked"
  }
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-toggle--sm"
    Md -> "gamut-toggle--md"
    Lg -> "gamut-toggle--lg"
  }
}

fn pressed_value(pressed: Bool) -> String {
  case pressed {
    True -> "true"
    False -> "false"
  }
}

/// Render the toggle group: a `<div role="group">`.
///
/// All three arguments are labelled. Pass your `toggle` renders in
/// `content`; give the group an accessible name in `attrs`
/// (`attribute.aria_label`, or `attribute.aria_labelledby`).
pub fn toggle_group(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge(
      [
        attribute.role("group"),
        attribute.class(
          "gamut-toggle-group " <> orientation_class(props.orientation),
        ),
      ],
      attrs,
    ),
    content,
  )
}

/// Render one toggle button.
///
/// All four arguments are labelled. `pressed` is your state, reflected into
/// `aria-pressed` (which also drives the pressed styling, CSS-only).
/// `attrs` land on the `<button>` — wire `event.on_click` there. `type` is
/// `button` by default so toggles never submit a surrounding form; override
/// in `attrs` if you need otherwise.
pub fn toggle(
  props props: ToggleProps,
  attrs attrs: List(Attribute(msg)),
  pressed pressed: Bool,
  content content: List(Element(msg)),
) -> Element(msg) {
  html.button(
    attrs.merge(
      [
        attribute.type_("button"),
        attribute.aria_pressed(pressed_value(pressed)),
        attribute.class("gamut-toggle " <> size_class(props.size)),
      ],
      attrs,
    ),
    content,
  )
}
