//// Label — a native `<label>` for a control, for layouts that `field`
//// does not fit.
////
//// A native label names its control through `for` and makes the label a
//// click target for it. No ARIA is needed (see the APG practice on names
//// and descriptions:
//// <https://www.w3.org/WAI/ARIA/apg/practices/names-and-descriptions/>).
////
//// - `required` shows a mark after the text. The mark is hidden from
////   assistive technology; put `attribute.required(True)` on the control,
////   which is what screen readers announce.
//// - `disabled` dims the label to match a disabled control.
////
//// ```gleam
//// html.div([], [
////   label.label(
////     props: label.Props(..label.props(), required: True),
////     attrs: [],
////     for: "project-name",
////     content: [html.text("Project name")],
////   ),
////   input.input(props: input.props(), attrs: [
////     attribute.id("project-name"),
////     attribute.required(True),
////   ]),
//// ])
//// ```

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Typed, defaulted configuration for a label.
pub type Props {
  Props(required: Bool, disabled: Bool)
}

/// Default label configuration: not required, enabled.
pub fn props() -> Props {
  Props(required: False, disabled: False)
}

/// Render a label for the control whose id is `for`.
pub fn label(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  for for: String,
  content content: List(Element(msg)),
) -> Element(msg) {
  let mark = case props.required {
    True -> [
      html.span(
        [attribute.class("gamut-label__required"), attribute.aria_hidden(True)],
        [html.text("*")],
      ),
    ]
    False -> []
  }
  let disabled = case props.disabled {
    True -> " gamut-label--disabled"
    False -> ""
  }
  html.label(
    attrs.merge(
      [attribute.for(for), attribute.class("gamut-label" <> disabled)],
      attrs,
    ),
    [element.fragment(content), ..mark],
  )
}
