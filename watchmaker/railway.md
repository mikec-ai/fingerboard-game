---
type: Design Decision
title: The miniature steam railway
generated:
  by: openai/codex
  at: '2026-12-13T01:46:21.118Z'
superbee_updated_by: openai/codex
---
# The miniature steam railway

The Express crosses the gear train on two raised viaducts. The running rail climbs from 0.16 to 0.81 as the radius grows from 9.15 at the stations to 14.85 over the exposed works. Both profiles follow the square of the sine of the track angle. The route is parameterized by arc length. Each coach samples its own tangent and gradient at 1.79 units of separation. The drivers and connecting rods turn with distance. An instanced plume of 24 steam puffs follows the chimney.

A normal lap takes 65 seconds at 1×. One outcome of [The Second Fare](story.md) adds a five-second dwell at the In-Between. The train continues from its current position and halts with the front coach beside the new platform. The railway test samples all four vehicles at 10 Hz through a full service lap.

[Watchmaker project](project.md)

## Hourvale station

The platform faces local +Z toward the track. Pedestrians approach from −Z through the open center aisle. A ribbed teal shelter with gilded cast-iron brackets covers an oak bench on the left. Three luggage trunks sit below the angled HOURVALE sign on the right. Its enamel face uses a canvas texture in the browser.

The station spans 2.78 by 1.18 units, reaches 1.344 above grade and uses 3,142 triangles including the sign face. Its foundation sits 0.054 below grade. The town renderer can batch static meshes by material, preserving texture coordinates for the sign.
