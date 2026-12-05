# Index

| Name | Aliases | What it is | Entry |
|---|---|---|---|
| hover intent | hoverintent, dwell open, intent delay | Open a hover menu only when the pointer slows and rests on the trigger; a fast pass does nothing; click pins. | `components/sidebar-flyout` (NOTES § Hover intent) |
| warm switch | skip delay, fast switch | Once one hover menu is open, siblings open faster until all close. | `components/sidebar-flyout` (NOTES § Warm switch) · `components/warm-tooltips` |
| safe triangle | menu aim, safe area, pointer grace area, aim triangle | Invisible triangle from the pointer to the open submenu that keeps it open and blocks hover on items crossed on the way. | `components/sidebar-flyout` (NOTES § Safe triangle) |
| warm tooltips | tooltip group, instant tooltips, tooltip warm-up | First tooltip waits; the next ones appear almost instantly while the pointer hops between triggers; cools after a pause. | `components/warm-tooltips` |
| squircle | continuous corners, G2 corners, corner smoothing, superellipse | Corners that ease into the radius instead of a border-radius arc; native `corner-shape` with an SVG fallback. | `components/squircle` |
| concentric corners | nested radius, inner radius | Inner radius = outer radius − padding, so nested curves stay parallel. | `components/squircle` (NOTES § What) |
| toast stack | stacked toasts, Sonner-style toasts, toast deck, notification stack | Toasts stack into a deck (newest in front, older ones peek out smaller), fan out on hover, swipe down to dismiss; timers pause on hover, focus and hidden tab. | `components/toast-stack` |
| status toast | promise toast, loading toast, success/error toast, action feedback | One toast follows an async action: "Saving…" spinner, then success or error (errors announce assertively). | `components/toast-stack` (NOTES § Behavior) · `components/floating-island` |
| undo toast | undo, snackbar with undo | Every action ends in a toast; reversible ones carry Undo and Ctrl/Cmd+Z. | `components/undo-toast` |
| inline confirm | two-step delete, confirm in place | A destructive button becomes its own confirmation instead of a modal; disarms on its own. | `components/undo-toast` (NOTES § Behavior) |
| change highlight | flash changed, highlight on change | Whatever an action or undo changed flashes briefly. | `components/undo-toast` |
| grow from trigger | transform origin, scale from button | An overlay scales out of the element that opened it and back into it. | `components/popover-picker` |
| flip | flip popover, open upward | Popover opens upward when there's no room below; always upward from a bottom bar. | `components/popover-picker` |
| asymmetric timing | close faster than open | Open 200–280 ms ease-out, close 120–180 ms ease-in. | `components/popover-picker` · every entry |
| quick-create | create option, create from search | A picker ends with "Create '<query>'", reachable by keyboard. | `components/popover-picker` |
| floating island | bulk action bar, selection pill | Bulk actions in a pill floating at the bottom center while something is selected. | `components/floating-island` |
| editable at rest | inline edit, click to edit | Editable values show a container and pencil at rest; edit in place with Enter/Esc. | `components/editable-at-rest` |
| sibling switcher | item switcher, title switcher, prev/next | A chevron by a detail page's title opens a searchable list of siblings; `[` `]` step. | `components/sibling-switcher` |
