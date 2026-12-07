//// Subtle, stateful motion for Lustre — the JS tier of gamut's motion policy.
////
//// CSS owns everything declarative: transitions, `@starting-style`,
//// keyframes, all reading the `--gamut-motion-*` tokens. This module is the
//// clock for motion that must live in the model — scroll-linked,
//// drag-linked, staged sequences.
////
//// ## The clock terminates itself
////
//// `clock` schedules exactly one `requestAnimationFrame` while any animation
//// is scheduled or running. Each `tick` advances the animations and drops
//// finished ones; when the last entry disappears, the next `clock` call
//// returns `effect.none()` and no frame is ever requested. Zero idle frames,
//// zero cost at rest.
////
//// ## Wiring it up
////
//// Keep `Animations` in your model and carry a `Tick(Float)` message:
////
//// ```gleam
//// pub type Msg { Opened Tick(Float) }
////
//// pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
////   case msg {
////     Opened -> #(
////       Model(..model, animations: motion.play(model.animations, "reveal", 0.2)),
////       effect.none(),
////     )
////     Tick(timestamp_ms) -> {
////       let animations = motion.tick(model.animations, timestamp_ms)
////       #(
////         Model(..model, animations: animations),
////         motion.clock(animations, Tick),
////       )
////     }
////   }
//// }
//// ```
////
//// In the view, read normalized progress and shape it with an easing:
////
//// ```gleam
//// let t = motion.ease_out(motion.progress(model.animations, "reveal"))
//// // t is eased 0.0–1.0 — map it onto transform/opacity only.
//// ```
////
//// ## Policy
////
//// JS-driven motion must pass the three tests (DESIGN.md): understandability,
//// clarity-if-removed, zero degradation. Animate `transform` and `opacity`
//// only. Under `prefers-reduced-motion`, do not start the clock at all —
//// check `prefers_reduced_motion` in update handlers, not in the view (the
//// server cannot know, and hydration would mismatch). CSS-side motion
//// reduces itself via the duration tokens.

import ease
import gleam/dict.{type Dict}
import gleam/float
import lustre/effect.{type Effect}

/// Named animations running on the self-terminating clock.
pub opaque type Animations {
  Animations(running: Dict(String, Entry), now: Float)
}

type Entry {
  Pending(duration_ms: Float)
  Running(duration_ms: Float, started_at: Float)
}

/// A fresh, idle clock.
pub fn new() -> Animations {
  Animations(running: dict.new(), now: 0.0)
}

/// Start (or restart) a named animation that runs for `seconds`.
/// Names are unique keys — replaying a name replaces the entry.
pub fn play(
  animations: Animations,
  name: String,
  seconds: Float,
) -> Animations {
  let duration_ms = float.max(seconds, 0.0) *. 1000.0
  Animations(
    ..animations,
    running: dict.insert(animations.running, name, Pending(duration_ms)),
  )
}

/// Remove a named animation. The clock starves when the last entry goes.
pub fn cancel(animations: Animations, name: String) -> Animations {
  Animations(..animations, running: dict.delete(animations.running, name))
}

/// Advance the clock to a high-resolution timestamp (milliseconds).
/// Finished entries are dropped, which lets the next `clock` call starve.
pub fn tick(animations: Animations, timestamp_ms: Float) -> Animations {
  let running =
    dict.fold(animations.running, dict.new(), fn(acc, name, entry) {
      case entry {
        Pending(duration_ms) ->
          case duration_ms <=. 0.0 {
            // Instant animation: done the moment the clock sees it.
            True -> acc
            False -> dict.insert(acc, name, Running(duration_ms, timestamp_ms))
          }
        Running(duration_ms, started_at) ->
          case timestamp_ms -. started_at >=. duration_ms {
            True -> acc
            False -> dict.insert(acc, name, entry)
          }
      }
    })
  Animations(running: running, now: timestamp_ms)
}

/// Normalized linear progress (0.0–1.0) of a named animation.
/// Absent or finished animations report 0.0 — use your component state for
/// final values, not the clock. Shape progress with an easing before mapping
/// it onto `transform` or `opacity`.
pub fn progress(animations: Animations, name: String) -> Float {
  case dict.get(animations.running, name) {
    Ok(Running(duration_ms, started_at)) ->
      float.clamp({ animations.now -. started_at } /. duration_ms, 0.0, 1.0)
    _ -> 0.0
  }
}

/// Does the clock have anything scheduled or running?
pub fn is_active(animations: Animations) -> Bool {
  dict.size(animations.running) > 0
}

/// The self-terminating clock effect: exactly one animation frame while
/// anything is scheduled or running, `effect.none()` when idle.
pub fn clock(animations: Animations, tick: fn(Float) -> msg) -> Effect(msg) {
  case is_active(animations) {
    False -> effect.none()
    True ->
      effect.from(fn(dispatch) {
        request_frame(fn(timestamp_ms) { dispatch(tick(timestamp_ms)) })
      })
  }
}

/// Approximates `--gamut-motion-easing-standard` — cubic-bezier(0.2, 0, 0, 1).
pub fn ease_standard(t: Float) -> Float {
  ease.symmetry(ease.cubic)(t)
}

/// Approximates `--gamut-motion-easing-in` — cubic-bezier(0.4, 0, 1, 1).
pub fn ease_in(t: Float) -> Float {
  ease.cubic(t)
}

/// Approximates `--gamut-motion-easing-out` — cubic-bezier(0, 0, 0.2, 1).
pub fn ease_out(t: Float) -> Float {
  ease.reverse(ease.cubic)(t)
}

/// Should JS-driven motion start at all? Check in update handlers, not in
/// the view: the server cannot know the user's preference, and a render that
/// depends on it would mismatch on hydration. CSS-side motion reduces itself
/// via the duration tokens; this gates the JS tier.
@external(erlang, "gamut_motion_ffi", "prefers_reduced_motion")
@external(javascript, "./motion.ffi.mjs", "prefersReducedMotion")
pub fn prefers_reduced_motion() -> Bool

@external(erlang, "gamut_motion_ffi", "request_frame")
@external(javascript, "./motion.ffi.mjs", "requestFrame")
fn request_frame(callback: fn(Float) -> Nil) -> Nil
