# PATTERNS — read before writing any block code

Hard-won fixes and anti-patterns. Each is a rule the assembled HTML must obey.

## Tables (List.js)

1. **List.js indexes your existing DOM via class hooks** (`valueNames`), it does NOT generate its own grid. This is why it stays clean. Prefer a hand-rolled semantic `<table>` + List.js over Tabulator/AG-Grid/DataTables — those *own* the DOM (`.tabulator-tableholder > .tabulator-table > .tabulator-row > .tabulator-cell …`) and fight every styling attempt. The redundant-wrapper bloat is exactly what makes them look like generic admin panels.

2. **Filter ⟂ Sort ⟂ Column-drag are orthogonal** because each keys off *classes/values*, never the column index. So you can add/remove any of them independently, and column-drag (which reorders cells) doesn't break sort/search (which read by class). Compose multiple column filters with **AND** via a shared `activeFilters` registry + one master `list.filter()` — never call `list.filter()` per-column (later calls clobber earlier ones).

3. **A numeric column's header alignment MUST match its cell alignment.** If cells are `text-align:right` (correct for numbers — aligns digits, eases magnitude comparison) but the `<th>` stays left, the title and the numbers sit at opposite ends and read as misaligned. Right-align both. Use `font-variant-numeric: tabular-nums` on numeric cells.

4. **A faint sparkline under a numeric value** (cell bottom, fill width = value/max) adds density without noise — beats colored pill badges (which read generic).

5. **Filter popovers must reopen with real active state.** If a categorical filter has two unchecked values, the next open must show those boxes unchecked. If a text or range filter is active, the input/readout must reflect it. Keep UI state (`filterState`) separate from predicate functions (`activeFilters`) so the predicates can stay simple and the controls can be reconstructed safely.

6. **Numeric range filters must tolerate constant columns.** When `min === max`, do not divide by zero and do not emit `NaN%` widths. Disable both thumbs, fill the full rail, and treat the column as unfiltered.

7. **Escape before `innerHTML`, then linkify.** User-provided table cells, labels, timeline text, category values, and attributes must pass through an HTML escape helper before insertion. Linkification runs on escaped text and must produce safe anchors with `rel="noopener noreferrer"`. Never interpolate raw user strings into markup.

## Classification diagnostics

8. **Prefer per-case predictions over reconstructed metrics.** If `y_true` and a probability score are available, compute confusion matrices, ROC, and PR curves directly from those rows. Only reconstruct from aggregate recall/class counts when raw predictions are unavailable.

9. **Threshold is an interaction, not a constant.** Binary reports should make the decision threshold visible and adjustable. The confusion matrix and inline metrics must update from the same threshold.

10. **Use ROC and PR together.** ROC can look strong under class imbalance; PR exposes positive-class retrieval quality. Show AUROC and AUPRC side by side when scores are available.

## SVG sizing

11. **An SVG with a `viewBox` has NO intrinsic size.** Its box size comes entirely from CSS; the drawing then scales to fit via `preserveAspectRatio` (default `xMidYMid meet`). To guarantee "the whole figure is always visible", give the svg explicit `width:100%; height:100%` to fill its container and let `meet` letterbox it. Do NOT use `height:auto` (it derives height from width and overflows) and do NOT rely on `max-height` inside flex. The flex parent needs `min-height:0` or it refuses to shrink and clips the bottom.

## Vue flowcharts

12. **The Vue in-DOM SVG foster-parenting trap (critical).** If you put raw `<line>/<path>/<rect>` inside `<svg>` in the HTML that Vue mounts (`#app`), the *browser's* HTML parser runs first and silently drops/relocates SVG children before Vue ever compiles them — custom component tags survive, raw SVG primitives vanish. Symptom: boxes render, connector lines disappear. **Fix: put ALL svg markup inside a Vue component's `template:` STRING** (compiled by Vue, which is SVG-namespace-aware). Use `vue.global.prod.js` (full build, includes compiler), not the runtime-only build.

13. **Single source of truth for edges.** Compute a `wires` computed that returns `{ d, a, b }` per edge (path string + both endpoints). Render the `<path>` *and* the endpoint dots from the SAME `a`/`b`. If you compute the line one way and draw the dots another (e.g. fixed ports), they won't meet — that's why connectors look like they sprout from a node's center instead of its border.

