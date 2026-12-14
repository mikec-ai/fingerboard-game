---
type: Research Note
title: An easy fold can have almost no repeated local structure
generated:
  by: openai/codex
  at: '2026-12-14T16:03:09.921Z'
superbee_updated_by: openai/codex
---
# An easy fold can have almost no repeated local structure

[Hard-pattern challenge](../hard.md) · [Per-phase bounds](exploration.md) · [Exact oracle](audit.md) · [Earlier capacity tests](../information.md)

**Independent construction and proof review, 14 December 2026.** Our attempted lower bound via repeated substrings fails even on strict programs that write each site exactly once. In the infinite all-layer model with free complete resets and integer hinges, there is a deterministic family W(n) using O(log⁴ n) paid turns. Every length-L substring of W(n) occurs just once, with L = log₂ n + O(log n / log log n). The family is indexed by length, without a common infinite-word prefix requirement. All logarithms below have base two.

This gives an unusually strong control for the hard-pattern question. For windows slightly shorter than log n, almost n bits of choice can survive even after prescribing **all** window frequencies, the boundary strings and certain final transitions to match this easy word. The counting argument for that claim is below.

## Why this defeats a grammar approach

For a straight-line grammar with a binary concatenation rule X = YZ, at most L−1 new length-L factors can cross the boundary of Y and Z. Every factor of length L ≥ 2 must cross some such boundary. This specializes [Charikar et al., The Smallest Grammar Problem, Lemma 3](https://web.cs.ucla.edu/~sahai/work/web/2005%20Publications/TransOnInfoTheory2005.pdf#page=4) to counting concatenations. Thus W(n) needs at least (n−L+1)/(L−1) concatenations. This order is maximal since one can precompute every binary block of length up to floor(log n / 2) in O(√n) concatenations, then concatenate the needed blocks in O(n / log n) more.

The [per-phase factor count](exploration.md) really does limit a single phase. Across resets, pieces in different phases can supply interleaved sets of sites. At 1,048,576 marks the example below has 1,048,530 distinct 47-letter windows, beating even 1 + 2·47·9,155 = 860,571. Straight-line grammars need at least 22,795 concatenations there. Any argument adding the single-phase factor allowances across resets fails.

## A reader can recover the starting index from a short window

Use primes p in increasing order starting at 2. A field for p has a two-bit prefix 01 and then k(p) = ceil(log p) binary digits, most significant first. In row x starting from zero these digits encode x mod p. We allow **the entire field to be complemented** independently on each row. Use the first bit to undo this exchange. A marker at the beginning of each row has a zero, then r+3 ones, then a zero, where r is the largest field digit count. The marker may also be complemented. Read 0 as M and 1 as V.

Let Q be the largest prime, P the product of all chosen primes, and K = r+5 + Σ(2+k(p)) the row width. Stop at the first Q with KP ≥ n. Concatenate rows and take exactly n symbols.

Take L = K+r+5. Every length-L window contains a full marker. A run of r+3 identical bits cannot occur elsewhere because each field starts with opposite bits. Even the run spanning the second prefix bit, r data bits and the first bit of the next field or marker has length at most r+2. The marker determines the start column modulo K. For each p, choose the first complete field of its kind in the window. It fits because its next start is less than K positions away and it has at most r+2 symbols. We know if it belongs to the starting row or the next one. After undoing any complement, subtract one modulo p in the latter case. The Chinese remainder theorem now determines the starting row uniquely in [0,P). The argument also applies to a window ending in the clipped row.

## The size estimate uses elementary arithmetic

The product of primes through X is at least 2^(X−log(X+1)−√X log X). Indeed the central binomial coefficient is at least 2^X/(X+1). For each prime p its exponent in this coefficient is at most floor(log X / log p), since the factorial valuations contribute zero or one per power. The factors beyond the first power contribute at most X per prime p ≤ √X. This proves the estimate.

The prime product through Q−1 is below n by minimality for n sufficiently large. Hence Q = O(log n) and log P ≤ log n + O(log log n). There are O(log n / log log n) chosen primes by splitting at √(log n) and counting the contributions of larger primes to log P. Rounding the field sizes, adding the prefix bits and adding the marker therefore give K ≤ log n + O(log n / log log n). Also n ≤ KP ≤ K·2^K. In particular L = log n + O(log n / log log n). No estimate of gaps between primes is needed.

## A program with zero repeated writes

For an interval of 2^m−1 sites, fold right to left at 2^(m−1), 2^(m−2), …, 1 with all senses M. The exterior rays lie at or below zero after the first turn. Each next hinge lies halfway between zero and the only positive old tip, which moves to zero. Thus every axis is clear. Halving superimposes the two open halves with opposite orientations. By induction the phase writes each mark exactly once. At local index i the sign is the bit above its least significant 1. The first reflection preserves this bit on stationary sites and toggles it for reflected sites other than the midpoint, which itself receives M.

For an arbitrary number of sites, take successive largest possible chunks of these lengths, each in a separate phase. At most two chunks per exponent suffice since 2·(2^m−1) is one less than the next chunk size. The total is O(log²(n+1)) turns. Translating and scaling the hinges applies the program to a finite arithmetic progression. Sites off its lattice never reach a hinge. Sites beyond its ends on the same lattice are protected by the same local exterior argument. Reversing all senses complements the entire written pattern.

For each p, residue y and column of that field, take all complete rows x ≡ y mod p. The target column is an arithmetic progression of stride Kp. Use the same sequence of chunk lengths across every column of this field for that residue, complementing the senses according to the corresponding bit of 01 followed by y. The only variation across rows with the same residue is the common exchange of every bit in that field. Treat the marker similarly with stride K. Put singletons in the last incomplete row. Each position belongs to exactly one such program, so no mark is overwritten. At most KQ = O(log² n) progressions give the stated turn bound. All choices can be generated in polynomial time.

## How many words share the short windows?

Let h+1 < L. Start with the empirical distribution of cyclic length-j windows in W(n), taking each of the n start indices with equal probability. Denote its entropy by H_j with H_0=0. Conditional entropy decreases under extra conditioning. Stationarity of the cyclic source then gives nonincreasing increments Δ_j = H_j−H_(j−1), each at most one. The n−L+1 nonwrapping length-L windows are distinct. Conditioning on whether a window wraps gives

    H_L ≥ (n−L+1) log(n−L+1) / n = log n − o(1).
    1−Δ_(h+1) ≤ (L−H_L)/(L−h).

Thus Δ_(h+1) = 1−o(1) for h ≤ α log n with any fixed α < 1. This also holds with b = floor(log n), u = max(1, floor(√floor(log b))) and h = b − ceil(b/u), asymptotically just below log n. In both cases 2^h log n = o(n).

For the actual **linear** word use the path of overlapping h-letter contexts. The source and end are the initial and final contexts. Each edge appends one bit. At every vertex with outgoing edges hold its last outgoing bit fixed, including at the end if it has a departure. For h=0 this fixes the last bit at the sole vertex. Permute the remaining outgoing bits separately at each vertex, counting repeated bits as indistinguishable.

The fixed exits other than the one at the terminal vertex form a directed tree toward the end on visited vertices. Following each such exit in the original path reaches the end or a vertex with a strictly later final departure. In any new ordering, walking from the source and taking each next listed bit must stop at the prescribed end by degree balance. Any unused edges are then balanced at every vertex. If any vertex still has an unused exit, its last exit is unused, so its successor has unused incoming and outgoing edges. Following the fixed exits forces an unused departure at the end, impossible. This also works when the start equals the end. The resulting word recovers every outgoing list. Consequently the product A of the binomial counts of the free lists counts distinct words exactly. This is the last-exit idea of the [BEST theorem](https://arxiv.org/pdf/1605.03319#page=7) with bit labels and one prescribed tree.

Each linear length-(h+1) count is unchanged. The terminal context supplies the extra suffix when contracting counts one letter at a time. All shorter linear counts agree as well. Every word has the same initial and terminal h letters.

To bound A from below, first count free lists on the cyclic data. At a vertex with d departures of which a are ones, the binomial coefficient is at least 2^(d H₂(a/d))/(d+1), since a is a mode of the binomial law with success probability a/d. Here H₂ denotes binary entropy. Multiplying over vertices gives at least 2^(n Δ_(h+1))/(n+1)^(2^h). Delete h wrapping edges from the data, then reserve at most 2^h last exits. Each removed entry reduces the count by a factor at most n, since the ratio of new to old binomial coefficients is the deleted symbol's frequency. Therefore

    log A ≥ n Δ_(h+1) − 2^h log(n+1) − (h+2^h) log n = n − o(n).

The entropy proof uses cyclic windows only to bound this **linear** count. The permutation procedure itself uses the original linear path. The asymptotic conclusion does not guarantee positive finite savings at small n.

## What the checks establish

Run `python3 -B crease/signals/hard-review.py`. Python computes the word directly from local indices. Node emits actual phases for the two earlier strict interpreters. Both reconstruct every sign, record zero contacts and exactly n crossings. A separate decoder also checks each residue and every overlapping length-L window. The tests cover 1 through 64 and five larger lengths.

| Marks | K | L | Distinct L-windows | Paid turns |
| ---: | ---: | ---: | ---: | ---: |
| 123 | 20 | 28 | 96 | 101 |
| 1,000 | 25 | 33 | 968 | 448 |
| 4,095 | 25 | 33 | 4,063 | 838 |
| 65,536 | 32 | 41 | 65,496 | 3,233 |
| 1,048,576 | 38 | 47 | 1,048,530 | 9,155 |

Without generating Euler trails, the script also groups all binary words of lengths 1 through 15 by their source, end, free counts and fixed exits. It checks the binomial product against the actual number in every group for each h from zero through floor(log n) and also h=n−1. All 327,394 word/context tests and 131,824 groups passed. Through length 12, a further 40,674 checks compared the implemented family size with the independent formula and verified the original word survived ranking and unranking.

At length 15 the words `MMMMMVVVMMVVMVV` and `MMMVVMMMMVVVMVV` are ranks 1 and 4 in the same eight-member family for h=2. The original [backward vertex optimizer](https://github.com/mikec-ai/fingerboard-game/blob/90071d15340ae89b87ae66b6a819a283f7bb47c1/crease/signals/check_crease.py) confirms independent strict minima of five and nine turns respectively. They match through length three and differ at length four. This finite comparison uses its own family, separate from the prime construction.

## Boundary of explicitness

A provably large family by itself does not pick an efficient hard member. For range avoidance, take m = floor(log A), restrict to the first 2^m ranks and pad a cheaper program decoder to m−1 input bits. Reserve output zero for invalid descriptions and out-of-range ranks. Include the error-mask index when covering nearby words. Every valid nearby family member among the chosen ranks has a preimage. The construction of this circuit and ranking must be uniform polynomial time in n. [Li, Theorems 1.1 and 1.5](https://arxiv.org/pdf/2310.17762#page=2) then provide the respective single-valued FS₂P and pseudodeterministic FZPP with NP oracle guarantees. Ordinary deterministic polynomial-time selection remains a distinct target. The proof supplies no claim of matching upper bounds for arbitrary strict folds or of external priority.
