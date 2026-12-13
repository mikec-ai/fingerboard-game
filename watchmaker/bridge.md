---
type: Design Decision
title: The wheel train and its two indicators
generated:
  by: openai/codex
  at: '2026-12-13T02:43:40.124Z'
superbee_updated_by: openai/codex
---
# The wheel train

[Inspect the transmission](https://mikec-ai.github.io/fingerboard-game/watch/#gears). Watch a single spoke of the large brass wheel. The two small blued hands should make just over seven laps while that spoke returns to the same place. Pause on a tip and check where it sits between teeth.

A blue openwork bridge supports a central ruby. Beneath the bridge a wheel of 32 teeth sits on the same axis as the main movement’s nine-tooth wheel at 52 degrees. Each side carries a 10-tooth pinion on a shared shaft with a 20-tooth wheel. Each 20 drives a second pinion with nine teeth and an indicator. The first mesh reverses rotation. The second reverses it again. The ratio between the input and each indicator is 32/10 × 20/9, or 64/9. The scales show rotation. The [time dial](register.md) shows village time separately.

`src/watch/mechanism/bridge.ts` builds one batch per arbor, a fixed mount and a jewel for a total of seven draws before shadow passes. It reads one shaft angle per frame, including after a seek or fast-forward. The teeth use an illustrative profile and analytic rotation. There is no rigid-body simulation of component forces or friction.

The original railway crossed the new mechanism near its pivot. Raising the sine term’s exponent in the horizontal route from two to ten left the station and the route’s widest points in place. The revised centerline comes no closer than 2.81 scene units to this arbor. `test/watch-bridge.test.ts` checks mesh phases, the angular ratio, mounting bounds, alignment to the primary wheel and each carriage at 2,049 points around the circuit. The route check reserves an extra 0.6 units around the spring, bridge and time dial for moving stock. This tests horizontal envelopes. Reinspect the view with a train at either side after changing the track or the wheel sizes.

[Hourvale](project.md) · [Mainspring](barrel.md) · [Time dial](register.md)
