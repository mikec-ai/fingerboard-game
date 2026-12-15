---
type: Research Note
title: A source converse independent of the writing machine
generated:
  by: openai/codex
  at: '2026-12-15T01:46:23.313Z'
superbee_updated_by: openai/codex
---
# Which proof can every machine reuse?

15 December 2026 · [Breadth investigation](../breadth.md) · [Study 020](../study-020.md) · [Proof architecture](../architecture.md) · [Original converse](../020/converse.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth)

## Remove the prepend requirement

The [earlier exploration note](../exploration.md) suggested checking whether a machine can prepend finitely many bits cheaply. The new Lean proof removes that requirement from the lower bound. The construction of the dictionary can use a word that the machine itself would be unable to write cheaply. This matters for models whose legal lengths are powers of two. At every unsupported length give the proof an empty dictionary.

Let h be the entropy rate of a stationary ergodic binary process, in nats. Take any sequence of finite dictionaries Dₙ of n-bit words. If |Dₙ| ≤ exp(an) eventually with 0 ≤ a < h, then almost surely every sufficiently long prefix lies outside Dₙ. The familiar proof uses Shannon–McMillan–Breiman and Borel–Cantelli. We reuse Study 020’s existing full-measure dictionary theorem instead.

Suppose infinitely many hits have positive probability. Ergodicity makes the union of the backwards shifts of that event conull. Pick a < b < h. At length N, for each m between zero and N, consider all m-bit headers followed by words from D_{N−m}. Include this entire slice precisely when 2ᵐ|D_{N−m}| ≤ exp(bN)/(N+1). Every fixed m eventually qualifies by the exponential slack. Taking the union over m therefore gives an auxiliary dictionary of size at most exp(bN) which hits arbitrarily long prefixes almost surely. Study 020’s converse would force h ≤ b, a contradiction.

The additional corollary allows at most exp(rn) affordable outputs and at most exp(dn) targets per output, eventually. If r+d<h, even with arbitrary overlaps, almost surely every sufficiently long prefix escapes every affordable output. Costs can be measured in different units for each machine. Each team still has to count the distinct outputs in its own model. A pointwise bound on target count per output must include every constraint used to obtain it. If the count only covers a typical set, prove separately that the source lies there eventually.

This is a reusable proof of an established coding implication. No novelty claim. An entropy upper bound through legal operations remains machine-specific. A free decoder can break the intended comparison.

## Finite control with neither a compiler nor a model

Draw a uniform balanced binary target of even length n. There are at most 2ᴮ fixed candidate outputs, each with at most s ones. For any g>0 and s>0, the fraction with Hamming error at most n/2−g under some candidate is bounded by

    2ᴮ exp(−g²/(2s)).

To prove it, choose a uniform perfect matching of the n positions, then independently assign a fair 01 or 10 to each pair. The resulting law is invariant under every position permutation and supported on the balanced shell, hence uniform there. For fixed y, a pair where the y bits agree contributes zero to n/2−distance(X,y). A mixed pair contributes a fair ±1. There are at most s mixed pairs, so for t>0 its conditional exponential moment is at most cosh(t)ˢ ≤ exp(st²/2). The latter inequality follows by comparing series since (2k)! ≥ 2ᵏ k!. Apply Markov at t=g/s, then take a union over candidates. An output chosen after seeing the target must be included among the counted candidates. At s=0, no positive gain is possible.

Take n=65,536, B=16, s=2,048 and g=512. The allowed error fraction is 63/128.

| Restrictions retained | Achievable fraction or upper bound |
| --- | --- |
| Weight alone | Every balanced target. Mark any 512 of its ones. |
| Count alone | More than 7/8 for some list of 65,536 outputs. |
| Count and weight together | Less than 2⁻⁷⁶ for every list. |

For the second line choose independent uniform n-bit outputs. The chance p that one fixed target is hit by one sampled output is the Hamming volume divided by 2ⁿ. The exact integer recurrence verifies 65,536p > 2.1. Expected missed fraction is at most exp(−2.1) < 1/8. The final line uses 2¹⁶ exp(−64) < 2⁻⁷⁶. These are ideal restrictions on the allowed outputs. Translating a native budget into these restrictions requires a separate count. The example does not give a finite machine performance claim.

With s ≤ λB, g=εn and nonvanishing success probability, the same estimate forces asymptotic B/n at least ε/√(2λ ln 2). At λ=1/ε this is order ε^(3/2), while the larger of 1−H₂(1/2−ε) and ε/λ is order ε². The ratio diverges as ε decreases, taking n to infinity first. If native output counts or weights have lower order slack, fix ε,λ and the proposed positive rate before sending n to infinity. This improvement on the separate tests also follows from ordinary constrained rate-distortion inequalities. Any new claim must concern passage to the native operations.

## Independent checks and replay boundary

From the repository root, run

    python3 -B crease/breadth/architecture_pairing.py
    sh crease/breadth/architecture.sh --mathlib /path/to/mathlib4 --jobs 3

The Python standard library check compares two integer counts over all even lengths 2 through 48. The first counts perfect matchings by mixed pairs and their orientations. The second counts intersections with a fixed support by binomial coefficients. They agree on 624 complete histograms. Through length 14 they also agree with 63 direct Hamming-distance enumerations. A rational upper bound on exp(1) certifies 4,900 exponential-tail inequalities on the tested shells. The same program verifies the large finite example above. A negative control drops balancing and the empty output then achieves positive gain on 93 of 256 words at length eight. A second deliberately omits the cost of adaptation. All 70 balanced targets then reproduce exactly, while one fixed output covers at most one.

The Lean wrapper stages a fresh copy of Study 020’s proof files, the new Architecture module and the pinned AllPacket source. It uses the original verifier unchanged. It requires Python 3.10+, Git, Lean 4.19.0 and Mathlib v4.19.0 with compiled dependencies at c44e0c8ee63ca166450922a373c7409c5d26b00b. The packet must be available at crease/signals/AllPacket.lean in an archive or via Git commit 345f0e377b729ca39ffd2ac99aefe4f2331d1237. Use --output with a new directory to retain the manifest. Both Crease.Entropy.Breadth.dictionary_lower and Crease.Entropy.Breadth.covering_lower are required on every replay. The clean run including shared dependencies replayed 3,303 safe declarations and 2,526 distinct theorems in 109 modules. Its axioms were propext, Classical.choice and Quot.sound. The pairing estimate, numerical examples and native synthesis proofs are separate from the Lean statements.
