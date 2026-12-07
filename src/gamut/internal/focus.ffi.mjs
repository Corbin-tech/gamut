// gamut focus FFI — move DOM focus by id (JS tier).
// Real behavior here, a no-op in gamut_focus_ffi.erl: the server never
// moves DOM focus.

export function focusById(id) {
  const el = document.getElementById(id)
  if (el != null) el.focus()
}

export function revealById(id) {
  const el = document.getElementById(id)
  if (el != null) el.scrollIntoView({ block: "nearest" })
}
