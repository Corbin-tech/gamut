// gamut theme FFI — document-root theme/brand application (JS tier).
// Empty values remove the attribute so the OS preference applies again.

export function setTheme(value) {
  if (value === "") delete document.documentElement.dataset.theme
  else document.documentElement.dataset.theme = value
}

export function setBrand(value) {
  if (value === "") delete document.documentElement.dataset.brand
  else document.documentElement.dataset.brand = value
}
