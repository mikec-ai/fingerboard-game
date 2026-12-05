---
type: Task
title: Collect and label real fingerboard reference runs
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T04:29:56.665Z'
superbee_updated_by: openai/codex
---
Find or capture footage with known timebase and scale. Label multiple successful and failed flatground ollies, nollies, kickflips and heelflips. Use side views for height and pitch and overhead views for rotation. Save source, stance, direction, pop end, labeled contact events, measurement uncertainty, and permission status. Hold out a group of runs before fitting. Evaluate the first 360-flip samples separately as a combined-motion reference.

## Frame labels and scale

Capture original files with a locked side camera at 120 or 240 fps. Keep a vertical ruler in the board's plane and record the measured deck length. Put a small visible center mark on the board's side to compare its height above its own resting position with the simulator's deck origin. If available, synchronize a second camera above the board using a shared visible moment so yaw and roll landmarks refer to the same attempt.

Save frame indices or source timestamps for load onset, wheel pivot, deck strike, unsupported takeoff, apex, finger catch, and wheel recontact. For each contact, note the last frame before the change and the first frame showing it. Use those bounds directly as uncertainty. Label occlusion or absent events explicitly. Check for retiming or duplicate frames. Record scale uncertainty separately and keep attempts grouped by filming session when splitting data into calibration and held-out groups. Include weak presses, toe-side and heel-side placements, and missed catches in addition to successful repetitions.

## Source scouting

Mike Schneider describes filming *Focusing* at 240 fps. This makes it a candidate for reviewing the order of contacts and finding potentially useful clips. An edited upload can change cadence and lacks a verified calibration scale, so no attempt from it has entered the measured corpus. The original footage and setup dimensions would need verification before using it for time or height scores.

[Original creator's description](https://www.youtube.com/watch?v=3lVcufCb-5M)
