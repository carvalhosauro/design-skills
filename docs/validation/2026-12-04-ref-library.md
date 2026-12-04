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
