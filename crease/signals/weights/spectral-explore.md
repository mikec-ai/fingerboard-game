---
type: Research Note
title: 'Symmetric square · Formal series, rotations and state memory'
generated:
  by: openai/codex
  at: '2026-12-14T22:34:35.413Z'
superbee_updated_by: openai/codex
---
# Spectral exploration · What a digit encoder must remember

14 December 2026 · [Spectral project](spectral.md) · [Earlier draft](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-symmetric-square-v1.pdf)

**Outcome.** Exact recovery and absolutely continuous sums coexist in a compact group with carry-free addition. Transporting the code to the circle by interleaving digits fails a finite test. On the circle uniformly bounded conditional multiplicity forces every atomless input law to be singular to all but countably many of its rotations. Any digit generator with uniformly bounded conditional multiplicity and absolutely continuous sums must retain essentially all past digit entropy. Even countably atomic recovery rules out infinitely many state meetings between independent samples. These written arguments leave [Ryzhikov's circle question](https://arxiv.org/pdf/2406.08409#page=8) open. No priority claim.

## A construction that tolerates common prefixes

Start from the [finite-field Sidon parabola](https://matematicas.uam.es/~franciscojavier.cilleruelo/LibroConjuntosdeSidonJavierCilleruelo.pdf#page=20). In the ring R = 𝔽ₚ[[t]] for odd prime p, draw independent Haar series U,V. Each has independent uniform coefficients. Encode each input as (U,U²) in the additive group R².

Given their sum (S,T), recover D² = 2T − S² for D = U − V. The ring is an integral domain so this determines D up to sign, hence the unordered inputs. Moreover (S,D) is Haar because 2 is a unit. Conditional on D having order r, write D = tʳd. The constant coefficient of d is uniform nonzero. Its square is uniform on the nonzero squares. For j > 0 the jth coefficient of d² is 2d₀dⱼ plus a function of earlier coefficients. All subsequent square coefficients are independent uniform. Thus the density of D² against Haar is 2pʳ on the stratum of order 2r with nonzero square leading coefficient and zero elsewhere up to null sets. This integrates to one and has infinite second moment. Passing from (S,D²) to (S,T) preserves Haar. Sharing r initial digits costs a finite decoding delay of r extra coefficients once the first difference appears.

Every homomorphism from this additive group to the circle has image of size at most p since the group has exponent p. A direct digit test also fails. At p = 3, interleave coefficients aⱼ of U with bⱼ of U² in base 9 digits 3aⱼ + bⱼ, constant term first. At four digits the words (0000, 2120) and (0001, 2112) give the same integer sum 5482 despite different formal first-coordinate sums 2120 and 2110. This rules out reading off the formal answer from that truncated integer sum. It leaves open a decoder using later digits.

## How much memory does a circle encoder need?

Use canonical mixed-radix expansions of an atomless circle law σ, with bases bⱼ ≥ 2, Dₙ = b₁⋯bₙ, prefix Wₙ = ⌊DₙX⌋ and tail Zₙ = {DₙX}. Absolute continuity of the iid sum implies atomlessness. Multiplicity here counts unordered pairs supporting the conditional law given the sum, almost everywhere for the sum law.

**Exact recovery.** For every n the tail alone must determine the prefix almost surely. Indeed let ν be the tail law and pᵢ(z) the conditional prefix probabilities. Even a decoder told both tails in order and the unordered prefixes makes error at least

    ∑_{i<j} ∫∫ min(pᵢ(z)pⱼ(w), pⱼ(z)pᵢ(w)) dν(z)dν(w)
    ≥ ∑_{i<j} (∫ min(pᵢ,pⱼ) dν)².

The extra information determines the sum but leaves two possible assignments. Distinct tails occur almost surely and the assignments then give different unordered pairs. The lower bound follows by taking the product of the two pointwise minima. Zero error forces mutually singular tail laws across distinct positive prefixes. In particular a countable state separating past and future must determine the prefix exactly, since two prefixes reaching that state would share its continuation law.

## Uniformly bounded multiplicity severely limits translation overlap

**Proposition.** Suppose σ is atomless and the conditional unordered pair law is supported on at most m points almost surely. Then σ admits a countable measurable partition modulo null sets into restrictions each singular to every one of its nonidentity rotates. In particular there are at most countably many rotations h for which σ and its rotate by h fail to be mutually singular. Absolute continuity of the sum is unnecessary.

**Proof.** Start with any positive restriction τ of σ. Whenever τ and its rotate by −h for some h ≠ 0 have a common nonzero submeasure, choose such a measure ν supported in a sufficiently small arc A disjoint from A+h. Existence follows by taking the minimum of the two densities with respect to their sum and restricting to one arc of a finite cover. Now both ν and its rotate by h are dominated by τ, on disjoint sets. Replace τ by ν and repeat.

After d steps there is a common nonzero measure ρ with all 2ᵈ translates by subset sums of the chosen rotations dominated by σ on pairwise disjoint sets. Indeed each split produces two disjoint children inside each preceding translated copy. Draw independent x,y from normalized ρ. For each subset put its shifts on x and the complementary shifts on y. The sum is unchanged and every resulting ordered law is absolutely continuous with respect to σ ⊗ σ. Thus almost surely all choices at once give positive posterior atoms at the same sum. Disjointness distinguishes all unordered pairs except possibly complementary choices, and those differ because x ≠ y almost surely. So 2ᵈ ≤ m.

The process therefore terminates, leaving a nonzero submeasure singular to all its nontrivial translates. Restrict the initial measure to the set where this submeasure has positive density to obtain an equivalent restriction with that property. Every positive remainder allows the same argument. A countable family covers almost all of σ by taking unions approaching the supremal mass covered by countably many such sets, then removing earlier sets to make a partition.

For any fixed two pieces, different translates of the first are pairwise mutually singular. Their nonzero overlaps with the second would give pairwise singular nonzero submeasures of a finite measure. Only countably many are possible since the sum of masses in any finite subfamily is bounded. Taking a countable union over the pairs proves the assertion. When m = 1 even one split is impossible.

**Memory without a state assumption.** On each piece, Zₙ determines Wₙ almost surely for every n. Overlap of two prefix tail laws would give overlap under rotation by their prefix difference divided by Dₙ. Choose finitely many pieces covering mass ≥ 1 − ε. Their index or an escape symbol costs a bounded number of bits, leaving at most ε log₂ Dₙ bits of conditional entropy. Hence H(Wₙ | Zₙ) = o(log Dₙ). In fact the posterior mass of the actual prefix stays bounded away from zero along almost every sample path, with a path-dependent bound. On a fixed piece F it dominates E[1_F | Zₙ], which converges by the reverse martingale theorem to the conditional expectation on the decreasing tail intersection, positive almost everywhere on F. The mass is positive also at each finite time. By data processing the entropy bound also applies with any state separating past and future in place of the tail.

## An explicit state count

**Uniform bound m.** Consider any time-dependent generator with countably many states Qₙ at time n, a fixed start, and transition probabilities for the next digit and state depending only on time and current state. Randomized transitions are allowed. Suppose the sum is absolutely continuous and conditional multiplicity is at most m almost everywhere. Then for all large n at least c√Dₙ states are reached with positive probability, for some c > 0. In bits,

    H(Wₙ | Qₙ) = o(log Dₙ),     H(Qₙ) ≥ (½ − o(1)) log₂ Dₙ.

**Proof.** Adapt the idea of [counting alternative automaton paths](https://arxiv.org/abs/2610.08525). Here we require *different* emitted words between the same states at the same two times. Call such a pair of positive paths a split. Define the depth of a reachable state as the largest number of successive splits along a positive path from the start to it, allowing shared endpoints and intervening connectors but no shared time steps. Depth never decreases along a path.

At depth d take two independent chains following identical connectors and opposite alternatives in each split. There are 2ᵈ choices assigning alternatives to chains independently across splits. All have positive probability, the same total prefix sum and the same iid law of the two continuing tails. Those tails differ almost surely by atomlessness, so fixing them in order distinguishes all 2ᵈ unordered numerical pairs.

To justify counting conditional representatives, restrict to the probability-one set where the realized unordered pair is a positive atom of the posterior and there are at most m such atoms. This is measurable by evaluating the posterior on shrinking balls around the pair. Every fixed path choice has positive probability, so intersecting the finitely many corresponding full-measure tail sets permits all assignments simultaneously. Hence 2ᵈ ≤ m.

Choose a reachable state of globally maximal depth and a positive path to it. From there a later state can be reached by only one emitted word, or another split would increase the depth. Restrict samples to that initial path. The restricted self-convolution is absolutely continuous by domination. If N prefixes remain possible at time n, its entire mass lies on at most N(N+1)/2 arcs of length 2/Dₙ. Every full-mass carrier has length bounded below by a fixed positive constant, giving the state count.

Along each sampled path depth eventually stabilizes. Given ε > 0 choose a time r and a finite list of (Wᵣ,Qᵣ) so that with probability ≥ 1 − ε the value is listed and depth never again increases. On this event the listed value and Qₙ determine Wₙ for n > r, because any two different continuations would add a split. For a list of length L the conditional entropy is at most 1 + log₂ L + ε log₂ Dₙ. Send n to infinity then ε to zero.

Finally the sum bin is determined by two prefixes and one carry bit. Absolute continuity gives sum-bin entropy (1 − o(1)) log₂ Dₙ. Indeed restrict to density ≤ M with mass ≥ 1 − ε for fixed sufficiently large M. Conditional bin mass is at most M/((1 − ε)Dₙ) and conditioning on the restriction indicator only lowers entropy on average. Thus 2H(Wₙ) + 1 bounds the sum-bin entropy from above, proving the claim by mutual information.

## Even countable recovery forbids recurring meetings

Assume only atomlessness and let two independent chains have infinitely many simultaneous state meetings. Their digits differ infinitely often almost surely since equality of any two corresponding infinite tails has probability zero. Mark successive meeting times, each after at least one differing digit since the preceding mark or the start.

At the kth mark exchange the future of the chains, doing nothing if the mark never occurs. This is a measure-preserving involution by conditioning on the positive finite histories up to the mark. The states agree, hence both future laws agree. The operation fixes the sum and all marks. Given the sum, sample an extra unordered pair independently from its posterior. The involutions preserve this enlarged law while leaving the extra pair fixed.

On the event of infinitely many marks, different cuts give different unordered numerical pairs almost surely. There is a differing digit before or at the first cut, and one between the cuts. These distinguish both possible orderings. Canonical expansions hold simultaneously under all countably many swaps. Thus the events that the kth swapped pair equals the extra draw on recurrent paths are pairwise disjoint, yet all have the same probability as a match before swapping. That probability must be zero. So recurrent paths carry no posterior atoms. Purely atomic posteriors force finitely many meetings almost surely, hence ∑_q P(Qₙ=q)² tends to zero.

## Checks and next test

Run `python3 trellis.py` in the accompanying experiment directory. The script enumerates all 4,096 three-layer binary transition tables on two states with both digits enabled. An interval calculation computes depths. An independent integer-sum oracle groups unordered pairs tagged with distinct tail values ¼ and ¾. All 7,200 reachable final states satisfy the bound. Forgetting every digit attains depth three and multiplicity eight. Giving both tails the same tag drops the peak to four, showing why orientation matters. The script also checks all 6,561 ordered series-prefix pairs at p = 3 and length four, obtaining 2,187 outputs of multiplicity two, 243 of multiplicity six and 81 of multiplicity nine. These are finite tests only.

The draft stores growing histories. These memory requirements alone do not exclude that class. The next construction test is to let the first differing digit control the decoding delay while retaining the full prefix state, then test whether the hidden circle carry can be resolved with that delay uniformly over later digits.

## Integration addendum

The [pinned trellis experiment](https://github.com/mikec-ai/fingerboard-game/blob/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/spectrum/tests/trellis.py) is included in the [replay archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-spectral-decoder-v1.zip). The lead's [shift inequality](spectral.md) proves finiteness above each positive overlap threshold even for countably atomic conditional laws. The partition and state arguments above make stronger structural conclusions under their own hypotheses.
