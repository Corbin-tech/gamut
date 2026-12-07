// gamut typeahead FFI — the characters typed in quick succession.

const PAUSE = 500

let buffer = ""
let last = 0

export function push(key) {
  const now = Date.now()
  buffer = now - last > PAUSE ? key : buffer + key
  last = now
  return buffer
}
