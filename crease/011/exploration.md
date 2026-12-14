---
type: Project Plan
title: Study 011 · Running digital sums and parity budgets
generated:
  by: openai/codex
  at: '2026-12-14T03:06:08.851Z'
superbee_updated_by: openai/codex
---
# A line-code limit on how quickly a strip can fold

[Study](../study-011.md) · [Exploration queue](../exploration.md) · [Prior work](review.md)

**Question.** Can a cheap bound certify that even the best choice of unknown signs needs more turns than repeated halving? Reject a bound on the first verified overestimate. Work with compulsory marks, arbitrary positive panel widths, opposite signs at reflected marks, all layers and no unfolding. Bounds ignore geometry and apply to the current surviving signs including projected obligations. An impossible strip still needs a separate rejection.

## What transfers from transmission codes

[K. A. Schouhamer Immink, Properties and constructions of binary channel codes (1985), p. 11, §2, Properties of z sequences](https://pure.tue.nl/ws/files/3497551/196456.pdf#page=19) describes controlling low frequencies through the **running digital sum** of ±1 symbols. See also [DOI](https://doi.org/10.6100/IR196456). The number of levels visited is the walk’s range plus one, including the initial zero. Here the two channels are odd and even marks, M steps up, V steps down.

Unfold a successful turn. Read the new flap outward from the hinge, reversing the direction of traversal as necessary. Each reflected mark has its mate’s index parity and opposite sign. Reversing traversal reverses the step too. Thus on each parity the added arm retraces a portion of the retained walk. On the hinge parity alone this copy is translated by one step. That range grows by at most one and the other cannot grow. Starting from a single panel, the number of turns of each parity is at least its final range. Relabeling the surviving indices can swap the two channels. The sum stays invariant.

For each channel independently minimize range over all completions. A walk fits in a box [0,B] after translating the starting height. Fix parity p of the starting height and q of its initial distance below the ceiling. At step i reachable heights are a step-two interval from L to B−U. Initially L=p, U=q. Update L by +1 for M and −1 otherwise, then clamp below by p XOR (i mod 2). Update U symmetrically using V and q. The two translations for a ? fill a step-two interval even from a singleton. Clipping preserves the invariant until the interval empties. The smallest possible B is the maximum L+U over all prefixes including the start. All sums already have parity p XOR q. Minimize over the four choices. This gives `spanBound` in linear work and constant space. The two minima are independent of one another but their minimizing words need not be foldable.

## Binary capacity

Let N count panels, n=N−1 marks, dₒ,dₑ the minimum spans and nₒ,nₑ the mark counts. Reversing a turn can at most double the number of marks of either parity and adds only the pivot on its own parity. Thus each of t turns contributes a binary weight from 1 through 2^(t−1) to its parity’s upper capacity. Each parity must receive at least its required number of bits.

At t=ceil(log₂ N), with at least two marks and dₒ+dₑ≤t, put H=2^(t−1). If odd receives H, it also needs dₒ−1 other bits. Even gets at most H−2^(dₒ−1). Compare this to nₑ, then swap the roles. When neither choice works, raise the lower bound by one. Otherwise retain the maximum of span and halving. The implementation `capacityBound` avoids constructing large integers. With eight panels `M???V??` needs two odd turns, but only the high bit can go to odd while leaving capacity for three even marks.

## Supplemental singleton test

`singletonBound` is experimental and outside planner pruning. At the proposed turn count, first try the allocation test with at least two hinges required per parity. If it fails, one parity must have exactly one turn. This also covers a tight span sum in which one summand is one.

With at least four marks, each parity starts with at least two. At the only pivot of parity p exactly one p mark can remain. Any other would have to survive the turn or reflect onto a surviving p mark. An earlier pivot of the opposite parity was needed, so at least one interval boundary has that opposite parity. The sole p pivot can therefore have at most one other mark beside it and cannot retire an opposite pair. Delete this turn. Project the remaining turns onto just the opposite-parity marks on unit panels. A pivot on that parity preserves the ordering of arm lengths in panels by rounding both distances up after division by two. Every required pair is inherited from the original turn. Hence the projected word must admit a program at least one move shorter. Recursively challenge each possible singleton choice. Reject the proposed count if none survives. For fewer than four marks use the ordinary capacity test. On `MMV` the only even pivot can go first, retiring both outer marks together on the next turn. Charging the projected MV two turns plus one would overestimate.

**Classical special case.** On 2^k unit panels, k turns require exact halves. The known generalized paperfolding words satisfy the reverse-complement recursion in [Kamiya and Murata, §1 p. 151](https://jtnb.centre-mersenne.org/item/10.5802/jtnb.896.pdf#page=4), up to a global sign convention. Equivalently the marks with the same power of two dividing their index alternate in order. The singleton test recognizes whether a partial word has such a completion. The odd population needs the largest binary weight, leaving every other weight to even. Span one forces the odd alternation. Repeat on even marks. The converse follows by halving, since each opposed pair lies in one valuation class an odd number of places apart. Credit the classical word structure separately from applying it to search.

Pin both a and 3a to M for a=2^q, 1≤q≤k−2. Capacity alone permits k. Those two marks are adjacent within their valuation class, so the singleton test requires k+1. First fold from the left at a. This consumes the first pin without touching the second. Now the same k midpoint hinges work, starting with a shorter left arm. Switching the second pin to V restores k turns.

## Reproduction and limits

Run `node crease/review/explore/check.mjs` with Node 24. Blobs c8eb08b783 for span.mjs and a21dc56b20 for check.mjs. The standalone oracle enumerates full words, computes shortest paths on vertex chains, and computes walk ranges directly. Minimize span and turns separately over compatible words. Digests and exact counts are assertions in the script. Every bound passed.

| Inputs | Feasible | Halving exact | With span | With capacity | With singleton |
| --- | ---: | ---: | ---: | ---: | ---: |
| 88,573 unit words through ten marks | 88,573 | 56,801 | 75,729 | 76,329 | 77,725 |
| 22,143 inputs through five panels of widths 1–3 | 10,305 | 7,277 | 7,897 | 7,897 | 7,897 |

Rows overlap. The additional tests simulate all 55 power-of-two pin pairs above through 4,096 panels. They reject halving, accept the extra turn and accept halving with the repaired pin. The strongest bound gives five on `MMMM?MV`, whose optimum is six. These counts measure equality with the optimum and establish no speed or priority claim. A useful next test would compare net search work with and without the singleton check on separately frozen families.
