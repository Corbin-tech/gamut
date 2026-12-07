//// Typed form-field wiring: label, control, help, and error.
////
//// A field owns the plumbing every form control needs and nothing more.
//// Given a single `id`, it renders a `label[for]` (the accessible name),
//// the control, a help paragraph, and an error paragraph — and hands the
//// control a computed attribute list: its `id`, `aria-describedby`
//// pointing at the rendered help/error ids, and `aria-invalid="true"`
//// when an error is shown. This follows the WAI-ARIA APG practice
//// *Providing Accessible Names and Descriptions* — names from labels,
//// descriptions referenced with `aria-describedby`
//// (https://www.w3.org/WAI/ARIA/apg/practices/names-and-descriptions/).
//// The composition model mirrors Base UI's `Field`
//// (https://base-ui.com/react/components/field), where one root wires
//// label, description, and error to any control.
////
//// The control is a callback `fn(List(Attribute(msg))) -> Element(msg)` so
//// any gamut control (or a raw element) plugs in and is wired for free —
//// forward the computed attributes and nothing else is needed:
////
//// ```gleam
//// field.field(
////   props: field.props(),
////   attrs: [],
////   id: "email",
////   label: [html.text("Email")],
////   help: [html.text("We only use it to sign you in.")],
////   error: option.Some([html.text("That address has no @.")]),
////   control: fn(attrs) { input.input(input.props(), attrs) },
//// )
//// ```
////
//// ## Deviations from the component pattern
////
//// - The render function takes `id`, `label`, `help`, `error`, and
////   `control` instead of a `content` list: a field's children are its
////   wiring, not free-form content.
//// - `label` and `help` render only when non-empty. `error` renders —
////   and marks the control invalid — only when `Some` *and* non-empty:
////   `Some([])` is treated as "no error". While an error renders, it
////   replaces the help text rather than competing with it.
//// - Child ids derive from the single `id`: `{id}-help`, `{id}-error`.
//// - Children render in the order label, control, help or error.
//// - Errors are announced through `aria-invalid` plus the
////   `aria-describedby` reference, not `aria-errormessage` or
////   `role="alert"`: screen-reader support for those is unreliable while
////   the described-by reference is announced everywhere.
////
//// ## Accessibility
////
//// The label provides the accessible name; help and error text are the
//// accessible description, announced on focus along with the invalid
//// state. Every field should carry a label — omit it only when the
//// control is labelled by adjacent content.
////
//// ## Tokens
////
//// Consumes `--gamut-space-2xs`, `--gamut-text-sm`, `--gamut-text-xs`,
//// `--gamut-text-muted`, and `--gamut-danger-text`. The component token
//// `--gamut-field-gap` drives the vertical rhythm between parts and is
//// the per-field override point.

import gamut/internal/attrs
import gamut/ui/icons/status
import gleam/list
import gleam/option.{type Option}
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Typed, defaulted configuration for a field.
pub type Props {
  Props(disabled: Bool)
}

/// Default field configuration: enabled.
pub fn props() -> Props {
  Props(disabled: False)
}

/// Render a form field: label, control, help, and error wiring.
///
/// The `control` callback receives the computed attributes — the field
/// `id` plus `disabled` when `props.disabled` is `True`, the
/// `aria-describedby` reference for any rendered help/error, and
/// `aria-invalid="true"` when an error is rendered — and turns them into
/// an element; forward them to any gamut control. If the control sets its
/// own `disabled`, leave `props.disabled` at its default so the attribute
/// is not emitted twice. Extra attributes for the field wrapper (e.g.
/// `attribute.class("user-row")`) go in `attrs`.
pub fn field(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  id id: String,
  label label: List(Element(msg)),
  help help: List(Element(msg)),
  error error: Option(List(Element(msg))),
  control control: fn(List(Attribute(msg))) -> Element(msg),
) -> Element(msg) {
  let help_id = id <> "-help"
  let error_id = id <> "-error"

  let has_help = case help {
    [] -> False
    [_, ..] -> True
  }
  let has_error = case error {
    option.Some([_, ..]) -> True
    _ -> False
  }

  let show_help = has_help && !has_error

  let describedby =
    list.filter(
      [
        case show_help {
          True -> help_id
          False -> ""
        },
        case has_error {
          True -> error_id
          False -> ""
        },
      ],
      fn(part) { part != "" },
    )
    |> string.join(" ")

  let control_attrs =
    [attribute.id(id)]
    |> list.append(case props.disabled {
      True -> [attribute.disabled(True)]
      False -> []
    })
    |> list.append(case describedby {
      "" -> []
      _ -> [attribute.aria_describedby(describedby)]
    })
    |> list.append(case has_error {
      True -> [attribute.aria_invalid("true")]
      False -> []
    })

  let label_el = case label {
    [] -> []
    [_, ..] -> [
      html.label(
        attrs.merge(
          [
            attribute.id(id <> "-label"),
            attribute.for(id),
            attribute.class("gamut-field__label"),
          ],
          [],
        ),
        label,
      ),
    ]
  }

  let help_el = case show_help {
    True -> [
      html.p(
        attrs.merge(
          [attribute.id(help_id), attribute.class("gamut-field__help")],
          [],
        ),
        help,
      ),
    ]
    False -> []
  }

  let error_el = case error {
    option.Some([_, ..] as content) -> [
      html.p(
        attrs.merge(
          [attribute.id(error_id), attribute.class("gamut-field__error")],
          [],
        ),
        [status.x_circle([]), html.span([], content)],
      ),
    ]
    _ -> []
  }

  html.div(
    attrs.merge([attribute.class("gamut-field")], attrs),
    list.append(label_el, [control(control_attrs)])
      |> list.append(help_el)
      |> list.append(error_el),
  )
}
