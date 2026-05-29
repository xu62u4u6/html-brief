---
name: html-brief
version: "0.3.0"
description: "Turn data, concepts, or experiment records into a single self-contained INTERACTIVE HTML page — tables (search / sort / Google-Sheets column filters / column drag), Vue SVG flowcharts, experiment-record blocks, classification diagnostics (ROC / PR / confusion matrix), and range sliders. Single file, pinned CDNs (List.js + Vue 3), built-in MOOD palette, optional impeccable styling. Use when the user wants an interactive report/dashboard/diagram from data — not just static prose."
argument-hint: 'html-brief <file-path|url> [--impeccable] [--no-open]   (or paste content)'
user-invocable: true
allowed-tools: Bash, Read, Write, WebFetch, Skill
license: MIT
---

# /html-brief

You turn **data, concepts, or experiment records** into ONE self-contained **interactive** HTML file: sortable/searchable/filterable tables, Vue flowcharts, experiment blocks, ROC / PR diagnostics, confusion matrices, range sliders.

This skill is a **recipe + a kit of pre-built blocks**, not a parser binary. You (Claude) read the block(s) you need from `templates/blocks/`, fill them with the user's data, and assemble one file. **Read `references/PATTERNS.md` before writing any code** — it encodes the bugs already solved and the anti-patterns to avoid.

## Core principles (non-negotiable)

