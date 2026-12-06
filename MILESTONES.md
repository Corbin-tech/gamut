# Milestones — gamut (ui-components)

Goal: make this hire-able on a resume. Deployed as a **private** GitHub repo
(`Corbin-tech/ui-components`). No keys/secrets in git. Verified starting state: 116/116 tests pass,
JS+Erlang targets compile, design gates pass, CI green, clean tree, MIT.

- [x] **M0 — Repo hygiene (blocker)**
  - Untrack generated/binary junk: add to root `.gitignore` → `examples/showcase/build/`,
    `examples/showcase/assets/`, `.lustre/`, `.DS_Store`, `dist/`; then
    `git rm -r --cached` those paths (~2,700 files + the 57 MB bun binary must leave git). Commit.
- [x] **M1 — Installability & links**
  - `gleam.toml`: add `[links]` with `Repository = "https://github.com/Corbin-tech/ui-components"`
    (update if the repo name differs at push time) and `Homepage` if applicable.
  - README quickstart: replace "Install (once published)" with a working git-dependency snippet
    (`gamut = { git = "https://github.com/Corbin-tech/ui-components", ref = "v0.1.0" }`) until hex-published.
- [x] **M2 — Visual proof**
  - Run the showcase (`examples/showcase`), capture 2–3 screenshots (light + dark, one component detail)
    and commit them under `docs/` (or `screenshots/`); embed at the top of `README.md`.
- [x] **M3 — Test gaps**
  - Add `test/button_test.gleam` (variant/size class matrix, attrs merge) and light tests for
    `alert_dialog`, `sheet`, `tone`. Keep `gleam test` green.
- [x] **M4 — AX/UX excellence pass (impeccable)**
  - Serve the showcase and run the impeccable skill on the rendered DOM:
    `~/.claude/plugins/marketplaces/impeccable/.vibe/skills/impeccable/scripts/impeccable detect --json <targets>`
    then `audit --target examples/showcase`; read `reference/craft-floor.md` (absolute bans) and
    `reference/audit.md` (a11y: focus visibility, contrast, keyboard operability of dialog/sheet/tabs/
    tooltip, aria wiring, reduced-motion collapse, target sizes). Fix every finding in the components
    (`src/gamut/ui/`), not just the showcase. Re-run `node tools/check-design.mjs` and `gleam test`.
- [x] **M5 — Docs & final**
  - Add `CONTRIBUTING.md`, README badges (CI, license, gleam version). CI already exists — verify it stays green.
  - `git status` clean; secrets scan empty; commit. Do NOT push; coordinator pushes private.

Definition of done: repo slim (no build artifacts/binaries), install snippet works, screenshots in README,
116+ tests green, impeccable audit findings fixed, ready for private push.
