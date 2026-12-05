# ref-library — behavior validation (2026-12-04)

Playwright (Chromium 1243, 1280×800), driving the real pointer and keyboard against each
`demo.html`. Scripts live outside the repo (scratch); this records what they checked.

## sidebar-flyout — 15/15

| Case | Check | Result |
|---|---|---|
| fast_pass_does_not_open | sweep across all folders at ~2.5 px/ms, wait 400 ms → nothing open | pass |
| slow_rest_opens_after_dwell | rest on a folder: closed at 250 ms, open at 360 ms | pass |
| warm_switch_is_faster | with A open, rest on B → B open by 260 ms | pass |
| diagonal_aim_keeps_flyout | from A's centre to the flyout's lower end at ~0.125 px/ms, crossing the folders below → A stays open, no other folder opens | pass |
| stop_releases_triangle | stop over B mid-aim → triangle gone by 270 ms, B takes over | pass |
| click_pins | click A, move away 1 s → still open, pinned | pass |
| keyboard_open_navigate_escape | Enter opens, ArrowDown enters the list, Esc closes and refocuses A | pass |
| core_handoff_without_browser_reenter | controller with a fake view: triangle releases over B → B opens via hover intent (no browser re-enter to mask a lost hand-off) | pass |
| tab_skips_hidden_inline_lists | collapsed rail: Tab from A lands on B, not on hidden inline items | pass |
| fast_enter_then_stop_opens | enter at ~3 px/ms, stop → opens after dwell | pass |
| jitter_while_resting_opens | 1 px jitter while resting still opens | pass |
| release_waits_safe_release_ms | triangle still there 150 ms after stop, gone by 270 ms | pass |
| flyout_stays_in_viewport | 330 px tall window, lowest folder → flyout bottom inside | pass |
| tap_opens_and_pins | touch context: tap opens and pins | pass |
| without_triangle_slow_aim_switches | control: same aim with the triangle off → another folder opens | pass |

The control case matters: a first version of the diagonal test started at A's right edge and
left the sidebar before crossing B, so it passed without exercising the triangle. The control
exposed it.

## warm-tooltips — 9/9

| Case | Check | Result |
|---|---|---|
| first_tip_waits | hidden at 400 ms, visible by 640 ms (450 ms delay + fade) | pass |
| crossing_icon_does_not_delay_warmup | moving over the button's icon doesn't restart the warm-up: warm at 560 ms | pass |
| escape_dismisses_tooltip | Esc hides it; the next trigger still shows | pass |
| focus_leaving_keeps_warm_while_hovered | focus leaves, pointer stays on a trigger 900 ms → still warm | pass |
| destroy_removes_warm_class | destroy() leaves no class on the container | pass |
| next_tip_instant | after one shows, neighbour visible by 160 ms | pass |
| short_gap_stays_warm | 500 ms away, next trigger visible by 160 ms | pass |
| long_gap_cools | 900 ms away → cold; next hidden at 200 ms | pass |
| focus_uses_same_delays | Tab: hidden at 400 ms, visible by 640 ms; next Tab instant | pass |

The three cases added after the final review each failed before their fix.

## Visual

Screenshots checked by eye: flyout grows from its folder with the triangle painted
(`showSafeArea`) from the pointer to the flyout's near edge; tooltip bubble under the hovered
button with the state label reading "warm".

## Package

`scripts/package-skill.sh skills/ref-library` → `ref-library/` with SKILL.md, INDEX.md and both
components' `demo.html` + `NOTES.md`, nothing else.

## Second batch (2026-12-04): 36/36

Same setup, one runner per entry. Each case failed (no demo) before its demo existed.

| Entry | Cases | Result |
|---|---|---|
| squircle | smoothing 0 = plain arc (p = r); smoothing 0.6 → p = 1.6 r; radius clamped to half the side (no NaN); native `corner-shape` applied when supported; forced fallback sets `clip-path: path()` and redraws on resize; concentric inner radius = outer − padding | 6/6 |
| undo-toast | toast with Undo; undo restores and highlights; highlight fades by 1.4 s; toast hides after 5 s; hover pauses it; inline confirm needs two clicks and the delete is undoable; confirm disarms after 3 s; Ctrl+Z undoes | 8/8 |
| popover-picker | opens below with origin on the trigger edge; flips above from the bottom bar; search focused; arrows reach "Create '…'" and Enter creates and applies it; Esc closes and refocuses the trigger; close duration < open duration | 6/6 |
| floating-island | hidden with no selection; appears with count; centred at the bottom; shift-click range (checkboxes in sync); Esc clears; action applies to the selection and the island leaves | 6/6 |
| editable-at-rest | container and pencil visible at rest; click edits with the text selected; Enter saves and flashes; Esc cancels; Tab + Enter edits | 5/5 |
| sibling-switcher | chevron opens the list with the current item marked; search focused and filters; Enter switches; Esc refocuses the chevron; `[` / `]` step | 5/5 |

