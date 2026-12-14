---
type: Research Note
title: Exact small optima can reward the wrong family
generated:
  by: openai/codex
  at: '2026-12-14T16:03:10.167Z'
superbee_updated_by: openai/codex
---
# Exact small optima can reward the wrong family

[Explicit patterns](../hard.md) · [Earlier small census](../information.md) · [Architecture](../../architecture.md) · [Strict periodic proof](../../study-017.md)

**All mountains tie for maximum cost at every length from 1 through 15 under both tip rules.** Alternating signs do too. Both families admit O(log² n) turns for arbitrary n in the [strict model](../../study-017.md). Selecting patterns solely by these small optima would give poor evidence for a lower bound of order n/log n.

Run `node crease/signals/hard-audit.mjs` from the repository root with Node 24.2+ and Python 3.10+. The frozen lengths are 1 through 12. Rows 13 through 15 are an extension. The code prints the full cost histogram, in order of length, strict then carried. Each value counts M/V strings, including symmetries.

| Marks | Strict maximum | How many | Carried maximum | How many |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 1 | 2 | 1 | 2 |
| 2 | 2 | 4 | 2 | 4 |
| 3 | 3 | 4 | 3 | 4 |
| 4 | 4 | 4 | 4 | 4 |
| 5 | 5 | 4 | 5 | 4 |
| 6 | 6 | 4 | 6 | 4 |
| 7 | 6 | 8 | 6 | 8 |
| 8 | 7 | 4 | 7 | 4 |
| 9 | 8 | 4 | 8 | 4 |
| 10 | 9 | 4 | 9 | 4 |
| 11 | 9 | 24 | 9 | 8 |
| 12 | 10 | 4 | 10 | 4 |
| 13 | 11 | 4 | 10 | 8 |
| 14 | 12 | 4 | 11 | 4 |
| 15 | 11 | 8 | 11 | 8 |

## Two small warnings

**Contact.** Of the 65,534 targets, 32,540 cost fewer turns if tips may be carried on a later axis. The first difference in increasing length and M-before-V order is MMMVV. Fold the right side left at 3M, 2M, 1M. The first tip lands at 1 on the second turn. The third turn still has two fresh crossings. The carried convention accepts this and charges three turns. Strict folding needs four. Carried means every layer moves, including when a crossing is exposed only on the opposite face.

**Overwrites.** Requiring disjoint phase supports first changes an optimum at seven mountains. With all turns moving right to left, use 4M, 2V, 1V in one phase and then 5M, 2M, 1M each from flat. Three corrections turn the first phase's VVMMVMM into MMMMMMM. Six turns suffice under either rule. Disjoint phases need seven. The test reruns the recurrence with any phase that would touch an already reserved site forbidden.

## Why these are optima

Every phase starts flat on the infinite integer line. A fold must have at least one fresh crossing and may not bend any exterior material. A no-crossing move can be dropped because it leaves the configuration fixed up to a global isometry. The cost is the count of whole-side turns. A complete reset preserves the latest sign at every site.

A change of moving side reflects the result through that hinge. Reflect the coordinates of the remaining turns accordingly and exchange later senses whenever the relative coordinate system reverses. Thus the phase can always send the right half left, and its integer hinges strictly decrease. If the first hinge is c in [1,n], the guards now point left, ending at 0 and 2c−n−1. Each later hinge must be greater than both and less than its predecessor. Every such candidate has a fresh stationary crossing from its original site.

Pull each candidate back through earlier right folds. A strictly lower coordinate has two possible preimages, one with reversed orientation. Higher coordinates have none. Equality with an earlier hinge finds an old tip. Reject the whole candidate if strict, or omit just that inverse branch if carried. The retained inverse branches give the fresh material sites and their orientations. Swapping the world sense complements every new sign. An old bend cannot straighten until full reset, so the sets written at different turns inside one phase are disjoint.

For each subset U of still required sites, compute minimum cost for every assignment there. This makes three possible states per site, namely M, V and unconstrained. The empty goal costs zero. If the final phase reaches H, only the desired signs on U ∩ H must agree with its choices of senses. Earlier turns have the strictly smaller goal U minus H. Try every compatible final phase, add its cost to that of the smaller goal and take the minimum. A phase touching nothing required may be dropped. If its cost is at least the number of required sites touched, singleton phases do just as well. This computes all 3^n states by increasing support mask. The chosen final phases give a witness by backward tracing. The enumeration is exponential and explicitly capped at 15.

## Verification and architecture

- All 131,068 optima, counting both rules, replayed at the predicted price against the full target in both the forward vertex and ordered-stack checkers. Strict replay required exposure on the swinging face. All global M/V swaps and swaps restricted to odd sites preserved price.
- The separate page solver in Crease-Signals.html searches panel centers with both moving sides and both senses by forward breadth-first search. All 2,044 prices through nine marks agreed. The older Python vertex enumerator in check_crease.py independently generated all 1,669 nonsingleton phase geometries through 15, matching the fresh site and orientation partitions up to sense exchange. Those two controls come from [90071d1](https://github.com/mikec-ai/fingerboard-game/tree/90071d15340ae89b87ae66b6a819a283f7bb47c1/crease/signals).
- The census SHA-256 is `0e20fd1f62edff7445c870c045c2e74c4185b9c05a9363da7c9e59e9db980435`. Hash the target, strict bit and price separated by single spaces with a trailing LF. Iterate increasing length, strict then carried, lexicographic with M first.
- Import `oracle(n,{strict:true})` once per length. Call `price(word)` or `plan(word)` on its result. Plans are standard arrays of whole-side phases. Keep the inverse search independent of the phase generator used for cross-checks. The unrestricted wildcard state relies on full resets. Partial rewinds require retaining geometry. A new family needs only to supply M/V text.

This is a finite exact control. It neither tests physical paper nor proves growth rates.
