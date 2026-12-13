---
type: Design Decision
title: The jewel setter at the ruby bearing
generated:
  by: openai/codex
  at: '2026-12-13T03:13:54.815Z'
superbee_updated_by: openai/codex
---
# The jewel setter at the ruby bearing

[Heart](heart.md) opens on a keeper doing one job. Follow the line of the long loupe down the ridged handle to the silver point on the ruby. At rest the setter watches the surface, turns a winding key in the free hand and hovers the point above the setting. A press folds the torso over the bench. At contact the point stays planted while the grip turns and the optical reticle brightens.

## Pose and contact

- `src/watch/heart/keeper.ts` exports `keeper()` with a Three.js group and `update(seconds, press, impulse)`. The controller supplies press and impulse in the range 0 to 1. All poses are deterministic from these inputs, so a paused frame can be reproduced in the Blender reference.
- The soles sit on the plane at y = 0. The standing silhouette reaches y = 1.760 at time zero. The silver tip and the named `Ruby contact` marker share the origin of the tool group. At full press both meet the jewel at (0.38, 0.94, 0) in watch coordinates, including during the impulse.
- Each wrist drives a fixed-length two-link arm with its own bend direction. The grip is rigid. The tool, winding key and fingers move together with their respective hand. The interaction is a choreographed service motion. It has no collision or force simulation.

## Craft and limits

`keeper/mask.ts` builds unequal loupes, engraved graduations, temple bearings and a stitched cap. `keeper/costume.ts` cuts the long coat and apron and assembles the breast watch, chain, knee joints and riding boots. `keeper/arms.ts` owns the reach solve, cuff seams, shoulder crests, rods, knuckles and tools. `keeper/joinery.ts` collects every rigid part into indexed meshes. `keeper/finish.ts` generates two small repeating maps for brushed metal and cloth at construction. No network, DOM or per-frame texture work is required.

The keeper uses 42,334 triangles across 18 meshes before shadow passes. Isolated TypeScript checks passed. I inspected four browser views and checked 2,000 wrist poses, with maximum wrist separation below 5 × 10⁻¹⁶ scene units. A second sweep checked the contact marker over 2,000 input combinations, including 1,000 full presses, and sampled the tool vertices for penetration. The tip landed exactly and no sampled tool vertex crossed the contact plane. Check the marker, the actual silver point, both wrists, the opening silhouette and the rim of the winding key again after changing any pivot or the jewel height.
