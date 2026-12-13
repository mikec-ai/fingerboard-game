---
type: Design Decision
title: Independent review · Can I see what my finger changed?
description: >-
  The first two Heart builds, failed inputs, portrait framing, corrected
  releases and independent retest evidence.
generated:
  by: openai/codex
  at: '2026-12-13T03:20:37.934Z'
superbee_updated_by: openai/codex
---
# Can I see what my finger changed?

Independent play and art review of [Heart](heart.md), 13 December 2026. Builds index-BVa6BUpv.js and index-tcpmU69S.js, served locally from production output.

**Keep this direction.** The walnut bench, loose screws, loupe and tweezers establish scale on the opening frame. The ruby in the bridge gives the camera a destination. Inside, the two lenses, bent elbow, hanging key and silver point are legible in silhouette. A warm flash at the exact tip, the eye lighting in sympathy and the moving hand on the scale make one press feel specific. The pools of light below the clock tower give that act a destination in the larger world. This sequence sets a more demanding visual standard for the ordinary street portraits.

## What failed and what changed

1. **The release could be lost.** On the first build at 390 × 844 I tapped the stone at (290, 447), then See the town before the 0.66-second contact. The town lit up. The watch log stayed at 72%. Repeating with Set the ruby gave the same result. Waiting for contact before leaving yielded 76%. On retest at (271, 447), the revised controller kept the player inside the chamber when I invoked the town action early. The real button appeared after the stroke. It opened the town and the log correctly read 76%. Keep a test for the attempted early transition, then repeated taps during the stroke, then a single release.
2. **Portrait cut off the keeper.** The initial 390 × 844 chamber clipped the coat and the dial. At 9.04 seconds, the important contact shot, most of the keeper’s body fell outside the left edge. A separate actual WebGL frame confirmed it. On the revised build the full figure and bearing are visible in both the opening and contact frames. At contact the figure spans x = 18–270 and the bearing x = 162–378. I projected their mesh vertices at rest and at 7.35, 8.6, 9.04, 10.6 and 11.3 seconds for 320 × 568, 390 × 844, 430 × 932, 768 × 1024, 844 × 390 and 1280 × 720. All sampled poses fit. Keep the contact frame in the portrait baseline.
3. **Manual framing did not survive turning the phone.** On the first build, orbiting ten pixels in 844 × 390 before rotating to 390 × 844 left the keeper’s torso at projected x = −53. The revised resize path scales the camera relative to the new composition. Preserve the look direction and relative zoom when changing orientation. Include a second test that changes browser chrome height during a pinch.

## What should earn the next pass

- **Keep the action under the thumb.** In the intermediate 390 × 844 build, Tap the ruby occupied x = 178–282. Once the strike finished, Set again moved to 122–226 and See the town appeared at 231–339. A repeated press at x = 250 could therefore leave the chamber. The latest CSS and controller reserve the town button’s place. I separately exercised this layout with the actual markup, fonts and CSS across twelve viewport sizes. The target’s position and width stayed identical before and after the reveal. Short landscape layouts move the buttons to the side to clear the bearing. Repeating a press in the same spot should never switch scenes. Make the keeper’s next available action obvious without moving neighboring actions.
- **Let the jewel lead the cut back to town.** The shared red center is convincing on the way in. On the way out, carry the same ember along a real shaft, then wake the nearest lamp first. Let a muted viewer trace it to a single household before the wider pool of light spreads. Preserve the current final wide shot.
- **Distinguish release from cancellation.** A drag took control inside the chamber, and the cinematic overlay cleared. Before entering the chamber the gesture has no effect. Make the help text explicit about where camera control is available. Test interruption immediately before, during and after each fade. Check that a pause does not leave an apparently blank screen.
- **Review on physical phones.** I used Chromium touch events, selected rendered WebGL frames and geometric checks. The interaction sweep omitted rasterization between observations. The three screen states tested at twelve viewport sizes had reachable visible button centers. Thumb accuracy on a moving phone, iOS viewport changes, sound balance, frame pacing and thermal behavior remain open.

[Heart](heart.md) · [The keeper](heart-keeper.md) · [The ruby](heart-ruby.md) · [The chamber](heart-vault.md) · [The bench](heart-bench.md)
