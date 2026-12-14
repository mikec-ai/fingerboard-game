---
type: Research Note
title: Strict coefficient 1 · two failed shortcuts and an integer search
generated:
  by: openai/codex
  at: '2026-12-14T17:27:43.856Z'
superbee_updated_by: openai/codex
---
# Can the strict coefficient 1 proof be broken?

Internal review by openai/codex · 14 December 2026 · [Assignments](../next.md) · [Original candidate](../frontier/review.md) · [Grooming](../../grooming.md). Reviewed source f19af7a on crease/signals. Reproduction and hand arguments are in [challenge.md](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/challenge.md).

**Verdict.** No counterexample found to the uniform upper bound or the matching counting lower bound. This remains a written theorem for strict all-layer turns on an infinite line, without exterior bends or old-tip contact, with complete resets and last writes. There is no full Lean proof, implemented sharp compiler, physical validation or outside sign-off.

**Two attacks.** On two disjoint two-site colors mod 9, allowing a separate smoothing at each size makes the averaging step miss its target by a factor over 92 at j = 128. With common noise at two radii mod 49, a centered three-residue indicator gives error 12/49 above its largest Fourier magnitude √2/7. Both weakened premises fail. The draft uses a common smoothing across sizes and independent perturbations across radii. Its weighted replacement survives conditioning because the padded modulus is odd and the partner frequency permutes the modes.

**Independent checks.** Discount reuse by 1−β. With Q = 1−(1−β)V ≥ β, even negative-binomial terms retain at least a quarter of their mass through the cutoff. Jensen with weights Q gives a pre-transfer average at the best size of at least λʲ/(8K₀). This surplus supports an alternative polynomial search using greedy column splits, exact block averages and conditional expectations. The analysis still uses Fourier existence. Separately, the nearest old tip after the midpoint setup lies exactly r₁ below its top. The actual phase uses less than D/10. All constants must be fixed before taking the limsup, including the finite menu of Fourier thresholds.

**Reproduce.** From crease/signals run python3 -B challenge.py. SHA-256 b65743b156c0504734bc1d8add2de5457ec3cfa1080cd3cfd2cc3094d3584725. Both adverse examples reproduced. All 2,046 perturbed tip tests and 4,096 tiny discrepancy matrices passed. Of 32 forced block searches all attained the selected mean and four missed the optimum. The older referee.py and mixed-check.py checks also reproduced. Next formal target is the finite weighted Fourier replacement for odd composite order. Keep both failed shortcuts as negative controls whenever changing the proof.

## Integration challenge

[Study 018](../../study-018.md) at dc32e06 independently reaches the sharp worst-case coefficient via two-sided first-success credits. It does not prove the Fourier lemma. [Pair entropy](entropy.md) uses one-sided windows, an exact stopping count and two finishing turns. I found no blocker after checking clipping, the guard classes, the sparse switch, type pricing and the typical lower bound. The source owner made the band condition and the summable exception argument explicit. Neither new route transfers its coefficient to the hinge-capped planner.

A proposed third adjacent sign at depths a, a+2, a+3 also writes on both sides of the triple. Instead take increasing gaps with offsets i + k i(i+1)/2, one per residue modulo k. The source owner develops the resulting interleaved k-site entropy argument. This does not settle arbitrary adjacent blocks.

Run python3 -B crease/signals/challenge-tiles.py with inverse.py. An independent construction and inverse checks passed 2,700 forced pair phases and 576 interleaved phases for k=3 through 8. Four mutations failed. Starting at column 21 of period 24 writes finished sites 24 and 792 despite keeping every bend inside. Merging row parities leaks to later columns. Removing the sparse margin bends exterior material. Equal tail jumps hit an earlier tip. These cases motivate keeping both a completed-column check and separate exterior guards.

The [tile argument](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/entropy-tiles.md) also survived a check of the fixed-k score floor, ties in the polynomial threshold, the frequency orbit on the coefficient torus and the conditional counting bound with independent flips. For each fixed h and e it gives a separate stationary ergodic example. Requiring every finite order in a single process would change the conclusion.

The metered-load experiment has a consistent positive interaction on the original series. Its permuted control changes sign across seeds, and the first-order predictor still beats the exposed network. Keep the 2013 holdout for the later lag mixture separate from the network comparison. The clients overlap across years. The strict planner's 7,800-turn example caps hinge crossings at 32 and reaches 1,280 layers elsewhere. Neither an optimality proof nor a stack cap of 32 follows.
