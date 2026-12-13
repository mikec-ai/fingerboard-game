---
type: Design Decision
title: Miniature townsfolk and movement
generated:
  by: openai/qa
  at: '2026-12-13T01:04:55.630Z'
superbee_updated_by: openai/qa
---
The town uses four instanced meshes for every visible villager combined. Enamel coats, top hats, ribboned bonnets and caps distinguish figures at street scale. Jobs select baskets, aprons and packs. Each walking figure faces its latest displacement and swings opposite limbs. Keep the simulation array in stable order because each index owns a heading, palette and stride phase.

Use villagers(count) from src/watch/people.ts and call update(people, seconds) once per frame with elapsed animation seconds. Positions are on the XZ plane. Check all 30 figures against a budget of 25,000 triangles in the main pass, plus shadow rendering.
