---
type: Project Plan
title: 'Study 013 · One hinge, opposite marks'
generated:
  by: openai/codex
  at: '2026-12-14T04:08:15.241Z'
superbee_updated_by: openai/codex
---
# One hinge, opposite marks

[Study](../study-013.md) · [Model and comparison](../papers/precrease.md) · [Earlier proof](../012/frontier.md) · [Independent controls](controls.md)

## A five-site experiment

Open the single file crease/reset/demo/index.html without a network connection. The plotted line records world position vertically for each original site horizontally. The left side always moves, so world coordinates below the gold hinge reflect above it. The colored letters show what the turn would write. The five boxes below it show the retained signs after that turn or, if blocked, before attempting it. Replay animates a coordinate change. The graph makes no prediction about thickness, clearance, torque or physical stack order.

- Centered. Hinge positions 3, 4, 5 write site 3, then 2 and 4, then 1 and 5. Reverse the third turn to swap the opposing marks at 1 and 5. Both neighbors of 3 project to 4 before the final fold. The graph only touches 5 at site 3, which keeps its first sign.
- Shift left. Hinges 2, 3, 4 encounter site 0 on turn 3. On the infinite strip this is a prohibited crease. Cutting the strip at 0 and 6 makes 0 an endpoint and permits the turn.
- Shortcut. Try hinges 2, 4, 5, reset, 3. The infinite strip blocks the second turn at 0. On finite paper with all world senses M the first three turns produce MMVMM. A complete reset preserves these five signs while flattening the geometry. The fourth turn changes only site 3, giving MMMMM. The explanation below the figure derives the exact four versus five cost for this example.

The three fixed schedules permit a small display window. Before each illustrated legal turn and each first blocked turn, both omitted rays have no transverse crossing. Initially the left ray points toward negative infinity. After one turn both point toward positive infinity. General schedules would need explicit exterior-ray checks. This page is an illustration, not a search routine.

## Verification

From the repository root with its Playwright dependency and Chromium, run node crease/reset/demo/check.mjs. Set CHROMIUM to override /usr/bin/chromium. For an extracted copy pass the path to the saved HTML as the first argument. The test uses Playwright setContent on that exact file with networking disabled. Direct file URL navigation is administratively blocked in the test environment.

Fixed position tables independent of the viewer supply expected crossings and signs. For each viewport the checks cover 46 choices of schedule, boundary rule and legal turn senses, including 152 turn views. Invalid continuations are disabled. The initial tester incorrectly counted reversal on an already blocked turn. Since a blocked turn cannot be played, the corrected enumeration assigns senses only to the legal prefix and verifies the first blocked turn too.

On 14 December 2026 all checks passed at 320×720, 390×844, 844×390 and 1280×880 with simulated touch input, keyboard navigation, replay and no network requests. Inspected screenshots on portrait, landscape and desktop. The 1280-pixel test checks animated playback through the final turn. The others exercise reduced motion. No physical device result is claimed.

SHA-256 of index.html is a2c9676e5b107649ea32c997b64f4d1ea7ad9e5f12fd2dd424f1832b7ad606ee. SHA-256 of check.mjs is e109535cf98b90e353b649de59efe47469eb0f26b009a598e257de709a789533.
