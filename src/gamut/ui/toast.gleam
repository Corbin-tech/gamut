//// Toast — brief, non-modal notifications in a live region.
////
//// The APG has no toast pattern. This module follows its guidance on live
//// regions and the Alert pattern
//// (<https://www.w3.org/WAI/ARIA/apg/patterns/alert/>):
////
//// - [`region`](#region) renders a labelled landmark with a polite live
////   list. Render it once, always, even when empty: a live region must be
////   in the DOM before content arrives in it, or it is not announced.
//// - Each [`toast`](#toast) is announced politely when it appears. A
////   `Danger` toast is `role="alert"`, which is announced at once. Every
////   toast carries a decorative tone icon, so color is never the only cue.
//// - Toasts never take focus. A toast with an action must also say how to
////   reach the action another way, because the toast can disappear.
//// - Do not auto-dismiss errors. For others, give at least 5 seconds per
////   line, and let the user dismiss: [`dismiss_after`](#dismiss_after)
////   returns a timer effect from `update`. The timer waits while the
////   pointer is over the region or focus is inside it (WCAG 2.2.1).
//// - If the same notification repeats, update the existing entry in your
////   model and include the count in its title instead of stacking duplicate
////   cards. The caller owns that identity and phrasing.
//// - Dismissing a toast from the keyboard moves focus to the next toast's
////   dismiss button, or back to where it was before the region when none
////   is left.
////
//// ```gleam
//// // model: toasts: List(#(Int, String))
//// Saved -> #(
////   Model(..model, toasts: [#(model.next_id, "Draft saved"), ..model.toasts]),
////   toast.dismiss_after(6000, ToastDismissed(model.next_id)),
//// )
////
//// toast.region(props: toast.region_props(), attrs: [], content: list.map(
////   model.toasts,
////   fn(t) {
////     toast.toast(
////       props: toast.props(),
////       attrs: [],
////       title: [html.text(t.1)],
////       description: [],
////       on_dismiss: Some(ToastDismissed(t.0)),
////     )
////   },
//// ))
//// ```

import gamut/internal/attrs
import gamut/ui/icons/navigation
import gamut/ui/icons/status
import gamut/ui/tone.{type Tone}
import gleam/option.{type Option, None, Some}
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

/// Configuration for the toast region.
pub type RegionProps {
  RegionProps(label: String)
}

/// Default region configuration: labelled "Notifications".
pub fn region_props() -> RegionProps {
  RegionProps(label: "Notifications")
}

/// Configuration for one toast.
pub type Props {
  Props(tone: Tone, dismiss_label: String)
}

/// Default toast configuration: neutral tone, dismiss button labelled
/// "Dismiss".
pub fn props() -> Props {
  Props(tone: tone.Neutral, dismiss_label: "Dismiss")
}

/// The fixed, labelled region that holds the toasts, newest first.
pub fn region(
  props props: RegionProps,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.section(
    attrs.merge(
      [
        attribute.class("gamut-toast-region"),
        attribute.aria_label(props.label),
      ],
      attrs,
    ),
    [
      html.ol(
        [
          attribute.class("gamut-toast-region__list"),
          attribute.aria_live("polite"),
          attribute.attribute("aria-relevant", "additions text"),
        ],
        content,
      ),
    ],
  )
}

/// One toast: a title, an optional description, and a dismiss button when
/// `on_dismiss` is set. Put an action button in `description` if needed.
pub fn toast(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  title title: List(Element(msg)),
  description description: List(Element(msg)),
  on_dismiss on_dismiss: Option(msg),
) -> Element(msg) {
  let role = case props.tone {
    tone.Danger -> [attribute.role("alert")]
    _ -> []
  }
  let body = case description {
    [] -> []
    _ -> [html.div([attribute.class("gamut-toast__description")], description)]
  }
  let close = case on_dismiss {
    None -> []
    Some(msg) -> [
      html.button(
        [
          attribute.type_("button"),
          attribute.class("gamut-toast__dismiss"),
          attribute.aria_label(props.dismiss_label),
          event.on_click(msg),
        ],
        [navigation.x([])],
      ),
    ]
  }
  html.li(
    attrs.merge(
      [
        attribute.class("gamut-toast gamut-toast--" <> tone.name(props.tone)),
        ..role
      ],
      attrs,
    ),
    [
      tone_icon(props.tone),
      html.div([attribute.class("gamut-toast__body")], [
        html.p([attribute.class("gamut-toast__title")], title),
        ..body
      ]),
      ..close
    ],
  )
}

fn tone_icon(t: Tone) -> Element(msg) {
  case t {
    tone.Neutral -> status.bell([])
    tone.Primary -> status.info_circle([])
    tone.Success -> status.check_circle([])
    tone.Warning -> status.alert_triangle([])
    tone.Danger -> status.x_circle([])
    tone.Info -> status.info_circle([])
  }
}

/// A timer effect: dispatch `msg` after `ms` milliseconds. Use it to
/// auto-dismiss a toast that is not an error. The clock stops while the
/// pointer is over the toast region or focus is inside it, and carries on
/// when both have left. A no-op on the server.
pub fn dismiss_after(ms: Int, msg: msg) -> Effect(msg) {
  effect.from(fn(dispatch) { set_timeout(ms, fn() { dispatch(msg) }) })
}

@external(erlang, "gamut_toast_ffi", "set_timeout")
@external(javascript, "../toast.ffi.mjs", "setTimeout_")
fn set_timeout(ms: Int, callback: fn() -> Nil) -> Nil
