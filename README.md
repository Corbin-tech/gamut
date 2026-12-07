# gamut

[![CI](https://github.com/Corbin-tech/ui-components/actions/workflows/ci.yml/badge.svg)](https://github.com/Corbin-tech/ui-components/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![gleam](https://img.shields.io/badge/gleam-%3E%3D%201.18.0-ffaff3.svg)](https://gleam.run/)

The opinionated design system for [Lustre](https://lustre.build) — typed Gleam UI primitives, a locked semantic CSS token contract, built-in fluid response scales, and subtle, spec-derived motion.

> **Status:** pre-release. v0.1 “Foundation” ships as a git dependency until it is published to Hex.

![gamut showcase — light mode](docs/showcase-light.png)
![gamut showcase — dark mode](docs/showcase-dark.png)
![gamut showcase — button component detail](docs/showcase-buttons.png)

## Why gamut

- **Typed primitives.** Variants and sizes are Gleam custom types — invalid UI does not compile.
- **Locked token contract.** Components read *only* semantic `--gamut-*` tokens. Token names are semver’d public API: you theme by setting values, never renaming. Your unlayered `:root` always wins, and the empty `gamut.overrides` layer is the escape hatch.
- **Fluid by default.** Type and space interpolate 320→1240px with a zoom-safety guarantee (`max ≤ 2.5 × min`), so 500% zoom never traps text.
- **Motion as policy.** ≤200ms, transform/opacity for per-frame motion (the only layout transitions are the documented `progress` width and `collapsible` height), `prefers-reduced-motion` honored. Every animation must pass three tests: understandability, clarity-if-removed, zero performance degradation.
- **Restrained defaults, enforced in CI.** No gradients in defaults, no glassmorphism, tokenized radius and shadow, and a self-hosted default face (Instrument Sans).

## Install

Pre-release: install from git until v0.1.0 is published to Hex.

```toml
[dependencies]
gamut = { git = "https://github.com/Corbin-tech/ui-components", ref = "main" }
```

> No release tag exists yet, so this tracks `main`, which can change without notice. Pin `ref` to a commit SHA for reproducible builds.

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

## Theming

Link `gamut.css` — it pulls in the generated color scales, the default face (Instrument Sans), and every component stylesheet. Pick a mode with `data-theme` and a brand preset with `data-brand` on the `<html>` element. Theming is root-level by design: semantic tokens are `var()` chains that resolve where they are declared, so setting the attributes on a wrapper would swap primitives but not semantics (see the Theming guide in the docs).

```gleam
import gamut/theme

// on the html element (SSR), or at runtime with theme.set / theme.set_brand:
// theme.mode(theme.Dark), theme.brand("tidewater")
```

Generate your own brand from a clone of this repo: `node tools/gen-brand.mjs <name> <hue>` → `priv/static/brands/<name>.css` (stay clear of the status hues: 150/75/25/250).

## Showcase

```sh
cd examples/showcase && ./dev.sh && gleam run -m lustre/dev start
```

Every component, token, and icon with live theme/brand toggles.

## Quality gates

```sh
node tools/check-design.mjs
```

The CI-enforceable rules: a WCAG contrast matrix over every semantic pair across light, dark, and each brand preset; the `max ≤ 2.5 × min` zoom-safety rule for fluid tokens; and the component-CSS grammar (semantic tokens only, no gradients, token-only radius/shadow, motion-token durations). Runs on every push via `.github/workflows/ci.yml`.

## Milestones

See [ROADMAP.md](ROADMAP.md) for what comes next.

| Milestone | Scope |
|---|---|
| **v0.1 Foundation** | Token contract, fluid scales, motion system, brand presets, 25 typed components (button → dialog) + 105 stroke icons |
| **v0.2 Overlays** | Collision-aware positioning engine: popover, dropdown menu, select, toast, table, slider… |
| **v0.3 Power patterns** | Combobox, command palette, carousel, tree view, resizable… |

## Documentation

- [DESIGN.md](DESIGN.md) — the token contract, motion policy, design principles, icon grammar.
- [CONTRIBUTING.md](CONTRIBUTING.md) — dev setup, quality gates, and the rules for component changes.
- Each component module is documented with its Gleam type signatures and the tokens it consumes.

## License

The code is MIT-licensed (see [LICENSE](LICENSE)). The bundled Instrument Sans font in `priv/static/fonts/` is licensed separately under the SIL Open Font License 1.1 ([`priv/static/fonts/OFL.txt`](priv/static/fonts/OFL.txt)).
