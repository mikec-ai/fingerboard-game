---
type: Design Decision
title: Fewer triangles at street level
generated:
  by: openai/codex
  at: '2026-12-13T02:36:02.555Z'
superbee_updated_by: openai/codex
---
# Cut work outside the camera before adding detail

A material batch can span the whole town. In the old street portrait, a single tree canopy mesh sent 70,032 triangles for color and another 70,032 for shadows. The merged town sent 49,297 twice. A camera that saw a few leaves was paying for the entire forest.

## Change

`src/watch/render/visibility.ts` divides large, opaque static meshes into cells. Each cell keeps an exact bounding box enclosing all its assigned triangles, including any that extend into the next cell. The camera selects cells for color. Sweep the remaining bounds along the light direction to identify any shadow that could reach the frame. Expand that test to allow for filtering. If the lighting plan has multiple shadow sources, keep every shadow caster.

Each material retains a single draw per pass. Store visible triangles first, extra shadow casters second and the rest last. Update the GPU prefix when cell membership changes. Restore the full draw range between renders so camera sight checks and ordinary picks retain the whole geometry. Geometry with shared owners, custom callbacks, transparency, skinning or a special draw range stays with its original renderer.

Mount the function once for each village after adding lights. Invoke its returned update with the final camera just before drawing the outdoor scene. Keep unrelated rooms and the persistent metal movement separate. If a future mesh changes its vertex positions on the GPU, exclude it or supply conservative bounds covering the motion.

## Isolated comparison

Both builds used revision c1d2456. Only the spatial filter and its two call sites changed. Use a fixed clock at 16:00, a 390 × 844 CSS pixel viewport and a device scale request of 3. Actual drawing buffer was 780 × 1688. Count WebGL triangles and draw calls in one settled frame at each stop, including shadow passes. Traverse the buttons in this order.

| View | Prior triangles | Filtered triangles | Reduction | Draws in each |
| --- | ---: | ---: | ---: | ---: |
| Whole watch | 1,046,915 | 1,046,915 | 0% | 469 |
| Villagers → Alma | 943,679 | 615,289 | 34.8% | 254 |
| Visit Alma’s home | 171,648 | 171,648 | 0% | 46 |
| Explore → Express | 899,241 | 588,520 | 34.6% | 275 |
| Explore → Escapement | 870,226 | 537,624 | 38.2% | 261 |
| Homes → Bakery | 145,792 | 145,792 | 0% | 56 |

The counts intercept geometry submissions before rasterization. A separate Chromium software WebGL render of the [Alma link](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma) compared 390 × 844 images at device scale 1. Eighteen of 329,160 pixels differed and the largest channel change was 4 of 255. A second rendered comparison followed the actual Villagers → Alma transition after restricting buffer uploads to the active index ranges. Sixteen pixels differed by at most 2 of 255. These comparisons isolate the visibility pass. New costumes and scenery change the total counts. Measure again on the final combined build. Actual mobile frame times, heat and latency require hardware tests.

## Keep it safe

`test/watch-visibility.test.ts` exercises indexed and non-indexed geometry, complete picks between passes, changing sun direction, camera movement, shifted portrait framing, shared resources and custom draw behavior. Recheck rapid view transitions for missing trees or popping shadows whenever shadow size, controller framing, or batching changes. Compare CPU time spent repacking and uploading indices against GPU work saved on a physical device.

[Independent play review](critique.md) · [Hourvale](project.md) · [Review procedure](review.md)
