// gamut brand FFI — command-line arguments and exit (JS tier).
import { toList } from "../gleam.mjs"

export function commandArguments() {
  return toList(globalThis.process?.argv.slice(2) ?? [])
}

export function halt(code) {
  globalThis.process?.exit(code)
}
