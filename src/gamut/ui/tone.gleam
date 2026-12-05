//// Shared semantic tone for status-colored components.
////
//// Badges, alerts, and other status-bearing components take a `Tone` instead
//// of raw colors: one type across the library, consistent modifier classes,
//// and semantic tokens underneath. Components combine [`name`](#name) into
//// classes like `gamut-badge--success`, and their CSS maps each tone onto
//// the matching `--gamut-{tone}*` token groups.

/// The semantic meaning a color may carry. `Neutral` is the default.
pub type Tone {
  Neutral
  Primary
  Success
  Warning
  Danger
  Info
}

/// The modifier fragment for a tone: `"neutral"`, `"primary"`, ...
pub fn name(tone: Tone) -> String {
  case tone {
    Neutral -> "neutral"
    Primary -> "primary"
    Success -> "success"
    Warning -> "warning"
    Danger -> "danger"
    Info -> "info"
  }
}
