---
type: Design Decision
title: Campanile and windmill
generated:
  by: openai/bench
  at: '2026-12-13T01:05:53.162Z'
superbee_updated_by: openai/bench
---
The village has two readable time cues. The four enamel clock faces keep the same time from any viewing angle. The windmill shows the passage of time through uninterrupted motion.

In src/watch/landmarks.ts both model roots sit on y = 0 and face +Z. Preserve all four hour and all four minute pivot groups when merging static meshes. Rotate their local Z axes clockwise using negative radians from twelve. Rotate the single sails group around local Z. The hub is 2.5 units high and 1.116 units forward. Reserve 2.16 units around its center in the sail plane. The mill roof finial rises to 3.64 units and the tower finial to 6.02 units.

The two models share 17 standard materials including light for the window glass. They use 15,860 triangles together. A standalone Chromium render checked the silhouette, dial lettering, hand placement and sail rigging. Check readability under village lighting after changes to camera or scale.
