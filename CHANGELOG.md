# Changelog

## 0.3.0 (2026-12-07) — Power patterns

### Added
- Nine components, each with an APG reference, tests, a showcase demo, and a component page: `combobox` (list autocomplete), `command_palette` (combobox in a modal dialog, with a Meta/Ctrl+K `shortcut`), `date_picker` (calendar grid with its own `Date` math), `navigation_menu` (disclosure navigation), `context_menu`, `hover_card`, `scroll_area`, `resizable` (window splitter, pointer and keyboard), `sidebar`.
- Label hooks: `dialog`, `alert_dialog`, and `sheet` take `close_label`; `breadcrumb` takes `label`. Every built-in string is now a prop.
- `priv/static/gamut.min.css`: the whole system in one minified file (one request instead of 44), built by `tools/gen-bundle.mjs` and kept in sync by CI. The README now shows how to copy the stylesheet and fonts into an app, and the showcase links `gamut.min.css` directly.
- `gamut-visually-hidden` utility class in the `gamut.utilities` layer.
- No-flash theming: `theme.set` and `theme.set_brand` remember the choice; `theme.restore()` (or `restore_script`) re-applies it in the `<head>` before the first paint; `theme.color_scheme_meta()` paints the browser canvas in the right mode before CSS loads; `saved_mode` and `saved_brand` start the model in agreement. A mode or brand switch turns transitions off for one frame, so the page changes at once instead of in a wave of color.
- `date_picker` trigger is named by a field label (`aria-labelledby="{id}-label {id}-trigger"`).
- Showcase: the giraffe logo, a two-row header with a scroll-spy pill nav, a live customizer (brand hue through `gamut/brand`, radius through `gamut/tokens`), docs search in the command palette, and component pages with a sidebar, a keyboard table, a copy button, an import line, and previous / next links.

- Typeahead: with a `select` or a menu (`dropdown_menu`, `context_menu`) focused, typing moves to the next option or item that starts with the typed characters. The `select` listbox is named by the field label.
- `date_picker.Dismiss`: the action for a press or focus outside the popup, which closes it without pulling focus back to the trigger.
- `tools/browser-tests.sh`: browser tests against the built showcase (keyboard contract per APG pattern, focus management, axe in light and dark), in `tools/browser`. `tools/ci.sh` now builds the real showcase bundle and runs them, and the Pages workflow deploys only after CI passes.
- `button.Danger` (a destructive solid), `button.busy()` (sets `aria-busy` and draws a ring before the label) and `button.icon_only(label:)` (a square button with an accessible name).
- `dropdown_menu.danger_item` for a destructive menu entry, and `alert.body(title:, content:)` for a titled callout.
- `alert.actions(attrs:, content:)` and `alert.dismiss(attrs:, label:, on_press:)` composition slots for action rows and dismissal.
- Input and textarea component pages demonstrate small/medium/large, disabled, read-only, and invalid states.
- Browser keyboard-contract coverage for checkbox, radio, switch, slider, toggle, toggle group, collapsible, popover, navigation menu, table sorting, scroll area, and sidebar.
- Browser regression coverage for command-palette focus restoration and for reduced-motion behavior across motion tokens, spinner, skeleton, indeterminate progress, busy buttons, and animated icons.
- `pages/recipes.md`: do/don't guidance and copy-paste-ready wiring recipes for validation, select/combobox choice, menus, dialogs and command palettes, date pickers, and toasts. It is registered as a Hex documentation page and linked from the showcase guides page.
- The accessibility guide now records the screen-reader announcement and focus contracts for composite widgets.
- Tokens `--gamut-border-control`, `--gamut-border-control-hover`, `--gamut-danger-active`, `--gamut-icon-stroke`, `--gamut-icon-tone`, and component override tokens `--gamut-alert-accent`, `--gamut-alert-dismiss-hover`, `--gamut-progress-track`, `--gamut-skeleton-fill`, `--gamut-switch-track-off`, `--gamut-switch-track-off-hover`, `--gamut-toast-icon`.
- `icon.play()` (triggers opt-in icon motion from caller state via `data-play`) and `icon.labeled(label)` (sets `aria-hidden="false"`, `role="img"`, and `aria-label` on standalone meaningful icons).
- Showcase: a landing section (what gamut is, install, quick start), a Guides page, a footer, a System theme option that follows the OS, a skip link, a document title per page, component pages with every size and state plus an options table, a component menu on narrow screens, purpose-based sections, a semantic-token table, and an icon catalogue with a filter, category groups and copy-on-press.
- Icons: 27 new masters — `more-vertical`, `grip-vertical`, `undo`, `redo`, `command` (actions); `sort-asc`, `sort-desc`, `list`, `grid` (data); `monitor` (environment); `save` (files); `bold`, `italic`, `underline`, `align-left`, `align-center`, `align-right`, `list-ordered`, `minus-square` (form); `chevrons-up-down`, `chevrons-left`, `chevrons-right`, `arrow-up-right`, `panel-right` (navigation); `plus-circle`, `minus-circle`, `alert-circle` (status). The set is now 132 masters.
- Icon aliases: `settings` (`cog`), `delete` (`trash`), `email` (`mail`), `spinner` (`loader`), `more` (`more-horizontal`).
- Icon gates in `tools/gen-icons.mjs`: an optical-size check (longest side of the drawn box 16–18px on the stroke centerline, 12px for a short list of compact marks; box centered within 1.5px) and a grid check (straight horizontal and vertical strokes on the 0.5px grid). Malformed path data now fails. `--stats` prints each icon's drawn box.
- `--gamut-icon-stroke` sets the icon stroke weight (default `2`).
- Soft icon style (pilot): 24 icons redrawn with 4px corners, whole-pixel strokes and one keyline each, in `gamut/ui/icons/soft/<category>` with the same function names as the stroke set, plus `gamut/ui/icons/soft/catalog`. Masters are in `icons/soft/`; the generator gates keyline, grid, corner radius, part roles and spacing.
- Two-tone icons: paths marked `data-tone="light"` are painted with `--gamut-icon-tone` (`color-mix(in oklch, currentColor 62%, var(--gamut-bg-app))`, overridden on solid and soft buttons to maintain ≥ 3:1 contrast and collapsed to `currentColor` in `forced-colors`).
- Opt-in icon motion: `icon.animated()` plays an icon's motion once on hover or keyboard focus of the nearest button, link or menu item, or while `data-play` is set. Seven CSS-only presets (`lift`, `swing`, `rotate`, `draw`, `bounce`, `nudge`, `pulse`) in `components/icon-motion.css`, 350ms at most, never looping, off under reduced motion. 24 icons in each style declare a motion; the generator fails a motion that leaves the canvas.
- `--gamut-motion-easing-overshoot`, for icon motion only.
- Showcase: a Stroke/Soft switch, an Animate toggle and a 16/20/24 px preview-size switch in the icon section.
- DESIGN.md: icon keylines (circle 20, square 18–19, portrait 16×20, landscape 20×16, stroke included) and a dot rule.

