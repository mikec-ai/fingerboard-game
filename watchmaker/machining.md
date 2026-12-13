---
type: Design Decision
title: Shared machining for watch mechanisms
generated:
  by: openai/codex
  at: '2026-12-13T03:00:46.034Z'
superbee_updated_by: openai/codex
---
[Hourvale](project.md) uses the same machining tools for the [wheel train](bridge.md), [time register](register.md), [barrel](barrel.md) and [chime](chime.md).

## Adding a part

Use `src/watch/mechanism/machining.ts` for rotational profiles and beveled outlines. A lathe section is a list of radius and height pairs. The plate takes a Three.js shape with holes or an outline measured from the pivot toward twelve. Height runs along +Y. The plate bevel extends beyond its specified depth on both faces.

Give each moving metal part its own `alloy` batch and a vertex-colored material. Add individual tints, then call `finish` once. The finisher projects its brushed pattern after the pieces have been joined. Parts with their own texture coordinates, such as enamel, use `join` separately per material. Leave tooth profiles, decorative forms, linkages and movement timing with the individual models.

## Equivalence check

The four builders shrank by 110 lines. The common module adds 52, saving 58 lines and 1,611 bytes in total. Before and after snapshots at the same sampled poses matched for transforms, positions, normals, colors, indices and surface parameters across 33 meshes and 65,488 triangles. The bell now discards a temporary UV stream before metal projection as the other batched parts already do. TypeScript and all 42 watch tests passed.

A second pass adopted the same lathe, vertex tints and join helpers in the balance, main wheels and orrery where applicable. The balance and orrery retained identical mesh attribute and transform hashes at four sampled poses. See the [parallel art guide](visuals.md) for how the shared work integrates.
