---
name: ui-taste
description: The user's UI/UX house rules, applied while designing. Use whenever creating, designing, redesigning or substantially changing a screen, page, flow, modal, table, form, dashboard or prototype, in a design canvas or in code (React, HTML). Covers spatial motion (overlays open from their trigger, close faster than open), feedback with Undo, popovers that float and flip, dead space and redundancy, editable-looking controls, design-system consistency (concentric corners, tabular numbers), and completeness (every entity can be created, edited, deleted, deactivated; empty and finished states; power-user shortcuts). Use alongside impeccable or any other design skill; these rules sit on top of them. Not for bug fixes or one-line tweaks.
---

# UI Taste

My house rules for product UI. Each rule exists because I had to correct an agent for breaking it
more than once. Apply them while you design, not afterwards. They sit on top of general design
skills and under the project's own design system: the DS decides tokens and components, these
rules decide behavior and judgment.

Answer in the user's language; keep UI copy in the product's language.

When the user names a pattern ("safe triangle", "undo toast", "grow from trigger"…), look it up in
[patterns.md](references/patterns.md) and build it as described there, without asking what it means.

## Procedure

**Small change** (one component, a copy tweak, a spacing fix): skip step 1, apply the core rules
to what you touch, run the self-check on it.

1. **Before drawing.**
   - Find and read the project's design system: a DS artifact or page, a tokens file, a
     `components/ui` folder, existing screens. Reuse its components, type scale, radii, colors.
     Never invent a one-off dropdown, font size or weight.
   - List every entity on the screen and, for each, its actions and states using
     [completeness.md](references/completeness.md). Anything you can't infer becomes a short
     question to the user, not a guess.
2. **While drawing.** Apply the core rules. When you touch an area, open its reference:
   any animation or transition → [motion.md](references/motion.md); any action result or
   destructive action → [feedback.md](references/feedback.md); any dropdown, popover, menu,
   modal → [overlays.md](references/overlays.md); layout and sizing →
   [density.md](references/density.md); anything editable or clickable →
   [affordance.md](references/affordance.md); type, numbers, corners, icons →
   [consistency.md](references/consistency.md).
3. **Before handing over.** Run the self-check below on the result and fix every miss. Click
   through what you built: everything shown must work.

## Core rules

Motion
1. Overlays (modal, dialog, confirm, create form) grow out of the element that triggered them and
   shrink back into it on close. → motion.md
2. Close is faster than open (open 200–280 ms ease-out, close 120–180 ms ease-in). Open is never
   instant or abrupt. → motion.md
3. Every expand/collapse, mode switch, and size change animates. No width or height jumps when
   content changes (e.g. "1 selected" → "2 selected"). → motion.md

Feedback
4. Every action gives feedback: a toast, with **Undo** whenever the action is reversible.
   → feedback.md
5. When an action changes values on screen, briefly highlight what changed. → feedback.md
6. Destructive actions: secondary placement, an inline confirm step, then a toast with Undo.
   Destructive text and buttons must pass contrast (4.5:1). → feedback.md

Overlays
7. Popovers, dropdowns and menus float over content; they never push the layout. They open upward
   when there is no room below, and always upward from a bottom bar. → overlays.md
8. Pickers for things that may not exist yet (tag, ingredient, component) offer inline
   quick-create. → overlays.md
18. Hover-opened menus and flyouts use **hover intent** (speed + dwell, click pins), **warm
    switch** between siblings, and a **safe triangle** toward the open submenu. → patterns.md
19. Every list, menu and picker works from the keyboard: arrow keys reach every row, including
    action rows ("Create…", "New window"); Enter selects, Esc closes, search is focused on open.
    → overlays.md

Density
9. No dead space: containers sized to their content, no unexplained gaps, no two blocks showing
   the same data, no horizontal scroll inside menus or panels. → density.md
10. Secondary explanations (legends, "calculated by…", status meanings) live in hover or
    expand, not as permanent captions. → density.md

Affordance
11. Editable things look editable at rest (icon + container) and react on hover. Status and
    on/off state have a visible indicator. → affordance.md
12. Power paths: a shortcut for the primary action (Ctrl/Cmd+S to save), a right-click menu on
    rows, quick actions in lists, and switching to a sibling item without going back.
    → affordance.md

Consistency
13. Concentric corners: inner radius = outer radius − padding. → consistency.md
14. Numbers and money use tabular figures and never wrap; size components for real values.
    → consistency.md
15. Use the project's components, type scale and icon set; nothing off-pattern. → consistency.md

Completeness
16. Every entity has reachable create, edit, delete and (where it applies) activate/deactivate,
    plus sensible empty, loading, error and finished states. → completeness.md
17. Everything shown works: buttons wired, icons present, previews accurate. If something is not
    interactive yet, label it so. → completeness.md

## Self-check

Before you hand over, answer each with yes, or fix it:

- [ ] Every overlay opens from its trigger and closes faster than it opened?
- [ ] No size jump anywhere content changes?
- [ ] Every action has feedback, with Undo where reversible? Changed values highlighted?
- [ ] Destructive actions confirmed inline, undoable, and readable?
- [ ] Every popover floats, and flips up near the bottom edge?
- [ ] Pickers allow quick-create where the item may not exist?
- [ ] Hover menus: hover intent, warm switch, safe triangle; click pins?
- [ ] Arrow keys reach every row of every list/menu, action rows included?
- [ ] No dead space, no duplicated data, no permanent captions that could be hover?
- [ ] Every editable thing looks editable before hover?
- [ ] Shortcut, right-click menu, and quick list actions where they fit?
- [ ] Concentric corners, tabular numbers, no wrapped values, DS components only?
- [ ] For every entity: create, edit, delete, activate reachable; empty, loading, error and
      finished states designed?
- [ ] Clicked through everything, and it all works?
