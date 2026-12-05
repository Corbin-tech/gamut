//// Icon catalog — every generated icon in one list.
//// For docs, showcase apps, and tooling. Importing it pulls every icon
//// into your bundle: do not use it in production code.

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import gamut/ui/icons/actions
import gamut/ui/icons/commerce
import gamut/ui/icons/communication
import gamut/ui/icons/data
import gamut/ui/icons/environment
import gamut/ui/icons/files
import gamut/ui/icons/form
import gamut/ui/icons/media
import gamut/ui/icons/navigation
import gamut/ui/icons/security
import gamut/ui/icons/status
import gamut/ui/icons/time
import gamut/ui/icons/users

/// A named icon render function.
pub type Icon(msg) {
  Icon(name: String, render: fn(List(Attribute(msg))) -> Element(msg))
}

/// All generated icons, sorted by category then name.
pub fn all() -> List(Icon(msg)) {
  [
    Icon("pencil", actions.pencil),
    Icon("x", navigation.x),
  ]
}
