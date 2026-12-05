//// Typed avatar: a circular image with an initials fallback.
////
//// With a non-empty `src` the avatar renders the picture, clipped to the
//// circle, covering the frame. With an empty `src` it derives initials from
//// `name` — the first letters of the first two words, uppercased — on the
//// neutral element surface. Callers pass `attrs` to the avatar root in both
//// cases; the `img` inside is owned by the component.
////
//// Deviation from the library's default signature, documented here: the
//// render function is value-bearing — `(props, attrs, src, alt, name)` —
//// instead of ending in a content list, because an avatar has no children.
//// Image-load-failure fallback is out of scope: gamut renders on the server
//// and ships no JavaScript, so a failed image shows the browser's broken-image
//// treatment of `alt`. Swap in the initials when a load failure matters.
////
//// Accessibility: no WAI-ARIA APG pattern applies. Pass the person's name as
//// `alt` for the image variant, unless the name is already visible adjacent
//// (an empty `alt` then marks it decorative). The initials fallback carries
//// `role="img"` with `aria-label` set to `name`, so assistive tech announces
//// the person, not the letters. A `name` with no usable words renders `?` so
//// the circle is never blank.
////
//// Tokens consumed: `--gamut-bg-element`, `--gamut-text-muted`,
//// `--gamut-radius-full`, and the type scale for the initials; sizing rides
//// the component tokens `--gamut-avatar-size` and `--gamut-avatar-font-size`.
////
//// ```gleam
//// avatar.avatar(
////   props: avatar.Props(size: avatar.Sm),
////   attrs: [],
////   src: "/img/corbin.png",
////   alt: "Corbin Johnson",
////   name: "Corbin Johnson",
//// )
//// ```

import gleam/list
import gleam/string
import gamut/internal/attrs
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

/// Circle diameter.
pub type Size {
  Sm
  Md
  Lg
}

/// Typed, defaulted configuration for an avatar.
pub type Props {
  Props(size: Size)
}

/// Default avatar configuration: medium.
pub fn props() -> Props {
  Props(size: Md)
}

fn size_class(size: Size) -> String {
  case size {
    Sm -> "gamut-avatar--sm"
    Md -> "gamut-avatar--md"
    Lg -> "gamut-avatar--lg"
  }
}

/// Render an avatar.
///
/// All five arguments are labelled. Use record-update on `props()` to vary the
/// size; `src` decides the variant — picture when non-empty, initials
/// otherwise; `alt` is the image's alt text (kept exactly as given);
/// `name` derives the initials and labels the fallback.
pub fn avatar(
  props props: Props,
  attrs attrs: List(Attribute(msg)),
  src src: String,
  alt alt: String,
  name name: String,
) -> Element(msg) {
  case src {
    "" -> initials_fallback(props, attrs, name)
    _ -> picture(props, attrs, src, alt)
  }
}

fn picture(
  props: Props,
  attrs: List(Attribute(msg)),
  src: String,
  alt: String,
) -> Element(msg) {
  html.span(
    attrs.merge(
      [attribute.class("gamut-avatar " <> size_class(props.size))],
      attrs,
    ),
    [html.img([attribute.src(src), attribute.alt(alt)])],
  )
}

fn initials_fallback(
  props: Props,
  attrs: List(Attribute(msg)),
  name: String,
) -> Element(msg) {
  // Whitespace-only names carry no label either: an empty `aria-label` is
  // invalid ARIA.
  let name = string.trim(name)
  let label =
    case name {
      "" -> []
      _ -> [attribute.attribute("aria-label", name)]
    }
  html.span(
    attrs.merge(
      [
        attribute.class("gamut-avatar " <> size_class(props.size)),
        attribute.role("img"),
        ..label
      ],
      attrs,
    ),
    [html.text(initials(name))],
  )
}

/// Initials for `name`: the first letters of its first two words, uppercased.
/// A name with no usable words yields `?` so the circle is never blank.
fn initials(name: String) -> String {
  let derived =
    name
    |> string.split(" ")
    |> list.filter(fn(word) { word != "" })
    |> list.take(2)
    |> list.map(first_letter)
    |> string.concat
  case derived {
    "" -> "?"
    _ -> derived
  }
}

fn first_letter(word: String) -> String {
  case string.pop_grapheme(word) {
    Ok(#(first, _)) -> string.uppercase(first)
    Error(Nil) -> ""
  }
}
