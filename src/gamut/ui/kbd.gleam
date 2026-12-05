//// Inline keyboard-key chip: `<kbd class="gamut-kbd">`.
////
//// Marks a key, key sequence, or other user input inline — "Press
//// ⌘ K to open the palette". The native `<kbd>` element already carries
//// the semantics, so no APG pattern applies and no ARIA is added; one
//// chip per key, with the separator (⌘ K, Ctrl + K) as plain text
//// between chips. Style is deliberately quiet: the chip reads as
//// typography, not chrome.
////
//// ## Deviations from the component pattern
////
//// `kbd` has no option axes — a `Props` record would be empty — so there
//// is no `props` argument and the render function is
//// `kbd(attrs, content)`, the documented exception to the props pattern
//// (like the generated icon modules).
////
//// ```gleam
//// html.p([], [
////   html.text("Press "),
////   kbd.kbd([], [html.text("⌘")]),
////   html.text(" "),
////   kbd.kbd([], [html.text("K")]),
////   html.text(" to open the palette."),
//// ])
//// ```
////
//// ## Tokens
////
//// Consumes `--gamut-font-mono`, `--gamut-text-xs`, `--gamut-text`,
//// `--gamut-bg-subtle`, `--gamut-border-subtle`, `--gamut-radius-sm`,
//// `--gamut-space-3xs`, `--gamut-space-2xs`.

import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Render a keyboard-key chip.
///
/// Both arguments are labelled; `attrs` merges by name with the library
/// default, so a user `class` appends while other attributes override.
pub fn kbd(
  attrs attrs: List(Attribute(msg)),
  content content: List(Element(msg)),
) -> Element(msg) {
  html.kbd(
    attrs.merge([attribute.class("gamut-kbd")], attrs),
    content,
  )
}
