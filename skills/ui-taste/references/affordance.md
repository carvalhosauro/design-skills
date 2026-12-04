# Affordance

The user should know what they can do without hovering around to find out.

## Editable looks editable at rest

An inline-editable value (price, quantity, name) shows, without hover: the value inside a subtle
container (border or tinted background) plus a small pencil icon. On hover the container gets a
stronger state (border/background change, pointer cursor).

- Why: "Can I set the price here? The UI doesn't say so." Then: a pencil that only appeared on row
  hover was still not enough — "the idea is the pencil *and* the container around it, and a hover
  state on that container".

## State is visible

On/off, active/inactive, consent status: always a visible indicator on the item itself and in
lists (badge, switch, dimmed row with an "Inactive" tag). Changing it is one click (switch or
menu item) followed by a toast with Undo.

- Why: "How does deactivate work? Where's the visual indicator?"

## Add actions are findable and scale

"Add component / ingredient / item" is a visible button at the end of its list and stays reachable
when the list is long (sticky footer or a repeat at the top).

- Why: "+ Component" was "very hidden — and what if the recipe sheet is very long?"

## Every listed thing can be managed

If an entity appears in a list, the user can edit and delete it from there or from its detail
page, and the way is visible (row click, "…" menu, right-click).

- Why: "How do I edit a recipe? How do I delete it?" — "Ingredient has no edit?"

## Power paths

- **Shortcuts:** primary action on Ctrl/Cmd+S (save), Esc closes overlays, Enter confirms.
  Show the shortcut in the button's tooltip.
- **Right-click menu** on rows (see overlays.md).
- **Quick actions in lists:** the most frequent edits (change price, activate/deactivate) happen
  in the row without opening the item.
- **Sibling switcher:** a chevron next to the item's title opens a searchable list of sibling
  items (GitHub-style repo/branch switcher), so the user switches items without going back.
- **Reflect choices:** a cover image set on an item also becomes its avatar/thumbnail elsewhere.
