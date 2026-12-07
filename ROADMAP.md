# Roadmap

Where gamut is headed. Dates are not promised; order is.

## v0.1.0 on Hex

- [x] Package metadata, links, and tarball contents checked (`gleam export hex-tarball`).
- [x] Stability policy: [pages/stability.md](pages/stability.md), published as a HexDocs page.
- [x] Release checklist in CONTRIBUTING.md; CI checks that the three version strings agree.
- [ ] Tag `v0.1.0` and run `gleam publish`. This needs the maintainer's Hex account.

## Docs site

- A hosted showcase with live theme and brand toggles, linked from the README and HexDocs.
- Per-component pages pairing a live demo with its code, the APG pattern it follows, and the tokens it reads.

## Theming API

- A typed `gamut/tokens` module for setting token overrides from Gleam instead of hand-written CSS.
- Brand generation as a Gleam entry point (`gleam run -m gamut/brand`), so consumers do not need the Node tooling.
- Decide on scoped (subtree) theming. Today theming is root-level by design; see the Theming guide.

## v0.2 "Overlays"

- Collision-aware positioning (CSS anchor positioning with a fallback).
- Popover, dropdown menu, select, toast, slider, table, pagination, toggle, label.
- Every new component ships with an APG reference, tests, and a showcase section.

## v0.3 "Power patterns"

- Combobox, command palette, date picker, navigation menu, context menu, hover card, scroll area, resizable panels, sidebar.
- Label hooks for localization and a right-to-left check.
