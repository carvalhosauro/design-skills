# ref-library skill — design

**Date:** 2026-12-04
**Status:** approved 2026-12-04 (builder check done; calls confirmed by the user)
**Repo:** `design-skills` · branch `feat/ref-library` (based on `feat/ui-taste`, PR #1)
**Builds on:** `docs/superpowers/specs/2026-12-04-ui-taste-design.md` (Roadmap item 2),
`skills/ui-taste/references/patterns.md`

## Intent

The user wants to tell an agent "use component X as reference for Y" and have it work. Named
patterns already exist as *descriptions* in `ui-taste/references/patterns.md`. Descriptions still
leave room for interpretation, and the hard ones (pointer-intent algorithms) are exactly the ones
the user is tired of explaining. Phase 2 turns named patterns into **working reference code with a
demo**, findable by name.

Success: the user says "use the safe triangle in this menu" (in Claude Code or claude.ai) and the
agent finds the reference, reads it, and ports the behavior with the same constants into the
target project's stack and design system, without the user explaining the pattern.

## Goals

- A skill, `ref-library`, that resolves a pattern/component name to its reference and tells the
  agent how to use it (read notes → read code → adapt to the project's stack and DS, keep
  behavior constants).
- First entries (seeds): the three hover patterns plus warm tooltips, ported from the user's
  browser canvas, where they were built and tuned.
- A format every future entry follows (own patterns now, third-party re-implementations in
  phase 3).

## Non-goals

- An installable package or npm library.
- React/Tailwind versions (stack decision: plain HTML/CSS/JS; the agent ports on demand).
- The other 12 named patterns (later entries, same format).
- `collect-ref` (phase 3).
- A gallery site or visual regression tooling.

## Anti-goals

- Demos tied to one product: no product names, brand colors or copy from the source canvas
  (privacy rule from the ui-taste spec applies: anonymized, denylist-guarded).
- Code an agent can't read in one pass: no frameworks, no build, no minification, no external
  network. The pattern logic must be separable from the demo scaffolding at a glance.
- Magic numbers scattered in code: every threshold is a named constant at the top, matching the
  values in `patterns.md`.

## Constraints

- **Stack (user decision):** plain HTML + CSS + JS, one self-contained `demo.html` per entry:
  inline `<style>` and `<script>`, no CDN, opens by double-click.
- **Location (user decision):** its own skill, `skills/ref-library/`, so the lookup instructions
  travel with the code to the Claude Code plugin and the claude.ai zip.
- **Portability:** the skill may contain `.html` files only under `skills/*/components/`; still
  no `.sh/.js/.cjs/.py` files and no executable bit anywhere under `skills/`.
- **Privacy:** same `.privacy-denylist` guard; the source canvas's product name is already on it.
- **Repo conventions:** tests in `tests/*.test.sh`, Conventional Commits, README catalog row.
- Text in English; demo UI copy in English (neutral, generic content).

## Approaches

Where the library lives (user picked **1** on 2026-12-04):

| | Shape | Trade-off |
|---|---|---|
| **1 (picked)** | Own skill `skills/ref-library/` with `INDEX.md` + `components/<name>/` | Lookup instructions built in; travels in plugin and zip. Needs a portability-guard exception for `.html`. |
| 2 | Top-level `components/`, linked from `patterns.md` | Simplest, but links break in the claude.ai zip and nothing tells the agent how to use a reference. |
| 3 | Inside `ui-taste` (`examples/`) | Travels in the zip, but couples the library to ui-taste; phase-3 third-party refs aren't house rules. |

Stack (user picked **A**): plain HTML/CSS/JS (A) over React+Tailwind+Motion with a Vite gallery
(B) and framework-free TS core + vanilla demo + React wrapper (C). A matches what Claude Design
produces, needs no build, and pointer-intent logic is framework-independent; C may come later if
all target projects turn out to be React.

## Design

### Layout

```
skills/ref-library/
├── SKILL.md
├── INDEX.md
└── components/
    ├── sidebar-flyout/
    │   ├── demo.html     ← hover intent + warm switch + safe triangle, one demo
    │   └── NOTES.md
    └── warm-tooltips/
        ├── demo.html
        └── NOTES.md
```

**One demo for the three hover patterns (my call):** they are one interaction in practice (the
source implemented them together) and comparing them is the point. The demo has a toggle per
pattern (on/off) so the user can feel what each one adds, plus the `showSafeArea` debug toggle
that paints the triangle. `INDEX.md` maps each of the three names to this entry and its NOTES
section.

### SKILL.md

- **Description** triggers on: "use X as reference/ref", "like the <pattern name>", "componente
  X", "do it like X", or building something that matches an indexed pattern (hover menu, flyout,
  submenu, tooltip group). Mentions it holds working reference implementations of the user's
  named patterns.
