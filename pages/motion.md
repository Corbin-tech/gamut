# Motion

gamut treats motion as policy, not decoration. The rules live in
`DESIGN.md`; this page is how they play out in the tokens and the
`gamut/motion` module.

## CSS first

Everything declarative stays in CSS: transitions, `@starting-style`, and
keyframes, all reading the `--gamut-motion-*` tokens. Component defaults
animate composited properties (`transform`, `opacity`) only, for ≤ 200ms —
the dialog enter animation, the switch knob slide, the collapsible's
`0fr → 1fr` grid row are all pure CSS. JavaScript is reserved for motion
that must live in the model: scroll-linked, drag-linked, and staged
sequences.

## The three tests

An animation earns its place only if it passes all three:

| Test | The question | How it is enforced |
|---|---|---|
| Understandability | Does it clarify where something came from or went? | Design review; the APG patterns gamut implements define what "where it went" means. |
| Clarity-if-removed | Does removing it lose no information? | Design review; e.g. dialogs simply unmount today (see [Accessibility](accessibility.html)) and pass. |
| Zero degradation | No layout thrash, no dropped frames, no main-thread cost at rest? | CI: `tools/check-design.mjs` fails literal transition durations (tokens only, so reduced motion can collapse them) and any infinite animation without an explicit reduced-motion stop. The JS clock self-terminates, so rest costs zero frames. |

## Motion tokens

| Token | Value | Role |
|---|---|---|
| `--gamut-motion-duration-instant` | 50ms | Imperceptible feedback. |
| `--gamut-motion-duration-quick` | 120ms | Default for state changes (borders, colors, knobs). |
| `--gamut-motion-duration-moderate` | 200ms | The ceiling for component defaults (dialogs, overlays). |
| `--gamut-motion-duration-slow` | 350ms | Large surfaces; opt-in, not a component default. |
| `--gamut-motion-easing-standard` | `cubic-bezier(0.2, 0, 0, 1)` | The default everywhere. |
| `--gamut-motion-easing-in` | `cubic-bezier(0.4, 0, 1, 1)` | Exits. |
| `--gamut-motion-easing-out` | `cubic-bezier(0, 0, 0.2, 1)` | Entrances. |
| `--gamut-motion-easing-overshoot` | `cubic-bezier(0.34, 1.4, 0.64, 1)` | Opt-in icon motion only: a turn that settles. |

Per-frame work in component defaults is restricted to `transform` and
`opacity` (plus `stroke-dashoffset` for opt-in icon `draw` motion; see
`DESIGN.md`). `tools/check-design.mjs` rejects literal transition durations
and infinite animations without a reduced-motion stop.

## Reduced motion

One media query collapses every duration token to `0.01ms`:

```css
@media (prefers-reduced-motion: reduce) {
  :root {
    --gamut-motion-duration-instant: 0.01ms;
    --gamut-motion-duration-quick: 0.01ms;
    --gamut-motion-duration-moderate: 0.01ms;
    --gamut-motion-duration-slow: 0.01ms;
  }
}
```

Because every transition reads the tokens, the whole system follows — no
per-component media queries. Collapsing a *finite* animation to ~0ms is
correct, but an *infinite* animation would strobe, so the four infinite
loops in the library (spinner rotation, skeleton pulse, the indeterminate
progress bar, and the busy-button ring) stop explicitly with
`animation: none` under the same media query, leaving static visuals.

Opt-in icon motion uses the inverse gate: those keyframes are only assigned
inside `@media (prefers-reduced-motion: no-preference)`, so they never
start when reduced motion is requested. Browser regression coverage checks
both sides of the contract.

## The JS tier: `gamut/motion`

For motion that must live in the model, `gamut/motion` provides a
self-terminating requestAnimationFrame clock. The loop lives in your Gleam
update function; the module only schedules frames:

| Function | What it does |
|---|---|
| `new()` | A fresh, idle `Animations` value. |
| `play(animations, name, seconds)` | Start (or restart) a named animation; names are unique keys. |
| `cancel(animations, name)` | Remove one; the clock starves when the last entry goes. |
| `tick(animations, timestamp_ms)` | Advance to a high-resolution timestamp; finished entries are dropped. |
| `progress(animations, name)` | Normalized linear progress 0.0–1.0; absent or finished animations report 0.0. |
| `is_active(animations)` | Anything scheduled or running? |
| `clock(animations, tick)` | The effect: exactly one frame requested while active, `effect.none()` when idle. |
| `ease_standard` / `ease_in` / `ease_out` | Gleam approximations of the three CSS easing tokens (via `easings_gleam`). |
| `prefers_reduced_motion()` | The gate — see below. |

The self-termination is the point: `clock` requests exactly one frame per
call while anything is scheduled or running; each `tick` advances the
animations and drops finished ones; when the last entry disappears, the
next `clock` call returns `effect.none()` and no frame is ever requested.
Zero idle frames, zero cost at rest — the zero-degradation test, by
construction.

Reach for it when motion is **scroll-linked** (progress tied to scroll
position), **drag-linked** (an element following a pointer), or **staged**
(a sequence with named, restartable parts). If a CSS transition can express
it, keep it in CSS.

## Gating on reduced motion

`prefers_reduced_motion()` gates the JS tier, and the module docs are
explicit about *where* to call it: in update handlers, **not in views**.
The server cannot know the user's preference, and a render that depends on
it would mismatch on hydration. The CSS side needs no gate — the duration
tokens already collapsed.

## A complete wired example

From the `gamut/motion` module docs — keep `Animations` in your model and
carry a `Tick(Float)` message:

```gleam
import gamut/motion
import lustre/effect.{type Effect}

pub type Msg {
  Opened
  Tick(Float)
}

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    // Do not start the clock at all under reduced motion.
    Opened ->
      case motion.prefers_reduced_motion() {
        True -> #(model, effect.none())
        False -> #(
          Model(..model, animations: motion.play(model.animations, "reveal", 0.2)),
          effect.none(),
        )
      }
    Tick(timestamp_ms) -> {
      let animations = motion.tick(model.animations, timestamp_ms)
      #(
        Model(..model, animations: animations),
        motion.clock(animations, Tick),
      )
    }
  }
}
```

In the view, read normalized progress and shape it with an easing — map it
onto `transform`/`opacity` only:

```gleam
let t = motion.ease_out(motion.progress(model.animations, "reveal"))
// t is eased 0.0–1.0.
```

Note the shape: `play` does not itself request a frame. The first frame is
requested by the `clock` effect your `Tick` handler returns, which is also
what keeps the loop running until the animation finishes — then starves.

The tokens and how to override them are covered in
[Theming](theming.html).
