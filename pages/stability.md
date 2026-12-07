# Stability policy

gamut follows [Semantic Versioning](https://semver.org/). This page says
what the public API is, what a release in the 0.x series may change, and
how long a deprecated name stays.

## What is public API

These are covered by the policy. A change to one of them is a breaking
change.

| Surface | Examples |
|---|---|
| Gleam modules, functions, types, and constructors that are not internal | `gamut/ui/button.button`, `button.Props`, `tone.Danger`, `theme.set` |
| Semantic tokens | `--gamut-primary`, `--gamut-text-muted`, `--gamut-space-m` |
| Component tokens | `--gamut-input-height`, `--gamut-alert-dialog-accent` |
| Primitive scale names (the theme-file tier) | `--gamut-accent-1` … `--gamut-accent-12` |
| The layer names and their order | `gamut.tokens`, `gamut.components`, `gamut.overrides` |
| Theme attributes and their values | `data-theme="dark"`, `data-brand="<name>"` |
| Stylesheet paths in `priv/static/` | `gamut.css`, `gamut.min.css`, `brands/<name>.css` |
| The rendered ARIA contract | roles, `aria-*` wiring, and keyboard behavior that a module doc promises |

## What is not public API

You can use these, but they can change in any release:

- Modules under `gamut/internal/` and the FFI modules (`*.ffi.mjs`,
  `gamut_*_ffi.erl`).
- The token **values**: colors, sizes, durations. A value can change in a
  minor or patch release to fix contrast, zoom safety, or motion. The
  design gates in CI make sure that a changed value still passes.
- CSS class names (`gamut-button--solid`). Style a component through its
  tokens or your own classes in `attrs`. Do not select gamut classes.
- The exact HTML structure, other than the ARIA contract above.
- The Node tools in `tools/`. They are for this repository.

## Releases before 1.0

- A **patch** release (`0.1.x`) never breaks public API.
- A **minor** release (`0.x.0`) may break public API. Each break has an
  entry under "Breaking" in the changelog, with the old name, the new
  name, and how to migrate.
- Pin a minor range in `gleam.toml`, for example
  `gamut = ">= 0.1.0 and < 0.2.0"`.

## Deprecation window

When a public name is replaced, the old name stays for at least **one minor
release** before it is removed:

- A Gleam function or type gets the `@deprecated("use … instead")`
  attribute, so the compiler warns at each call site.
- A renamed token keeps the old name as an alias of the new one
  (`--gamut-old: var(--gamut-new)`), and the changelog lists it.

After 1.0, a deprecated name stays until the next major release.
