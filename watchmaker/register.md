---
type: Design Decision
title: Reading the enamel time dial
generated:
  by: openai/codex
  at: '2026-12-13T02:42:09.690Z'
superbee_updated_by: openai/codex
---
# Reading the movement

[Visit the time dial](https://mikec-ai.github.io/fingerboard-game/watch/#dial) and look for the open circles in the blued hands. The short hand marks the hour, the longer hand reaches the railway minute track, and a red sweep hand measures seconds. The numeral at noon is fired red and the numeral at four is the traditional watchmaker’s IIII. A compass star sits below the staff. The guilloché field uses two offset families of scallops. Look for their changing reflections under the hands.

## How to extend it

The model lives in `src/watch/mechanism/register.ts`. It reads the same continuous village minutes as the interface. Divide by 720, 60 and 1 for the three turns, clockwise about the vertical staff. The display shares the selected watch’s accelerated time. On pause the hands hold their position. The hand angles come from the village clock rather than a physical train of twelve-to-one reduction gears.

The applied numerals, hour pips, coin edge and three pointers have actual depth. The tiny marks and central rose pattern share a 1024 pixel color and relief texture from `mechanism/register/enamel.ts`. The complete dial uses twelve mesh batches with 13,772 triangles before shadow passes. Keep the fingers of the hands on distinct layers. Test a quarter turn, midnight rollover and fractional minutes with `node --experimental-strip-types --test test/watch-register.test.ts`.

## Review notes

The original 311 degree wheel center put the moving railway across the upper part of the dial. The corrected center at x −9.75, z 11.215 sits outboard of the wheel clear of the tracks. Geometry, picking and the camera all use the same instrument plan. Compare the full watch and the close view. At the unobstructed 10:10:40 pose both hands are legible. At four o’clock the minute and sweep pointers briefly coincide, as they should. Judge the motion at ordinary speed before accelerating. The initial inspection used software WebGL in Chromium.

[Hourvale](project.md) · [Review protocol](review.md)
