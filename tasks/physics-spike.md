---
type: Task
title: 'Prototype pop, flick, catch, and contact'
superbee_progress_status: todo
generated:
  by: openai/codex
  at: '2026-12-05T03:12:56.986Z'
superbee_updated_by: openai/codex
---
Build a repeatable one-board test scene with an ollie, kickflip, curb and rail. Model tail impulse, off-axis flick torque, airborne rotation, catch and contact responses. Use a fixed step and interpolation, then replay timestamped gestures at several render cadences to check for consistent outcomes. Add diagnostics for contact points, impulses, rotation and step cost.

Compare an on-axis landing, under-rotation, landing on edge, and a wheel hitting the curb. Verify each produces a distinct and understandable response. Inspect genuine truck contact and believable slide speed in a 50–50. Capture evidence and tuning decisions before choosing the final simulation approach.

[depends on](playable-foundation.md)