- **One HTML file out.** No separate CSS/JS/image files.
- **Pinned CDNs only** for libraries (List.js `2.3.1`, Vue `3.5.13` global). No `npm install`. Output needs network to load CDNs — say so in the reply.
- **Unify tokens, vary components.** Every block shares ONE `:root` token set so table + flowchart look like one product (PATTERNS #17).
- **Never ship generic AI slop.** No Inter/Roboto/system default display fonts, no purple-on-white, no zebra tables, no third-party data-grids that fight theming (PATTERNS #18).
- **Hard rules (PATTERNS H1–H4) override everything — including the example markup in template blocks:** (H1) no emoji — draw inline `<svg>` glyphs instead; (H2) no gradients of any kind; (H3) no Claude/AI palette (purple→blue, cyan-on-dark, neon); (H4) no side-stripe accents (`border-left/right` >1px OR `box-shadow:inset` substitute) on cards/callouts/win-rows.
- **Progressive disclosure.** Read only the block(s) the data needs; don't inline blocks you won't use.
- **Escape all user data before `innerHTML`.** Template blocks include example data for readability; generated reports must escape labels, cell values, timeline text, URLs, and attributes.

## Step 1 — Resolve input

| `<argument>` | Action |
|---|---|
| `^https?://` | `WebFetch` the URL for raw content |
| existing file path (`.csv`, `.json`, `.md`, …) | `Read` it |
| inline text | use as-is |
| empty | ask the user to paste, then wait |

Then set:
- `OUT_DIR = ${HTML_BRIEF_DIR:-$HOME/Documents/html-brief}` and `mkdir -p`
- `SLUG` = kebab-case of the first heading/title (≤50 chars)
- `OUT_PATH = $OUT_DIR/$SLUG.html`

## Step 2 — Detect shape & choose blocks

| Data signal | Block | File |
|---|---|---|
| tabular / array-of-objects / CSV | interactive **table** | `templates/blocks/table.html` |
| graph / pipeline / steps / "A → B" / architecture | **flowchart** (Vue) | `templates/blocks/flowchart.html` |
| metrics, confusion matrix, run logs | **experiment** blocks | `templates/blocks/experiment.html` |
| binary predictions / `y_true` + score / ROC / PR / threshold analysis | **classification diagnostics** | `templates/blocks/classification-diagnostics.html` |
| any numeric range control | **range slider** | `templates/blocks/range-slider.html` |

State out loud which blocks you chose and why. Most reports use 1–2 blocks; don't force all of them.

## Step 3 — Plan per-column table filters (decompose the filter)

For a table, classify EACH column → pick its filter mixin (this is the "Google Sheets filter hidden in the column header" the user wants):

| Column kind | Filter mixin | UI |
|---|---|---|
| categorical (≤ ~15 distinct values) | checkbox-list | header ▾ → checkboxes + "all" |
| numeric / continuous | range slider | header ▾ → dual-thumb min/max |
| free text | substring | header ▾ → text input |

All filters compose with **AND** via a shared registry — see `templates/blocks/filter-column.html` (PATTERNS #2: filter ⟂ sort ⟂ drag, all key off classes/values, never column index).

## Step 4 — Pick a MOOD (palette)

Scan the topic, pick ONE mood word, derive the palette. Put `Mood · {mood}` in the eyebrow line so the page reads as tuned, not templated.

| Topic signal | Mood | Ground | Ink | Accent |
|---|---|---|---|---|
| AI / dev / ML / agents | **editorial** | `#FFFFFF` | `#15161B` | `#0029FF` cobalt |
| science / research / data / medical | **alpine** | `#F8FAFC` | `#0B1220` | `#0F4C5C` evergreen |
| experiment records / lab / metrics | **lab** | `#F3EFE6` plaster | `#1A1714` | `#D6361F` vermilion |
| finance / markets | **bookish** | `#F5F0E6` | `#1A1A2E` | `#7B5D2E` umber |
| product / consumer | **highlighter** | `#FFFFFF` | `#15161B` | `#FFEA00` |
| nightlife / media | **nocturnal** | `#15161B` | `#ECECEC` | `#FF1493` |
| nothing fits | **editorial** (fall back) | `#FFFFFF` | `#15161B` | `#0029FF` |

Derive `--mute`, `--hair`, `--panel` from ground+ink (mute ≈ 45% ink, hair ≈ 12% ink, panel ≈ ground±4%). Pick a **distinctive** display font per mood (Fraunces, Archivo Black, Newsreader, Instrument Serif…) + a refined body + JetBrains Mono for numerics — never Inter/Roboto as the display face.

## Step 5 — Optional styling upgrade (impeccable / frontend-design)

ONLY if the user passes `--impeccable` or explicitly asks to "make it beautiful / wow / distinctive":
- Invoke the `impeccable` (craft) or `frontend-design` Skill to get a bold palette + type direction.
- Map its output into the `:root` token vars; keep the block structure intact.
- Otherwise **skip** — the built-in MOOD path is the default and needs no design interview.

## Step 6 — Assemble the single file

1. `<head>`: meta, Google Fonts for the mood, pinned CDNs for chosen blocks only:
   - table → `<script src="https://cdnjs.cloudflare.com/ajax/libs/list.js/2.3.1/list.min.js"></script>`
   - flowchart → `<script src="https://unpkg.com/vue@3.5.13/dist/vue.global.prod.js"></script>`
2. ONE `:root { … }` token block (mood palette). All block CSS references these vars.
3. Inline each chosen block's markup + CSS + JS, fed with the user's data.
4. **Apply `references/PATTERNS.md`** — especially: SVG sizing (#11), Vue-SVG-in-component-string-template (#12), numeric header alignment (#3), filter/sort/drag orthogonality (#2).
5. For table filters, preserve active UI state when reopening the popover, and handle constant numeric columns without `NaN%` widths.
6. Linkify every `https?://…` after escaping text; never emit a bare URL. Use `rel="noopener noreferrer"` and open external links in a new tab only when appropriate.

### Classification diagnostics

If the input contains per-case binary predictions (`y_true`, `y_score` / `y_prob` / probability column), prefer `templates/blocks/classification-diagnostics.html` over a static confusion matrix. It computes:
- ROC curve + AUROC
- Precision-recall curve + AUPRC
- Threshold-controlled confusion matrix
- ACC, balanced ACC, F1, per-class recall and precision

If only aggregate confusion values are available, use `templates/blocks/experiment.html` instead.

## Step 7 — Save + open

Write via the Write tool (not `echo`). Then, unless `--no-open` appears:
```bash
open "$OUT_PATH" 2>/dev/null || xdg-open "$OUT_PATH" 2>/dev/null || echo "Wrote: $OUT_PATH"
```
Skip the open if `--no-open` appears in the argument.

## Step 8 — Reply (< 150 words)

```
Rendered → <OUT_PATH>
Mood: <mood>   Blocks: <table, flowchart, …>
Interactive: <search · sort · column-filter(categorical+range) · drag · …>
Rows: <n>   Links: <count>   (needs network for CDNs)
```

## Secret hygiene

If the content matches API-key shapes (`sk_…`, `xai-…`, `gho_…`, `AKIA…`, `AIza…`, `-----BEGIN … PRIVATE KEY-----`) or looks like a `.env`, refuse and warn — the user may be pasting secrets unintentionally.