- **Procedure:**
  1. Find the name in `INDEX.md` (names and aliases, case-insensitive). Not found → say so, list
     the closest entries, and fall back to the description in ui-taste's `patterns.md` if one
     exists.
  2. Read the entry's `NOTES.md` first (what, why, constants, pitfalls, port notes), then the
     pattern-core part of `demo.html`.
  3. Port the behavior into the target: the project's stack (React, Vue, plain…) and design
     system (tokens, components). Keep the constants and the behavior; replace the demo's
     look entirely.
  4. Keep the keyboard/touch path (click/Enter pins) and the debug toggle if the target is a
     prototype.
  5. In the hand-over, name the pattern and the reference used.
- Short "Adding an entry" section: the format below, plus "add a row to INDEX.md and, if the
  pattern is named in ui-taste's patterns.md, add the entry name to its Example column".

### INDEX.md

Table: `| Name | Aliases | What it is | Entry |`. Rows:
- hover intent — aliases: hoverintent, dwell open → `components/sidebar-flyout` (§Hover intent)
- warm switch — aliases: skip delay, fast switch → `components/sidebar-flyout` (§Warm switch) and
  `components/warm-tooltips`
- safe triangle — aliases: menu aim, safe area, pointer grace area → `components/sidebar-flyout`
  (§Safe triangle)
- warm tooltips — aliases: tooltip group, instant tooltips → `components/warm-tooltips`

### Entry format

**`demo.html`**
- Top comment: entry name, one line, origin/credit, "pattern core is in the `PATTERN CORE`
  script block".
- `<script>` order: (1) `// === CONSTANTS ===` named thresholds; (2) `// === PATTERN CORE ===`
  pure, commented logic with no DOM building, e.g. `pointerSpeed(prev, cur)`,
  `isAimingAt(prevPt, pt, rect)`, a small state machine/controller with `onEnter/onMove/onLeave`;
  (3) `// === DEMO ===` markup wiring, toggles, fake data.
- Neutral demo content (generic folders/items), the user's taste applied (ui-taste rules: grow
  from trigger, asymmetric timing, reduced motion, keyboard reach).

**`NOTES.md`** sections: What · Why (from the catalogue, anonymized) · Constants (table, values
below) · Behavior (step list) · Keyboard & touch · Pitfalls · Porting notes (e.g. React: refs
for timers, `pointermove` on the window, cleanup on unmount; the overlay technique) · Origin.

### Constants (from the source implementation, already tuned by the user)

| Constant | Value | Meaning |
|---|---|---|
| `PASS_SPEED` | 0.5 px/ms | at/above: pointer is passing, don't open |
| `DWELL_MS` | 300 | slow pointer resting this long opens the flyout |
| `WARM_DWELL_MS` | 200 | dwell when another flyout is already open (warm switch) |
| `AIM_GRACE_MS` | 500 | leaving the trigger while aiming at the open flyout |
| `LEAVE_MS` | 180 | leaving in any other direction |
| `FLYOUT_LEAVE_MS` | 300 | leaving the flyout itself |
| `SAFE_RELEASE_MS` | 220 | triangle dissolves after the pointer stops this long |
| `STOP_CLOSE_MS` | 150 | pointer stopped outside trigger and flyout → close |
| `BACKTRACK_PX` | 1.5 | a horizontal move back by more than this drops the triangle |
| `AIM_SLOP_PX` | 12 | vertical tolerance when projecting the aim line onto the flyout edge |
| `TIP_DELAY_MS` | 450 | first tooltip delay |
| `TIP_WARM_MS` | 40 | tooltip delay while warm |
| `TIP_COOL_MS` | 700 | time away from any tooltip trigger before going cold |

