// gamut tabs FFI — focus management (JS tier).
// Mirrors the dialog FFI pattern: real behavior here, a no-op in
// gamut_tabs_ffi.erl — the server never moves DOM focus.

export function focusTab(id) {
  const el = document.getElementById(id)
  if (el != null) el.focus()
}
