# gamut — agent notes

Gleam design system for Lustre. Read DESIGN.md for the token contract and
CONTRIBUTING.md for the component rules. ROADMAP.md is the plan.

- Check everything with `tools/ci.sh`. It is the same script CI runs and it
  prints one line per check. Do not run the steps one at a time unless one
  fails.
- Generated files: never edit by hand. Change the generator, run it, and
  commit both.
  - `priv/static/gamut-scales.css` ← `tools/gen-scales.mjs` (curves in
    `tools/scale-core.mjs`)
  - `src/gamut/ui/icons/*.gleam` ← `tools/gen-icons.mjs`
    (masters in `icons/src/`)
  - `priv/static/brands/*.css` ← `tools/gen-brand.mjs`
- Do not read the generated icon modules, `docs/*.png`, `build/`,
  `manifest.toml`, or `examples/showcase/{build,assets}`. Grep them if you
  need one fact.
- A new component needs: `src/gamut/ui/<name>.gleam` (APG link in the module
  doc), `priv/static/components/<name>.css` imported in `priv/static/gamut.css`,
  `test/<name>_test.gleam`, a showcase section, and a CHANGELOG line.
