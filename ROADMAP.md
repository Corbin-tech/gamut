# Roadmap

Where gamut is headed. Dates are not promised; order is.

## v0.1.0 on Hex

- [x] Package metadata, links, and tarball contents checked (`gleam export hex-tarball`).
- [x] Stability policy: [pages/stability.md](pages/stability.md), published as a HexDocs page.
- [x] Release checklist in CONTRIBUTING.md; CI checks that the three version strings agree.
- [ ] Tag `v0.1.0` at commit `b96ff6f` (the last commit before the v0.2 work) and run `gleam publish` there, then tag and publish `v0.2.0` and `v0.3.0` from their commits (or publish only `v0.3.0` from the head). This needs the maintainer's Hex account.

## Docs site

- [x] A hosted showcase with live theme and brand toggles (`.github/workflows/pages.yml`), linked from the README and the HexDocs sidebar.
- [x] Per-component pages (`#/components/<module>`): the live demo, its code, the APG pattern it follows, and the tokens it reads.
- [ ] Turn on Pages once: Settings → Pages → Source: "GitHub Actions". This needs the repository owner.

## Theming API

- [x] A typed `gamut/tokens` module for setting token overrides from Gleam instead of hand-written CSS.
- [x] Brand generation as a Gleam entry point (`gleam run -m gamut/brand`), so consumers do not need the Node tooling.
- [x] Scoped (subtree) theming decided: attributes stay root-level, and semantic token values set on a wrapper re-theme the subtree. See the Theming guide.

## v0.2 "Overlays"

- [x] Collision-aware positioning (CSS anchor positioning with a fallback): `gamut/ui/floating`.
- [x] Popover, dropdown menu, select, toast, slider, table, pagination, toggle, label.
- [x] Every new component ships with an APG reference, tests, and a showcase section.

## v0.3 "Power patterns"

- [x] Combobox, command palette, date picker, navigation menu, context menu, hover card, scroll area, resizable panels, sidebar.
- [x] Label hooks for localization: every built-in string is a prop.
- Right-to-left support was dropped from v0.3 by decision.

## v0.4 "Component completion"

- [x] Combobox affordances: placeholder, trailing chevron, and active-vs-committed selection.
- [x] Replace the remaining font/CSS glyph affordances with the icon set in select, table, pagination, and breadcrumb.
- [x] Command palette affordances: leading search icon, a clearer overflow boundary, and a keyboard-hint footer.
- [x] Alert and toast composition: tone icons, action/dismissal slots, and duplicate collapsing.
- [ ] Field polish: validation timing, a complete state matrix, and consistent label/help sizing.

## v0.5 "Accessibility hardening"

- [ ] Per-component axe and keyboard-contract browser tests in CI.
- [ ] Real Windows High Contrast validation beyond browser forced-colors emulation.
- [ ] Documented screen-reader expectations for composite widgets.
- [ ] Focus-restoration and reduced-motion regression coverage.

## v0.6 "Documentation and adoption"

- [ ] Do/don't guidance and copy-paste-ready recipes for the highest-risk components.
- [ ] Consumer integration examples beyond the showcase shell.
- [ ] Migration notes for pre-1.0 API changes.
- [ ] Docs-site polish once Pages is enabled by the repository owner.

## v1.0 "Release readiness"

- [ ] Public API and deprecation audit.
- [ ] Package contents, changelog, versioning, and release automation review.
- [ ] Bundle-size and runtime-performance budgets.
- [ ] Final upgrade guide.
