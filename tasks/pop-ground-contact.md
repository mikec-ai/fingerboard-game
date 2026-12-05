---
type: Task
title: Model fingerboard pop from wheel pivot and deck strike
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T04:24:04.016Z'
superbee_updated_by: openai/codex
---
## Model

Use the real deck profile, wheel locations, mass, and inertia. At application input, record the finger's deck-local contact point, motion, and release timing. Most touchscreens do not report reliable force, so estimate a continuous load from motion and contact timing. Never use the gesture to request a trick or select a takeoff speed.

Apply load where the finger touches. The board should rock on the rear wheels, rotating the tail down until the deck contacts the bench. Resolve the ground reaction at the actual hit point. Track the subsequent loss of support independently. Let a releasing finger stop applying downward load, and let the second finger guide, flick, or catch through its own moving contact. Use equivalent geometry at the nose for nollies.

## Verification

At first record onset of loading, last wheel support before the strike, tail contact, liftoff, apex, catch, and first wheel touchdown. Record pitch at contact and takeoff alongside height and time in the air. First compare a weak press, tip press, inboard press, early versus late release, and centered versus offset press. A held-down press should settle and rapid loading can pop. Include misses and compare regular, goofy, and nose-pop mirrors. Use a continuous sweep of positions to catch discontinuities at zone boundaries.

Measure timing, pose, and repeatability from calibrated high-speed side and overhead footage. Label contact uncertainty and keep held-out runs. Synthetic replay first checks that the contact sequence is causal and repeatable across playback and render rates. Later compare mobile playtest feedback about when the board feels loaded and whether the same technique transfers from the real board.

## Current state

The bench-06 prototype corrects the sign of tail preload. It still applies lift from input strength on release, so tail strike and flight do not yet emerge as separate contact events.

[Prototype revision](https://github.com/mikec-ai/fingerboard-game/commit/c06d797)