### Breaking
- `dialog.release` now takes the dialog's `id` (`dialog.release("confirm")`, the same `id` passed to `dialog.trap`), so nested modals can close in any order.
- `dropdown_menu.on_key` now takes `labels: List(String)` (the items' visible text, in order, excluding separators) instead of `count: Int`, to drive typeahead.
- `combobox.combobox` gains a `selected: Option(String)` argument for the committed label. The active suggestion keeps the APG `aria-selected` behavior, while the check mark and selected visual state belong only to the committed label. `combobox.Props` gains `placeholder`.
- `command_palette.Props` gains `keyboard_hints: List(#(String, String))`.
- `tooltip.Props` and `hover_card.Props` gain `dismissed: Bool`. Set it on `Escape` and clear it when the pointer or focus leaves the trigger.
- `toast.RegionProps` drops the unused `dismiss_label` field; the dismiss label lives on each toast's `Props`.
- `date_picker.Action` gains `Dismiss`, for outside pointer presses or focus leaving the popup (close without pulling focus back to the trigger).
- `button.button` renders `type="button"` by default; pass `attribute.type_("submit")` explicitly when a button should submit a form.
- `on_escape` and `return_focus` moved from `popover` and `dropdown_menu` to `floating`, where every overlay can use them. (Unreleased v0.2 API.)

### Changed
- The motion guide now counts the busy-button ring among the infinite animations that stop under reduced motion and states the inverse media gate for animated icons.
- The sidebar demo's panel id no longer duplicates its demo heading id, so `aria-controls` names one element unambiguously.
- A field error now replaces help in the markup and accessible description, not only visually. The showcase validates its email field on blur instead of on the first keystroke, and its placeholder is explicitly an example.
- Read-only inputs and textareas use the subtle surface; checkbox, radio, and switch choice labels use the same small size and medium weight as field labels and radio legends.
- Toasts render a decorative tone icon automatically and expose `aria-relevant="additions text"` so collapsed repeat counts are announced; the showcase updates repeated notifications in place instead of stacking duplicates.
- `command_palette` gains a leading search icon and a keyboard-hint footer; `combobox` gains a trailing chevron.
- Select, combobox, breadcrumb, pagination and table affordances now use the icon set instead of text or CSS-drawn glyphs.
- Light-mode scale step 8 is darker (L 0.685 → 0.620) so control borders reach 3:1; inputs, selects, textareas, outline buttons, checkboxes, radios, toggles and the switch's off track now use `--gamut-border-control`.
- `--gamut-primary-active` is a darker step, so a press is visible after hover.
- The progress and skeleton tracks, the slider fill, the kbd key, table sort arrows, pagination's disabled edges, and checkbox, radio, switch and command-palette label sizes were retuned for contrast and consistency. Field errors carry an icon; the date picker and toast use the icon set instead of text glyphs.
- `forced-colors` rules: button, checkbox, radio, switch, toggle, toggle group, select, combobox, command palette, pagination, badge, progress, skeleton, calendar, sidebar, navigation menu, tooltip, dialog and resizable keep their state and borders in Windows High Contrast without disabling focus rings.
- `hover_card` is no longer `aria-hidden` while visible; `visibility: hidden` keeps it out of the accessibility tree while closed.
- `floating.dismiss` also fires when focus moves outside the overlay, and listens from the moment it runs. Combobox, select, popover, menus and the date picker therefore close on `Tab`.
- `context_menu` passes the pointer position as `--gamut-context-menu-x` / `-y` instead of inline `left` / `top`, inside a `gamut-context-menu__layer` element; the stylesheet keeps the menu inside the viewport.
- Icons redrawn so they read at 16px: `cog` (a toothed gear, no longer a second sun), `phone` (a handset), `tag`, `paperclip`, `pencil`, `share` (one node branching to two), `link`, `gift`, `users` (the second head is a full arc), `inbox` (a tray, not a pocket), `wallet` (a billfold with a clasp, no longer a second credit card). The function names are the same; the drawings are not.
- Icons simplified because they filled in at 16px: `hierarchy`, `sparkles`, `sliders` (two tracks), `video` (no inner play mark), `eye-off` (no pupil), `lightbulb` (no filament), `file-text` (two lines), `qr-code`.
- Icons resized or recentered to the keylines: `toggle`, `volume` (two waves, a closed speaker, and the speaker sits where it does in `volume-x`), `volume-x`, `key`, `chart-column`, `pause`, `play`, `stop`, `shuffle`, `rss`, `shopping-bag`, `message-circle`, `sun`, `send`, `credit-card`, `ticket`, `eye`, `user-check`, `user-plus`, `file`, `database`, `bell`, `map-pin`, `clipboard`.
- Dots that vanished at 16px are now small circles: `more-horizontal`, and the dots in `rss`, `calendar`, `image`, `tag`, `shopping-cart`, `target`.
- Icons with square corners now follow the 2px corner rule: `copy`, `check-square`, `lock`, `unlock`, `calendar`.
- DESIGN.md said the icons were "pixel-grid aligned". The rule is now the one the generator checks: straight strokes on the 0.5px grid.

### Fixed
- `toast.ffi.mjs`: defer timer-resume checks past `focusout`/`pointerout` (fixing a permanent timer freeze on blur to body), check hover/focus state before registering new timers (fixing immediate 0ms expiry), and guard non-DOM JS runtimes.
- `dialog.ffi.mjs`: exclude hidden/disabled-fieldset/inert elements from focus-trap targets, unlock page scroll if a trapped modal unmounts without `release`, resolve HTML5 IDs safely without `querySelector` syntax errors, fall back to a lower modal when a nested invoker is disconnected, and stop duplicate synthetic Escape bubbling.
- `combobox`, `select`, `command_palette`: add `tabindex="-1"` to scrollable listboxes, name the combobox listbox with `aria-labelledby`, guard empty-list `action`/`aria-activedescendant`, fix squashed `.gamut-select__check` padding, and widen combobox/command-palette icon padding.
- `date_picker`: forward control-level attributes (`disabled`, `aria-describedby`, `aria-invalid`, `aria-label`) from `field` to the trigger button and stop grid Escape from double-firing with `floating.on_escape`.
- `typeahead`: isolate the key buffer per widget and reset it on navigation/close keys.
- `resizable`: ignore non-primary pointer buttons (right-click), clean up overlapping drags, and guard zero-size containers.
- `tooltip` / `hover_card`: add a WCAG 1.4.13 hover bridge to `hover_card`, delay tooltip `visibility` so invisible bubbles never swallow clicks during the show delay, and dismiss immediately (`transition-delay: 0s`) on Escape.
- `toast` / `alert` / `field` / `table` / `input` / `textarea`: raise neutral toast icon contrast above 3:1, fix alert dismiss flex/hover styling, align multiline field error icons, remove sub-3:1 opacity on unsorted table marks, and keep invalid borders visible on read-only inputs/textareas.
- `theme`: mirror `style.colorScheme` in `restore_script` and `setTheme` to eliminate pre-CSS mode flashes, and skip redundant startup reflows.
- Showcase: fix license label (`MIT`), soft-icon catalog import paths and animated copy snippets, pagination staying on `#/components/pagination`, vertical tabs focus target, radio variant group names, duplicate input/textarea state matrices, sticky sidebar scroll math, dead section links, and Overview heading hierarchy.
- Showcase: a failed copy reports a danger toast instead of claiming success, and the first page load leaves the skip link as the first tab stop.
- Dialogs: `Escape` closes after a press on the overlay; locking the page scroll no longer shifts the layout by the scrollbar's width.
- Toasts: an auto-dismiss timer waits while the pointer is over the region or focus is inside it; dismissing from the keyboard no longer drops focus to the page.
- `resizable`: a drag ends when the button is released outside the window.
- A disabled `pagination` edge is exposed as a disabled link.
- Tooling: make `gen-bundle.mjs` single-pass string-aware (and fail on unclosed comments), fix `check-design.mjs` comment stripping / fallback `var()` checking / `color-mix()` contrast resolution, harden `gen-icons.mjs` and `gen-icon-index.mjs`, check soft icon modules and showcase formatting in `tools/ci.sh`, and fix macOS Chrome detection and scrollbar test portability in `tools/browser-tests.sh`.

## 0.2.0 (unreleased) — Overlays

### Added
- `gamut/ui/floating`: the positioning engine. CSS anchor positioning (`position-area`, flips with `position-try-fallbacks`) with an absolute fallback, and `dismiss` for light dismiss.
- Nine components, each with an APG reference, tests, a showcase demo, and a component page: `popover`, `dropdown_menu` (Menu Button), `select` (Select-Only Combobox), `toast` (live region), `slider` (native range), `table` (sortable headers), `pagination`, `toggle`, `label`.
- `dropdown_menu.on_key` and `select` turn keys into typed actions and prevent the default only for the keys they handle.
- Tokens `--gamut-z-popover` (30) and `--gamut-z-toast` (60), and component tokens for the new parts.

### Changed
- `field` gives its label the id `{id}-label`, so a non-labelable control (`select`) can point `aria-labelledby` at it.
- Tabs, menus, and listboxes share one roving-focus module (`gamut/internal/focus`).

### Fixed
- `attrs.merge` dropped the library's `style` when a caller passed one. Styles now concatenate, library first.

## 0.1.0 (unreleased)

### Added
- Locked `@layer` architecture: `gamut.third-party → tokens → reset → base → components → utilities → overrides`.
- Primitive color scales: 6 families × 12 steps × light/dark in oklch, generated by `tools/gen-scales.mjs`.
- Semantic token layer (surfaces, text, borders, primary, status, focus ring, radius, elevation).
- Fluid type scale (320→1240px, ratio 1.2→1.25) and fluid space scale with one-up pairs.
- Motion tokens with `prefers-reduced-motion` collapse; ≤200ms defaults, compositor-friendly policy (see DESIGN.md).
- Theme helpers: `gamut/theme` (`data-theme`, `data-brand`).
- First typed primitive: `gamut/ui/button` (variant + size as custom types).
- `gamut/motion`: the in-house self-terminating rAF clock (`clock`, `play`, `tick`, `progress`), easings_gleam-backed easing presets matching the CSS motion tokens, and `prefers_reduced_motion` — dual-target (no-op on the server).
- `gamut/internal/attrs`: attribute merge — user attributes win by name, `class` concatenates.
- Icon system: `tools/gen-icons.mjs` validates the icon grammar (24px grid, 2px round stroke, currentColor, path-only, safe-zone walker) and generates one typed function per glyph; 105 stroke masters across 13 category modules plus aliases (`close`, `edit`). `--check` validates without writing; `tools/gen-preview.mjs` builds a visual QA sheet.
- v0.1 component surface (25 modules): button, field (APG name/description wiring via a control callback), input, textarea, kbd; badge, card, avatar, separator, skeleton, spinner; alert, breadcrumb, progress; checkbox, radio (+ fieldset/legend group), switch, toggle_group (native controls, CSS-only state via `:checked`/`aria-pressed`); tabs (roving tabindex + wrap helpers), accordion (heading levels + region), collapsible (grid-rows height animation), tooltip (CSS-only reveal, delay token); dialog (+ alert_dialog, sheet presets) with dual-target focus-trap/scroll-lock FFI and `trap`/`release` effect helpers.
- Per-component CSS files (`priv/static/components/*.css`) imported into the `gamut.components` layer; shared `Tone` type; semantic tokens for element surfaces, overlays, stacking, disabled.
- Fixed `attrs.merge` emitting library classes twice; `gleam_stdlib` declared as a direct dependency.
- Default face: Instrument Sans (SIL OFL 1.1) self-hosted in `priv/static/fonts` (latin + latin-ext variable subsets), loaded via `fonts.css`.
- Brand presets: shipped examples `tidewater` (hue 195) and `flare` (hue 350); activated with `data-brand` on `<html>` (theming is root-level).
- `tools/check-design.mjs` — CI design gates: WCAG contrast matrix (126 pairs × 6 themes, oklch→linear sRGB), the `max ≤ 2.5 × min` fluid rule, and the component-CSS grammar. Scales tuned to pass: solids darkened (light 9/10 → L .50/.44; dark .52/.46 with dark-mode hover darkening), focus ring = accent-9.
- Icon catalog module (`gamut/ui/icons/catalog`) for docs/showcase; catalog codegen bug fixed (aliases only).
- Hexdocs pages: theming, icons, motion, accessibility.
- GitHub Actions CI: build both targets, test, generated-code sync check, icon grammar, design gates, docs build, showcase build.
- Showcase app (`examples/showcase`): every component, token, and the 105-icon catalog with root-level theme/brand toggles. Run: `./dev.sh && gleam run -m lustre/dev start`.

- Stability policy (`pages/stability.md`, a HexDocs page): what is public API, what 0.x minors may break, and the one-minor deprecation window.
- `tools/ci.sh`: every CI check in one command, one line per check. CI runs it. It also checks that the version in `gleam.toml`, `src/gamut.gleam`, and `gamut.css` agree.

- Showcase site: `examples/showcase/build.sh` builds a static site that works under any base path, and `.github/workflows/pages.yml` deploys it to GitHub Pages. Component pages at `#/components/<module>` pair each live demo with its code, its APG pattern, and the tokens it reads (read from its stylesheet at runtime).

- `gamut/tokens`: a typed constant for every token (122, generated from the stylesheets by `tools/gen-tokens.mjs`). Phantom kinds make `tokens.set(tokens.primary, tokens.rem(1.0))` a compile error. Output as an inline `style`, a CSS rule, or a `<style>` element.
- `gamut/brand`: brand presets from Gleam, `gleam run -m gamut/brand -- <name> <hue>`, on both targets. It replaces `tools/gen-brand.mjs`, and CI regenerates the shipped presets with it.
- Theming guide: the scoped-theming decision. `data-theme` and `data-brand` stay root-level. Semantic token values set on a wrapper re-theme that subtree.

### Fixed
- Theming guide: component tokens must be set on the component element. On an ancestor they have no effect, but the guide said they did.
- `gleam.toml` `links` moved above `[repository]`. Below it, TOML read it as `repository.links`, so the links never reached Hex.
- `tabs.focus(id)` effect (dual-target FFI, a no-op on the server): automatic activation now moves DOM focus to the newly selected tab, per the APG — wire it from `update` on arrow/Home/End.
- `--gamut-text-xs` fluid floor raised to 0.75rem (12px) — help text, badges, kbd, tooltips, and sm buttons no longer render sub-12px.
- Showcase reflow at 320–390px: `minmax(min(Nrem, 100%), 1fr)` on the auto-fit grids (`.scale-panels`, `.demo-grid--2`, `.demo-grid--cards`) — no more horizontal overflow (WCAG 1.4.10).
- Showcase craft: brandmark is the page `h1`; demo labels no longer sit above headings (no eyebrow labels above headings); section intros measure 50ch with `text-wrap: pretty`.
