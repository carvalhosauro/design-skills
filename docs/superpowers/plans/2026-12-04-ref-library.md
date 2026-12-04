# ref-library Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship `skills/ref-library`, a skill that resolves a named pattern to working reference code, seeded with `sidebar-flyout` (hover intent + warm switch + safe triangle) and `warm-tooltips`, ported from the user's browser canvas.

**Architecture:** Markdown skill (`SKILL.md` + `INDEX.md`) plus `components/<name>/{demo.html,NOTES.md}`. Each demo is one self-contained HTML file with three script sections: CONSTANTS, PATTERN CORE, DEMO. Bash tests guard structure/portability/privacy; Playwright (scratch, not committed) proves behavior.

**Tech Stack:** HTML/CSS/vanilla JS, bash, Playwright (Chromium cached at `~/.cache/ms-playwright/chromium-1243`, driver in `$SCRATCH/grader/node_modules`).

**Spec:** `docs/superpowers/specs/2026-12-04-ref-library-design.md`

Repo root `~/repo/me/design-skills`, branch `feat/ref-library` (spec committed). `$SCRATCH` = `/tmp/claude-1000/s/797924924289/scratchpad`.

## Global Constraints

- Plain HTML + CSS + JS; each `demo.html` self-contained (inline style/script, no CDN/network, opens by double-click).
- Script sections marked exactly `// === CONSTANTS ===`, `// === PATTERN CORE ===`, `// === DEMO ===`.
- Constants and values (verbatim from spec): `PASS_SPEED` 0.5 px/ms · `DWELL_MS` 300 · `WARM_DWELL_MS` 200 · `AIM_GRACE_MS` 500 · `LEAVE_MS` 180 · `FLYOUT_LEAVE_MS` 300 · `SAFE_RELEASE_MS` 220 · `STOP_CLOSE_MS` 150 · `BACKTRACK_PX` 1.5 · `AIM_SLOP_PX` 12 · `TIP_DELAY_MS` 450 · `TIP_WARM_MS` 40 · `TIP_COOL_MS` 700.
- Port from the source canvas (claude-artifacts `read_file`, path `project/Main.dc.html`; local copy already at `$SCRATCH/claude-0/a/00000000-0000-0000-0000-000000000000/scratchpad/artifact-files/60e28212-9130-49da-b96a-fa0c7b79b0d2/project/Main.dc.html`). Never copy product names, copy text, colors or comments verbatim; demo content is neutral English.
- Demos follow ui-taste rules (grow from trigger, asymmetric timing, reduced motion, keyboard reach, tabular nums where numbers appear).
- Portability allow-list under `skills/`: `.md` anywhere; `.html` + `.png .jpg .jpeg .webp .gif .svg` only under `skills/*/components/`; nothing else; no executable bit.
- Privacy test (`.privacy-denylist`) green before every commit.
- Conventional Commits + session trailer. No push without the user.

## Review Focus

1. Pointer lingers *exactly* at the speed threshold or jitters while resting → must not open on a fast pass, must open after dwell when slow (check at fire time, not only on enter). Behavior test in Task 3.
2. Flyout open and the pointer moves diagonally across another folder toward it → other folder must not open or take hover; after stopping over that folder, it responds after `SAFE_RELEASE_MS`. Test in Task 3.
3. Touch/keyboard (no hover): click/Enter must open and pin; Esc closes and returns focus. Test in Task 3.
4. Tooltip cooling: leaving to a non-trigger for < 700 ms keeps warm; > 700 ms goes cold. Test in Task 4.
5. An entry added to INDEX.md without its files, or a demo missing a marker/constant → `ref-library.test.sh` fails. Red-path fixtures in Task 2.

---

### Task 1: Portability allow-list

**Files:** Modify `tests/skills.test.sh` (portability block) · Modify `tests/guards.test.sh`

- [ ] **Step 1:** Add fixtures to `tests/guards.test.sh`: `html_outside_components_fails` (`skills/demo/x.html`), `js_file_fails` (`skills/demo/components/a/x.js`), `unknown_extension_fails` (`skills/demo/notes.txt`) → guard exits non-zero with `markdown` in output; `html_in_components_passes` (`skills/demo/components/a/demo.html` + `a.png`) → passes.
- [ ] **Step 2:** Run `bash tests/guards.test.sh` → the three `_fails` cases FAIL (guard currently allows them).
- [ ] **Step 3:** Replace the portability check with the allow-list from Global Constraints (one `find` listing violators; message `FAIL: skills are markdown only (+ html/images under components/): <files>`).
- [ ] **Step 4:** Run all suites → pass.
- [ ] **Step 5:** Commit `fix(tests): make skill portability an allow-list`.

### Task 2: ref-library skeleton + structure test

**Files:** Create `skills/ref-library/SKILL.md`, `skills/ref-library/INDEX.md`, `tests/ref-library.test.sh` · Modify `tests/guards.test.sh`, `README.md`

**Interfaces:** Produces entry paths `components/sidebar-flyout/`, `components/warm-tooltips/` (Tasks 3–4 create them); INDEX columns `| Name | Aliases | What it is | Entry |`.

