// gamut theme FFI — document-root theme/brand application (JS tier).
// Empty values remove the attribute so the OS preference applies again.
// Each choice is remembered, so restore_script can apply it before the
// next first paint. Storage can be unavailable (privacy modes): ignore it.

const THEME_KEY = "gamut-theme"
const BRAND_KEY = "gamut-brand"

function remember(key, value) {
  try {
    if (value === "") localStorage.removeItem(key)
    else localStorage.setItem(key, value)
  } catch {}
}

function recall(key) {
  try {
    return localStorage.getItem(key) ?? ""
  } catch {
    return ""
  }
}

// Swap a root attribute without a color wave: every transition is off for
// the frame of the switch, then back on.
function quietly(apply) {
  const root = document.documentElement
  root.setAttribute("data-gamut-switching", "")
  apply(root)
  void root.offsetHeight
  requestAnimationFrame(() =>
    requestAnimationFrame(() => root.removeAttribute("data-gamut-switching")),
  )
}

export function setTheme(value) {
  remember(THEME_KEY, value)
  quietly((root) => {
    if (value === "") delete root.dataset.theme
    else root.dataset.theme = value
  })
}

export function setBrand(value) {
  remember(BRAND_KEY, value)
  quietly((root) => {
    if (value === "") delete root.dataset.brand
    else root.dataset.brand = value
  })
}

export function savedTheme() {
  return recall(THEME_KEY)
}

export function savedBrand() {
  return recall(BRAND_KEY)
}
