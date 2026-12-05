//// Controlled radio built on a native input, plus a `group` wrapper that
//// renders the fieldset + legend grouping the APG radio pattern calls for.
////
//// What it renders: a native `<input type="radio">` whose visible circle is
//// the input itself (`appearance: none` + custom styling in
//// `priv/static/components/radio.css`), wrapped in a positioning
//// `<span class="gamut-radio">` together with one decorative
//// `<span class="gamut-radio__visual" aria-hidden="true">` that carries the
//// inner dot. As with the checkbox, the wrapper exists because Firefox does
//// not generate pseudo-elements on `input` elements and a data-URI dot could
//// not follow the `--gamut-primary` token; the dot scales in via a `transform`
//// transition driven purely by the `:checked` pseudo-class.
////
//// Implements the WAI-ARIA APG Radio Group pattern:
//// https://www.w3.org/WAI/ARIA/apg/patterns/radio/
//// The keyboard contract is the native one — per APG, "Down arrow / Right
//// arrow: moves focus to and checks the next radio button in the group" (and
//// Up/Left the previous). Native inputs in a group deliver this for free:
//// radios that share a `name` are one group in the accessibility tree, so
//// pass the same `attribute.name("…")` in `attrs` to every radio in the set.
//// `group` renders the APG's native grouping — a `<fieldset>` whose
//// `<legend>` names the set.
////
//// This is a controlled component: you own which value is selected in your
//// model, pass `checked: True` only for that radio, and re-render in
//// response to `event.on_check`. The bare control's 1.25rem circle is under
//// gamut's 24px pointer-target floor on its own — give it a label via
//// `labeled` (or wrap it in a `<label>` yourself, same pattern), which also
//// supplies the accessible name.
////
//// Tokens consumed (radio.css): `--gamut-primary`,
//// `--gamut-primary-hover`, `--gamut-border`, `--gamut-border-hover`,
//// `--gamut-radius-full`, `--gamut-motion-duration-quick`,
//// `--gamut-motion-easing-standard`, `--gamut-opacity-disabled`,
//// `--gamut-space-2xs`, `--gamut-text-sm`, plus the scoped geometry token
//// `--gamut-radio-box`.
////
//// ```gleam
//// radio.group(
////   props: radio.group_props(),
////   attrs: [],
////   legend: [html.text("Shipping speed")],
////   content: [
////     radio.labeled(
////       props: radio.props(),
////       attrs: [attribute.name("speed"), event.on_check(fn(_) { Select("standard") })],
////       checked: model.speed == "standard",
////       content: [html.text("Standard (5–7 days)")],
////     ),
////   ],
//// )
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Circle size of the control.
pub type Size {
  /// 1rem circle, for text-xs contexts.
  Sm
  /// 1.25rem circle. The default.
  Md
  /// 1.5rem circle, for text-md contexts.
  Lg
}

/// Typed, defaulted configuration for a radio.
pub type Props {
  Props(size: Size)
}

/// Default radio configuration: medium.
pub fn props() -> Props {
  Props(size: Md)
}

/// Layout of a radio group.
pub type Orientation {
  /// Options stack vertically. The default.
  Stacked
  /// Options flow on one row, wrapping.
  Inline
}

/// Typed, defaulted configuration for a radio group. Kept separate from
/// `Props` (which configures the control) because this module hosts two
/// components.
pub type GroupProps {
  GroupProps(orientation: Orientation)
}

/// Default radio-group configuration: stacked.
pub fn group_props() -> GroupProps {
  GroupProps(orientation: Stacked)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-radio--sm"
    Md -> "gamut-radio--md"
    Lg -> "gamut-radio--lg"
  }
}

fn orientation_class(orientation: Orientation) -> String {
  case orientation {
    Stacked -> "gamut-radio-group--stacked"
    Inline -> "gamut-radio-group--inline"
  }
}

/// Render a radio control.
///
/// All three arguments are labelled. `attrs` land on the native input (e.g.
/// the shared `attribute.name("…")`, `attribute.value("…")`,
/// `attribute.disabled(True)`, `event.on_check`), so form semantics keep
/// working as usual. `checked` reflects your model's selection.
pub fn radio(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  checked checked: Bool,
) -> Element(msg) {
  let input =
    html.input(
      attrs.merge(
        [
          attribute.type_("radio"),
          attribute.class("gamut-radio__input"),
          attribute.checked(checked),
        ],
        attrs,
      ),
    )

  let visual =
    html.span(
      attrs.merge(
        [attribute.class("gamut-radio__visual"), attribute.aria_hidden(True)],
        [],
      ),
      [],
    )

  html.span(
    attrs.merge([attribute.class("gamut-radio " <> size_class(props.size))], []),
    [input, visual],
  )
}

/// Render a radio wrapped in its `<label>`.
///
/// The label wraps the control and the given content, giving an implicit
/// name association and a pointer target that spans control + text. `attrs`
/// land on the input, exactly as in `radio`.
pub fn labeled(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  checked checked: Bool,
  content content: List(Element(msg)),
) -> Element(msg) {
  html.label(
    attrs.merge([attribute.class("gamut-radio-label")], []),
    [radio(props: props, attrs: attrs, checked: checked), ..content],
  )
}

/// Render the radio group: a `<fieldset>` with a `<legend>`.
///
/// `legend` names the set (the APG radio pattern's native grouping); pass the
/// radio controls in `content`. Extra attributes for the fieldset (e.g.
/// `attribute.disabled(True)`, which disables the whole set natively) go in
/// `attrs`. Radios inside must still share one `name` — see the module docs.
pub fn group(
  props props: GroupProps,
  attrs attrs: List(Attribute(msg)),
  legend legend: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  let legend_element =
    html.legend(
      attrs.merge([attribute.class("gamut-radio-group__legend")], []),
      legend,
    )

  html.fieldset(
    attrs.merge(
      [
        attribute.class(
          "gamut-radio-group " <> orientation_class(props.orientation),
        ),
      ],
      attrs,
    ),
    [legend_element, ..content],
  )
}