- [ ] **Step 1: Write `tests/ref-library.test.sh [repo-root]`**: for `skills/ref-library` (skip with `ok` if absent): every `components/...` path in INDEX.md exists; every `components/*/` has `demo.html` + `NOTES.md`; each demo contains the three markers; no `src="http`, `href="http`, `url(http`, `fetch(`, `import(`; every constant named in the entry's NOTES.md Constants table (first column, backticked) appears in its demo.
- [ ] **Step 2:** Red fixtures in `tests/guards.test.sh` calling `ref-library.test.sh <fixture>`: `index_path_missing_fails`, `demo_missing_marker_fails`, `demo_external_resource_fails`, `constant_not_in_demo_fails`, plus `valid_ref_library_passes`.
- [ ] **Step 3:** Run → fixture tests behave (red-path pass once script exists; run before writing the script → FAIL "No such file").
- [ ] **Step 4:** Write `SKILL.md` (frontmatter + procedure + "Adding an entry", per spec §SKILL.md) and `INDEX.md` (4 rows per spec §INDEX.md). README Skills row: `| [ref-library](skills/ref-library/SKILL.md) | Working reference implementations of named patterns, found by name: "use the safe triangle in this menu". |`
- [ ] **Step 5:** Run all suites → only `ref-library.test.sh` fails on the real repo (entries missing). Commit `feat(ref-library): add skill, index and structure guard` (body notes the red check until Tasks 3–4).

### Task 3: sidebar-flyout entry

**Files:** Create `skills/ref-library/components/sidebar-flyout/{demo.html,NOTES.md}` · scratch `$SCRATCH/grader/flyout.spec.js`

**Interfaces:** Demo exposes, for tests only, `window.__flyout = { state() → {openId, pinned, safe: bool}, constants }` and rail items with `data-folder="<id>"`, flyout `data-flyout`, toggles `data-toggle="intent|warm|triangle|showSafeArea"`.

- [ ] **Step 1: Write `flyout.spec.js`** (node + playwright, Chromium path above, rail collapsed): `fast_pass_does_not_open` (move across folder at ≥1 px/ms, wait 400 ms → `openId` null); `slow_rest_opens_after_dwell` (enter slowly, rest; at 250 ms closed, at 360 ms open); `warm_switch_is_faster` (with A open, rest on B → open by 260 ms); `diagonal_aim_keeps_flyout` (from folder A's right edge, move toward flyout's middle crossing folder B in 10 px steps, 8 ms apart → `openId` stays A, B never opens); `stop_releases_triangle` (stop over B → after 220 ms `safe` false; B opens after dwell); `click_pins` (click A, move away 1 s → still open, `pinned`); `keyboard` (focus A, Enter → open; ArrowDown moves into the list; Esc → closed and focus on A); `toggle_off_triangle` (disable triangle → diagonal move across B switches to B).
- [ ] **Step 2:** Run `node $SCRATCH/grader/flyout.spec.js` → FAIL (file missing).
- [ ] **Step 3:** Port the source into `demo.html`: CONSTANTS (the 10 flyout constants), PATTERN CORE (speed, aim projection, dwell/leave timers, triangle overlay geometry, controller with `onEnter/onMove/onLeave/onClick/onKey`), DEMO (collapsible rail with 5–6 neutral folders, flyout grown from the folder, toggles, `showSafeArea` painting the triangle translucent). Write `NOTES.md` sections per spec §Entry format, with the Constants table.
- [ ] **Step 4:** Run `flyout.spec.js` → all pass; run all bash suites → only the warm-tooltips path still missing.
- [ ] **Step 5:** Commit `feat(ref-library): add sidebar-flyout reference`.

### Task 4: warm-tooltips entry

**Files:** Create `skills/ref-library/components/warm-tooltips/{demo.html,NOTES.md}` · scratch `$SCRATCH/grader/tips.spec.js`

**Interfaces:** `window.__tips = { warm() → bool }`; triggers `[data-tip]`.

- [ ] **Step 1: Write `tips.spec.js`**: `first_tip_waits` (hover trigger: hidden at 400 ms, visible by 520 ms); `next_tip_instant` (then hover neighbor: visible by 120 ms); `short_gap_stays_warm` (leave to empty space 500 ms, hover another → visible by 120 ms); `long_gap_cools` (leave 800 ms → next waits ~450 ms); `focus_uses_same_delays` (Tab to trigger → hidden at 400 ms, visible by 520 ms).
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Port (CSS `.tips-warm` delay swap + over/out timers) into `demo.html` with the 3 TIP constants; toolbar of 6–8 icon buttons; `NOTES.md`.
- [ ] **Step 4:** Run `tips.spec.js` → pass; all bash suites → pass.
- [ ] **Step 5:** Commit `feat(ref-library): add warm-tooltips reference`.

### Task 5: ui-taste patterns link-up

**Files:** Modify `skills/ui-taste/references/patterns.md`

- [ ] **Step 1:** Add an `Example` column (`ref-library → sidebar-flyout` for hover intent, warm switch, safe triangle; `ref-library → warm-tooltips` for warm switch and the new row); add a **Warm tooltips** row and section (450/40/700, focus same delays, pointer-events none); replace Hover intent's "~300 ms grace" bullet with the timer split from the spec's Calls section.
- [ ] **Step 2:** Run all suites → pass. `grep -c "ref-library" skills/ui-taste/references/patterns.md` ≥ 4.
- [ ] **Step 3:** Commit `feat(ui-taste): link named patterns to ref-library examples`.

### Task 6: Validation record + package

**Files:** Create `docs/validation/2026-12-04-ref-library.md`

- [ ] **Step 1:** Re-run both spec scripts; record each case's pass/fail and measured timings in the doc, plus one screenshot check per demo (read the PNG; triangle visible with `showSafeArea`).
- [ ] **Step 2:** `scripts/package-skill.sh skills/ref-library` → `unzip -Z1` shows `ref-library/SKILL.md`, `INDEX.md`, both components' files only.
- [ ] **Step 3:** All suites pass → commit `test(ref-library): record behavior validation`.
