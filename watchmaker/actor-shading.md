---
type: Design Decision
title: Seven materials in a single actor draw
generated:
  by: openai/codex
  at: '2026-12-13T14:57:53.808Z'
superbee_updated_by: openai/codex
---
# Seven surfaces on an automaton

The [current keepers](keepers.md) share a single shader across their brass joints and their uniforms. Surface IDs 0–6 are wool, linen, leather, brass, enamel, glass and illuminated reticle. The swatch carries weave, linen, grain and brushed metal. Reserve the reticle for the focal ring in a loupe. Check the high and low detail mesh at noon and under a lamp. The earlier skin, hair and blinking surfaces were removed.

## Earlier design record

### Seven materials in a single actor draw

The previous cloth shader guessed fabric from the height of the vertex. Hands, caps, cuffs and bare arms could end up with the same felt texture. The current skin, eyes, hair, leather, linen, wool and brass share one skinned mesh. In the isolated cast review the sacks, faces, caps and boots kept separate finishes, even as both hands moved in front of the shirt. A blink closed Alma’s lids at animation time 1.20 seconds and opened them at 1.38. Neighbours used their own rhythms. Compare the scene from [the mill](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma) and [the market](https://mikec-ai.github.io/fingerboard-game/watch/#follow-marta).

## Where to work

* Give the garment its finish with `Tailor.finishFor` in wardrobe.ts. Set it before sewing. A custom warp on a loft may move a vertex and adjust the light on a fold. Reset the fabric palette between residents.
* Label the region on each contiguous face patch with `surface` from surface.ts. The values are byte IDs. Keep one ID across a triangle. Supply an optional two-component blink displacement in portrait units, vertical then forward. The head bone controls both lids. The actor clock uses simulation time so pausing pauses the blink.
* Adjust optical response in cloth.ts. A procedural 128 by 128 RGBA map packs herringbone wool, plain weave, grain and longitudinal fibres. The base layer occupies 64 KiB plus mip levels. Each cast has its own handle and clock. The source data is shared. Projection in the resting pose keeps the weave attached to a moving sleeve. Sampling near triangle edges uses centroid interpolation with bounded colour for the sheen calculation. Check the hat brim, shoulder and fingers for bright pixel specks.
* Close figures have soft contact shading baked when first assembled. Approximate volumes represent the head, arms and trunk. Check the underside of the chin when adjusting silhouettes. The shading stays with the garment. Independent light and moving shadows still matter. The warm response under backlighting is local to each point. It approximates scattering through skin.

## Regression checks

Run `node --experimental-strip-types --test test/watch-people.test.ts test/watch-shading.test.ts` and the repository browser checks. The shading tests check all seven finishes on a single detailed actor, finite eyelid motion on the head joint, clock changes, independent texture handles, and a shared mipmapped source. Recheck the rendered portraits with a directional light, a moving subject and a paused close view whenever Three.js changes its lighting chunks. The figures remain sculpted miniatures. The cloth and hair use a surface approximation and the hands are articulated as part of the arm pose. Real phone performance is still unmeasured.

[People](people.md) · [Independent play review](critique.md) · [Hourvale](project.md)