Safe-triangle technique to keep: an absolutely positioned, `aria-hidden` overlay covering the
rail up to the flyout's edge, shaped with `clip-path: polygon(cursor, flyoutTopNear,
flyoutBottomNear)`, above the rail (it eats hover on items underneath) and repositioned on every
`pointermove`. Warm tooltips: a `.tips-warm` class on a container swaps the CSS transition delay.

### ui-taste update

`patterns.md`: add an **Example** column — `ref-library → sidebar-flyout` for hover intent, warm
switch, safe triangle; `ref-library → warm-tooltips` for warm switch's tooltip case. Add the warm
tooltips values (450 / 40 / 700 ms) to its Warm switch section. Plain text, not a cross-skill
relative link (skills are zipped separately).

### Tests

- `tests/skills.test.sh` portability: allow `*.html` under `skills/*/components/`; everything
  else unchanged.
- New `tests/ref-library.test.sh`: every INDEX.md entry path exists; every `components/*/` has
  `demo.html` + `NOTES.md`; every demo has the three markers (`=== CONSTANTS ===`,
  `=== PATTERN CORE ===`, `=== DEMO ===`); no external resource (`src="http`, `href="http`,
  `@import url(http`, `fetch(`); each constant name in the table above appears in its demo.
- Red-path fixtures for the new test in `tests/guards.test.sh` style.

### Validation

Playwright, in-session (not committed tooling): open each demo, drive the pointer —
fast pass over a folder (no open), slow rest (opens at ~300 ms), diagonal move toward the flyout
across another folder (flyout stays, other folder doesn't open), stop over another folder
(switches after release), click (pins), keyboard Enter/arrows/Esc; tooltips: first ≈450 ms, next
≈instant, cold again after 700 ms. Record results in `docs/validation/2026-12-04-ref-library.md`.

## Calls made after the builder check (mine — user to confirm while reading)

- **Source is available and this is a port.** The source is the user's browser design canvas
  (owner-only Claude Design artifact, readable via the claude-artifacts MCP `read_file`, path
  `project/Main.dc.html`, custom `.dc.html` template + JS class). Relevant parts: tooltip CSS
  (`.tip`, `.tips-warm`), the safe-area overlay markup (`clip-path: polygon(...)`), and the
  methods under "Folder flyout: hover intent", "Warm tooltips" and "Safe triangle". Port the
  logic to vanilla JS and check behavior against it. The canvas contains a denylisted product
  name: never copy names, copy text, colors or comments verbatim into the repo; run the privacy
  test before every commit.
- **Timer mapping (from the source):** `DWELL_MS`/`WARM_DWELL_MS` gate opening and are checked
  again when they fire (still slow, still the same candidate); leaving the trigger → `AIM_GRACE_MS`
  if the projected aim line hits the flyout edge (±`AIM_SLOP_PX`), else `LEAVE_MS`; while the
  triangle exists it owns the close decision; triangle release with the pointer outside the
  trigger and flyout → `STOP_CLOSE_MS`; leaving the flyout → `FLYOUT_LEAVE_MS`. `patterns.md`'s
  single "~300 ms grace" line is updated to this split, so constants and patterns.md match.
- **Triangle overlay** covers the rail only (from the left edge to the flyout's near edge, full
  height of the window/container), not the viewport.
- **Warm tooltips:** ported from the source (the "open fast" behavior the user pointed at in the
  same message that named the hover patterns; added to the catalogue §12). Warm starts when the
  first tooltip has actually shown (`TIP_DELAY_MS` elapsed), cools after `TIP_COOL_MS` away from
  every trigger. *Addition (mine):* keyboard focus uses the same delays via `:focus-visible`
  (the source is hover-only). Tooltips are `pointer-events: none` (no hovering onto the bubble).
  **Warm tooltips** becomes its own row in `patterns.md`.
- **Portability guard becomes an allow-list:** under `skills/`, `.md` anywhere; `.html` and image
  assets (`.png .jpg .jpeg .webp .gif .svg`, for phase-3 references) only under
  `skills/*/components/`; anything else, or any executable bit, fails. Red-path fixtures: html
  outside `components/`, a `.js` file, an unknown extension.

## Left to the builder

- Demo look (within the ui-taste rules), fake data, toggle UI.
- Exact function names in the pattern core.
- Whether warm-tooltips' demo also shows the flyout warm switch side by side.
