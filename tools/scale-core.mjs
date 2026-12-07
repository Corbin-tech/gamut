// Shared scale design data for gamut's color generators and CI gates.
//
// Single source of truth for the 12-step curves (documented in DESIGN.md):
//   light: steps 1–5 surfaces (high L, low C), 6–8 borders (step 8 holds
//          3:1 on steps 1–3 and white: the boundary of a control), 9–10 solids
//          (peak chroma, dark enough for a white foreground), 11–12 text
//   dark:  same steps, inverted lightness curve; solids lighter and vivid
//
// A family may override the lightness curves (lightL/darkL) when its hue
// needs a different solid weight to pass the WCAG contrast gates —
// tools/check-design.mjs verifies the result end to end.

export const LIGHT_L = [
  0.985, 0.970, 0.940, 0.910, 0.885, 0.830, 0.760, 0.620, 0.500, 0.440,
  0.430, 0.280,
];

// Dark solids are darker than you might expect: every hue must hold a
// white foreground at 4.5:1, and greens/teals/ambers run bright at equal
// lightness. Hover in dark mode darkens (step 10 < step 9) so white
// contrast improves on hover, mirroring light mode.
export const DARK_L = [
  0.160, 0.190, 0.230, 0.300, 0.370, 0.440, 0.500, 0.560, 0.520, 0.460,
  0.830, 0.930,
];

export const FAMILIES = [
  {
    name: "gray",
    hue: 264,
    lightC: [0.002, 0.004, 0.006, 0.008, 0.010, 0.010, 0.010, 0.012, 0.014, 0.012, 0.010, 0.008],
    darkC: [0.004, 0.006, 0.008, 0.012, 0.016, 0.016, 0.016, 0.018, 0.016, 0.014, 0.010, 0.006],
  },
  {
    name: "accent",
    hue: 285,
    lightC: [0.004, 0.008, 0.014, 0.020, 0.026, 0.028, 0.032, 0.040, 0.185, 0.170, 0.150, 0.110],
    darkC: [0.008, 0.010, 0.016, 0.024, 0.032, 0.038, 0.044, 0.050, 0.160, 0.150, 0.120, 0.060],
  },
  {
    name: "success",
    hue: 150,
    lightC: [0.004, 0.008, 0.014, 0.020, 0.026, 0.028, 0.032, 0.040, 0.170, 0.155, 0.135, 0.100],
    darkC: [0.008, 0.010, 0.016, 0.024, 0.032, 0.038, 0.044, 0.050, 0.145, 0.135, 0.110, 0.055],
  },
  {
    name: "warning",
    hue: 75,
    lightC: [0.004, 0.008, 0.014, 0.020, 0.026, 0.028, 0.032, 0.040, 0.150, 0.140, 0.120, 0.090],
    darkC: [0.008, 0.010, 0.016, 0.024, 0.032, 0.038, 0.044, 0.050, 0.130, 0.120, 0.100, 0.050],
  },
  {
    name: "danger",
    hue: 25,
    lightC: [0.004, 0.008, 0.014, 0.020, 0.026, 0.028, 0.032, 0.040, 0.190, 0.175, 0.155, 0.115],
    darkC: [0.008, 0.010, 0.016, 0.024, 0.032, 0.038, 0.044, 0.050, 0.155, 0.145, 0.120, 0.060],
  },
  {
    name: "info",
    hue: 250,
    lightC: [0.004, 0.008, 0.014, 0.020, 0.026, 0.028, 0.032, 0.040, 0.170, 0.155, 0.135, 0.100],
    darkC: [0.008, 0.010, 0.016, 0.024, 0.032, 0.038, 0.044, 0.050, 0.150, 0.140, 0.115, 0.055],
  },
];

export function oklch(l, c, h) {
  return `oklch(${l.toFixed(3)} ${c.toFixed(3)} ${h})`;
}

// The 12 CSS declarations for a family in a mode ("light" | "dark").
export function decls(family, mode) {
  const ls = mode === "dark" ? family.darkL ?? DARK_L : family.lightL ?? LIGHT_L;
  const cs = mode === "dark" ? family.darkC : family.lightC;
  const lines = [];
  for (let i = 0; i < 12; i++) {
    lines.push(`    --gamut-${family.name}-${i + 1}: ${oklch(ls[i], cs[i], family.hue)};`);
  }
  return lines.join("\n");
}

export const ACCENT = FAMILIES.find((f) => f.name === "accent");
