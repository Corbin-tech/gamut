#!/usr/bin/env node
// gamut icon codegen: icons/src/<category>/<name>.svg → src/gamut/ui/icons/<category>.gleam
//
// Two styles share this generator: the stroke set in icons/src and the soft
// set in icons/soft → src/gamut/ui/icons/soft/<category>.gleam.
//
// Validates every source against the gamut icon grammar (DESIGN.md):
//   - root: viewBox="0 0 24 24", fill="none", stroke="currentColor",
//     stroke-width="2", round caps + joins
//   - children: only <path> elements with `d` (plus optional data-part,
//     data-pivot, data-vector, data-tone, and soft data-role; paths stay
//     unmerged so per-subpath draw-on animation remains possible)
//   - all path endpoints stay inside the 24px grid; a 1px safe zone is
//     counted as a warning (not enforced — some glyphs deliberately touch it)
//   - straight horizontal and vertical strokes sit on the 0.5px grid
//   - optical size: the longest side of the drawn box is 16–18px (12px for
//     the compact marks) and the box is centered within 1.5px
//   - kebab-case file names
//   - motion: a root data-motion, moving paths marked data-part="move";
//     every frame of the motion stays inside the 24px canvas
//   - soft style: a keyline per icon, whole-pixel straight strokes, 4px
//     corners, a role per path, parts that touch or keep 1.5px
//
// Emits one typed Gleam function per icon. Unused icons are tree-shaken at
// the function level by any ES-module bundler.
//
// Run: node tools/gen-icons.mjs (--check validates without writing,
// --stats prints each icon's drawn box, --verbose lists safe-zone warnings)

import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, readdirSync, readFileSync, unlinkSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const SRC = fileURLToPath(new URL("../icons/src", import.meta.url));
const OUT = fileURLToPath(new URL("../src/gamut/ui/icons/", import.meta.url));
const CHECK_ONLY = process.argv.includes("--check");
const STATS = process.argv.includes("--stats");
const VERBOSE = process.argv.includes("--verbose") || STATS;

const ROOT_ATTRS = {
  viewBox: "0 0 24 24",
  fill: "none",
  stroke: "currentColor",
  "stroke-width": "2",
  "stroke-linecap": "round",
  "stroke-linejoin": "round",
};

// Discoverability aliases emitted after the canonical function.
const ALIASES = {
  x: ["close"],
  pencil: ["edit"],
  cog: ["settings"],
  trash: ["delete"],
  mail: ["email"],
  loader: ["spinner"],
  "more-horizontal": ["more"],
};

const errors = [];
let warnings = 0;

function parseAttrs(text) {
  const attrs = {};
  for (const m of text.matchAll(/([a-zA-Z-]+)="([^"]*)"/g)) attrs[m[1]] = m[2];
  return attrs;
}

// Flattens an SVG elliptical arc to points on the curve (SVG 1.1 F.6.5).
function arcPoints(x1, y1, rx, ry, rot, large, sweep, x2, y2) {
  // Identical endpoints draw nothing (SVG 1.1 F.6.2).
  if (x1 === x2 && y1 === y2) return [];
  const phi = (rot * Math.PI) / 180, cos = Math.cos(phi), sin = Math.sin(phi);
  const dx = (x1 - x2) / 2, dy = (y1 - y2) / 2;
  const x1p = cos * dx + sin * dy, y1p = -sin * dx + cos * dy;
  rx = Math.abs(rx); ry = Math.abs(ry);
  const lambda = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry);
  if (lambda > 1) { rx *= Math.sqrt(lambda); ry *= Math.sqrt(lambda); }
  const num = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p;
  const den = rx * rx * y1p * y1p + ry * ry * x1p * x1p;
  const k = (large === sweep ? -1 : 1) * Math.sqrt(Math.max(0, num / den));
  const cxp = (k * rx * y1p) / ry, cyp = (-k * ry * x1p) / rx;
  const cx = cos * cxp - sin * cyp + (x1 + x2) / 2;
  const cy = sin * cxp + cos * cyp + (y1 + y2) / 2;
  const angle = (ux, uy, vx, vy) =>
    Math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);
  const t1 = angle(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry);
  let dt = angle((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry);
  if (!sweep && dt > 0) dt -= 2 * Math.PI;
  if (sweep && dt < 0) dt += 2 * Math.PI;
  const pts = [];
  for (let n = 1; n <= 24; n++) {
    const t = t1 + (dt * n) / 24;
    pts.push([
      cx + rx * Math.cos(t) * cos - ry * Math.sin(t) * sin,
      cy + rx * Math.cos(t) * sin + ry * Math.sin(t) * cos,
    ]);
  }
  return pts;
}

