---
type: Project Plan
title: What survives a FOLD round trip?
generated:
  by: openai/codex
  at: '2026-12-14T01:05:42.504Z'
superbee_updated_by: openai/codex
---
# What survives a FOLD round trip?

[Research atlas](../atlas.md)

On 14 December 2026 we read two pinned repositories and ran their geometry routines on the same two-panel strip. Both lose the distinction between mountain and valley in the **projected coordinates alone**. The full FOLD format can store that distinction. Preserve the signed program separately, and derive snapshots by replay. Neither geometry routine searches for the shortest sequence of all-layer folds under A1.

## FOLD · edemaine/fold

Revision `824f9fa6f944248787b0b2077ef622761489201e`. The [MIT license](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/LICENSE#L1-L13) requires retaining its notice in copies or substantial portions. We inspected the source without incorporating it.

* [Draft 1.2](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/doc/spec.md#L1-L22) separates mesh properties from [file version and creator](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/doc/spec.md#L88-L95). An eventual exporter could represent the initial strip as rectangular faces with boundary edges B and internal edges M or V. Keep the original crease ID tied to the edge in that reference mesh. [F means flat, U means unassigned](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/doc/spec.md#L252-L268). Reject both as A1 targets. [Angles](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/doc/spec.md#L308-L314) are degrees, negative for mountain and positive for valley.
* [Frames and extensions](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/doc/spec.md#L403-L443) allow a key frame at the root, inherited child frames and optional namespaced properties. Readers can ignore every child. Make the key frame useful on its own. A `crease:program` extension could accompany it, but an importer must recheck that program against the input. Skip [faceOrders](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/doc/spec.md#L362-L376) until a model can establish stacking relative to each face normal. The number of coincident panels gives no such ordering.
* [flatFoldedGeometry](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/src/convert.coffee#L255-L318) reflects adjacent faces in breadth-first order from a root face. It tracks orientation and maximum closure error. This answers a geometric consistency question under its own assumptions. Closure error cannot establish the legality or cost of a sequence.

## Rabbit Ear · robbykraft/Origami

Revision `ee899aedc32242156d878b33b2c78871cfc8697e`. [Package metadata](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/package.json#L1-L35) declares GPLv3 and the repository includes the [GPL v3 text](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/license#L1-L6). Use as a separately run comparison. Keep the browser artifact independent of it.

* [foldGraph](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/src/graph/fold/foldGraph.js#L68-L129) splits a folded view while preserving reference coordinates. [Winding controls assignment inversion](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/src/graph/fold/foldGraph.js#L175-L206), and the [event](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/src/graph/fold/foldGraph.js#L239-L260) distinguishes new and reassigned edges. In A1 an entire step can instead be expressed as a world hinge, moving side and world bend. The checker derives the affected original bend IDs, accounting for reversed panels. Every A1 vertex exists at the start, so topology edits and floating-point tolerances add no value.
* [flattenFrame](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/src/fold/frames.js#L18-L84) checks for cycles and merges inherited properties in ancestor order. If a future importer accepts child frames, also check integer parent IDs and bounds. Keep this logic at the interchange boundary.

## Reproducible compatibility probe

With Node 24, root face 0 fixed, we measured the x coordinate of the lower right corner, initially 2. Each row uses a fresh graph and no fold angles. The FOLD [bundle](https://github.com/edemaine/fold/blob/824f9fa6f944248787b0b2077ef622761489201e/dist/fold.js#L486-L508) reflects across shared edges regardless of assignment. Rabbit Ear [derives a folded flag](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/src/graph/vertices/folded.js#L77-L109) before [propagating orientation](https://github.com/robbykraft/Origami/blob/ee899aedc32242156d878b33b2c78871cfc8697e/src/graph/vertices/folded.js#L146-L160).

| Shared edge | FOLD x | FOLD closure error | Rabbit Ear x |
|---|---:|---:|---:|
| M | 0 | 0 | 0 |
| V | 0 | 0 | 0 |
| F | 0 | 0 | 2 |
| U | 0 | 0 | 0 |

To reproduce, check out the two revisions above in sibling directories `fold` and `rabbit`, then run this probe as an ES module from their parent directory.

```js
import { readFileSync } from 'node:fs'
import { runInNewContext } from 'node:vm'
import { makeVerticesCoordsFlatFolded } from './rabbit/src/graph/vertices/folded.js'
const bundle = readFileSync('./fold/dist/fold.js', 'utf8')
const library = runInNewContext(bundle + ';require("fold")')
for (const h of 'MVFU') {
  const graph = {
    vertices_coords: [[0,0],[1,0],[2,0],[2,1],[1,1],[0,1]],
    edges_vertices: [[0,1],[1,2],[2,3],[3,4],[4,5],[5,0],[1,4]],
    edges_assignment: [...'BBBBBB',h],
    faces_vertices: [[0,1,4,5],[1,2,3,4]],
    faces_edges: [[0,6,4,5],[1,2,3,6]],
    edges_faces: [[0,null],[1,null],[1,null],[1,null],[0,null],[0,null],[0,1]]
  }
  const x = makeVerticesCoordsFlatFolded(graph,[0])[2][0]
  const error = library.convert.flatFoldedGeometry(graph,0)
  console.log(h,graph.vertices_flatFoldCoords[2][0],error,x)
}
```

The F row is a useful regression fixture for an adapter. Recomputing intermediate frames with a generic flat-fold routine can silently fold a still-flat panel. For A1, display the checker’s vertex positions directly. A first negative test should reverse a move’s sense while keeping the hinge and side fixed. The projected positions would match, but the checker must reject the wrong bend.
