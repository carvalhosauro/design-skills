---
name: ref-library
description: Working reference implementations of the user's named UI patterns, found by name. Use when the user says "use X as reference", "like the <pattern>", "do it like X", "componente X", or names a pattern such as safe triangle (menu aim), hover intent, warm switch, warm tooltips, squircle, undo toast, stacked toasts, status toast, inline confirm, grow from trigger, flip, quick-create, floating island, editable at rest or sibling switcher, and when building something an indexed pattern covers (hover menus, flyouts, submenus, tooltip groups, rounded corners, toasts, pickers, bulk actions, inline editing, detail-page navigation). Each entry is a self-contained HTML demo with the tuned constants and notes on porting it to the project's stack and design system.
---

# Reference library

Working code for patterns I care about, so you port proven behavior instead of re-inventing it
from a description. Each entry is one self-contained `demo.html` (plain HTML/CSS/JS) plus a
`NOTES.md`.

## Procedure

1. **Find the entry.** Look the name up in [INDEX.md](INDEX.md) (names and aliases, ignore case).
   Not there → say so, list the closest entries, and use the pattern's description in the
   `ui-taste` skill's `references/patterns.md` if it has one.
2. **Library first.** Read the entry's `NOTES.md` § Libraries and check the target's stack and
   `package.json`. If a listed library fits (e.g. Sonner for toasts in React, Floating UI for
   placement) and the project allows the dependency, **use it instead of porting the demo**:
   set its options to the entry's constants, and use Behavior, Keyboard & touch and Pitfalls as
   the checklist of what it must still do (add the missing parts on top). Port the
   PATTERN CORE only when no library fits the stack, the dependency isn't wanted, or the
   library can't do a behavior that matters. In that case, say which.
3. **Read before writing.** Read the entry's `NOTES.md` first (what, why, constants, behavior,
   pitfalls, porting notes), then the `=== CONSTANTS ===` and `=== PATTERN CORE ===` sections of
   its `demo.html`. The `=== DEMO ===` section is scaffolding; skim it only for wiring.
4. **Port the behavior, not the look.** Rebuild it in the target's stack (React, Vue, plain…)
   and design system (tokens, components). Keep the constants' names and values, the state
   transitions, and the edge cases from NOTES. Replace the demo's markup, colors and copy
   entirely.
5. **Keep the non-hover paths.** Click and Enter open and pin; Esc closes and returns focus.
   In a prototype, keep the debug toggle (e.g. `showSafeArea`) so the user can tune by eye.
6. **Say what you used.** In the hand-over, name the pattern, the entry and the library if any
   ("toast stack: Sonner, configured from ref-library → toast-stack") and list any constant you
   changed and why.

## Adding an entry

- `components/<name>/demo.html`: self-contained, opens by double-click, no network. Script
  sections in this order, marked exactly: `// === CONSTANTS ===` (every threshold as a named
  constant), `// === PATTERN CORE ===` (the logic, commented, no demo markup),
  `// === DEMO ===` (markup, toggles, fake data). Neutral content: no product names or brand
  colors.
- Before building, search for libraries that already do it (React, Vue, Svelte, Angular, plain
  JS, CSS-native). The entry still documents the behavior and values; the library goes in
  NOTES § Libraries.
- `components/<name>/NOTES.md`: What · Why · Libraries (the libraries to use instead, per
  stack, or "None known") · Constants (table; first column is the backticked
  constant name) · Behavior · Keyboard & touch · Pitfalls · Porting notes · Origin (own, or
  "inspired by <site>", re-implemented from observation, no copied source or brand assets).
- Add a row to INDEX.md. If `ui-taste`'s `patterns.md` names the pattern, put the entry in its
  Example column.