14. **Anchor = ray-rectangle intersection.** To make a wire touch a node's *border* facing the target (not its center): from the node center, toward `(tx,ty)`, scale by `s = min( halfW/|dx|, halfH/|dy| )` → `{ cx + dx*s, cy + dy*s }`. The smaller scale picks whichever edge you hit first; no need to branch on which side.

15. **Bezier control points go on the dominant axis.** For a wire `a→b`: if `|dx| >= |dy|` use horizontal control points (`a.x±k, a.y` / `b.x∓k, b.y`); else vertical. This makes wires leave and enter nodes *perpendicular* to the border — the hallmark of a clean schematic. For **many-to-one convergence** (several `pᵢ` into one node), the vertical-dominant case already fans them in cleanly — each wire leaves its source straight down and curves into the shared target (equivalently `M x1 y1 C x1 midY, x2 midY, x2 y2`), without knotting.

16. **Stacked-slice glyph** (e.g. an MRI volume / image stack): draw 3 rounded rects offset by `(i*5, -i*5)`, white fill + colored stroke, back-to-front. Reads instantly as "a stack of slices".

## Design system

17. **Unify tokens, vary components.** One `:root` palette + type scale shared across every block makes a table and a flowchart feel like one product. This is the single biggest lever on perceived quality.

18. **Atmosphere over flat color.** A faint `feTurbulence` grain as a fixed `body::before` overlay (opacity ≈ 0.045) gives pages the weight of a printed artifact. Flat solid backgrounds read as AI slop.

## Hard rules — NEVER violate (user-mandated)

These are absolute. They override convenience and override the example markup in template blocks (which predate these rules — do not copy their gradients/emoji/stripes verbatim).

H1. **No emoji, anywhere.** Not in headings, callouts, legends, or status markers. Where you reach for an emoji (🏆 trophy, ⚠️ warning, ✓ check, 🔬 lab), draw a small inline `<svg>` glyph instead (`currentColor` fill/stroke, sized in `em`). Emoji render inconsistently across platforms and read as AI slop.

H2. **No gradients.** No `linear-gradient` / `radial-gradient` / `conic-gradient` — not in backgrounds, not in fills, not in text. Use a single solid token color; for emphasis use a flat background tint (`color-mix(in srgb, var(--accent) 8%, var(--panel))`), weight, or size — never a gradient.

H3. **No Claude / AI palette.** Banned: purple→blue gradients, violet-on-white, cyan-on-dark, neon accents on dark. Pick a MOOD palette from SKILL.md Step 4 and tint neutrals toward its accent. Never pure `#000` / `#fff` — always tint.

H4. **No side-stripe accents (impeccable BAN 1).** No `border-left` / `border-right` wider than 1px as a colored accent on cards / list items / callouts / win-rows / alerts — **and do NOT substitute `box-shadow: inset Npx 0 0` either** (the inset trick is explicitly banned as the same tell). To mark a "best/winner" row or a hero callout, use a full 1px border, a flat background tint, or a leading mono index/glyph — not a stripe.

## Anti-patterns — REJECT on sight

- Inter / Roboto / Arial / system-ui as the **display** face → pick a characterful display font.
- Purple-gradient-on-white.
- Zebra-striped table rows (Bootstrap tell). Use hairline row borders + a hover accent instead.
- Everything-is-a-pill (rounded badges everywhere). Mix in editorial labels (small-caps mono + a tick/dot).
- Dropping in a heavyweight data-grid for "clean" — it will be the opposite.
- Bare unlinked URLs in output.
- 5-minute polling loops, dead whitespace, monotone gray UIs.

### More AI tells (from the `impeccable` skill's `<absolute_bans>` + DON'Ts)

- **Gradient text** (`background-clip:text` + gradient fill) — top-3 AI tell. Solid color only.
- **Glassmorphism everywhere** — decorative blur / glass cards / glow borders.
- **Sparklines as decoration** — tiny charts that look sophisticated but convey nothing. (PATTERNS #4's sparkline is allowed ONLY when fill = real value/max and it adds density to a numeric cell.)
- **Generic rounded-rect + drop shadow** as the default card — safe, forgettable.
- **Hero metric template** — big number / small label / supporting stats / accent. Vary the composition.
- **Identical card grids** — same-sized icon+heading+text repeated endlessly. Vary spacing for rhythm.
- **Center-everything.** Left-aligned + asymmetric reads as more designed.
- **Body text wider than ~75ch** — cap with `max-width` so the eye can track.
