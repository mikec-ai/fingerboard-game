---
type: Project Plan
title: Find your feet · Hourvale controls
generated:
  by: openai/codex
  at: '2026-12-13T04:28:53.483Z'
superbee_updated_by: openai/codex
---
# Find your feet

A player found [the first walk in Hourvale](ramble.md) glitchy and hard to navigate. Passing scripted trips missed turns made a little too early, aiming at a clock instead of its door, and a stick that moved to wherever a finger landed.

## Release checks

- Put one-tap choices for town and the machinery in reach from the first frame. Show the destination while walking. Pause immediately on a manual takeover.
- Leave the stick where it is drawn. The rest of the screen should let a player look around. Test release, interrupted taps and simultaneous steering with both thumbs.
- Make the service walk forgiving at bends. A held forward input should reach town. Preserve both branches. Check the rail contact from the earlier review.
- Pick what is visible, including the clocktower and planks. Keep walking corrections small and predictable, including at a low frame rate. Check arrival at the selected door, reversal, the whole quest and a return from the observatory.
- Record [input](ramble-input.md), [bridge](ramble-viaduct.md) and [review](ramble-review.md) findings. Replay on the public build and report what still needs a physical phone.

## What changed

The bridge now offers **Town square** and **Mainspring** on the first frame. Pick either to follow brass arrows with a named destination and a progress indicator. For manual control, hold the top arrow on the ring. Drag elsewhere to look. A touch used to stop travel cannot also start a new walk on release. The map has a path back to the service bridge in **All places**. Remaining repairs are offered after each one is finished.

The controls review reproduced three different sources of apparent jumps.

- **Picking** used to find the ground through planks and furniture. The picker now intersects the full rendered deck width, uses the visible scenery to occlude the floor and recognizes the tower and house facades. Tapping the clock at 420,100 and the tower at 420,125 on an 844 × 390 viewport leads to the square. A tap at 422,213 stays on the deck. The two bakery taps no longer send the player around a wall or table.
- **Turning** used to follow single grid corners and would compute a heading even for a zero-length route. The guide now looks ahead along the path, eases into the stop and allows one bounded turn per frame. The square to mainspring reversal dropped from a peak of 73 degrees in a 100 ms step to 11 degrees. Re-selecting the same framed destination leaves the view alone.
- **Movement** used an invisible lower-left walking region and a stick that moved under the thumb. The ring now stays in place. Its centre is neutral and its arrows work on press. A held forward input can follow the walkway down to the street, with room to steer at the fork. Repeating the uncorrected descent with generated geometry covered 1,785 starts across headings, frame rates and initial offsets.

## Review and release

[Controls revision ca9f680](https://github.com/mikec-ai/fingerboard-game/commit/ca9f6802ed3b49827ed5a3f010562a758a8bcc0b) · [GitHub Pages workflow](https://github.com/mikec-ai/fingerboard-game/actions/runs/49066372437)

The production build and 133 unit tests passed. The route replay now includes the three initial bridge taps and an unsteered walk into town, followed by the 462 outdoor routes, 26 interior crossings and two directions around the moon. All 490 routes passed in 217,123 simulated frames. On the compiled build, a Chromium touch replay checked both shortcuts, neutral takeover, a tap to stop, the bakery obstruction in both views, contact cancellation and the entire three-repair and thirteen-bell journey.

A separate replay emulated a 390 × 844 high-density display with 100 ms frame steps. An unassisted press on the top arrow reached the square. The drawing buffer width dropped from 780 to 546 pixels after sustained slow frames and returned to 780 on exit. The CSS width stayed at 390 and the stick stayed in place. This confirms the response to slow frames. It does not measure the frame rate on a real phone.

When reviewing by hand, first try a walk without reading the guide. Then press and release halfway down the ramp. The player should stop, look around without starting another walk and recover via a path, landmark or map. Review touch latency, aim accuracy, thermal behavior and camera comfort on hardware.

## Live check

GitHub Pages published [ca9f680](https://github.com/mikec-ai/fingerboard-game/commit/ca9f6802ed3b49827ed5a3f010562a758a8bcc0b) on 13 December 2026. Ten public scripts, stylesheets and textures matched the tested build byte for byte. A Chromium touch replay of the [public game](https://mikec-ai.github.io/fingerboard-game/watch/#walk) passed both quick routes, stick takeover and tap to stop. It also entered rooms, completed all three repairs, reached all thirteen bells from two sides of the moon, saved the discovery and returned. A separate review of rendered landscape frames on the compiled build checked the bridge, turns and arrival actions going to the square and back to the mainspring. Hardware feel still needs a phone check.
