---
type: Design Decision
title: The atelier around Hourvale
generated:
  by: openai/codex
  at: '2026-12-13T03:49:53.560Z'
superbee_updated_by: openai/codex
---
# The atelier around Hourvale

[Ramble](ramble.md) puts the camera down among the roofs. Keep a second scale in frame by surrounding the village and the walnut worktop with the room of the watchmaker.

## Landmarks

- A fanlight over the north casement frames the single setting sun, several rooflines and the first lit windows of the city beyond. The lateral windows catch the cooler light at the edge of dusk.
- A pair of full-height regulators read the same time as the village. Look south for the larger clock. The pendulums have two-second periods and different phases.
- A brass armillary sphere stands before each pair of side windows. Spare wheels, pendants and the ledger cases sit at different distances to give movement through the town a visible shift of perspective.
- The coffered ceiling closes overhead. A narrow overlap beneath the translucent worktop closes the view at the floor.

## Integration

Mount the group from `src/watch/ramble/atelier.ts` while walking and call its `update(seconds, minutes)` with elapsed simulation seconds and village minutes. The hour and minute hands are direct readings, with no independent wall clock. The painted sky stays at dusk. Use the existing village lens and stage disposal.

Each octagonal bay is built in its own coordinates, facing the centre. The wall plane is 58 units from the centre. The room clears a 30-unit radius around the village at street level. Vertex shading and five procedural canvas textures supply the light, dial art, books and city silhouettes. The room adds no shadow casters or light sources. Only the six moving assemblies need regular transforms. The complete backdrop occupies 14 meshes and 36,442 triangles.

## Review

I checked the isolated room in Chromium at a field of view of 64 degrees from (2.18, 2.4, 9), looking north, south, sideways and up, using the village optics. A ray sweep checked 1,080 directions across three viewpoints for opaque coverage. The geometry and clock angles passed the standalone checks. Retest both horizons when the town lens, bench fade or walk limits change. These isolated checks do not establish frame rate on a phone.

## A seal for the market square

The tower doors carry a brass orrery over both handles, with a lapis centre marked XIII. The amber jewel at lower left lights for the mainspring, the turquoise jewel at lower right for the balance, and the top ruby for the keeper. After all thirteen bells have sounded, the little stars around the inner rim join in a blue constellation. The seal reflects the progress passed in by the walk controller.

`src/watch/ramble/seal.ts` uses the tower placement from `town.ts` and elevation from the door in `landmarks.ts`. Adjust its mount with either of those transforms. The y stretch applies to placement alone to keep the face round. The back plate seats in the raised oak panels and its decorated front clears the brass handles. The seal adds five meshes and 6,768 triangles. I checked all sixteen input combinations across a hundred frames each and rendered the tower at street distance and up close.
