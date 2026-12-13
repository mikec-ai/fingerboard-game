---
type: Design Decision
title: The audible escapement and strike train
generated:
  by: openai/codex
  at: '2026-12-13T02:59:59.442Z'
superbee_updated_by: openai/codex
---
Hourvale starts silent. The first sound gesture builds a small bank of four synthesized samples in Web Audio. A paired mechanical click alternates pitch, distant birds answer each other between 06:00 and 19:00, and short cricket phrases take over at night.

The movement now sets the rhythm. The bronze test stroke is audible when inspecting the [bell](chime.md). Every quarter the tower sounds three notes, audible at a lower level from the town. The hammer and bell sounds both use `mechanism/beat.ts`. The former hourly phrase belongs to the earlier story experiment.

Call `soundscape().toggle` from the sound button gesture. Pass continuous village minutes, pause state and the current bell view to the same instance each frame. Winding the crown adds a short ratchet sequence. Chime starts are spaced by at least 130 milliseconds in time lapse. A pause, hidden tab or sound-off gesture fades the sound. Resuming skips missed strikes.

The phase test verifies quarter boundaries, intervening minutes, rebound and midnight. Check tone, levels, latency and fast-forward on headphones and a physical phone.

[Hourvale project](project.md)
