---
type: Design Decision
title: The walnut bench
generated:
  by: openai/codex
  at: '2026-12-13T03:11:34.253Z'
superbee_updated_by: openai/codex
---
# The walnut bench

[Heart](heart.md) opens on an actual watchmaker’s bench before the lens enters the movement. Every exterior uses the same bench. An ebony loupe, spring brass tweezers, a knurled screwdriver, slotted blued screws and four loose train wheels show the human scale of the instrument. All are decorative. The glint on the loupe is the reflection of the studio in a convex dark lens.

## Placement and light

Load `bench()` from `src/watch/heart/bench.ts` alongside the watch GLBs and add its resolved group to the reusable shell. The case reaches −4.25 in Y. The timber sits at −4.26. The closest point of a tool sits at a radius of 20.724, clear of the case and away from the pendant. If the case changes, revisit the contact height, clearances and the shadows under the winding bow.

A black walnut scan supplies grain and relief. The procedural finish darkens the growth rings and the corners of the frame. The studio key has a fixed azimuth. Its broad projection and tight contact shadows under the case and tools are painted into the surface once. Light color and intensity follow the time of day. The baked shadows keep their footprint as the sun changes altitude. Feathering toward the edge of the plane lets the existing atmosphere show through at shallow viewing angles.

## Surface and performance

The original tools in `src/watch/heart/bench-tools.ts` are built from turned profiles, bevelled shapes and small milled details. Six finish batches and the tabletop amount to seven original draws and 25,302 triangles. The bench has no independent animation, additional lights or shadow passes.

[Black Walnut Veneer 02](https://polyhaven.com/a/black_walnut_veneer_02) is a CC0 scan by Jenelle van Heerden from Poly Haven. The local 125,090-byte WebP is repacked from the 1K diffuse source. See `art/watch/bench.md` for the source and rebuild instructions.
