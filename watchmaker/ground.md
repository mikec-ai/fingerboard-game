---
type: Design Decision
title: Footpaths and the cottage gardens
generated:
  by: openai/codex
  at: '2026-12-13T02:36:21.425Z'
superbee_updated_by: openai/codex
---
# A garden down to shoe height

Begin at [Alma’s mill](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma) and look down at the edge of the road. The stone should have visible grain, a narrow green joint, a few copper leaves and soft soil where blades take over. As the camera pulls back the paving should disappear into a legible footpath. Compare [Marta’s doorway](https://mikec-ai.github.io/fingerboard-game/watch/#follow-marta). The mill has white wild carrot and alpine lupins. The bakery grows marigolds. Keep the entryways clear.

## Art and code ownership

- `land.ts` lays out each garden in the same coordinate frame as the street graph, using separate deterministic seeds for the verge, garden and leaves. Keep the train platform at both ends clear.
- `render/ground.ts` stores the road weight, contact shadows and moss variation in three channels of a 1024-pixel square texture. The surface samples the original Poly Haven grass and stone scans at full resolution in world space. The edges of stones are uncovered according to the brightness of the stone and grass, so the roadside is irregular. A small angle-limited parallax shift deepens the gaps. It fades with distance.
- `render/herbarium.ts` draws a reusable 768-pixel square texture atlas with eight grasses, seven flowering stalks and a copper beech leaf. Draw a new species here, then place it by name in the garden plan. The atlas has sixteen slots.
- `render/meadow.ts` assembles arched clusters and curled windfalls into one indexed mesh. The plants receive shadows and their soft contact spots are baked into the ground mask. The stalks use cutout surfaces and are static. A close side view can still reveal the construction.

## Check the result

At revision c1d2456 a single painted ground map spread 2048 pixels across the whole town. A close-up softened the stones, and near the mill the verge looked like scattered paper wedges. Compared 390 × 844 Chromium images of the two views above through four iterations. The first separated the lawn from the pavement, the second replaced the grass wedges, the third planted the mill and bakery and the fourth applied the shallow relief. TypeScript passed. The meadow geometry went from 54,954 vertices and 33,054 triangles to 32,544 vertices and 21,696 triangles, including the fallen leaves. The meadow still draws as one mesh. Alpha cutout costs and filtering on a phone need hardware checks. Inspect the lamp-lit road at dusk for flicker during touch zoom and check the edges in a real mobile browser.

[Hourvale](project.md) · [Independent review](critique.md) · [Review procedure](review.md)
