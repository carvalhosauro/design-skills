# sibling-switcher

A chevron next to a detail page's title opens a searchable list of its siblings, so you can
jump to another item without going back to the list.

## What

On a detail page ("Order #1042"), the title itself (name + chevron, one button) opens a small panel listing the
sibling items (other orders) with a search box, the current item marked. Pick one and the page
switches. `[` and `]` step to the previous and next sibling without opening anything.

## Why

Going back to the list, finding the next item and opening it is three steps for something done
dozens of times in a row (reviewing orders, triaging tickets). GitHub's repo/branch switcher
does the same next to the title.

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- None known for the whole pattern. Build it from a combobox in a popover:
  **Radix Popover + cmdk** (shadcn/ui Combobox), **Headless UI Combobox**, **React Aria
  ComboBox** or **Zag.js combobox**. Add the `[` `]` shortcuts and the guard from this entry.

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `OPEN_MS` | 200 ms | list grows from the chevron (ease-out) |
| `CLOSE_MS` | 140 ms | and closes faster (ease-in) |

## Behavior

1. `createSiblings(items, currentId, onGo)`: `filter(query)` matches title and subtitle;
   `step(±1)` wraps around; `go(id)` switches and calls `onGo(item)`.
2. The whole title is the trigger (name + chevron in one button). Clicking it opens the panel
   aligned under it, growing from its centre
   (`transform-origin`); the search input gets focus and the current item is the active option.
3. Arrows move, Enter switches and closes, Esc closes and returns focus to the chevron, Tab or
   a click outside close.

4. `[` / `]` anywhere on the page (except in text fields, or with modifier keys, or while the
   panel is open) step to the previous / next sibling.

The list model (`createSiblings`) and the UI controller (`createSwitcher`: open/close,
keyboard, outside click, focus return, the `[` `]` guard) are both in PATTERN CORE.

## Keyboard & touch

As above. The title button has `aria-haspopup="listbox"` and `aria-expanded`; its name is the
title plus a visually hidden ", switch order"; the list marks the current item with `aria-current`. Touch: tap the chevron, tap an
item.

## Pitfalls

- Sibling order different from the list the user came from: keep the same sort and filters
  (pass them along, or store them in the URL).
- A chevron-only trigger: a 16 px target next to a big title. Make the title and chevron one
  button.
- Shortcuts firing while typing in a field.
- Losing unsaved edits when switching: block or ask, like leaving the page.
- A list of thousands: load it lazily and search server-side; keep the current item in view.

## Porting notes

- **Routers:** `go(id)` is a navigation (`router.push`), not local state; the list comes from
  the same query as the index page.
- **cmdk / Combobox:** the panel is a small command menu scoped to siblings.
- Prefetch the next and previous items so `[` / `]` feel instant.

## Origin

Own pattern: the user's house rules (ui-taste `affordance.md`, GitHub-style), seen in their
validation prototypes, re-implemented here.
