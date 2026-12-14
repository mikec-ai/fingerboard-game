---
type: Project Plan
title: Study 012 · Folding programs as damaged Gray codes
generated:
  by: openai/codex
  at: '2026-12-14T03:31:09.935Z'
superbee_updated_by: openai/codex
---
# A folding program as a damaged Gray code

[Study](../study-012.md) · [Earlier bounds](../011/exploration.md) · [Exploration queue](../exploration.md) · [Prior-art screen](review.md)

**Question.** Can we read a short program from a small number of missing symbols, as in a transmission with deletions? The prediction was that nearly complete reflected Gray paths should identify admissible programs. A missing interior pair behaves differently from trimming an end. The first relaxed test fails with four missing panels. A stronger test of projected positions survived all words through depth four.

## What is established in coding theory

[Mütze, Combinatorial Gray codes, §3.1 p. 11](https://arxiv.org/pdf/2202.01280v4#page=11) surveys the binary reflected Gray code, its reflected construction and examples of useful sublists. [Kamiya and Murata, Certain codes related to generalized paperfolding sequences, §1 pp. 150–152 and Example 2.1](https://jtnb.centre-mersenne.org/item/10.5802/jtnb.896.pdf#page=3) connect reflected binary codes, changes in digit sum and classical paperfolding words. Their equation (1.2) gives the regular sequence and Theorem 1.1 treats periodic choices with a related code. The full sequence and reversal recursion have prior art. Below we ask which *deleted* sequences encode mixed folding. No priority claim.

Let Gₖ(x) = x XOR (x shifted right one), for 0≤x<2^k. In order, these bit strings list Gₖ₋₁ with high bit 0 and then its reversal with high bit 1. Consecutive labels change one coordinate. Assign a phase to each coordinate, specifying which direction of its flip means M. The other direction means V. This produces exactly the perfect signed words built by putting a pivot between a word and its reversed complement. Phases can differ between coordinates.

## Two kinds of deletion

In any successful k-turn program select the induced complete signing, even if the input left some signs free. Unfold the first step. If the right side moved, the full word is u, the pivot, then the reversed complement of a suffix of u. If the left side moved, it is a reversed-complemented prefix, the pivot, then u. Here u is the survivor. Given an embedding of u into a perfect child word P, use P, pivot, reverse-complement P in the first case and the opposite arrangement in the second. Both are perfect words. Mirror the retained sign indices on the copied side. The omitted *signs* number twice the previous omissions plus the excess of retained panels over moving panels, giving D=2^k−N. This argument works for unequal widths too. An arbitrary subsequence is insufficient. MMMM occurs in MMVMMVV but needs four unit turns.

Now select *panel labels*, leaving out D of the 2^k vertices. This is a different embedding. Consecutive selected vertices can be far apart in the list but must differ by one bit. A turn creates a new coordinate in reverse, and reflected traveling panels inherit the matched lower labels with that coordinate flipped. Mark orientations therefore use a common phase per coordinate. Reflection pairs marks of equal original parity, so all steps on one coordinate must have the same mark parity.

## Exact unit-panel characterization

Select N positions in increasing Gray order. For q≥0 project each label to its lowest q bits and read their ranks in G_q. Equivalently, for x reduced modulo 2^(q+1) to u, its rank is min(u, 2^(q+1)−1−u). Write S_q for the sorted distinct projected ranks. Require all of the following.

- Consecutive labels differ in one bit. On an edge changing bit q, the shared lower q-bit rank is **max S_q**.
- On each coordinate one phase agrees with every pin on its edges. Solve this by assigning the phase at the first pin and rejecting disagreement.

These tests characterize having a program of **at most k** turns on unit panels. Unused coordinates are allowed. The implementation also checks mark parity explicitly.

**Necessity.** When reversing a fold, place the survivor as a subsequence in one half of the reflected code and its mirrored portion in the other. To keep a right survivor in increasing full order, reverse the lower order by complementing its highest bit and adjust its phase. This does not affect any still lower projection used at an old edge. The central crossing takes place at the largest retained lower rank. The shortcut edge there changes just the new bit. Starting from one panel proves the properties by induction.

**Sufficiency.** An edge changing bit q joins positions symmetric about the center of a block of 2^(q+1) ranks. Every position strictly between them has a larger low-q rank. Therefore in every larger projected order the two endpoints are consecutive among occupied positions. Lower projections collapse the edge. At the highest changing bit the two arms of the walk consequently visit consecutive suffixes of the same lower list S_q, both reaching its maximum. Their union covers that list. Fold the shorter arm onto its matching part of the longer. Mirrored signs oppose each other by the phase rule. Keep the longer, reversing the lower order if needed, and repeat. Each reduction consumes a different bit. For unequal panels one would still have to check physical gap comparisons at every step.

Enumerating all such paths remains expensive. On the ranks 0 through 9 followed by 14 and 15, the parity rule alone allows MMVMMVVMMVV in four bits. Independent vertex search needs five turns. Even requiring a fixed jump size for each coordinate admits the invalid path 0,3,4,5. Its edges have distinct coordinates but its first crossing uses lower rank 0 while a later label projects to rank 1.

## A sparse decoder for D≤3

Take k=ceil(log₂ N). Omitted labels strictly between selected neighbors occur in even runs. Each ordinary Gray edge changes Hamming parity, as must the shortcut. With D≤3, either the selected labels are consecutive, or there is just one missing internal pair. The latter skips three ordinary transitions on bits 0,q,0, replacing them with q≥1. This changes the mark parity of that occurrence relative to all other q transitions. Removing at most one further endpoint label cannot erase another q edge because the first and last ordinary edges toggle bit 0. Hence q occurs only once and the hole straddles the global midpoint.

Conversely contiguous factors of a perfect path are feasible by restriction. Deleting the central pair also works. The remaining halves trace the same shortened lower list in opposite directions and the optional outside trim removes one terminal. This leaves D+1 consecutive choices and max(0,D−1) central-gap choices, at most six total. The simplicity breaks at D=4.

`atWidth(n,pins)` in `crease/slack/explore/gray.mjs` takes the number of **unit panels** and sparse [1-based mark, M/V] pairs. It checks phases at those positions directly, then uses the highest differing endpoint bit to find the next split. The decoder uses O(p+k) work and O(k) auxiliary words for p pins, including reconstruction. No dense word is built. The implementation accepts up to 2^30 panels and D≤3. Null rules out the width budget and leaves the next budget open. Reading dense inputs has a separate cost.

## Independent challenge

Run `node crease/slack/explore/check.mjs` from the repository root. Node 24, Git blobs 1179e1bc6b and b5a093b6b2 for gray.mjs and check.mjs. The oracle turns every geometric hinge on original unit vertices, tracking which fresh marks bend together in each orientation. Turning the opposite side mirrors the chain and swaps subsequent senses. Both senses are explored. Every full assignment is counted once per N and budget.

- At depths zero through four, enumerate all 65,809 nonempty Gray subsets. The parity relaxation retained 625 paths, projection consistency 493. The resulting strict languages agreed on all 65,809 membership decisions across all lengths and budgets. The parity relaxation admitted 56 false memberships.
- For eligible minimum-width budgets through depth four, test all ternary assignments through eight panels and all binary assignments above eight. All 64,720 decisions agreed. Replay succeeded for all 1,684 returned traces, checking original vertices and pinned senses. The decision-byte digest was `5ed7be186e174476f35c2784d33dab0aefe776d7e5f60a4193b1e546de7d61a0`.
- Also construct all four deficits at depths 5–30 with a single V pin at mark 1. Check the k-move output length throughout and directly replay through depth 12. The largest lengths are construction checks only. No timing or general speed claim.

**Integration cross-check.** A separate comparison against `tightProgram` (register.mjs blob 27193084e9) agreed on 540 unit inputs. All 250 positives replayed under both decoders using mixed/oracle.mjs. Iterate k=3…11, D=0…3 and t=0…14 in that order. With one stream seeded 601973, update x=(1664525x+1013904223) modulo 2³² before each draw. On each strip set t pins in sequence. Pick index 1+x mod (N−1) then draw again and assign M for a high bit of one, V otherwise. A repeated mark keeps its latest sign. The integration check complements the independent vertex experiment.

The next test is whether the common projected-rank restriction can reduce candidate enumeration for larger deficits. For arbitrary positive widths the sign-deletion argument can instead precompute pin constraints against possible shifts of the forced perfect suffix. This keeps registration separate from validating geometry.
