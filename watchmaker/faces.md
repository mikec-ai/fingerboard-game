---
type: Design Decision
title: The keepers’ loupes
generated:
  by: openai/codex
  at: '2026-12-13T14:57:51.141Z'
superbee_updated_by: openai/codex
---
# The keepers’ loupes

The [ruby setter](https://mikec-ai.github.io/fingerboard-game/watch/#ruby) sets the visual standard for every keeper. Follow [Alma](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma) to see the same blued pivots, unequal jade loupes, gold trim and stitched band on a much smaller figure. The former human face, hair and hat builders have been removed. Street, room and portrait figures use the same mask design.

## Design and review

Every mask is assembled in `src/watch/people/head.ts` using a shared indexed lathe in `people/face/lathe.ts`. A trade changes the silhouette. Wheel fitters wear a fluted barrel, chime workers a flared bell and dial painters a porcelain dome. Precision work extends the loupe. Its side stays with the individual. The helmet ribs, graduated bezel, enamel crest, shoulder of the lens, speaking grille and side bearings are visible at portrait scale. Uniform dyes and metal pigments come from the same palette as the rest of the keeper.

In the first studio review both lenses looked like equally bright eyes. The next pass separated their apertures, added a long knurled barrel and gave each cheek a blued, bronze or porcelain plate. Frontal, side, rear and working views were reviewed in Chromium. At street distance keep the paired glass, trade crown and rim. Reserve the fine chasing for portraits.

## Checks

Both versions bind to the same neck and add no separate draw. A street mask uses 436 triangles. A portrait uses 4,598 to 4,774. A sweep of the thirty named keepers at both detail levels checked 113,302 vertices for finite attributes and all triangle indices for valid references. The new mask test checks normals, size, loupe continuity and geometry budgets across five trades. All eight mask, figure and shading checks passed.

See [the complete cast and movement pass](keepers.md).

## Earlier design record

### Portraits at the mill

Start with [Alma](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma). Turn until the face is lit and look under the lifted brim. In the first painted figures a dark bead stood for an eye and a hard band of shadow crossed the nose. The revised mesh seats both eyelids in a carved eye socket. A shallow iris disc sits behind the lash line. A blink drops the upper lid, raises the lower one and withdraws the visible surface of the eye. Select another neighbor to see independent timing. Watch a blink through the full cycle at normal speed and check that the eyes stay still when paused.

## Parallel ownership

* Shape and age live in `src/watch/people/face/planes.ts`. The face points along positive Z. Distances run from zero at the chin to one at the crown. More horizontal samples fit a nose or an eyelid while a cubic profile keeps the sides of the jaw smooth.
* Eyes, ears, brows, mouth and blink offsets live in `face/features.ts`. `face/locks.ts` lays swept locks over a common skull surface. Exposed hair and covered styles have separate silhouettes to keep wisps from piercing caps.
* `head.ts` joins the features and headwear into one indexed mesh. The garment maker binds that mesh at the neck. A material ID and a pair of vertical and depth displacements per vertex let the shader light skin, hair, fabric, metal and eyes and animate the lids. The distant mesh skips fine features. The head needs no separate draw call.
* Keep the [resident rig](people.md) and rendering code independent of a particular face. Check both the reunion and a street shot before changing neck height, hat clearance or jaw depth.

## Review notes

Compared twelve head studies in frontal, three-quarter and profile views. On the first pass the sclera was too bright, especially under directional light. The next version reduced the contrast, colored the iris and tapered both eyelid edges. The first hair study pierced the band of the farmer’s hat. Covered styles now retain the short temporal strands, with a higher front brim to expose the eyes. The complete blink also received a separate render.

The portrait of the farmer uses 5,344 triangles for head and hat, up from 4,264 in the earlier study. A sweep of 120 combinations tested both detail levels and two costume profiles over the thirty resident jobs. Positions, normals and blink offsets were finite. The four resident tests passed. These are stylized figures. The corners of a lip and the motion of an eyelid become subpixel details from the high camera. Judge expression from a close moving shot, then check posture and clothing silhouette at normal play size.
