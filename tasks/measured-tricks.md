---
type: Task
title: Recognize tricks from observed board motion and stance
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T04:09:09.606Z'
superbee_updated_by: openai/codex
---
Test a tail ollie, nose pop, switch ollie, kickflip, heelflip, partial rotation and a bail. Track which end popped and compare measured signed roll/yaw at a supported landing. Verify real scoop mechanics against the 360 flip benchmark before calling it playable.

The recognizer observes signed rotation, actual pop end, stance and a supported landing. Local tests cover ollie, nollie, switch ollie, kickflip, heelflip, partial rotation and missed landings. A 360-flip detection fixture is present. The physical scoop input and reference measurement remain open.
