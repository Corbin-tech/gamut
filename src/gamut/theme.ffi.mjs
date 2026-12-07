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
  if (typeof document === "undefined") return
  const root = document.documentElement
  const current = root.dataset.theme ?? ""
  if (current === value && root.style.colorScheme === value) return
  quietly((el) => {
    if (value === "") {
      delete el.dataset.theme
      el.style.removeProperty("color-scheme")
    } else {
      el.dataset.theme = value
      el.style.colorScheme = value
    }
  })
}

export function setBrand(value) {
  remember(BRAND_KEY, value)
  if (typeof document === "undefined") return
  const root = document.documentElement
  const current = root.dataset.brand ?? ""
  if (current === value) return
  quietly((el) => {
    if (value === "") delete el.dataset.brand
    else el.dataset.brand = value
  })
}

export function savedTheme() {
  return recall(THEME_KEY)
}

export function savedBrand() {
  return recall(BRAND_KEY)
}
