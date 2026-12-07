//// Label hooks: every built-in English string can be replaced.

import gamut/ui/breadcrumb
import gamut/ui/combobox
import gamut/ui/command_palette
import gamut/ui/dialog
import gleam/option.{None, Some}
import gleam/string
import gleeunit/should
import lustre/element
import lustre/element/html

pub fn dialog_close_label_is_a_prop_test() {
  dialog.dialog(
    props: dialog.Props(
      ..dialog.props(),
      id: "d",
      close_label: "Fermer",
      on_close: Some(Nil),
    ),
    attrs: [],
    open: True,
    title: [html.text("Titre")],
    content: [],
  )
  |> element.to_string
  |> string.contains("aria-label=\"Fermer\"")
  |> should.be_true
}

pub fn breadcrumb_label_is_a_prop_test() {
  breadcrumb.breadcrumb(
    props: breadcrumb.Props(label: "Fil d’Ariane"),
    attrs: [],
    items: [breadcrumb.CrumbCurrent([html.text("Accueil")])],
  )
  |> element.to_string
  |> string.contains("aria-label=\"Fil d’Ariane\"")
  |> should.be_true
}

pub fn combobox_placeholder_is_a_prop_test() {
  combobox.combobox(
    props: combobox.Props(..combobox.props(), placeholder: "Rechercher…"),
    attrs: [],
    id: "city",
    open: False,
    active: None,
    query: "",
    selected: None,
    options: [],
    on_action: fn(a) { a },
  )
  |> element.to_string
  |> string.contains("placeholder=\"Rechercher…\"")
  |> should.be_true
}

pub fn command_palette_keyboard_hints_are_a_prop_test() {
  let rendered =
    command_palette.command_palette(
      props: command_palette.Props(
        ..command_palette.props(),
        id: "p",
        keyboard_hints: [#("Échap", "Fermer")],
      ),
      attrs: [],
      open: True,
      query: "",
      active: 0,
      groups: [
        command_palette.Group("Actions", [command_palette.Command("Ouvrir", "")]),
      ],
      on_action: fn(a) { a },
    )
    |> element.to_string

  should.be_true(string.contains(rendered, "Échap"))
  should.be_true(string.contains(rendered, "Fermer"))
  should.be_false(string.contains(rendered, "Close"))
}
