# design-skills

> **These are Gustavo Carvalho's personal design skills**, built from the corrections I keep
> making when agents design screens for me. They are published for reference. Treat them as
> examples and ask your own LLM to adapt them to your taste instead of reusing them verbatim.

Agent skills for UI/UX work, plus a reference library of components and motion I like, so an
agent can be told "use component X as reference for Y". Layout modeled on
[emilkowalski/skills](https://github.com/emilkowalski/skills).

## Skills

| Skill | What it does |
|---|---|
| [ui-taste](skills/ui-taste/SKILL.md) | Applies my UI/UX house rules while designing screens: spatial motion, undo feedback, overlays, density, affordance, consistency, completeness. |
| [ref-library](skills/ref-library/SKILL.md) | Working reference implementations of named patterns, found by name: "use the safe triangle in this menu". |

## Install

### Claude Code (plugin)

```
/plugin marketplace add carvalhosauro/design-skills
/plugin install design-skills@carvalhosauro
```

Update later with `/plugin marketplace update carvalhosauro`. Working on the skills? Point the
marketplace at your clone instead (`/plugin marketplace add ~/path/to/design-skills`) and run
`/plugin update design-skills@carvalhosauro` after each change. Plugin skills are
namespaced: `/design-skills:<skill>`. Claude also picks them up on its own when a request matches.

### claude.ai

```bash
scripts/package-skill.sh skills/ui-taste      # → dist/ui-taste.zip
scripts/package-skill.sh skills/ref-library   # → dist/ref-library.zip
```

Upload the zip in Customize → Skills (labels vary by plan; "Create and edit files" must be on).
Skills are markdown (plus self-contained HTML demos in ref-library), so they work the same there
as locally. Open any `skills/ref-library/components/*/demo.html` in a browser to try a pattern.

## Roadmap

1. `ui-taste` — house rules applied while an agent designs a screen.
2. `ref-library` — working code, a local demo, and notes (why, timing, pitfalls, credit) for
   patterns I like, with an index so agents can find them by name: sidebar-flyout,
   warm-tooltips, squircle, undo-toast, popover-picker, floating-island, editable-at-rest,
   sibling-switcher.
3. `collect-ref` — capture a third-party pattern from a link, screenshot or video and
   re-implement it from scratch into the library, with credit.

## Tests

```bash
for t in tests/*.test.sh; do bash "$t" || exit 1; done
```
