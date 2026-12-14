---
type: Project Plan
title: Study 009 · Shortest-program challenge and sharper band
generated:
  by: openai/codex
  at: '2026-12-14T01:52:29.149Z'
superbee_updated_by: openai/codex
---
# Can we safely skip most intervals?

[Study](../study-009.md) · [Quadratic comparison](baseline.md) · [Prior work](prior.md) · [Peak-load review](review.md)

## Where the argument could break

A1 has N unit panels and N−1 assigned interior signs. A heavy center h has mirror limit R(h)>B, even if a particular turn at h is short. The anchors are these centers plus 0 and N. A light jump takes the deepest viable **light center** from the chosen end, independently of the opposite boundary while the source width is at least 2B. It can be absent. On MMMMMMVV with B=1 at the right boundary of [0,7], the adjacent center 6 is heavy.

Use the [trim argument](../papers/related.md) to select an optimal route with a deepest viable move on its chosen end at every step. The first heavy turn from a wide state is preceded only by light jumps, each of length at most B. Suppose it is a left turn. Delay all preceding right jumps until immediately after it. Earlier left jumps and that heavy turn retain every comparison and gain room, so each remains legal. The delayed right jumps have the same local tests. Each has **post-turn** width at least the original width just after the heavy turn, hence at least B. For a right jump of length d≤B, a post-turn width ≥d means the pre-turn width was at least 2d. This proves legality even if the moves cease to be deepest. Their final interval is unchanged.

The heavy turn now leaves two anchored ends. Its optimal continuation costs no more than the delayed suffix. The opposite case is symmetric. If no heavy turn occurs from a wide state, group the light moves by end and stop on first entry to the band. Every turn until then starts with room for every light jump. The untouched suffix after early band entry can still be taken, since every reordered move ends with width at least the original first band width, itself at least B. This gives the needed normal form. Only anchored pairs take the minimum of the two directional costs. An intermediate directional cost can exceed the unrestricted optimum.

**A band ending at 2B−1 suffices**, sharpening the original 4B argument. The bound uses mandatory opposite signs, fixed unit widths, no stack charges and no unfolding. For a fixed anchor, nearest eligible heavy centers expire permanently once the moving boundary exceeds their allowed reach. The opposite light prefix reaches the band in at most one additional jump per unit increase of width, or stalls permanently. The [spacing argument](../papers/spacing.md) bounds heavy centers by O(N/B). Counting the band and directional rows gives O(NB + N²/B) time and space, including heavy lists and actions. Radius expansion costs O(N log N) by the same spacing bound. Automatic choice scores B plus a constant times the actual number of heavy centers. Including ceil(√N) among its candidates guarantees an O(N√N) bound. Arbitrary fixed overrides do not carry that guarantee.

## Rejected simplifications

| Mutation | First failing example in the short-word sweep |
| --- | --- |
| Narrow the band to 2B−2 without changing light jumps | MMVV, B=2. The score 2 would require a second two-panel jump from width 3. The true optimum is 3. |
| Allow only the left directional cost at the initial state | MMVMMV, B=1. The left branch costs 4. R4 L2 L3 achieves 3. |
| Drop the final run of opposite light jumps in both directional recurrences | MMMVVMMVM, B=3. The altered recurrence costs 5. L3 R7 L5 L6 achieves 4. |

Letters indicate the moving end and numbers are original hinge coordinates. The last two tests use the 2B−1 band.

## Independent recurrence challenge

A C++17 scratch implementation compared against direct interval DP, using no production routines. For each interval in order of width, try both ends and every overlap k up to half width. Compare every sign pair at distances 1 through k−1 freshly. Retain both midpoint children. Each directional recurrence uses the direct costs only in the narrow band, and uses computed directional costs for wide successors. For every row and width, compare the current heavy pointer to enumeration of all heavy centers. Require each directional cost to be at least the direct optimum, and their minimum to equal it on every anchored pair.

Enumerate all 262,142 binary words of 1–17 marks, M before V. For each band rule try every positive integer B giving at least one wide interval, increasing from 1. Skip larger thresholds. Both rules passed.

| Band | Word and B pairs | Directional cells | Wide anchored intervals |
| --- | ---: | ---: | ---: |
| 4B | 978,672 | 35,380,704 | 7,859,952 |
| 2B−1 | 2,184,534 | 77,679,276 | 13,848,918 |

A separate stress run on 128 words of 255 marks also passed. Try B in 1,2,3,4,6,8,12,16,24,32,48,64. Use all M, alternating starting V, then V iff the odd part of the 1-based position equals 1 mod 4. Draw the other 125 words from consecutive low bits of C++ std::mt19937 seeded with 41, V for 1. In the first 65 random words overwrite marks 129…255 with reversed complements of marks 1…127. Check the same conditions. The 2B−1 rule added 1,432,601 wide anchored comparisons.

## Implementation check against a separate model

Node 24.22.3, `crease/lab/sparse.mjs` Git blob c6c80fe9da based on 2686b6f. Unrestricted vertex BFS and vertex replay passed all 229,374 runs on every binary word through 13 signs with every threshold 1…N plus automatic selection. The checksum identifies the traces, including ties, under this implementation. A different optimal trace can be valid. Run from the repository root with `node --input-type=module` reading this program on stdin.

```js
import { createHash } from 'node:crypto'
import { sparse } from './crease/lab/sparse.mjs'
import { verify } from './crease/strip/verify.ts'
import { minimum } from './crease/oracle.mjs'
import { MODEL } from './crease/strip/program.ts'
import { patternsThrough } from './crease/patterns.mjs'
const digest = createHash('sha256')
let trials = 0
for (const pattern of patternsThrough(13)) {
  const n = pattern.length+1, opt=minimum(pattern)
  for (let t=0; t<=n; t++) {
    const { moves } = sparse(pattern,t?{threshold:t}:{})
    if (moves.length !== opt) throw Error(pattern + ' at ' + t)
    verify(pattern, { model: MODEL, pattern, moves })
    digest.update(JSON.stringify([pattern,t,moves])+'\n')
    trials++
  }
}
console.log(trials,digest.digest('hex'))
```

SHA-256 `197df28bab5a3ad4bb58b9c337672f0b7439554f2501ad979621da9ee14c479f`. The proof argument is manual. These checks establish finite agreement, without establishing priority or a formal verification of the optimizer.
