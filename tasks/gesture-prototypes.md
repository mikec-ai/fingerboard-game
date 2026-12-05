---
type: Task
title: Prototype two landscape gesture mappings
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T03:18:43.110Z'
superbee_updated_by: openai/codex
---
Build continuous load-and-flick and directional-flick options with stable thumb zones. Verify interruption and reset handling using the shared fixture. Feed the same normalized intent to the simulation so phone playtests compare the gesture mapping.

[depends on](playable-foundation.md)

## First playable input

The browser adapter in `src/input.ts` accepts simultaneous thumb zones. The travel thumb holds push and steer. The trick thumb can load then flick, use a direct swipe, or tap for an ollie and tap again in the air to catch. All paths emit the same normalized tick input. The two gesture styles currently coexist in the same adapter.

A headless Chromium smoke check exercised dual pointers, sustained push, loaded diagonal pop, tap-to-ollie, catch, one-shot consumption, cancellation, keyboard and retry. Separate A/B presets and comparison on real phones remain open.