// Reads a command's numbers. In an arc, the two flags are single digits
// and may run into the next number ("0 013 3" is flags 0, 1 then 3 3).
// Returns null when anything in the text is not a number: a browser stops
// drawing at that point, so the icon would be incomplete.
function parseNumbers(text, isArc) {
  const firstNumber = /\s*([-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)/y;
  const nextNumber = /\s*,?\s*([-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)/y;
  const firstFlag = /\s*([01])/y;
  const nextFlag = /\s*,?\s*([01])/y;
  const nums = [];
  let at = 0;
  for (;;) {
    const isFlag = isArc && (nums.length % 7 === 3 || nums.length % 7 === 4);
    const re = nums.length === 0 ? (isFlag ? firstFlag : firstNumber) : isFlag ? nextFlag : nextNumber;
    re.lastIndex = at;
    const m = re.exec(text);
    if (!m) break;
    nums.push(parseFloat(m[1]));
    at = re.lastIndex;
  }
  if (text.slice(at).trim() !== "") return null;
  return nums;
}

const ARITY = { m: 2, l: 2, h: 1, v: 1, c: 6, s: 4, q: 4, t: 2, a: 7 };

const onGrid = (n, step) => Math.abs(n / step - Math.round(n / step)) < 1e-6;

// Walks path data, tracking the cursor so relative commands validate as
// absolute points. Checks three things:
//   - every endpoint stays inside the 24px grid (safe zone is a warning);
//   - a straight horizontal or vertical segment has its fixed coordinate on
//     the 0.5px grid, so its edges land on whole or half pixels at 24px;
//   - the drawn curve (flattened, control points excluded) is added to
//     `box`, the icon's stroke-centerline bounding box.
function checkPath(name, d, box, shape = { lines: [], arcs: [] }, step = 0.5) {
  let cx = 0, cy = 0, sx = 0, sy = 0;
  let px = 0, py = 0; // last control point, for S and T
  let family = ""; // "c" or "q" when the previous segment was that curve
  const grow = (x, y) => {
    box.minX = Math.min(box.minX, x); box.maxX = Math.max(box.maxX, x);
    box.minY = Math.min(box.minY, y); box.maxY = Math.max(box.maxY, y);
    if (shape.lines.length === 0) shape.lines.push([]);
    shape.lines[shape.lines.length - 1].push([x, y]);
  };
  const visit = (x, y) => {
    if (x < 0 || x > 24 || y < 0 || y > 24) {
      errors.push(`${name}: point (${x}, ${y}) leaves the 24px grid`);
    } else if (x < 1 || x > 23 || y < 1 || y > 23) {
      warnings++;
      if (VERBOSE) console.warn(`  warn ${name}: point (${x}, ${y}) inside the 1px safe zone`);
    }
  };
  const line = (x, y) => {
    const r = (n) => Math.round(n * 1000) / 1000;
    if (Math.abs(x - cx) < 1e-6 && Math.abs(y - cy) > 0.05 && !onGrid(x, step)) {
      errors.push(`${name}: vertical segment at x=${r(x)} is off the ${step}px grid`);
    }
    if (Math.abs(y - cy) < 1e-6 && Math.abs(x - cx) > 0.05 && !onGrid(y, step)) {
      errors.push(`${name}: horizontal segment at y=${r(y)} is off the ${step}px grid`);
    }
    cx = x; cy = y; px = x; py = y; family = ""; visit(x, y); grow(x, y);
  };
  const checkBounds = (x, y) => {
    if (x < -1e-6 || x > 24 + 1e-6 || y < -1e-6 || y > 24 + 1e-6) {
      errors.push(`${name}: curve point (${x.toFixed(2)}, ${y.toFixed(2)}) leaves the 24px grid`);
    }
  };
  const bezier = (p) => {
    // p: [[x,y] ...] control polygon starting at the cursor
    for (let n = 1; n <= 24; n++) {
      let pts = p;
      const t = n / 24;
      while (pts.length > 1) {
        pts = pts.slice(1).map((q, j) => [
          pts[j][0] + (q[0] - pts[j][0]) * t,
          pts[j][1] + (q[1] - pts[j][1]) * t,
        ]);
      }
      checkBounds(pts[0][0], pts[0][1]);
      grow(pts[0][0], pts[0][1]);
    }
    const end = p[p.length - 1], ctl = p[p.length - 2];
    cx = end[0]; cy = end[1]; px = ctl[0]; py = ctl[1]; visit(cx, cy);
    family = p.length === 4 ? "c" : "q";
  };
  // S and T mirror the previous control point only after a curve of their
  // own family; otherwise the control point is the current point.
  const mirror = (f) => (family === f ? [2 * cx - px, 2 * cy - py] : [cx, cy]);
  const unknown = d.match(/[^MmLlHhVvCcSsQqTtAaZzeE\d\s.,+-]/);
  if (unknown) errors.push(`${name}: unvalidated path command '${unknown[0]}'`);
  if (!/^\s*[Mm]/.test(d)) errors.push(`${name}: path data must start with a move`);
  for (const [, cmd, args] of d.matchAll(/([MmLlHhVvCcSsQqTtAaZz])([^MmLlHhVvCcSsQqTtAaZz]*)/g)) {
    if (cmd.toLowerCase() === "z") {
      // Closing draws a straight line back to the subpath start.
      if (cx !== sx || cy !== sy) line(sx, sy);
      px = cx; py = cy; family = "";
      if (args.trim() !== "") errors.push(`${name}: unexpected '${args.trim()}' after ${cmd}`);
      continue;
    }
    const rel = cmd === cmd.toLowerCase();
    const c = cmd.toLowerCase();
    const nums = parseNumbers(args, c === "a");
    if (nums === null || nums.length === 0 || nums.length % ARITY[c] !== 0) {
      errors.push(`${name}: malformed or incomplete arguments in '${cmd}${args.trim()}'`);
      continue;
    }
    const X = (n) => (rel ? cx + n : n), Y = (n) => (rel ? cy + n : n);
    if (c === "m") {
      for (let j = 0; j + 1 < nums.length; j += 2) {
        const x = X(nums[j]), y = Y(nums[j + 1]);
        if (j === 0) { cx = x; cy = y; sx = x; sy = y; px = x; py = y; family = ""; shape.lines.push([]); visit(x, y); grow(x, y); }
        else line(x, y);
      }
    } else if (c === "l") {
      for (let j = 0; j + 1 < nums.length; j += 2) line(X(nums[j]), Y(nums[j + 1]));
    } else if (c === "h") {
      for (const n of nums) line(X(n), cy);
    } else if (c === "v") {
      for (const n of nums) line(cx, Y(n));
    } else if (c === "a") {
      for (let j = 0; j + 6 < nums.length; j += 7) {
        const x = X(nums[j + 5]), y = Y(nums[j + 6]);
        // A zero radius draws a straight line (SVG 1.1 F.6.2).
        if (nums[j] === 0 || nums[j + 1] === 0) { line(x, y); continue; }
        shape.arcs.push({ rx: Math.abs(nums[j]), ry: Math.abs(nums[j + 1]), large: nums[j + 3], dx: Math.abs(x - cx), dy: Math.abs(y - cy) });
        for (const [ax, ay] of arcPoints(cx, cy, nums[j], nums[j + 1], nums[j + 2], nums[j + 3], nums[j + 4], x, y)) {
          checkBounds(ax, ay);
          grow(ax, ay);
        }
        cx = x; cy = y; px = x; py = y; family = ""; visit(x, y); grow(x, y);
      }
    } else if (c === "c") {
      for (let j = 0; j + 5 < nums.length; j += 6) {
        bezier([[cx, cy], [X(nums[j]), Y(nums[j + 1])], [X(nums[j + 2]), Y(nums[j + 3])], [X(nums[j + 4]), Y(nums[j + 5])]]);
      }
    } else if (c === "s") {
      for (let j = 0; j + 3 < nums.length; j += 4) {
        bezier([[cx, cy], mirror("c"), [X(nums[j]), Y(nums[j + 1])], [X(nums[j + 2]), Y(nums[j + 3])]]);
      }
    } else if (c === "q") {
      for (let j = 0; j + 3 < nums.length; j += 4) {
        bezier([[cx, cy], [X(nums[j]), Y(nums[j + 1])], [X(nums[j + 2]), Y(nums[j + 3])]]);
      }
    } else if (c === "t") {
      for (let j = 0; j + 1 < nums.length; j += 2) {
        bezier([[cx, cy], mirror("q"), [X(nums[j]), Y(nums[j + 1])]]);
      }
    }
  }
}

// Optical size gate. Measured on the stroke centerline (the ink is 2px
// larger): the longest side of an icon's bounding box must be 16–18px, and
// the box must be centered within 1.5px. Simple marks that are drawn small
// on purpose are listed in COMPACT and only need a longest side of 12px.
const SIZE_MIN = 16, SIZE_MAX = 18, COMPACT_MIN = 12, CENTER_TOLERANCE = 1.5;
const COMPACT = new Set([
  "check", "minus", "plus", "x", "more-horizontal", "more-vertical",
  "grip-vertical", "chevron-down", "chevron-left", "chevron-right",
  "chevron-up", "chevrons-up-down", "chevrons-left", "chevrons-right",
  "arrow-up-right",
]);

function checkOpticalSize(label, name, box) {
  const w = box.maxX - box.minX, h = box.maxY - box.minY;
  const dx = (box.minX + box.maxX) / 2 - 12, dy = (box.minY + box.maxY) / 2 - 12;
  const f = (n) => n.toFixed(1);
  if (STATS) console.log(`  ${label.padEnd(34)} ${f(w).padStart(5)} x ${f(h).padStart(5)}  offset ${f(dx)}, ${f(dy)}`);
  const longest = Math.max(w, h);
  const min = COMPACT.has(name) ? COMPACT_MIN : SIZE_MIN;
  if (longest < min - 0.05 || longest > SIZE_MAX + 0.05) {
    errors.push(`${label}: longest side is ${f(longest)}px, expected ${min}–${SIZE_MAX}px`);
  }
  if (Math.abs(dx) > CENTER_TOLERANCE + 0.05 || Math.abs(dy) > CENTER_TOLERANCE + 0.05) {
    errors.push(`${label}: drawn ${f(dx)}, ${f(dy)}px off center, limit is ${CENTER_TOLERANCE}px`);
  }
}

const KEBAB = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const fnName = (kebab) => kebab.replace(/-/g, "_");

// ——— motion ————————————————————————————————————————————————————————————
// One motion per icon, declared on the root as data-motion. The moving
// paths carry data-part="move", with an optional data-pivot="x y" (the
// point they turn or scale around, default 12 12) and, for nudge, a
// data-vector="dx dy". Amplitudes come from icon-motion.css so the CSS
// and this check cannot drift.
const MOTIONS = ["lift", "swing", "rotate", "draw", "bounce", "nudge", "pulse"];
const MOTION_CSS = readFileSync(
  fileURLToPath(new URL("../priv/static/components/icon-motion.css", import.meta.url)),
  "utf8",
).replace(/\/\*[\s\S]*?\*\//g, "");
const amplitude = (name) => {
  const m = MOTION_CSS.match(new RegExp(`--gamut-icon-${name}:\\s*(-?[\\d.]+)`));
  if (!m) { errors.push(`icon-motion.css: --gamut-icon-${name} is missing`); return 0; }
  return parseFloat(m[1]);
};
const AMPLITUDE = { lift: amplitude("lift"), bounce: amplitude("bounce"), swing: amplitude("swing"), pulse: amplitude("pulse") };
// The rotate motion eases with an overshoot; check a little past the turn.
const ROTATE_OVERSHOOT = 1.15;

const pair = (text) => {
  const raw = (text ?? "").trim();
  if (!raw) return null;
  const parts = raw.split(/[\s,]+/);
  if (parts.length !== 2 || parts.some((s) => s === "")) return null;
  const n = parts.map(Number);
  return n.every(Number.isFinite) ? n : null;
};

// Every transform a motion reaches, as functions of a point.
function motionFrames(motion, pivot, vector, turn) {
  const [px, py] = pivot;
  const rot = (deg) => ([x, y]) => {
    const a = (deg * Math.PI) / 180, c = Math.cos(a), s = Math.sin(a);
    return [px + (x - px) * c - (y - py) * s, py + (x - px) * s + (y - py) * c];
  };
  const shift = (dx, dy) => ([x, y]) => [x + dx, y + dy];
  switch (motion) {
    case "lift": return [shift(0, -AMPLITUDE.lift)];
    case "bounce": return [shift(0, -AMPLITUDE.bounce)];
    case "nudge": return [shift(vector[0], vector[1])];
    case "swing": {
      const frames = [];
      for (let n = -8; n <= 8; n++) frames.push(rot((AMPLITUDE.swing * n) / 8));
      return frames;
    }
    case "pulse": return [([x, y]) => [px + (x - px) * AMPLITUDE.pulse, py + (y - py) * AMPLITUDE.pulse]];
    case "rotate": {
      const frames = [];
      for (let n = 1; n <= 24; n++) frames.push(rot((turn * ROTATE_OVERSHOOT * n) / 24));
      return frames;
    }
    default: return [];
  }
}

function checkMotionCanvas(label, motion, parts, turn) {
  // Pulse scales the stroke itself too, widening the 1px half-stroke.
  const margin = motion === "pulse" ? AMPLITUDE.pulse : 1;
  for (const part of parts.filter((p) => p.move)) {
    for (const frame of motionFrames(motion, part.pivot, part.vector, turn)) {
      for (const point of part.shape.lines.flat()) {
        const [x, y] = frame(point);
        if (x < margin - 1e-6 || x > 24 - margin + 1e-6 || y < margin - 1e-6 || y > 24 - margin + 1e-6) {
          errors.push(`${label}: the ${motion} motion leaves the canvas at (${x.toFixed(1)}, ${y.toFixed(1)})`);
          return;
        }
      }
    }
  }
}

// ——— the soft style ——————————————————————————————————————————————————————
// Keylines on the stroke centerline (the ink is 2px larger): [width, height].
const KEYLINES = { circle: [18, 18], square: [16, 16], landscape: [18, 14], portrait: [14, 18] };
const KEYLINE_TOLERANCE = 0.5, SPACING = 3.5, TOUCH = 0.1;

function checkKeyline(label, keyline, box) {
  const w = box.maxX - box.minX, h = box.maxY - box.minY, f = (n) => n.toFixed(1);
  const dx = (box.minX + box.maxX) / 2 - 12, dy = (box.minY + box.maxY) / 2 - 12;
  if (STATS) console.log(`  ${label.padEnd(34)} ${f(w).padStart(5)} x ${f(h).padStart(5)}  offset ${f(dx)}, ${f(dy)}  ${keyline}`);
  const off = (a, b) => Math.abs(a - b) > KEYLINE_TOLERANCE + 1e-6;
  if (keyline in KEYLINES) {
    const [kw, kh] = KEYLINES[keyline];
    if (off(w, kw) || off(h, kh)) errors.push(`${label}: drawn ${f(w)}×${f(h)}px, the ${keyline} keyline is ${kw}×${kh}px`);
  } else if (keyline === "live") {
    if (off(Math.max(w, h), 18)) errors.push(`${label}: longest side is ${f(Math.max(w, h))}px, the live keyline is 18px`);
  } else if (keyline === "mark") {
    const longest = Math.max(w, h);
    if (longest < 12 - 1e-6 || longest > 16 + 1e-6) errors.push(`${label}: longest side is ${f(longest)}px, a mark is 12–16px`);
  } else {
    errors.push(`${label}: root data-keyline must be circle, square, landscape, portrait, live or mark`);
  }
  if (Math.abs(dx) > CENTER_TOLERANCE + 0.05 || Math.abs(dy) > CENTER_TOLERANCE + 0.05) {
    errors.push(`${label}: drawn ${f(dx)}, ${f(dy)}px off center, limit is ${CENTER_TOLERANCE}px`);
  }
}

// A quarter-turn corner (an arc whose end is one radius across and one
// radius down) must be 4px on an element 8px or larger, 2px below that.
function checkCorners(label, part) {
  const b = part.box;
  const big = b.maxX - b.minX + 2 >= 8 && b.maxY - b.minY + 2 >= 8;
  const min = big ? 4 : 2;
  for (const arc of part.shape.arcs) {
    const quarter = arc.large === 0 && Math.abs(arc.rx - arc.ry) < 1e-6 && Math.abs(arc.dx - arc.rx) < 1e-6 && Math.abs(arc.dy - arc.rx) < 1e-6;
    if (quarter && arc.rx < min - 1e-6) {
      errors.push(`${label}: a ${arc.rx}px corner on ${big ? "an element 8px or larger" : "a small element"}, the minimum is ${min}px`);
      return;
    }
  }
}

function segmentDistance(a, b, c, d) {
  const sub = (p, q) => [p[0] - q[0], p[1] - q[1]], dot = (p, q) => p[0] * q[0] + p[1] * q[1];
  const pointToSegment = (p, q, r) => {
    const qr = sub(r, q), len = dot(qr, qr);
    const t = len === 0 ? 0 : Math.max(0, Math.min(1, dot(sub(p, q), qr) / len));
    return Math.hypot(p[0] - (q[0] + qr[0] * t), p[1] - (q[1] + qr[1] * t));
  };
  const cross = (p, q) => p[0] * q[1] - p[1] * q[0];
  const side = (p, q, r) => Math.sign(cross(sub(q, p), sub(r, p)));
  if (side(a, b, c) !== side(a, b, d) && side(c, d, a) !== side(c, d, b)) return 0;
  return Math.min(pointToSegment(a, c, d), pointToSegment(b, c, d), pointToSegment(c, a, b), pointToSegment(d, a, b));
}

// Separate parts touch or are at least 1.5px apart (3.5px between
// centerlines at stroke 2): no near-touches.
function checkSpacing(label, parts) {
  const segments = (part) => part.shape.lines.flatMap((line) => line.slice(1).map((p, i) => [line[i], p]));
  for (let i = 0; i < parts.length; i++) {
    for (let j = i + 1; j < parts.length; j++) {
      let min = Infinity;
      for (const [a, b] of segments(parts[i])) for (const [c, d] of segments(parts[j])) min = Math.min(min, segmentDistance(a, b, c, d));
      if (min > TOUCH && min < SPACING - 0.02) {
        errors.push(`${label}: paths ${i + 1} and ${j + 1} are ${(min - 2).toFixed(1)}px apart; parts touch or keep 1.5px`);
      }
    }
  }
}

const ALLOWED_ROOT = {
  stroke: new Set([...Object.keys(ROOT_ATTRS), "xmlns", "data-motion", "data-turn"]),
  soft: new Set([...Object.keys(ROOT_ATTRS), "xmlns", "data-motion", "data-turn", "data-keyline"]),
};
const PATH_ATTRS = { stroke: ["d", "data-part", "data-pivot", "data-vector", "data-tone"], soft: ["d", "data-part", "data-pivot", "data-vector", "data-tone", "data-role"] };

const STYLES = [
  { style: "stroke", src: SRC, out: OUT, module: "gamut/ui/icons", from: "icons/src", grammar: "24px grid, 2px round stroke, currentColor" },
  {
    style: "soft",
    src: fileURLToPath(new URL("../icons/soft", import.meta.url)),
    out: join(OUT, "soft/"),
    module: "gamut/ui/icons/soft",
    from: "icons/soft",
    grammar: "soft style: keylines, 4px corners, whole-pixel strokes",
  },
];

let iconCount = 0;
const outputs = [];
const staleFiles = [];
for (const { style, src, out, module: modulePath, from, grammar } of STYLES) {
  const soft = style === "soft";
  const categories = existsSync(src)
    ? readdirSync(src, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name).sort()
    : [];
  const activeCategories = [];
  const catalog = [];
  let styleCount = 0;
  for (const category of categories) {
    const fns = [];
    const files = readdirSync(join(src, category)).filter((f) => f.endsWith(".svg")).sort();
    if (files.length === 0) continue;
    activeCategories.push(category);

    for (const file of files) {
      const name = file.replace(/\.svg$/, "");
      const label = `${soft ? "soft/" : ""}${category}/${name}`;
      if (!KEBAB.test(name)) errors.push(`${label}: name is not kebab-case`);
      // The soft style is the same set: a soft icon must exist in the stroke set.
      if (soft && !existsSync(join(SRC, category, file))) errors.push(`${label}: no stroke icon of that name in ${category}`);
      const source = readFileSync(join(src, category, file), "utf8");

      const root = source.match(/<svg([^>]*)>/);
      if (!root) { errors.push(`${label}: no <svg> root`); continue; }
      const rootAttrs = parseAttrs(root[1]);
      for (const [k, v] of Object.entries(ROOT_ATTRS)) {
        if (rootAttrs[k] !== v) errors.push(`${label}: root ${k} must be "${v}"`);
      }
      const extraRoot = Object.keys(rootAttrs).filter((k) => !ALLOWED_ROOT[style].has(k));
      if (extraRoot.length > 0) errors.push(`${label}: unexpected root attribute(s): ${extraRoot.join(", ")}`);
      const leftover = source
        .replace(/<!--[\s\S]*?-->/g, "")
        .replace(/<svg[^>]*>/, "")
        .replace(/<\/svg>/, "")
        .replace(/<path[^>]*?\/?>/g, "")
        .trim();
      if (leftover !== "") errors.push(`${label}: only <path> elements are allowed inside <svg>`);

      if ("data-motion" in rootAttrs && rootAttrs["data-motion"] === "") {
        errors.push(`${label}: data-motion must not be empty`);
      }
      if ("data-turn" in rootAttrs && rootAttrs["data-turn"] === "") {
        errors.push(`${label}: data-turn must not be empty`);
      }
      const motion = rootAttrs["data-motion"] ?? "";
      if (motion && !MOTIONS.includes(motion)) errors.push(`${label}: unknown data-motion "${motion}"`);
      const turn = rootAttrs["data-turn"] ? Number(rootAttrs["data-turn"]) : 0;
      if (motion === "rotate" && !(turn > 0 && turn <= 360)) errors.push(`${label}: rotate needs data-turn, the symmetry period in degrees`);
      if (motion !== "rotate" && "data-turn" in rootAttrs) errors.push(`${label}: data-turn only applies to the rotate motion`);

      const descMatch = source.match(/<!--\s*desc:\s*(.+?)\s*-->/);
      const desc = descMatch ? descMatch[1] : name;

      const parts = [];
      const box = { minX: Infinity, maxX: -Infinity, minY: Infinity, maxY: -Infinity };
      for (const m of source.matchAll(/<path([^>]*?)\/?>/g)) {
        const attrs = parseAttrs(m[1]);
        const extra = Object.keys(attrs).filter((k) => !PATH_ATTRS[style].includes(k));
        if (!attrs.d || extra.length > 0) {
          errors.push(`${label}: <path> takes ${PATH_ATTRS[style].join(", ")}${extra.length ? `; found ${extra.join(", ")}` : ""}`);
          continue;
        }
        const part = {
          d: attrs.d,
          move: attrs["data-part"] === "move",
          pivot: pair(attrs["data-pivot"]) ?? [12, 12],
          vector: pair(attrs["data-vector"]) ?? [0, 0],
          light: attrs["data-tone"] === "light",
          role: attrs["data-role"] ?? "",
          shape: { lines: [], arcs: [] },
          box: { minX: Infinity, maxX: -Infinity, minY: Infinity, maxY: -Infinity },
        };
        if ("data-part" in attrs && !part.move) errors.push(`${label}: data-part must be "move"`);
        if ("data-tone" in attrs && !part.light) errors.push(`${label}: data-tone must be "light"`);
        if ("data-pivot" in attrs && !pair(attrs["data-pivot"])) errors.push(`${label}: data-pivot must be "x y"`);
        if ("data-vector" in attrs && !pair(attrs["data-vector"])) errors.push(`${label}: data-vector must be "dx dy"`);
        if (("data-pivot" in attrs || "data-vector" in attrs) && !part.move) errors.push(`${label}: data-pivot and data-vector need data-part="move"`);
        if ("data-vector" in attrs && motion !== "nudge") errors.push(`${label}: data-vector only applies to the nudge motion`);
        if (part.move && motion === "nudge" && !("data-vector" in attrs)) errors.push(`${label}: a nudge part needs data-vector`);
        if (soft && !["primary", "secondary", "detail"].includes(part.role)) errors.push(`${label}: <path> needs data-role primary, secondary or detail`);
        checkPath(label, attrs.d, part.box, part.shape, soft ? 1 : 0.5);
        for (const k of ["minX", "minY"]) box[k] = Math.min(box[k], part.box[k]);
        for (const k of ["maxX", "maxY"]) box[k] = Math.max(box[k], part.box[k]);
        parts.push(part);
      }
      if (parts.length === 0) { errors.push(`${label}: no path data`); continue; }
      if (!Number.isFinite(box.minX)) { errors.push(`${label}: path produced no geometry`); continue; }

      if (soft) {
        checkKeyline(label, rootAttrs["data-keyline"] ?? "", box);
        for (const part of parts) checkCorners(label, part);
        checkSpacing(label, parts);
        if (!parts.some((p) => p.role === "primary")) errors.push(`${label}: no primary part`);
        if (parts.filter((p) => p.role === "detail").length > 3) errors.push(`${label}: more than three detail paths`);
      } else {
        checkOpticalSize(label, name, box);
      }
      if (motion && !parts.some((p) => p.move)) errors.push(`${label}: data-motion="${motion}" but no path has data-part="move"`);
      if (!motion && parts.some((p) => p.move)) errors.push(`${label}: data-part="move" without a root data-motion`);
      if (motion) checkMotionCanvas(label, motion, parts, turn);

      iconCount++;
      styleCount++;
      catalog.push([category, name, fnName(name)]);
      const glyph = (p) => {
        const a = [];
        if (p.move) {
          a.push("icon.moving()");
          if (p.pivot[0] !== 12 || p.pivot[1] !== 12) a.push(`icon.pivot("${p.pivot[0]}px ${p.pivot[1]}px")`);
          if (motion === "nudge") a.push(`icon.vector("${p.vector[0]}", "${p.vector[1]}")`);
          if (motion === "draw") a.push("icon.drawn()");
        }
        if (p.light) a.push("icon.light()");
        return a.length === 0 ? `icon.glyph("${p.d}")` : `icon.part("${p.d}", [${a.join(", ")}])`;
      };
      const glyphs = `[\n${parts.map((p) => `      ${glyph(p)},`).join("\n")}\n    ]`;
      const call = motion
        ? `  icon.motion(\n    "${motion}",\n    "${turn || ""}",\n    attrs,\n    ${glyphs},\n  )`
        : parts.length === 1
          ? `  icon.icon(attrs, [${glyph(parts[0])}])`
          : `  icon.icon(\n    attrs,\n    ${glyphs},\n  )`;
      const motionDoc = motion ? `\n///\n/// Motion: \`${motion}\`. Opt in with \`icon.animated()\`.` : "";
      fns.push(
        `/// \`${name}\` — ${desc}${motionDoc}\npub fn ${fnName(name)}(attrs: List(Attribute(msg))) -> Element(msg) {\n${call}\n}\n`,
      );
      for (const alias of ALIASES[name] ?? []) {
        if (!KEBAB.test(alias)) errors.push(`${label}: alias '${alias}' is not kebab-case`);
        iconCount++;
        fns.push(
          `/// Alias of \`${name}\`.\npub fn ${fnName(alias)}(attrs: List(Attribute(msg))) -> Element(msg) {\n  ${fnName(name)}(attrs)\n}\n`,
        );
      }
    }

    outputs.push([
      join(out, `${category}.gleam`),
      `//// Generated by tools/gen-icons.mjs from ${from}/${category} — do not edit by hand.
//// gamut icon grammar: ${grammar} (see DESIGN.md).

import gamut/ui/icons/icon
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

${fns.join("\n")}`,
    ]);
    console.log(`${soft ? "soft/" : ""}${category}: ${files.length} icons ${CHECK_ONLY ? "validated" : `→ ${category}.gleam`}`);
  }

  if (existsSync(out)) {
    const keep = new Set([...activeCategories, "catalog", ...(soft ? [] : ["icon"])]);
    for (const f of readdirSync(out)) {
      if (!f.endsWith(".gleam")) continue;
      const mod = f.replace(/\.gleam$/, "");
      if (!keep.has(mod)) {
        const full = join(out, f);
        if (CHECK_ONLY) errors.push(`stale icon module ${soft ? "soft/" : ""}${f}: delete it`);
        else staleFiles.push(full);
      }
    }
  }

  if (activeCategories.length > 0) {
    const imports = activeCategories.map((c) => `import ${modulePath}/${c}`).join("\n");
    const entries = catalog.map(([cat, name, fn]) => `    Icon("${name}", ${cat}.${fn}),`).join("\n");
    outputs.push([
      join(out, "catalog.gleam"),
      `//// Icon catalog — every generated ${soft ? "soft-style " : ""}icon in one list.
//// For docs, showcase apps, and tooling. Importing it pulls every icon
//// into your bundle: do not use it in production code.

${imports}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

/// A named icon render function.
pub type Icon(msg) {
  Icon(name: String, render: fn(List(Attribute(msg))) -> Element(msg))
}

/// All generated ${soft ? "soft-style " : ""}icons, sorted by category then name.
pub fn all() -> List(Icon(msg)) {
  [
${entries}
  ]
}
`,
    ]);
  }
  console.log(`${style}: ${styleCount} masters`);
}

if (errors.length > 0) {
  console.error(`\n${errors.length} grammar error(s):`);
  for (const e of errors) console.error(`  ✗ ${e}`);
  process.exit(1);
}

if (!CHECK_ONLY) {
  mkdirSync(join(OUT, "soft"), { recursive: true });
  for (const path of staleFiles) unlinkSync(path);
  for (const [path, text] of outputs) writeFileSync(path, text);
  // Emit gleam-formatted output so `gleam format --check` and the CI sync
  // check agree.
  execFileSync("gleam", ["format", OUT], { stdio: "inherit" });
}
console.log(`\n${iconCount} icons ${CHECK_ONLY ? "validated" : "→ functions generated"} (${warnings} safe-zone warnings).`);
