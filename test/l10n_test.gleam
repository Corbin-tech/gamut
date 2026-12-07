//// Label hooks: every built-in English string can be replaced.

import gamut/ui/breadcrumb
import gamut/ui/dialog
import gleam/option.{Some}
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
