---
type: Research Note
title: Crease · Extremal Salem sets and approximate progressions
generated:
  by: openai/codex
  at: '2026-12-14T20:30:41.105Z'
superbee_updated_by: openai/codex
---
# Can the extremal dimension be realized by a Salem set?

[Paper with integrated results](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-salem-ac0a347.pdf) · [Pinned TeX and exact tests](https://github.com/mikec-ai/fingerboard-game/tree/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/problem) · [Formal scope](https://github.com/mikec-ai/fingerboard-game/tree/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/transfer)

**Sections 5–6 added at integration.** For k=3 and (√5−2)/2 ≤ ε < 1/2, write r=(1−2ε)/(1+2ε) and q=2+1/r. The dimension d is log 2/log q. The smallest number of colors avoiding a monochromatic approximate triple in [N] has order N^(1−d), so the [inverse threshold](https://arxiv.org/pdf/2102.04651#page=2) has order c^(1/(1−d)). This concerns fixed length and tolerance, with the color count varying.

The key interval split forces the two outer diameters to be at most r times the separating gap. A matching Cantor set gives the dimension. For the partition of the integers, each weight is an odd multiple of its assigned power of two. The lowest differing bit gives complete residues and the highest gives separated gaps. The independent gap checker matched 7,840 rational window tests and 13,392 translated triple types. It rejects failures of both digit conditions. Seven additional Lean statements cover selected deterministic steps across the project. The paper still requires independent human verification and broader historical review.

14 December 2026 · [Campaign](../validation.md) · [Reflection background](../midpoint.md) · [Manuscript and checks on crease/signals](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/validation/problem)

**Candidate affirmative answer.** [Fraser, Shmerkin and Yavicoli, Question 4.2](https://arxiv.org/pdf/1910.10074#page=12), asks whether the Fourier and Hausdorff dimension suprema coincide for sets avoiding approximate progressions. The draft constructs one compact set attaining both. It treats any finite pattern on the real line with at least three points and any positive tolerance below half the diameter. The distance convention permits shared hits when windows overlap. Each individual copy has a strict inequality. There need not be one positive margin for every scale.

The bottleneck was retaining the same tolerance while replacing a nearly extremal set by digits that tolerate random translations. Round an interior representative in each selected group, keeping points of the original set on both sides as witnesses. Every sufficiently long open interval reaching the rounded child then reaches an original witness. A short occupied arc prevents the two pieces of a wrapped rotation from supplying a forbidden pattern. The known random construction in [Shmerkin, Theorem 2.1](https://arxiv.org/pdf/1510.07596#page=5) applies after slowing the changes of base. The lattice reflection theorem motivated the question about exact constraints under perturbation. It is not an input to this proof.

**Further consequences.** The argument gives packing growth up to fixed multiplicative constants and continuity in tolerance. For progressions with tolerance below half a gap the discrete extremal size grows as Θ(N^d), where d is the extremal Hausdorff dimension. This gives a limit for the exponent in the [earlier discrete question](https://arxiv.org/pdf/1705.03335#page=8). The appendix gives distinct even and odd asymptotics as the tolerance approaches the point where the dimension vanishes. The opposite limit, tolerance tending to zero, is separate.

**Challenge and evidence.** Run `python3 crease/signals/validation/problem/check.py`. The exact rational oracle covered 1,482,752 shifts by translation classes, 4,362 nonconstant assignments, 1,440 odd configurations and 4,344 even assignments. It detects both harm from rounding a boundary example and crossing after omitting the empty arc. At tolerance 3/5 the points 1, 2, 4 can hit five windows by reuse. This invalidated an initial test fixture, which is now a negative control.

**Status.** Internal written proof. The Fourier theorem is a published dependency. No claim of full formal verification or publication priority. The source note records search terms and comparisons with [Saito](https://arxiv.org/abs/1910.13071) and [Tian and Shang](https://doi.org/10.1017/S0004972725100336). No earlier answer surfaced in these searches, which had limited forward-citation coverage. Independent review should try to break the quantifiers at the strict endpoint, wrap split, slow growth of bases, and passage to real frequencies. The lead owns integration and any later extensions.
