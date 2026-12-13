---
type: Design Decision
title: An articulated bronze hour bell
generated:
  by: openai/codex
  at: '2026-12-13T03:00:44.997Z'
superbee_updated_by: openai/codex
---
# The hour bell

Open [the belfry](https://mikec-ai.github.io/fingerboard-game/watch/#chime). Through a gilded stone arch the left pulley lifts its weight, the hammer to the right drops against the flared bronze lip, and the clapper lags the swinging bell. The tower clock below the railing uses the same village time. Rosa and her fellow keepers tend this department.

## Motion and workmanship

A test stroke falls at the start of every game minute. Every quarter hour has three strokes instead of one. The hand-built linkage is a visual reconstruction. Its analytical pulses show contact and recoil. The rope remains a straight run and the weight and hammer are driven by the same phase. The [sound bank](sound.md) and the hammer share one strike phase in `mechanism/beat.ts`. The exercise does not model impacts, acoustic resonance or rope dynamics.

The campanile in `landmarks.ts` keeps its stonework, crest and rails in the static town. `render/batch.ts` extracts the complete `Chime` rig before merging. `mechanism/chime.ts` builds a hollow lathed bell and five additional assemblies with color in the mesh vertices. In this implementation the moving assembly has six meshes and 7,428 triangles before the shadow pass.

## Review

On the development build I inspected the original and updated arch from the same camera. A run over 86,400 frames at 24 Hz covered an hour-long village day at normal speed. I observed 1,632 hammer strokes and finite transforms throughout. Across 101 phases of one stroke the closest sampled hammer vertex reached within 0.000017 scene units of the bell profile at impact. Recheck visibility through the arch and the hammer contact if the suspension point, tower proportions or silhouette changes.

[Hourvale project](project.md) · [Landmarks](landmarks.md)

## Island bells

Open [the island bell](https://mikec-ai.github.io/fingerboard-game/watch/?w=1#chime) in a nested watch. Each island realm uses the same six-part rig as Hourvale. A fixed brass socket supports a fluted frame over the wheel at 184 degrees. Its sixty marks echo the dial. The hammer, clapper and suspended weight move with the current watch's clock.

Both the lens and the mount use the wheel’s actual center from the movement plan via `world/instrument.ts`. The support merges into the island’s two existing metal batches. The inner bell adds six animated draws before shadows. If the rear wheel moves, update the spindle selection and check the sightline, axle clearance and rope guides together.

I inspected the island approach in Chromium at 390 × 844, 844 × 390 and 1000 × 680. A separate sweep of 245 first- and second-generation watch plans found exactly one chime immediately after the dial in every case.
