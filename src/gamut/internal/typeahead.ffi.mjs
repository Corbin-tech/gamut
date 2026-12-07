// gamut typeahead FFI — the characters typed in quick succession.

const PAUSE = 500

let buffer = ""
let last = 0
let lastScope = null

function currentScope() {
  if (typeof document === "undefined") return null
  const active = document.activeElement
  return (
    active?.closest?.('[role="menu"], [role="listbox"], [role="combobox"]') ??
    active ??
    null
  )
}

export function push(key) {
  const now = Date.now()
  const scope = currentScope()
  const fresh = now - last > PAUSE || scope !== lastScope
  buffer = fresh ? key : buffer + key
  last = now
  lastScope = scope
  return buffer
}

export function reset() {
  buffer = ""
  last = 0
  lastScope = null
}
