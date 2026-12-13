---
type: Design Decision
title: Turning the crown and finding resonance
generated:
  by: openai/codex
  at: '2026-12-13T03:39:23.255Z'
superbee_updated_by: openai/codex
---
[Ramble](ramble.md) gives walkers two maintenance jobs at the edge of the watch. Each uses the actual movement shot. The overlay leaves the central jewel, spring and wheel visible.

## Wind the mainspring

Drag clockwise on the engraved crown or turn a circle over the movement. The control accepts any initial angle. Lifting and changing grip leaves earned rotation in place. Motion through the hub begins a fresh grip. Reverse movement can lose at most one tooth. Tapping the crown or pressing Right advances 30 degrees.

A complete revolution delivers three winding strokes at 120, 240 and 360 degrees. Each calls the existing power service for four clicks. The scale shows degrees of rotation, independent of the power reserve. The slipping clutch still protects a full spring.

## Tune the balance

Move the regulator until the blue trace coincides with the gold one. Directional feedback indicates whether to speed up or slow down. Three consecutive steady beats confirm the adjustment. Drifting out of tune resets the count. The read-only balanceError exposes the amount of mismatch on a scale from zero to one for the movement and sound.

Each station reports success once. Return or Escape leaves the workbench. Progress survives switching instruments during the same walk. The owner of the walk handles long-term discoveries.

## Independent checks

Five Node tests exercise angular wrap, the power queue, regrips, reversing, hand tremor, keyboard steps, resonance tolerance and refresh rates. An isolated Three.js build with the existing movement passed Chromium touch drags at 320 × 568, 390 × 844, 568 × 320, 844 × 390 and 980 × 756. Additional keyboard checks covered Escape, resuming work, reduced motion and disposal. These were simulated inputs. The full walk, audio mix, iOS Safari and response under a real thumb still warrant separate checks.
