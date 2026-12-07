// gamut command palette FFI — the global Meta/Ctrl shortcut (JS tier).
// A no-op in gamut_command_palette_ffi.erl: the server has no keyboard.

const shortcuts = new Map()

export function listenShortcut(key, callback) {
  if (typeof document === "undefined") return
  const target = key.toLowerCase()
  const previous = shortcuts.get(target)
  if (previous != null) document.removeEventListener("keydown", previous)
  const onKeyDown = (event) => {
    if (
      (event.metaKey || event.ctrlKey) &&
      !event.altKey &&
      event.key.toLowerCase() === target
    ) {
      event.preventDefault()
      callback()
    }
  }
  shortcuts.set(target, onKeyDown)
  document.addEventListener("keydown", onKeyDown)
}
