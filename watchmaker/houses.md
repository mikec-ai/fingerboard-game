---
type: Design Decision
title: Handcrafted cottages around the clockwork
generated:
  by: openai/codex
  at: '2026-12-13T02:27:57.205Z'
superbee_updated_by: openai/codex
---
The village uses seven cottage designs with shared miniature construction details. A striped shopfront and a counter of loaves identify the bakery. The other houses vary in width, eave height, plaster, shutter color, flowerboxes and chimney position. Alternating courses of individual clay or blue slate tiles give the roofs texture from above.

Each cottage stands on the ground plane with the entrance facing forward. Shared materials support geometry batching across the village. The light material marks the window panes for the night cycle. An empty smoke marker above the flue locates the chimney plume.

The bakery uses 2,832 triangles and every other style uses fewer than 2,600. All seven share 17 material instances.

## Entering a household

Each of Hourvale’s twelve houses now has its own arrangement. The bakery also has a dedicated room. The same kit makes 27 variants for the three inner-watch families. Compare [Alma’s home](https://mikec-ai.github.io/fingerboard-game/watch/#cottage), [Rosa’s hearth](https://mikec-ai.github.io/fingerboard-game/watch/#cottage-9) and [Sula’s room](https://mikec-ai.github.io/fingerboard-game/watch/?w=1#home-1). The household buttons follow the associated people. Enter from a person’s profile and leave to recover the tracking shot.

`world/homes.ts` composes furniture, personal objects, lighting and camera framing through shared plans. Extend `rooms/` for a new object, then test support, clearances and room boundaries in `test/watch-homes.test.ts`. A two-room cache keeps visits bounded. The reunion figures stay in the parent story when a room is evicted. Watch for clipped furniture on a phone, empty walls and props that promise an interaction the game does not yet offer. The [review](critique.md) sets a standard for making a room a place to discover a clue.
