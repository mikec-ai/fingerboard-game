---
type: Task
title: Score candidate physics against held-out runs
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T05:29:30.578Z'
superbee_updated_by: openai/codex
---
Build a repeatable comparison of peak height, airtime, orientation landmarks, wheel contact and per-trick classification against the held-out references. Keep synthetic probes and measured reference outcomes separately labeled. Run frozen tick inputs across quarter, half and full speed and across distinct render cadences. Use the provisional targets in the calibration goal and record any adjustment before evaluating a candidate.

[depends on](calibration-references.md)

## Scorer ready for real references

Run `npm run --silent physics:score -- path/to/corpus.json`. The report compares frozen tick inputs on the current tune with measured capture frame and scale intervals. It reports per-attempt strike, apex, catch and landing timing relative to takeoff, height, signed orientation and first-wheel agreement. It reports recognition by intended trick and false names on misses. It rejects fit/held-out splits that share a filming session or the same replay inputs and records hashes for the inputs and corpus.

The original thresholds remain 10% median airtime, 10% median apex height and 15 degrees median orientation error. Median orientation is calculated per attempt and then across attempts. Required metrics without measurements remain unverified. The synthetic demo exercises the format and cannot satisfy the real-capture targets. The block on measured results is the unretimed, calibrated footage and its paired inputs, rather than the scorer.

All 28 tests passed. The bench-06 and bench-07 synthetic browser traces still replay exactly. The scorer is on the shared physics branch.

[Scoring revision](https://github.com/mikec-ai/fingerboard-game/commit/e03b22d)
[Synthetic corpus example](https://github.com/mikec-ai/fingerboard-game/blob/e03b22d/test/fixtures/calibration-synthetic.json)

Bench-08 adds an optional guide-onset frame interval. The calibration report now compares that event's timing and orientation alongside strike, apex, catch and landing. The input and its simulated impulses are independently recorded in replay.

[Guide scoring and replay revision](https://github.com/mikec-ai/fingerboard-game/commit/6d74620)

Bench-09 uses interpolated touchdown time in the airtime and contact timing metrics. The report can compare first wheels and deck contact on measured successful attempts and misses. Use the first physical ground contact as the landing frame interval even when the trick fails. Wheel and deck support have been checked against the rendered starter model. No physical observations were scored in this revision.

[Contact calibration support](https://github.com/mikec-ai/fingerboard-game/commit/75d3c32)

Bench-10 can compare a filmed flick frame interval and optional deck-local contact bounds in millimeters. The input measures the last visible contact and estimates impulse from the swipe. The fixed fitting and held-out thresholds are unchanged. Actual timing, surface location and leverage still need a calibrated capture of the physical trick.

Bench-11 accepts optional measured catch-position bounds in deck-local millimeters. Replay records the exact sampled touch and the resulting pitch, roll and yaw rate changes. The synthetic 360 replay exercises timing and position comparison. The phone-test baseline and real footage collection are recorded in the corresponding tasks.

[Catch measurements and synthetic example](https://github.com/mikec-ai/fingerboard-game/commit/7d56f1f)

Bench-12 adds optional real scoop-frame labels and deck-local rear-finger position bounds. The report also compares landing displacement along and across the deck's takeoff heading. The synthetic 360 flip exercises those measurements. A calibrated overhead clip can provide horizontal trajectories, while a synchronized side clip can provide pitch and contact timing. The physical-reference corpus and phone feedback are pending.

[Scoop calibration and replay](https://github.com/mikec-ai/fingerboard-game/commit/87bda70)

### Variable acquisition frame times

An optional `captureTimesMs` map supplies known acquisition timestamps for the labeled frame endpoints. The report derives its contact and airtime intervals from that map. It validates coverage and increasing timestamps and records which timebase each attempt uses. Constant-rate captures can use `frameRate`. The frame review command reports presentation timestamps and a source digest to help verify the footage before assigning acquisition times. All 38 tests and the build passed.

[Timestamp scoring and frame review](https://github.com/mikec-ai/fingerboard-game/commit/0a87975)

### Pop phases and grounded misses

The scorer accepts an optional interval for the start of the sharp wheel pivot and bounds for the fingertip's deck-local position. Side-only footage can supply the longitudinal coordinate. Films that show a press but no takeoff can still verify the observed phases. Occluded phases remain unscored. Report pivot-to-strike and strike-to-takeoff intervals where both endpoints are observable, using the acquisition timebase and the simulator's 120 Hz ticks.

All 41 tests passed locally. The synthetic examples verify the success sequence and a grounded miss separately. The provisional physics thresholds are unchanged. No real records were scored, and the current physics tune remains bench-12. Use calibrated, unretimed close side footage that keeps the wheels, bench, and fingertip visible through the attempted snap.

[Scorer revision](https://github.com/mikec-ai/fingerboard-game/commit/cb60c68)
[GitHub Pages CI](https://github.com/mikec-ai/fingerboard-game/actions/runs/47484063387)
