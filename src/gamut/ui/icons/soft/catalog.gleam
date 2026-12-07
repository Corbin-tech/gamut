//// Icon catalog — every generated soft-style icon in one list.
//// For docs, showcase apps, and tooling. Importing it pulls every icon
//// into your bundle: do not use it in production code.

import gamut/ui/icons/soft/actions
import gamut/ui/icons/soft/communication
import gamut/ui/icons/soft/files
import gamut/ui/icons/soft/form
import gamut/ui/icons/soft/navigation
import gamut/ui/icons/soft/security
import gamut/ui/icons/soft/status
import gamut/ui/icons/soft/time
import gamut/ui/icons/soft/users
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

/// A named icon render function.
pub type Icon(msg) {
  Icon(name: String, render: fn(List(Attribute(msg))) -> Element(msg))
}

/// All generated soft-style icons, sorted by category then name.
pub fn all() -> List(Icon(msg)) {
  [
    Icon("bookmark", actions.bookmark),
    Icon("check", actions.check),
    Icon("cog", actions.cog),
    Icon("copy", actions.copy),
    Icon("download", actions.download),
    Icon("pencil", actions.pencil),
    Icon("plus", actions.plus),
    Icon("share", actions.share),
    Icon("trash", actions.trash),
    Icon("upload", actions.upload),
    Icon("mail", communication.mail),
    Icon("send", communication.send),
    Icon("folder", files.folder),
    Icon("eye", form.eye),
    Icon("refresh-cw", navigation.refresh_cw),
    Icon("search", navigation.search),
    Icon("x", navigation.x),
    Icon("lock", security.lock),
    Icon("unlock", security.unlock),
    Icon("bell", status.bell),
    Icon("heart", status.heart),
    Icon("star", status.star),
    Icon("calendar", time.calendar),
    Icon("user", users.user),
  ]
}
