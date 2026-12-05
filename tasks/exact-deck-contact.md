---
type: Task
title: Tune measured board contact and practice speed
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T04:09:08.870Z'
superbee_updated_by: openai/codex
---
Verify near-tip, center, and off-center deck touches on physical phones. Compare their applied impulses, amplitude and rotation while keeping playback rate out of the force calculation. Use the close overhead board as the primary test surface.

The overhead release projects pointer hits onto the playable deck mesh and records deck-local x and z. The 120 Hz model now varies pop leverage and lateral roll with those coordinates. Quarter through full speed changes the clock multiplier while the physics step stays fixed. Local touch automation verified contacts and stance. The current geometry and force mapping are approximate and need measured physical references.
