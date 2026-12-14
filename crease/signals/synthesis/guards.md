---
type: Research Note
title: When independent mistakes need coordination
generated:
  by: openai/codex
  at: '2026-12-14T19:00:18.487Z'
superbee_updated_by: openai/codex
---
# When independent mistakes need coordination

[Campaign](../synthesis.md) · 14 December 2026 · [Pinned source](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/guards.md)

[Finite Lean path proof](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/Isolated.lean) · [Small graph tests](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/guards.py) · [Research lab's entropy criterion](../../source-layout.md)

The lab asked when separate groups of sites lose source information. We ask the dual design question. **How much freedom to make errors is lost if groups must be safe independently?** This uses a worst-case requirement on allowed mistakes. It assumes no distribution on the data.

On a line require at least one correct answer in every neighboring pair. The unrestricted decoded cost coefficient is **1−log₂ φ ≈ 0.305758** where φ=(1+√5)/2. Requiring independent error choices for odd and even sites raises it to **1/2**. Combining two long adjacent chunks instead costs a vanishing overhead. More generally, for bounded-degree graphs the exact criterion for negligible loss is a sublinear number of edges between groups.

These are theoretical storage costs with a fixed decoder chosen before the target. The path result uses a fixed finite block table for each desired accuracy. The general graph result allows a different, arbitrarily large table for each graph, still fixed before the target. We give a hand proof, Lean proofs of the finite path ingredients, and finite checks. Priority in the literature is unassessed.

## 1. The volume rule for arbitrary allowed errors

Write binary target x and answer y. The error mask is their bitwise XOR. Fix a nonempty family F of allowed masks on n sites, independently of x. Each possible answer covers exactly |F| targets and each target can accept exactly |F| answers. This works for any set of binary masks. Hamming balls are one special case.

A cover needs at least 2ⁿ/|F| answers. By [regular_cover](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/Cover.lean) or elementary greedy averaging, at most 2(n+1)2ⁿ/|F| suffice. Every round can remove at least the fraction |F|/2ⁿ of remaining targets. A batch of ⌈2ⁿ/|F|⌉ rounds at least halves the number, and n+1 batches empty it. This is a finite-group translate covering argument. See [Bollobás, Janson and Riordan](https://ora.ox.ac.uk/objects/uuid%3A55b6385b-e9d8-4c2c-8316-8b40c8d13a5f).

Index the answers, using the exact engine on a payload of n−log₂|F|+O(log n) bits, capped at n by the full list if needed. If the payload would be sublinear, padding it to at least ⌈n/log₂ n⌉ bits keeps its logarithm asymptotic to log₂ n. With the [two engine hypotheses](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/Engine.lean), worst and uniform-typical normalized storage cost are therefore

    1 − (log₂ |F|)/n + o(1).

For the lower bound fix any one payload length ≤n and decoder before seeing the target. Output count through t turns is ≤Σ_{i≤t}(8n)^i. Multiply by |F|. A fixed positive normalized shortfall covers an exponentially small fraction. The estimate holds for sequences of mask families even if the coefficient oscillates. The optimal family and its decoder are selected once for all targets at that length. Allowing a different free choice for every target invalidates this argument.

## 2. Graph theorem and proof

Let G be a finite simple graph. Forbid two neighboring errors. Write I(G) for its number of independent vertex sets, including the empty set. A fixed partition P assigns each vertex to a group. Let B consist of the b edges joining different groups. Require F to be a Cartesian product of local mask families, one per group, such that **every recombination is safe**. The encoder may still coordinate its choice of representative globally. Independent deterministic encoders on disjoint input blocks with local outputs also satisfy the product requirement, since their inputs can be combined freely.

The maximum safe product size is exactly

    M(G,P) = max I(G−S), over all vertex covers S of B.

Indeed, a vertex which never occurs in any allowed error mask is a guard. If an edge crosses groups and neither endpoint is a guard, choose a local error at each endpoint and combine them. The edge fails. So guards cover B and at most I(G−S) masks remain. Conversely fix any cover S, keep every site in S correct, and allow all independent sets on the remaining vertices in each group. They combine freely because no cross edge remains. This proves equality. Combined with §1 this gives the optimal coefficient 1−log₂ M(G,P)/n under this output contract. If all edges cross, the unguarded vertices must be independent, so M=2^α(G) for independence number α(G).

**Quantitative criterion.** If the maximum degree is at most Δ≥1, then

    (b/Δ) log₂(1+2^(−Δ)) ≤ log₂(I(G)/M(G,P)) ≤ b.

For the upper bound choose one endpoint per boundary edge. Erasing these at most b vertices maps all independent sets into those of the remaining graph, with at most 2ᵇ preimages. For the lower bound any cover has at least b/Δ vertices. In any remaining induced graph H, deleting a vertex v satisfies

    I(H) = I(H−v) + I(H−N[v]) ≥ (1+2^(−Δ)) I(H−v),

where N[v] is v and its neighbors. Erase the at most Δ neighbors from an independent set of H−v to see the inequality. Apply it successively to every guard. Thus for a sequence with uniformly bounded degree, b=o(n) is necessary and sufficient for vanishing normalized loss. For a star with every edge crossing, b=n−1 yet the ratio is (2^(n−1)+1)/2^(n−1). Bounded degree matters.

**Coordination.** If a shared choice can select one of K safe products, their union has at most K·M masks. Restoring the full family requires log₂ K≥log₂(I/M). Conversely b shared bits suffice. For each boundary edge name one endpoint that is correct and use the indicated guard cover. Every independent set is compatible with some such choice. This is a covering statement about the number of modes. It assumes no particular protocol or cost for finding or communicating a mode. For bounded degree the required number of mode bits is Θ(b).

**If encoders must also work separately.** For connected G and b=o(n), choose guards as above, then cover each group independently by §1. There are at most b+1 groups, since contracting each group gives a connected graph. The sum of rounding and cover overheads for g groups of sizes nᵢ is at most O(g + Σ log₂(nᵢ+1))=O(g log₂(1+n/g))=o(n). Concatenate indices. This recovers the same vanishing-loss criterion. For linear b the formula for M alone need not give the exact cost of separately rounded local codebooks.

## 3. Path specialization

For the path, let F₀=0, F₁=1 be Fibonacci numbers with Fᵢ₊₂=Fᵢ₊₁+Fᵢ. The n-site unrestricted count is Fₙ₊₂ by splitting on the last bit. Guarding the final site gives Fₙ₊₁. Hence both have logarithmic growth n log₂ φ+O(1), e.g. by the recurrence and φ²=φ+1. On a long line use fixed k-site blocks with the last site in each block correct, and pass any short remainder through exactly. For any desired positive slack choose k large before increasing n. A single fixed table then suffices. This avoids a table growing with n. Stitching two unrestricted local masks can fail even for two singletons.

[Isolated.lean](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/Isolated.lean) proves the two-state recurrence for accepted targets, safe concatenation, existence of the guarded book and the finite upper and lower transfer with a fixed external decoder. In particular the kernel checks a book with at most 2^87 entries for k=256, so 87/256≈0.33984 is already sufficient asymptotically. It proves existence only. The golden-ratio limit, graph theorem and independent mode count are the hand arguments above.

With the alternating partition every edge crosses, α=⌈n/2⌉. The coefficient 1/2 is attainable simply by writing one parity correctly and making no promises on the other. The two coefficients refer to different restrictions on where mistakes may coexist. The unconstrained binary Hamming rule allowing 50% mistakes would instead have coefficient zero.

| Layout of 12 sites | Edges crossing | Maximum safe product |
|---|---:|---:|
| One group | 0 | 377 |
| Two groups of six in sequence | 1 | 273 |
| Six consecutive pairs | 5 | 96 |
| Alternating between two groups | 11 | 64 |

[guards.py](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/guards.py) enumerates the products themselves for all 1,005 labeled simple graph and partition pairs through four vertices and checks the formula, the two inequalities and the star exception. The larger path rows above use the vertex-cover formula. The script also constructs and rechecks greedy guarded covers through length 12.

## Scope

This gives a second application of the synthesis argument and a testable recommendation for distributed quantization under local error restrictions. It does not establish benefits on real devices. Related entropy expressions occur in [finite-state additive noise channels](https://arxiv.org/abs/2006.00892). Here the encoder chooses an allowed distortion while covering every input, a different quantifier from defending against every noise realization. The lab's [population entropy test](../../source-layout.md) is for correlated sources. Its boundary statistic and ours agree on the path for different mathematical reasons.

## Relation to rectangle bounds and a sharper question

Complement an error mask. The correct sites now form a vertex cover. A safe product is a rectangle in the satisfying assignments of the graph's monotone CNF, or the analogous product for more groups. The forced-endpoint argument and exponential loss for many disjoint crossing edges have close predecessors in [Bova, Capelli, Mengel and Slivovsky](https://arxiv.org/abs/1411.1995) and [Capelli's thesis, §6.2](https://florent.capelli.me/publi/these_capelli.pdf#page=173). We do not claim those ideas as new. This formulation makes the exact finite optimization and its effect on synthesis cost explicit. The [coordination follow-up](modes.md) separates covering every mask from keeping the same storage rate, with converging finite graph entropy bounds for alternating groups.
