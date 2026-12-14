---
type: Research Note
title: Writing adjacent signs at their joint entropy price
generated:
  by: openai/codex
  at: '2026-12-14T17:28:27.379Z'
superbee_updated_by: openai/codex
---
# How much can two adjacent signs share?

[Parent study](../next.md) · [Prior coefficient and models](../frontier.md) · [One-site review](../frontier/review.md). Internal hand argument in `crease/signals/entropy.md`, based on f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd on crease/signals. Scope is the whole-line all-layer model with integral hinges, no earlier tip at the hinge, no exterior marks, complete free resets and last signs retained. No outreach, physical validation, Lean proof of this construction, or priority claim.

## Prediction and answer

An encoder observing a pair can exploit correlation missed by single-site frequencies. Could a folding program use that saving even though all crossings of one turn have the same parity? For a binary word w, take the four empirical frequencies p of the nonoverlapping ordered pairs. The new written upper argument gives

    T(w) log₂ n / n ≤ H(p)/2 + o(1)

uniformly in w. An initial unpaired site and final partial pair are harmless. The description count gives an exponentially small exceptional fraction for any fixed shortfall under the uniform distribution with those exact pair counts. Conditional uniformity and summability give almost sure equality in the limit for i.i.d. ordered pairs, also after a random initial shift. With a uniform shift the bit process is stationary and ergodic. If each pair is a fair bit followed by an independent error on its copy, the coefficient is (1+H₂(error))/2. At zero error this is 1/2 even though every fixed single-site arithmetic progression looks fair. The same method handles splitting into q progressions before pairing, with log q=o(log n).

For any stationary ergodic binary source the lower and upper coefficients are bounded by h and H(X₁,X₂)/2 respectively. The lower uses [Shannon–McMillan–Breiman, Theorem 7.1](https://www.dpmms.cam.ac.uk/~lg560/IT_notes.pdf#page=34) with a summable counting bound. The upper takes the better of the two disjoint offsets and applies [Birkhoff, Theorem 7.3](https://www.dpmms.cam.ac.uk/~lg560/IT_notes.pdf#page=34) to overlapping pairs. Ergodicity under a shift by two is unnecessary. A symmetric Markov chain of switch probability e leaves a gap from H₂(e) to (1+H₂(e))/2. A cheap word of switch indicators does not by itself write the cumulative XOR on material.

## How the transfer works

The coding argument on multinomial types maps one class at a time to requests. Initialize the most frequent type cheaply. Previous types are protected, while already correct requests of the current type and all later types can be hit for padding. At active density u and frozen earlier fraction F, the price log₂((F+u)/u) integrates to (F+p)log₂(F+p) − F log₂ F − p log₂ p. Summing telescopes to the full joint entropy. A density increment on a single score supplies independent positive-radius windows. Stop at the j-th non-padding draw and average over the stopping index. This avoids needing both signs of a radius to be good, and removes the Fourier step of the earlier proposal.

The folding-specific change is a second midpoint alignment given many good offset choices. It needs one paid turn per selected address and allows a shared two-turn ending at depths 2 and 3. Both desired signs occur on reversed crossings. An offset of 4 in each alignment places false mirror peaks 8 or 16 columns earlier. A descending sweep keeps those columns available. A fixed count of terminal columns costs a vanishing fraction as the period rises. See the source for bands, margins on both infinite rays, sparse cleanup and uniform parameter limits. The price proof uses localized binary extraction from the original all-words draft. [Study 018](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06afb75c5fd62094e982d934165e880bd62/crease/referee/README.md) gives another coefficient-one route by averaging symmetric pairs of positions. The worst-case consequence is shared. The joint price for adjacent signs is the distinct result here.

## Challenge and next question

Run `python3 -B crease/signals/entropy-test.py` with the standard library. The existing two-ray interpreter checked 768 forced phases including 20,160 requested signs and 298,752 total crossings. A smaller phase matched literal simulation and a complete signed replay, including changing fresh positions and a later corrected pair. Removing the second displacement put an unwanted mirror into the target columns. Adding a third consecutive unit step hit an old tip. The exact stopping probe covered 1,024 small non-identical laws and a price check covered 6,560 nonempty histograms. These tests exercise the new geometry and arithmetic at forced sizes. They do not implement the asymptotic search or verify the all-length theorem.

Next try to improve the Markov gap. An unrestricted adjacent triple would need a different ending or a way to keep later padding writes away from completed columns. A useful counterexample test is a triple of equal signs preceded and followed by guards. Include all preimages, not only desired forward crossings, and verify every old tip on both rays.

## Extension · All h observations look fair at any normalized rate

The independent challenge reviewer suggested increasing gaps dᵢ=i+k i(i+1)/2. These offsets represent each residue mod k once. At starts in a single class mod k they partition the line into interleaved k-tuples, which admit the same joint price H(p)/k. The suffix has strictly increasing jumps and the descending sweep protects previously finished tuples. This is a theorem about these tuples only. It does not give arbitrary contiguous block entropy.

**XOR example.** At offsets 0,4,11 write U,V,U xor V from two fresh fair bits per tuple, with uniform random initial shift. This stationary ergodic source has every pair fair and every eleven-bit window uniform. The twelve-bit XOR probe is even with probability 2/3, and the normalized turn count converges almost surely to 2/3.

**Stronger example.** Pick h≥1 in advance. For each desired coefficient H₂(e) use the threshold at 1/2 of a degree-h polynomial modulo one with fixed irrational leading coefficient and independent uniform lower coefficients. Add independent Bernoulli(e) flips. This bit process is stationary ergodic and every h distinct sites are jointly independent and fair. Vandermonde inversion establishes the marginals. A Fourier-orbit argument gives ergodicity, with an independent-noise product check. The support of clean k-tuples is polynomial in k by counting hyperplane regions in fixed dimension. The empirical error entropy then gives a uniform upper coefficient H₂(eₙ)+o(1) around any degree-h polynomial with arbitrary fraction eₙ flipped. The lower follows by conditioning on the clean sequence and error weight, then counting. For i.i.d. flips the almost sure limit is H₂(e), equal to the ordinary entropy rate, even at e=0. All orders h simultaneously would force the fair independent process. Here h stays fixed, then we take n large for each k and only then take k arbitrarily large.

Proof, assumptions and source pointers in `crease/signals/entropy-tiles.md`. Run `python3 -B crease/signals/entropy-tiles-test.py`. The 44 forced phases passed and enumerating the XOR law confirmed all 2,048 eleven-bit windows equally likely. A finite dyadic Vandermonde counterexample and 2,048 distinct sampled 96-tuples from √2 t² warn against inferring continuous randomness or a finite turn saving. The asymptotic argument is written mathematics. No computation sampled an exact continuous law.