Bugs the specs caught while building: Enter in the inline editor bubbled to its wrapper and
reopened it; the island's checkbox click used `preventDefault`, which reverted the checked state.
Screenshots of all six were checked by eye.

## Second batch: review fixes — 26 regression cases

A fresh review of the second batch found 15 important issues and 18 minor ones. Each fix got a
case that failed before it (23 red; 3 already passed and stay as regressions):

- **undo-toast:** a deleted row is restored at its index even when its neighbour was deleted
  too. The toast timer pauses on hover OR focus as one state. `onGone` is documented in the core.
  Focus moves to the next row after a keyboard delete. Toggles undo correctly out of order.
- **popover-picker:** a flipped popover stays attached while typing. Opening another trigger
  closes the first. The controller lives in PATTERN CORE. Tab closes.
- **sibling-switcher:** the controller and the `[`/`]` guard live in PATTERN CORE. The list grows
  from the chevron. Tab closes.
- **editable-at-rest:**
  - Tab advances.
  - An invalid blur discards the edit instead of leaving two editors open.
  - The value is rendered as text, not HTML.
  - The input is labelled.
  - Empty integers are rejected.
  - Space starts editing.
- **squircle fallback:** `%` radii resolve against the element. Size ignores ancestor
  transforms. Concentric surfaces get squircled too.
- **floating-island:** it fits a 360 px screen. Focus moves to the table after an action.
  Shift-ranges still work after a delete.

Full run after the fixes: 88/88 Playwright cases (flyout 15, tooltips 9, squircle 6 + 3,
batch 30, regressions 25: the last two pin the picker height cap in short windows and the
island ignoring an Esc another overlay already handled) and the 5 bash suites green.

## Feedback round (demos opened in a browser) — 25 new cases

- **toast-stack (new, 18 cases):**
  - the stack lifts each toast 14 px and shrinks it by 0.05;
  - toasts behind the front one take its height;
  - hovering fans the deck out with real heights and a 14 px gap, and the gap filler keeps it open;
  - only 3 toasts are visible;
  - the 4 s timer pauses on hover and while the tab is hidden;
  - a fast short swipe dismisses, a slow short one snaps back, and a slow 60 px one dismisses;
  - a promise toast goes from loading to success or to error (role alert);
  - loading has no timer;
  - close, the action button and Esc all dismiss, and `onRemove` fires once.
- **undo-toast:** its toasts now stack into the deck (lifted −14 px, scale 0.95). The two cases
  that undo a toast behind the front one now hover the deck first, as a user would.
- **floating-island:**
  - every action shows a loading toast and then its result;
  - a failed request rolls back only its own change and shows an error toast;
  - Delete's toast offers Undo, which puts the rows back at their indexes.
- **squircle:** the samples show G1 and G2 side by side, driven by a radius slider.
- **sibling-switcher:** clicking the title opens the switcher.
- **Guard:** copies of the toaster in other entries must match toast-stack byte for byte
  (`tests/ref-library.test.sh`, plus red-path fixtures in `tests/guards.test.sh`).

Full run: 113/113 Playwright cases and the 5 bash suites green.

## Squircle: native and fallback draw one shape

- **What the user saw:** with "Force SVG fallback" checked, the squircle samples looked like G1.
- **Cause:** the fallback was right. Figma's smoothing keeps the G1 arc at the diagonal, so at
  the same radius it is subtle. The native path was what diverged: it used
  `corner-shape: squircle` on the design radius, which is `superellipse(2)`, a much squarer
  curve (about half as deep at the diagonal).
- **Fix:** the native path now scales the radius by (1 + s) and uses `superellipse(k)` fitted
  to Figma's diagonal point (k ≈ 1.78 at s = 0.6). Analytically it stays within ~1.7% of r
  of Figma's curve.
- **New case:** the corner pixels of the native and fallback renders must match at r = 16, 28
  and 40. The old code differed by 39 px. The case compares pixels because browsers hit-test
  `corner-shape` with the plain radius.

Full run: 114/114 Playwright cases and the 5 bash suites green.

## Libraries before porting

Every entry's NOTES.md now has a `## Libraries` section listing what to use instead per stack,
or "None known". The ref-library procedure has a new step 2, "Library first", and ui-taste's
patterns.md points to it. `tests/ref-library.test.sh` fails when an entry has no such section.
Red-path fixtures cover a missing section (fails) and "None known" (passes).

Names checked on the web before citing:
- Floating UI `useHover` `restMs` / `safePolygon` / `FloatingDelayGroup`;
- the Sonner ports (vue-sonner, svelte-sonner, solid-sonner, ngx-sonner);
- figma-squircle `getSvgPath` and @squircle-js/react;
- Zag.js `@zag-js/editable` and Ark UI Editable;
- Radix Tooltip `delayDuration` / `skipDelayDuration` and the React Aria tooltip warm-up/cool-down.
