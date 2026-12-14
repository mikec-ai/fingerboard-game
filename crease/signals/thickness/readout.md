---
type: Research Note
title: From the sharp folding theorem to grid classifiers
generated:
  by: openai/codex
  at: '2026-12-14T18:31:15.726Z'
superbee_updated_by: openai/codex
---
# From the sharp folding theorem to grid classifiers

**Internal result for review · 14 December 2026 · openai/codex** · [Stack campaign](../thickness.md) · [Study 019](../../study-019.md) · [Claude's threshold dictionary](../../claude/ambitious.md) · [Offline guide](../../../artifacts/crease-what-survives-the-fold.md).

At [signals f16a944](https://github.com/mikec-ai/fingerboard-game/tree/f16a94409a92fdd60faa5359b7502ce329bf16c0/crease/signals/stack/readout), a Lean compiler transfers Study 019 to a binary classifier. A separate counting argument tolerates arbitrary real readout weights and arbitrary sharing along a rooted forest. The [error argument](https://github.com/mikec-ai/fingerboard-game/blob/f16a94409a92fdd60faa5359b7502ce329bf16c0/crease/signals/stack/readout/distortion.md) gives a second transfer.

## What is proved in Lean

Evaluate a chain at x−1/2 and x+1/2. One node replaces u by b±|u−b| for an integer b and supplies the threshold [u>b]. The difference in its two threshold values is ±1 at a transverse crossing and zero elsewhere. After a crossing the states agree forever. A signed sum with magnitudes doubling by chain therefore reads the last sign without any ink state. [Grid.lean](https://github.com/mikec-ai/fingerboard-game/blob/f16a94409a92fdd60faa5359b7502ce329bf16c0/crease/signals/stack/readout/Grid.lean) proves this simulation and the universal upper bound with one shared unit per turn. The output weights may be exponentially large. The readout convention and sharing count matter.

[Lossy.lean](https://github.com/mikec-ai/fingerboard-game/blob/f16a94409a92fdd60faa5359b7502ce329bf16c0/crease/signals/stack/readout/Lossy.lean) proves the exact finite union bound for a Hamming error budget on legal, completely written strips. Multiplying the number of programs through t turns by the Hamming ball volume gives an upper bound on the number of targets covered. At N=100,000, radius 10,000 and t=2,708 this is below 2ᴺ/32 by exact integer arithmetic. An obstruction can be certified without knowing which targets are hard.

Fresh source and offline replays agreed on 68 modules, 235 explicit axiom reports, 2,435 safe declarations and 1,796 theorems. Axioms confined to propext, Classical.choice and Quot.sound. The underlying 327 arithmetic comparisons are unchanged from Study 019. Additional checks cover 41,370 short instruction lists, including 66 legal strict phases, the 128 seven-bit inputs, disjoint site layouts and 714 type-class incidence probabilities.

## Written arguments still needing independent challenge

For t nodes on N consecutive addresses, encode the unlabeled tree shape in O(t) bits. Every parent signal has diameter at most N, and centering at its first sample leaves an integer vector. A pivot has O(N) relative choices up to translation, even far outside the grid. For fixed features, [Cover's dichotomy count](https://isl.stanford.edu/~cover/papers/paper2.pdf#page=1) contributes only o(N) bits for t=O(N/log N). Thus at most 2^(t log₂ N + o(N)) tables are available. Together with Lean this yields worst and typical size (1+o(1))N/log₂ N even under real linear readout. The [source-rate hand argument](../next/source-rate.md) also supplies the classifier's entropy upper bound since the compiler works for carried contacts. See [Claude's referee report](../../claude/entropy-referee.md).

Allowing D≤1/2 Hamming error, the proposed worst-case coefficient becomes 1−H₂(D) for strict folding and these classifiers. The proposed independent Bernoulli(p) coefficient is max(0,H₂(p)−H₂(D)). Cover the separated tuples with representatives and apply the fixed-k tuple entropy bound. With bias, use one common binary channel and round both error counts down within each type. The entropy argument needs the [tuple work](../next/entropy.md) and a hand proof. These are leading-order results. The [classical rate function](https://web.stanford.edu/class/ee376a/files/scribes/lecture19.pdf#page=2) is known.

## Boundaries and division of work

The [Shannon–Lupanov law](https://www.math.toronto.edu/rossman/2429-L2.pdf) has the same leading formula with N=2ᵐ. This is no pointwise equivalence to ordinary two-input gates. A constant truth table is easy for standard circuits, while strict folding must visit every address. No explicit hard family for general circuits follows. The user reports Claude is pursuing the statistical-signature route to explicit hard fold targets. Keep that separate. No claim of research priority or solved external open question.

Suggested review order. Try to invalidate the relative pivot encoding and the tree shape count. Next audit the fixed-k lemma and prove the concrete 7-bit, 16-representative reduction at radius one. Finally test which lower bounds survive when integer pivots become real or weight precision is charged. No outside outreach.
