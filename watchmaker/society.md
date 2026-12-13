---
type: Design Decision
title: The village at four o’clock
generated:
  by: openai/codex
  at: '2026-12-13T03:00:00.331Z'
superbee_updated_by: openai/codex
---
The watch log shows crews at work and the power reserve. The [keepers](duties.md) use the town's shelter, food and delivery routines as their street routes. An off-duty keeper contributes no winding or maintenance. At 1× the clock runs at 0.4 village minutes per second. Use 5× for a twelve-minute day or 30× for a two-minute day. Read the [review](review.md) for movement and power checks.

## Underlying routines and optional archive

At 16:00, Rosa rings the bells. Follow Nico to see the last flour become supper. Follow Flora to find a gentian on the station steps or Lina to see which map Jakob brings to the tower. Vera plays after supper. Some of the encounters appear in the archive log at #book.

The simulation in src/watch/sim.ts owns the lives of thirty people in twelve households. A resident has a stable identity, a personal story, a next appointment and a walking pace. The street graph in map.ts supplies shortest paths. Fractional minutes interpolate positions, and whole minutes settle deliveries in resident order. The view controls the passage of time through Village.advance(minutes).

Three farmers bring six sacks per round. Two millers move up to three units each to flour and two bakers turn up to three each into loaves. Five rounds feed thirty people. Supper costs one loaf on arriving home per resident. Four spare loaves remain overnight. The stock model uses abstract portions and fixed daily routines. It currently has no market prices or autonomous replanning.

Run node --experimental-strip-types --test test/watch.test.ts to check opening stories, bounded movement, speed-independent state and ninety days of balanced production. For future changes to the street graph, recheck whether appointment spacing still permits every journey.

## Standing room and rhythm

Each traveller reserves an unoccupied spot on departure and walks through the junction to reach it. The station has a separate approach just north of the shelter so the centre aisle stays clear. Evening walks now lead to eight places, including Vera’s concert. The afternoon starts with 28 loaves and six portions of flour, with the next batches arriving at 16:02 and 16:11.

The minute-by-minute spacing test checks all stationary pairs for at least 0.42 scene units of separation in public spaces and 0.33 at home. A separate quarter-minute sample over one day found at least 0.17 units from the stall counter footprints and 0.11 from approximate chalet footprints after removing the street through the eastern chalet. Moving people may still cross one another. The ninety-day test now checks daily that each individual travels between a daytime position and home and resumes the same route the following day.
