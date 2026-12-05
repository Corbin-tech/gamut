//// The showcase's own icon catalog: all 105 generated icons with their
//// names, standing in for `gamut/ui/icons/catalog`.
////
//// Why not the library catalog? gamut v0.1 ships a stale one:
//// `catalog.all()` lists only two entries ("pencil" and "x") because
//// tools/gen-icons.mjs pushes to the catalog only inside the alias loop —
//// icons without aliases never make it into the list. This module mirrors
//// the catalog's shape (typed name + render function) with the complete
//// set so the Icons section can render every glyph. Alias functions
//// (`close` for `x`, `edit` for `pencil`) are omitted: they render the same
//// glyphs, and the grid shows one cell per master.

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
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

/// A named icon render function, mirroring `catalog.Icon`.
pub type Icon(msg) {
  Icon(name: String, render: fn(List(Attribute(msg))) -> Element(msg))
}

/// All generated icons, sorted by category then name.
pub fn all() -> List(Icon(msg)) {
  [
    // actions
    Icon("bookmark", actions.bookmark),
    Icon("check", actions.check),
    Icon("cog", actions.cog),
    Icon("copy", actions.copy),
    Icon("download", actions.download),
    Icon("filter", actions.filter),
    Icon("link", actions.link),
    Icon("minus", actions.minus),
    Icon("more-horizontal", actions.more_horizontal),
    Icon("paperclip", actions.paperclip),
    Icon("pencil", actions.pencil),
    Icon("plus", actions.plus),
    Icon("share", actions.share),
    Icon("sliders", actions.sliders),
    Icon("trash", actions.trash),
    Icon("upload", actions.upload),
    // commerce
    Icon("credit-card", commerce.credit_card),
    Icon("gift", commerce.gift),
    Icon("qr-code", commerce.qr_code),
    Icon("receipt", commerce.receipt),
    Icon("shopping-bag", commerce.shopping_bag),
    Icon("shopping-cart", commerce.shopping_cart),
    Icon("tag", commerce.tag),
    Icon("ticket", commerce.ticket),
    Icon("wallet", commerce.wallet),
    // communication
    Icon("inbox", communication.inbox),
    Icon("mail", communication.mail),
    Icon("message-circle", communication.message_circle),
    Icon("phone", communication.phone),
    Icon("rss", communication.rss),
    Icon("send", communication.send),
    // data
    Icon("chart-column", data.chart_column),
    Icon("chart-pie", data.chart_pie),
    Icon("hierarchy", data.hierarchy),
    Icon("table", data.table),
    Icon("target", data.target),
    Icon("trending-up", data.trending_up),
    // environment
    Icon("globe", environment.globe),
    Icon("map-pin", environment.map_pin),
    Icon("moon", environment.moon),
    Icon("sun", environment.sun),
    // files
    Icon("clipboard", files.clipboard),
    Icon("cloud", files.cloud),
    Icon("code", files.code),
    Icon("database", files.database),
    Icon("file", files.file),
    Icon("file-text", files.file_text),
    Icon("folder", files.folder),
    Icon("terminal", files.terminal),
    // form
    Icon("asterisk", form.asterisk),
    Icon("check-square", form.check_square),
    Icon("circle-dot", form.circle_dot),
    Icon("eye", form.eye),
    Icon("eye-off", form.eye_off),
    Icon("toggle", form.toggle),
    // media
    Icon("camera", media.camera),
    Icon("image", media.image),
    Icon("mic", media.mic),
    Icon("pause", media.pause),
    Icon("play", media.play),
    Icon("shuffle", media.shuffle),
    Icon("stop", media.stop),
    Icon("video", media.video),
    Icon("volume", media.volume),
    Icon("volume-x", media.volume_x),
    // navigation
    Icon("arrow-down", navigation.arrow_down),
    Icon("arrow-left", navigation.arrow_left),
    Icon("arrow-right", navigation.arrow_right),
    Icon("arrow-up", navigation.arrow_up),
    Icon("chevron-down", navigation.chevron_down),
    Icon("chevron-left", navigation.chevron_left),
    Icon("chevron-right", navigation.chevron_right),
    Icon("chevron-up", navigation.chevron_up),
    Icon("external-link", navigation.external_link),
    Icon("home", navigation.home),
    Icon("log-in", navigation.log_in),
    Icon("log-out", navigation.log_out),
    Icon("menu", navigation.menu),
    Icon("panel-left", navigation.panel_left),
    Icon("refresh-cw", navigation.refresh_cw),
    Icon("search", navigation.search),
    Icon("x", navigation.x),
    // security
    Icon("key", security.key),
    Icon("lock", security.lock),
    Icon("shield", security.shield),
    Icon("unlock", security.unlock),
    // status
    Icon("alert-triangle", status.alert_triangle),
    Icon("ban", status.ban),
    Icon("bell", status.bell),
    Icon("check-circle", status.check_circle),
    Icon("flag", status.flag),
    Icon("heart", status.heart),
    Icon("help-circle", status.help_circle),
    Icon("info-circle", status.info_circle),
    Icon("lightbulb", status.lightbulb),
    Icon("loader", status.loader),
    Icon("sparkles", status.sparkles),
    Icon("star", status.star),
    Icon("x-circle", status.x_circle),
    // time
    Icon("calendar", time.calendar),
    Icon("clock", time.clock),
    // users
    Icon("user", users.user),
    Icon("user-check", users.user_check),
    Icon("user-plus", users.user_plus),
    Icon("users", users.users),
  ]
}
