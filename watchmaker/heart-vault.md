---
type: Design Decision
title: The escapement chamber and its working train
generated:
  by: openai/codex
  at: '2026-12-13T03:12:04.539Z'
superbee_updated_by: openai/codex
---
[Heart](heart.md) puts the keeper at the center of the watch, framed by a working escapement, a chapter ring and a jewel bearing.

## Mechanism

The chamber in `src/watch/heart/vault.ts` takes elapsed seconds, the fractional count of released teeth, and the contact impulse. Each release unlocks one of 18 saw teeth and rocks the opposing ruby pallets. The train holds its phase between releases. The 44-tooth wheel drives a pinion of 24 teeth and a crown of 26 using shared pitch and the same tangent alignment as the [bridge](bridge.md). The contact starts a traveling wave across the distant pilot lights.

The platform uses a separately polished insert and soft, painted contact under both soles and the pedestal. Adjust those footprints in `vault/bezel.ts` if the keeper's stance or the bearing moves. The lamp halos use one depth-tested additive mesh. A physical bulb remains in each chapter socket for offline renderers.

## Verification

The environment contains 136,930 triangles in 16 meshes before shadow passes. A local geometry check found finite vertex attributes. In 200 sampled poses the driven wheels kept their tooth ratios and held position when only the clock advanced. Checked the default camera and oblique views in Chromium, including a combined keeper and ruby pass.
