// gamut resizable FFI — pointer dragging (JS tier). A no-op in
// gamut_resizable_ffi.erl: the server has no pointer.

let activeStop = null

export function followPointer(id, vertical, callback) {
  if (typeof document === "undefined") return
  activeStop?.()
  const group = document.getElementById(id)
  if (group == null) return
  const onMove = (event) => {
    // No button is held: the release happened where the page could not
    // hear it (another window, a browser gesture). The drag is over.
    if (event.buttons === 0) return onUp()
    const box = group.getBoundingClientRect()
    if (box.width <= 0 || box.height <= 0) return
    let share
    if (vertical) share = (event.clientY - box.top) / box.height
    else share = (event.clientX - box.left) / box.width
    callback(Math.round(share * 100))
  }
  const onUp = () => {
    activeStop = null
    window.removeEventListener("blur", onUp)
    document.removeEventListener("pointermove", onMove)
    document.removeEventListener("pointerup", onUp)
    document.removeEventListener("pointercancel", onUp)
    document.documentElement.style.removeProperty("cursor")
  }
  activeStop = onUp
  document.documentElement.style.cursor = vertical ? "row-resize" : "col-resize"
  window.addEventListener("blur", onUp)
  document.addEventListener("pointermove", onMove)
  document.addEventListener("pointerup", onUp)
  document.addEventListener("pointercancel", onUp)
}
