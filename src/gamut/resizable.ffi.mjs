// gamut resizable FFI — pointer dragging (JS tier). A no-op in
// gamut_resizable_ffi.erl: the server has no pointer.

export function followPointer(id, vertical, callback) {
  const group = document.getElementById(id)
  if (group == null) return
  const rtl = getComputedStyle(group).direction === "rtl"
  const onMove = (event) => {
    const box = group.getBoundingClientRect()
    let share
    if (vertical) share = (event.clientY - box.top) / box.height
    else if (rtl) share = (box.right - event.clientX) / box.width
    else share = (event.clientX - box.left) / box.width
    callback(Math.round(share * 100))
  }
  const onUp = () => {
    document.removeEventListener("pointermove", onMove)
    document.removeEventListener("pointerup", onUp)
    document.removeEventListener("pointercancel", onUp)
    document.documentElement.style.removeProperty("cursor")
  }
  document.documentElement.style.cursor = vertical ? "row-resize" : "col-resize"
  document.addEventListener("pointermove", onMove)
  document.addEventListener("pointerup", onUp)
  document.addEventListener("pointercancel", onUp)
}
