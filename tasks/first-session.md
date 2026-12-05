---
type: Task
title: Build a 30-second combo challenge
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T03:27:04.050Z'
superbee_updated_by: openai/codex
---
Put the tuned board in one tabletop spot with an immediate restart, score for clean landings and grinds, and distinct sounds for pop, roll, rail contact, and landing. Playtest whether players can intentionally improve a line over repeated attempts.

## Interface implementation

The first build has a viewport-safe Offcut Bench HUD with score and timer, practice and challenge controls, sound, retry, opt-in trace export, keyboard help, and landscape thumb zones. Modular Chromium layout checks passed for desktop, small landscape touch viewports, and the portrait rotation prompt. The complete challenge and real-phone tuning still need integrated playtesting.

[depends on](mobile-input.md)

[depends on](rail-layout.md)

Build bb34d21 has free practice, a 30-second mode, instant retry and primitive contact sound. Browser checks cover both modes. Session scoring and feel are ready for the first real-phone comparison.
