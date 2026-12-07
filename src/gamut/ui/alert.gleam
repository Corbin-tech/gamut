//// Typed static callout for brief, important messages.
////
//// Renders a `<div>` tinted with the shared `Tone` type (see `gamut/ui/tone`)
//// and one modifier class per tone. The alert is a *static* region: it emits
//// no `role` of its own. Per the WAI-ARIA APG Alert pattern
//// (https://www.w3.org/WAI/ARIA/apg/patterns/alert/), `role="alert"` is for
//// messages that appear *dynamically* — screen readers then announce them
//// without moving focus. Alerts present before the page finishes loading are
//// not announced, so a static callout has nothing to gain from the role; when
//// the alert appears in response to an event, pass
//// `attribute.role("alert")` in `attrs`. The APG also warns alerts must not
//// capture focus or auto-dismiss (WCAG 2.2.1 / 2.2.3).
////
//// Tone is never the only signal: pair the callout with an icon from
//// `gamut/ui/icons` (e.g. `status.check_circle`, `status.info_circle`,
//// `status.alert_triangle`, `status.x_circle`) and word the message so its
//// meaning stands alone — the colors only reinforce it. Icons inherit the
//// alert's text color via `currentColor`, so they pick up the tone for free;
//// this module deliberately bakes none in.
////
//// ```gleam
//// alert.alert(
////   props: alert.Props(..alert.props(), tone: tone.Success),
////   attrs: [],
////   content: [
////     status.check_circle([]),
////     html.text("Saved. A receipt is on its way."),
////   ],
//// )
//// ```
////
//// Tokens consumed (scoped as `--gamut-alert-*` inside the component class):
//// Neutral maps to `--gamut-bg-subtle`, `--gamut-text`,
//// `--gamut-border-subtle`; every other tone maps to its semantic group —
//// background `--gamut-{tone}-subtle`, text `--gamut-{tone}-text`, border
//// `--gamut-{tone}` — plus `--gamut-space-m` padding, `--gamut-space-2xs`
//// gap, and `--gamut-radius-md`.

import gamut/internal/attrs
import gamut/ui/tone.{type Tone}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Typed, defaulted configuration for an alert.
pub type Props {
  Props(tone: Tone)
}

/// Default alert configuration: neutral tone.
pub fn props() -> Props {
  Props(tone: tone.Neutral)
}

fn tone_class(t: Tone) -> String {
  "gamut-alert--" <> tone.name(t)
}

/// The text part of an alert with a title: put it after the icon. The title
/// takes the tone color; the message under it stays in the text color.
pub fn body(
  title title: List(Element(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div([attribute.class("gamut-alert__body")], [
    html.div([attribute.class("gamut-alert__title")], title),
    html.div([], content),
  ])
}

/// Render a static alert callout.
///
/// All three arguments are labelled. Use record-update on `props()` to change
/// the tone; pass extra attributes (e.g. `attribute.role("alert")` when the
/// callout appears dynamically, or `attribute.id`) in `attrs`; content last —
/// text plus any icons the caller chose.
pub fn alert(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.div(
    attrs.merge(
      [attribute.class("gamut-alert " <> tone_class(props.tone))],
      attrs,
    ),
    content,
  )
}
