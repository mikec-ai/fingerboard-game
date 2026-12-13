---
type: Design Decision
title: The winding barrel and mainspring
generated:
  by: openai/codex
  at: '2026-12-13T02:42:53.447Z'
superbee_updated_by: openai/codex
---
# The winding barrel

[Inspect the mainspring](https://mikec-ai.github.io/fingerboard-game/watch/#spring). During a winding contribution the fluted stem turns on the right. Follow the small brass crown wheel to the twenty-tooth sunburst ratchet. The dark click on the opposite side lifts and settles as a tooth passes. Its task is to hold the winding arbor against reversal. The larger outer drum keeps turning beneath them. Look for the stud where the ribbon ends just inside the engraved ring. The [balance spring](https://mikec-ai.github.io/fingerboard-game/watch/#balance) elsewhere on the watch serves a different purpose. It governs the beat.

## Construction

The [first engaged wheel](gear.md) carries this open drum at 22 degrees. The drum matches its 48-second turn. One winding contribution turns the ratchet through two teeth. A ten-tooth wheel moves in the opposite direction at twice the angular speed. The barrel follows elapsed movement time, the ratchet follows cumulative winding and the exposed strip follows the village reserve. One can inspect the same mechanism after seeking without replaying a history of impulses.

The outer fastening stays fixed relative to the drum. The ribbon tightens toward the arbor as the reserve increases. Varying the radial pitch compensates for the changed turn count. This is a kinematic illustration. The cutaway leaves the winding clutch hidden inside the arbor, and the simulation does not solve elasticity, torque or collisions between the three-dimensional teeth.

## Checks for an artist

Compare a full circle at elevation 1.1, yaw 0.39 and distance 11 against the oblique view at elevation 0.61, yaw −0.34 and distance 7.46. Verify that both chamfers catch the light, the darker side walls remain distinct and no part of the train enters the drum. The nearest point among 65,536 samples of the rail centerline was 3.414 units from the arbor. With a 2.26-unit barrel and a conservative 0.55 allowance for the track and cars, 0.60 units remain clear.

The isolated WebGL build included 18,516 triangles in eight meshes before shadow rendering. At five samples from empty to full, measured centerline lengths ran between 51.0003 and 51.0196 scene units. Run `node --experimental-strip-types --test test/watch-barrel.test.ts` to check the driven rotation, relative winding, anchor, reusable buffers and ribbon length. Geometry lives under `src/watch/mechanism/barrel.ts` and `src/watch/mechanism/barrel/`.

[Hourvale](project.md) · [Independent review](critique.md)
