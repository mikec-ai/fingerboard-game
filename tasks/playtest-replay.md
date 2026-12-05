---
type: Task
title: Capture and replay a phone playtest attempt
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T03:27:03.342Z'
superbee_updated_by: openai/codex
---
Add a build ID, fixed reset, and opt-in export of the last run. Replay one supplied attempt with the matching build and compare takeoff, catch, rail contact and roll-away under multiple render frame schedules. Record example feedback in the playtest plan.

[depends on](physics-spike.md)

[depends on](playable-foundation.md)

Build bb34d21 exports local tick-indexed input and physics events. The Node replay CLI reproduced a Chromium-exported run exactly. A run captured on a real phone and cross-browser/playtest comparisons remain open.
