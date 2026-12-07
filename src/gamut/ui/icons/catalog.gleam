//// Icon catalog — every generated icon in one list.
//// For docs, showcase apps, and tooling. Importing it pulls every icon
//// into your bundle: do not use it in production code.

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

/// A named icon render function.
pub type Icon(msg) {
  Icon(name: String, render: fn(List(Attribute(msg))) -> Element(msg))
}

/// All generated icons, sorted by category then name.
pub fn all() -> List(Icon(msg)) {
  [
    Icon("bookmark", actions.bookmark),
    Icon("check", actions.check),
    Icon("cog", actions.cog),
    Icon("command", actions.command),
    Icon("copy", actions.copy),
    Icon("download", actions.download),
    Icon("filter", actions.filter),
    Icon("grip-vertical", actions.grip_vertical),
    Icon("link", actions.link),
    Icon("minus", actions.minus),
    Icon("more-horizontal", actions.more_horizontal),
    Icon("more-vertical", actions.more_vertical),
    Icon("paperclip", actions.paperclip),
    Icon("pencil", actions.pencil),
    Icon("plus", actions.plus),
    Icon("redo", actions.redo),
    Icon("share", actions.share),
    Icon("sliders", actions.sliders),
    Icon("trash", actions.trash),
    Icon("undo", actions.undo),
    Icon("upload", actions.upload),
    Icon("credit-card", commerce.credit_card),
    Icon("gift", commerce.gift),
    Icon("qr-code", commerce.qr_code),
    Icon("receipt", commerce.receipt),
    Icon("shopping-bag", commerce.shopping_bag),
    Icon("shopping-cart", commerce.shopping_cart),
    Icon("tag", commerce.tag),
    Icon("ticket", commerce.ticket),
    Icon("wallet", commerce.wallet),
    Icon("inbox", communication.inbox),
    Icon("mail", communication.mail),
    Icon("message-circle", communication.message_circle),
    Icon("phone", communication.phone),
    Icon("rss", communication.rss),
    Icon("send", communication.send),
    Icon("chart-column", data.chart_column),
    Icon("chart-pie", data.chart_pie),
    Icon("grid", data.grid),
    Icon("hierarchy", data.hierarchy),
    Icon("list", data.list),
    Icon("sort-asc", data.sort_asc),
    Icon("sort-desc", data.sort_desc),
    Icon("table", data.table),
    Icon("target", data.target),
    Icon("trending-up", data.trending_up),
    Icon("globe", environment.globe),
    Icon("map-pin", environment.map_pin),
    Icon("monitor", environment.monitor),
    Icon("moon", environment.moon),
    Icon("sun", environment.sun),
    Icon("clipboard", files.clipboard),
    Icon("cloud", files.cloud),
    Icon("code", files.code),
    Icon("database", files.database),
    Icon("file-text", files.file_text),
    Icon("file", files.file),
    Icon("folder", files.folder),
    Icon("save", files.save),
    Icon("terminal", files.terminal),
    Icon("asterisk", form.asterisk),
    Icon("bold", form.bold),
    Icon("check-square", form.check_square),
    Icon("circle-dot", form.circle_dot),
    Icon("eye-off", form.eye_off),
    Icon("eye", form.eye),
    Icon("italic", form.italic),
    Icon("toggle", form.toggle),
    Icon("underline", form.underline),
    Icon("camera", media.camera),
    Icon("image", media.image),
    Icon("mic", media.mic),
    Icon("pause", media.pause),
    Icon("play", media.play),
    Icon("shuffle", media.shuffle),
    Icon("stop", media.stop),
    Icon("video", media.video),
    Icon("volume-x", media.volume_x),
    Icon("volume", media.volume),
    Icon("arrow-down", navigation.arrow_down),
    Icon("arrow-left", navigation.arrow_left),
    Icon("arrow-right", navigation.arrow_right),
    Icon("arrow-up-right", navigation.arrow_up_right),
    Icon("arrow-up", navigation.arrow_up),
    Icon("chevron-down", navigation.chevron_down),
    Icon("chevron-left", navigation.chevron_left),
    Icon("chevron-right", navigation.chevron_right),
    Icon("chevron-up", navigation.chevron_up),
    Icon("chevrons-up-down", navigation.chevrons_up_down),
    Icon("external-link", navigation.external_link),
    Icon("home", navigation.home),
    Icon("log-in", navigation.log_in),
    Icon("log-out", navigation.log_out),
    Icon("menu", navigation.menu),
    Icon("panel-left", navigation.panel_left),
    Icon("refresh-cw", navigation.refresh_cw),
    Icon("search", navigation.search),
    Icon("x", navigation.x),
    Icon("key", security.key),
    Icon("lock", security.lock),
    Icon("shield", security.shield),
    Icon("unlock", security.unlock),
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
    Icon("minus-circle", status.minus_circle),
    Icon("plus-circle", status.plus_circle),
    Icon("sparkles", status.sparkles),
    Icon("star", status.star),
    Icon("x-circle", status.x_circle),
    Icon("calendar", time.calendar),
    Icon("clock", time.clock),
    Icon("user-check", users.user_check),
    Icon("user-plus", users.user_plus),
    Icon("user", users.user),
    Icon("users", users.users),
  ]
}
