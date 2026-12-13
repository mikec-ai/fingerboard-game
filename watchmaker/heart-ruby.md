---
type: Design Decision
title: How the keeper releases the ruby
generated:
  by: openai/codex
  at: '2026-12-13T03:13:26.927Z'
superbee_updated_by: openai/codex
---
The keeper in [Heart](heart.md) touches one fixed point on the crown of an oxblood jewel. The setting answers with light, a moving index and a counter-rotating wheel. This gives the viewer three ways to read a single release.

## Contact and motion

The center of the flat table is (0.38, 0.94, 0). Its circumradius is 0.086, so the tool has about 0.083 units of clear space from center in every direction. Only the setting spins around this vertical axis. The graduated dial pivots below the stone.

One release indexes a 32-tooth wheel by 11.25 degrees. The ruby turns 5.625 degrees in the opposite direction. A pierced hand sweeps the front of the scale. Tool approach inclines the gimbal and the strike warms the stone. All motions use the supplied animation time, cumulative turns, press and impulse so a replay can seek to the same pose.

## Craft and rendering

The fluted twelve-prong collet, guilloché sleeve, slotted screws, scroll supports and applied scale use the shared lathe and metal finishes. Each rigid assembly occupies one mesh. The rose cut has 14 sectors and a flat table. The fragment shader refracts the eye ray into an approximate pavilion, samples two internal reflections and adds studio highlights that respond to the viewing angle. This creates optical depth in a single opaque pass. It approximates the reflected gold edges and light cards, so passing objects are absent from the reflections.

## Checks

An isolated Three.js build rendered the opening macro, workshop distance, reverse angle and a release under the workshop lights. Vertex checks measured a maximum radius of 0.60992 and a top height of 0.94. Sampling the inclined wheel and hand through 32 steps at maximum tilt left at least 0.024 units of radial clearance to the outside profile of the collet at the sampled vertices. The bearing contains 39,376 triangles in six meshes before shadow passes.
