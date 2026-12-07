// gamut command palette FFI — the global Meta/Ctrl shortcut (JS tier).
// A no-op in gamut_command_palette_ffi.erl: the server has no keyboard.

const shortcuts = new Map()

export function listenShortcut(key, callback) {
  const previous = shortcuts.get(key)
  if (previous != null) document.removeEventListener("keydown", previous)
  const onKeyDown = (event) => {
    if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === key) {
      event.preventDefault()
      callback()
    }
  }
  shortcuts.set(key, onKeyDown)
  document.addEventListener("keydown", onKeyDown)
}
