//// Internal attribute helpers.
////
//// The library owns the merge between its default attributes and the ones a
//// caller passes: duplicate attributes never compose in HTML, so instead of
//// concatenating lists, we resolve them by name.

import gleam/list
import gleam/string
import lustre/vdom/vattr.{type Attribute, Attribute, Property}

/// Merge library default attributes with user-supplied ones.
///
/// - a user string attribute replaces the library default of the same name;
/// - `class` values concatenate (library classes first, user classes after);
/// - `style` values concatenate too (library first, so a user declaration
///   wins per property); Lustre joins the two when it renders;
/// - DOM properties and event handlers always pass through untouched.
pub fn merge(
  defaults: List(Attribute(msg)),
  user: List(Attribute(msg)),
) -> List(Attribute(msg)) {
  let user_names = names(user)
  let kept =
    list.filter(defaults, fn(attr) {
      case attr {
        // Library classes are carried by the merged class attribute below.
        Attribute(name: "class", ..) -> False
        Attribute(name: "style", ..) -> True
        Attribute(name: name, ..) -> !list.contains(user_names, name)
        _ -> True
      }
    })
  let user_rest =
    list.filter(user, fn(attr) {
      case attr {
        Attribute(name: "class", ..) -> False
        _ -> True
      }
    })
  let classes = class_value(list.append(defaults, user))
  case classes {
    "" -> list.append(kept, user_rest)
    _ -> [vattr.attribute("class", classes), ..list.append(kept, user_rest)]
  }
}

fn names(attrs: List(Attribute(msg))) -> List(String) {
  list.filter_map(attrs, fn(attr) {
    case attr {
      Attribute(name: name, ..) -> Ok(name)
      _ -> Error(Nil)
    }
  })
}

fn class_value(attrs: List(Attribute(msg))) -> String {
  attrs
  |> list.filter_map(fn(attr) {
    case attr {
      Attribute(name: "class", value: value, ..) -> Ok(value)
      _ -> Error(Nil)
    }
  })
  |> string.join(" ")
  |> string.trim
}

/// Split attributes into `#(control_attrs, wrapper_attrs)` for composite
/// widgets whose outer element wraps an inner interactive control (such as
/// `date_picker` inside a `field`).
pub fn split_control(
  attrs: List(Attribute(msg)),
) -> #(List(Attribute(msg)), List(Attribute(msg))) {
  list.partition(attrs, is_control_attr)
}

/// Whether `attrs` contains an attribute or property with `target` name.
pub fn has(attrs: List(Attribute(msg)), target: String) -> Bool {
  list.any(attrs, fn(attr) {
    case attr {
      Attribute(name: name, ..) | Property(name: name, ..) -> name == target
      _ -> False
    }
  })
}

fn is_control_attr(attr: Attribute(msg)) -> Bool {
  case attr {
    Attribute(name: name, ..) | Property(name: name, ..) ->
      case name {
        "disabled"
        | "required"
        | "aria-describedby"
        | "aria-invalid"
        | "aria-required"
        | "aria-label"
        | "aria-labelledby" -> True
        _ -> False
      }
    _ -> False
  }
}
