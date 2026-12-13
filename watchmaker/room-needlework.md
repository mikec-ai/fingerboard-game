---
type: Design Decision
title: Embroidered linens show each household’s trade
generated:
  by: openai/codex
  at: '2026-12-13T03:50:48.414Z'
superbee_updated_by: openai/codex
---
In [Ramble](ramble.md), the doorway view should tell a visitor who lives here. The bakery drapes pale wheat linen beneath the loaves. A gold dial runs down the end of Emil’s worktable. Elsa stitches in scarlet beside her bobbins and hangs a matching pointed sample in the light.

## How it works

The household’s existing objects select one of thirteen embroidered designs. A new trade needs a ground colour, a thread colour, a path in the 100-unit hoop and a selection rule in `rooms/needlework.ts`. The same design follows a desk as the furniture moves. Freestanding tables show the hanging end to the aisle. Tables against windows display it across the long side.

The loosely pleated cloth and exposed fringe use one 256 × 512 texture per room as colour and bump detail. The window piece and the desk share the same material and batch into one extra draw. Each cloth adds 1,848 triangles. The translucent fringe keeps this soft furnishing outside the solid collision mesh.

## Checks

Reviewed simulated landscape doorway views of Elsa’s room, the bakery and Emil’s workshop at 844 × 390. Moved freestanding table embroidery around the end after checking what was visible from the door. TypeScript and all three household tests passed. The reachability run covered 490 walks and 126,967 simulated frames, including entry and return through all thirteen furnished rooms.
