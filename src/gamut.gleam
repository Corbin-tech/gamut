//// gamut — the opinionated design system for Lustre.
////
//// Typed Gleam UI primitives (`gamut/ui/*`), a locked semantic CSS token
//// contract (`--gamut-*` custom properties in `@layer`), built-in fluid
//// (Utopia-style) scales, and subtle, spec-derived motion.
////
//// ## Quickstart
////
//// 1. Link the stylesheet that ships in the package's `priv/static/` directory
////    (serve it from your backend, or copy it into your frontend build).
//// 2. Import a primitive and render it:
////
//// ```gleam
//// import gamut/ui/button
//// import lustre/element/html
////
//// fn save_button() {
////   button.button(
////     props: button.props(),
////     attrs: [],
////     content: [html.text("Save")],
////   )
//// }
//// ```
////
//// ## Theming
////
//// Components read only semantic tokens. Theme by setting values on `:root`
//// (unlayered always wins), pick a mode with `gamut/theme`, or override a
//// component via its `--gamut-{component}-*` tokens. See `DESIGN.md` for the
//// full contract.

pub const version = "0.1.0"
