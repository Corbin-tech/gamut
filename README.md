# gamut

The opinionated design system for [Lustre](https://lustre.build) — typed Gleam UI primitives, a locked semantic CSS token contract, built-in fluid (Utopia-style) scales, and subtle, spec-derived motion.

> **Status:** pre-release. v0.1 “Foundation” is in development; not yet published to Hex.

## Why gamut

- **Typed primitives.** Variants and sizes are Gleam custom types — invalid UI does not compile.
- **Locked token contract.** Components read *only* semantic `--gamut-*` tokens. Token names are semver’d public API: you theme by setting values, never renaming. Your unlayered `:root` always wins, and the empty `gamut.overrides` layer is the escape hatch.
- **Fluid by default.** Type and space interpolate 320→1240px with a zoom-safety guarantee (`max ≤ 2.5 × min`), so 500% zoom never traps text.
- **Motion as policy.** ≤200ms, transform/opacity only, `prefers-reduced-motion` honored. Every animation must pass three tests: understandability, clarity-if-removed, zero performance degradation.
- **Unslop defaults, enforced in CI.** No gradients in defaults, no glassmorphism, tokenized radius and shadow, and a default face that is not Inter.

## Install (once published)

```toml
[dependencies]
gamut = ">= 0.1.0 and < 1.0.0"
```

Link the stylesheet (ships in the package’s `priv/static/`):

```html
<link rel="stylesheet" href="/gamut.css" />
```

```gleam
import gamut/ui/button
import lustre/element/html

fn view() {
  button.button(
    props: button.props(),
    attrs: [],
    content: [html.text("Save")],
  )
}
```

## Milestones

| Milestone | Scope |
|---|---|
| **v0.1 Foundation** | Token contract, fluid scales, motion system, brand presets, ~22 components (button → dialog) + ~100 stroke icons |
| **v0.2 Overlays** | Collision-aware positioning engine: popover, dropdown menu, select, toast, table, slider… |
| **v0.3 Power patterns** | Combobox, command palette, carousel, tree view, resizable… |

## Documentation

- [DESIGN.md](DESIGN.md) — the token contract, motion policy, unslop principles, icon grammar.
- Each component module is documented with its Gleam type signatures and the tokens it consumes.
