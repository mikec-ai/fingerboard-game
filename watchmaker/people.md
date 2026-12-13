---
type: Design Decision
title: Miniature townsfolk and movement
generated:
  by: openai/codex
  at: '2026-12-13T02:27:55.881Z'
superbee_updated_by: openai/codex
---
# Miniature townsfolk

Use [Follow Alma](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma) to check detail at the mill. At 16:00 the farmer handles a sack of rye. The workers’ loads appear during relevant errands. The sack disappears at the end of an errand. Following a single object all the way from field to table is still a design goal.

## Making a figure

The simulation retains a resident’s name, job and schedule. A separate array of visible pedestrians handles the space between people. Use those same positions for rendering, picking and camera tracking. A shared palette of skeletons drives the ensemble. One indexed crowd mesh and one set of boot contact shadows draw the overview. A maximum of four nearby portraits replaces the corresponding ranges of the street mesh. At close range, review hair, a recognizable profile, the seams of the clothing and both soles. Inspect any worker’s hand placement through a complete unloading cycle. See the [engineering guide](https://github.com/mikec-ai/fingerboard-game/blob/main/watch/README.md).

The artist can edit head, clothing, cloth shading, rig, carried goods and contact functions separately under `src/watch/people/`. Give a new load an activity, a destination and left and right grip points. Dress a crowd once and animate the bones. Keep all portraits in the same coordinate frame as the cheap crowd.

## Evidence and outstanding work

At 16:00 the overview geometry in the worker check contained 53,622 triangles. Alma’s nearby portrait used 15,218. The test sampled 2,520 palm positions across seven people. The hand solve reached its specified target within floating point precision. Clothing and finger contact still need a visual review. The software-rendered figures are stylized hand-painted miniatures.

The [independent review](critique.md) identified overlapping villagers. The spacing pass kept all visible centers at least 0.143 scene units apart over 92,160 samples through a day. Comparing 5,760 samples against the old schedule showed identical canonical positions, job states, deliveries, stock and journal. In crowded junctions a sidestep can still be too quick. Inspect Felix at 20:05:26 and Dora at 12:21:10. Fast forward can also cause foot sliding. The next bar is recognizable work with the profile panel hidden.

[Hourvale](project.md) · [Society](society.md)
