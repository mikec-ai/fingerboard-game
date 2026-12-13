---
type: Design Decision
title: Parallel art direction and engineering
generated:
  by: openai/codex
  at: '2026-12-13T02:59:58.954Z'
superbee_updated_by: openai/codex
---
# Parallel work on one movement

Give a change one clear owner and one shot that would expose a mistake. Keep the same camera, simulation time, viewport and browser for comparison. Each contributor can run `node scripts/watch-shots.mjs studio /tmp/my-review gears dial` to build and serve an isolated copy of the current checkout. Choose different output folders for each pass. Separate worktrees also isolate source edits. The [gallery guide](https://github.com/mikec-ai/fingerboard-game/blob/main/watch/SHOTS.md) gives commands for a standalone comparison.

## Choose the smallest shared change

| Area | One place to edit | Check |
| --- | --- | --- |
| [Mainspring](barrel.md), [gears](bridge.md) and [time dial](register.md) | `world/instrument.ts` fixes the center, touch area and close-up to each spindle | Move the camera, touch the physical part and follow the tour in both worlds |
| [Bell](chime.md) | `mechanism/beat.ts` drives sound and visible strikes | Watch the hammer at a quarter hour and hear the same three strokes at 1× |
| [Metalwork](machining.md) | `mechanism/machining.ts` turns profiles, bevels plates, adds vertex colors and joins parts | Inspect the blued bridge, the sky globe, the balance and a steel pivot |
| [Duties](duties.md) | `world/duties.ts` links a keeper to their tool, profile and mechanical department | Follow an active keeper and return via the corresponding part |
| [Faces](faces.md), [costume](costume.md) and [shading](actor-shading.md) | The shared rig and garment surfaces live under `people/` | Inspect Alma and Marta, then the two sisters at the oven |
| [Ground](ground.md) and [visibility](visibility.md) | The street and shadow batches live in `render/` | Follow the feet, check shadow contact, orbit, then tap the same roof |

A merge must keep gestures and both directions of travel between a keeper and a part. Inspect the same shots after merging. Run the repository tests and the Pages browser journeys. Record the defect, evidence and residual risk in the [review](review.md). The person doing the independent review should start with the opening screen and no explanation.

## What shrank and what grew

Compared with c1d2456 the browser entry fell from 424 to 370 lines. The style sheet fell from 20,054 to 17,632 bytes. Removing duplicate controls and selectors also exposed a tablet overlap. The archive uses a separate adapter. A shared metal pass replaced three independent batchers. In a second pass the balance, main wheels and orrery also adopted the shared tools. Mesh attribute and world-transform hashes of the sixteen balance meshes and sixteen orrery meshes matched at four sampled poses.

The runtime source in `src/watch` grew by 3,882 lines overall. The new hand-built models, props and authored schedules account for much of the growth. Favor an edit to a recipe over another implementation. Track whether one change reaches both levels of detail, multiple cameras and every relevant world. A new part still needs real geometry, a drive and a place to install it. The goal is for a change of finish, trading tool or camera to be a single edit.

[Hourvale](project.md) · [Independent review](mechanism-review.md) · [Extension guide](https://github.com/mikec-ai/fingerboard-game/blob/main/watch/README.md)
