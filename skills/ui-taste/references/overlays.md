# Overlays

Dropdowns, popovers, menus, pickers and modals.

## Float, don't push

Overlays render above content (portal / `position: fixed` / popover API). Opening one never
changes the size of the container it was opened from.

- Why: an "add component" list that expanded its parent card ("where the cost comes from") was
  flagged; "it should sit *over* the container".

## Flip when there's no room

Place below the trigger by default. If there isn't enough room below in the viewport, open
upward. From a bottom bar or floating island, always open upward.

- Do: each bulk action in the bottom island (tag, move to funnel, assign, send template) has an
  up-chevron; clicking opens an upward list to choose *which* tag/funnel/person, and the action
  runs only after the choice. Then the list closes and a toast with Undo confirms.

## Pickers: search + quick-create

A picker for something that may not exist yet (tag, ingredient, recipe component, category) is a
dropdown with search and a "Create '<query>'" row at the end. Quick-create opens a minimal inline
form or small modal grown from the picker, then selects the new item.

- Why: "it should be a dropdown with the option to quick-create"; "does it make sense to
  quick-register an ingredient from here if it doesn't exist?"

## Create flows

Creating a full entity from a list page uses a modal grown from the "New …" button (see
motion.md), not an inline panel that reflows the page. Exactly one create button per screen.

## Context menus

Rows support right-click with a native-feeling menu (copy link, open, start conversation, edit,
delete). Mirror the same actions in a "…" button for discoverability; never leave a "…" menu
empty.

## Stay in the system

Overlays use the project's own dropdown/menu/popover components and styles. "Aren't these
dropdowns off-pattern?" — if the DS has one, use it.

## Hover-opened menus

Menus and flyouts that open on hover follow **hover intent**, **warm switch** and the **safe
triangle** — see patterns.md for thresholds and behavior. Nested content in a compact sidebar opens
as a flyout to the side; in an expanded sidebar it expands in place.

## Keyboard

Every list, menu and picker is fully usable from the keyboard:

- Search input focused on open; typing filters.
- Arrow keys move through **every** row, including action rows at the end ("Create profile…",
  "New private window"). Wrap from last to first.
- Enter selects, Esc closes and returns focus to the trigger.

- Why: arrows couldn't reach "Create profile" or "Private window" in a profile switcher.

## Switchers open toward free space

A compact switcher in a bottom corner (e.g. current profile/workspace) is just its name plus an
up-chevron. Clicking opens an upward list with search already focused, each item marked by its
color (dot or tinted background), and quick-create at the end that opens the existing create flow.
