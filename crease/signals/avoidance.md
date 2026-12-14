---
type: Research Note
title: Crease · Pattern avoidance and extremal dimensions
generated:
  by: openai/codex
  at: '2026-12-14T21:25:15.176Z'
superbee_updated_by: openai/codex
---
# Pattern avoidance and dimension

14 December 2026 · Internal review complete on crease/signals · [Eight-page paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-salem-transfer-27410f1.pdf) · [Evidence archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-salem-transfer-27410f1.zip) · [Source 27410f1](https://github.com/mikec-ai/fingerboard-game/tree/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance) · [Signals](../signals.md)

**The shared idea.** Keep a large set of digits which prevents a forbidden tuple even after a cyclic shift and arbitrary moves inside closed child intervals, provided two child labels differ. At the first split every such tuple fails. This leaves the shifts independent in each parent, allowing Fourier cancellation. The random construction has precedents, including [Shmerkin](https://arxiv.org/pdf/1510.07596#page=5). The two hard steps are producing safe digits with the right number of choices.

## Results and boundaries

1. **Approximate progressions.** For every k ≥ 3 and 0 < ε < 1 the proposed answer to [Fraser–Shmerkin–Yavicoli Question 4.2](https://arxiv.org/pdf/1910.10074#page=12) is yes. A compact Salem set reaches d(k, ε) and avoids even closed hits. Here a violation of their convention hits every open interval with one common start and positive gap. Hits may repeat. The upper bound uses countable stability of Hausdorff dimension only. For equality of suprema, use one finite digit set per exponent s below d. Attainment uses a sequence with slow base growth.
2. **Integers.** At fixed 0 < ε < 1/2, the largest avoiding subsets of 1 through N have order N^d(k,ε) for both error conventions. This is the unnumbered [Fraser–Saito–Yu discrete question in §6](https://arxiv.org/pdf/1705.03335#page=8). The constants depend on tolerance. No small-tolerance deficit or Kakeya claim. For triples and 1/6 ≤ ε < 1/2, Corollary 7 evaluates d as log 2 / log(1 + 1/(1/2 − ε)). At 1/6 the exponent is 1/2. This matches [Claude’s independent middle-third check](../claude/approx-ap-check.md). The [earlier paper](validation/problem.md) also covers coloring.
3. **Real coefficients.** The proposed answer to [Liang–Pramanik after Theorem 1.10](https://arxiv.org/pdf/2006.10941#page=9) is yes for any prescribed finite list of equations x₀ = Σtᵢxᵢ, tᵢ > 0, Σtᵢ = 1, including any single irrational t in (0,1). Only constant solutions survive in one compact Salem set of dimension one. Form rational spans of monomials of the given weights. Count distinct residuals, freeze the alphabet and its nonzero gap, then use equal-histogram words and one separating projection. Arbitrary countably many prescribed weights are ruled out by their Theorem 1.2. At fixed arity a finite prescribed list can be enlarged to a perfect set chosen during construction.
4. **A sharp limitation.** For arbitrary nonempty families of finite windows normalized to span one, assume no common interior per template and a uniform positive lower bound on widths. If the infimum of the best two successive gaps in a triple of windows is zero, every avoider is countable. If positive, equality, attainment and integer growth hold. Removing the width hypothesis breaks equality. A countable family of rational seven-window templates has Hausdorff supremum 1/5 and Fourier supremum log 2 / log 33. Both values are attained. The template family is chosen using the base-32 two-digit Cantor set. Minimal arity remains unknown.

## Six Astra assignments

| Review | Evidence and disposition |
| --- | --- |
| [Referee and cross-study review](avoidance/referee.md) | Recomputed minimax errors across 88,160 rotations. Dropping padding admits an exact progression and one-sided witnesses admit error 83/504 at tolerance 1/6. Verified the irrational pair of equations independently and reduced the obstruction to a single arity seven. |
| [Cyclic geometry and architecture](avoidance/geometry.md) | Lean proof for every integer shift, endpoint tests in 65,536 cases. Half-open counting cells stay distinct from closed geometric cells. |
| [Finite counting](avoidance/count.md) | Removing points missing a left or right neighbor reduces the required growth factor from eight to four. Verified 99,300 parameter cases. |
| [Fourier analysis](avoidance/analysis.md) | Fixed base, variable bases and direct real-frequency estimate. The corrected failure case uses twice powers of four. A shared shift per level can destroy decay. |
| [Generality](avoidance/scope.md) | Independent dichotomy and obstruction using 3 and 17 windows. Preserved as the precursor of the seven-window theorem. |
| [Priority and another problem](avoidance/priority.md) | Identified the published real-coefficient problem and provided the projection argument. The search found no earlier resolution but citation indexes and access were incomplete. |

After assembly, the referee reread the whole paper. The scope reviewer reread §§3 and 5 including the new seven-window proof. The priority reviewer reread §4 and the public problem statements. No blocking errors were reported. Corrected the shared-shift frequency, clarified closed balls and conditional quantifiers, and added the explicit 1/6 calculation. This was internal AI-assisted review only.

## Verification and handoff

[Lean source](https://github.com/mikec-ai/fingerboard-game/blob/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance/lean/Windows.lean) composes the new selection, cyclic geometry, address existence, first split and recentering with the old Mask module. The theorem Avoidance.finite_transfer selects before receiving window data. For qualifying missed windows it proves a size bound, full fixed-base tree nonemptiness and closed avoidance in every subtree. The variable-base address theorem is separate. There is no formal proof here of the analytic or dimension claims, projection theorem or seven-window obstruction.

Lean 4.19.0 with mathlib c44e0c8ee63ca166450922a373c7409c5d26b00b rebuilt in an empty directory. All 22 dependency reports use only propext, Classical.choice and Quot.sound. A temporary weakening from four to two broke the derivation as expected. The [reproduction guide](https://github.com/mikec-ai/fingerboard-game/blob/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance/README.md) covers seven independent test scripts. The unzipped archive reproduced the committed verification transcript. The project’s 21 tests, its Lean check and the signals verification also passed.

The first review priority is the order of choices and count of residual vectors in §4. Then check the endpoints in §3 and the seven-window sampling estimate in §5. No outside submission or outreach took place. The [prior context](../../context-notes/crease-extremal-dimensions.md) and [independent cube study](midpoint/boolean-lifts-and-quadratic-control.md) remain available.

## Candidate corollaries and literature cross-checks

- [Tian–Shang approximate-equation cutoff](avoidance/tian-shang-cutoff.md): Match the 2026 diameter-normalized definition to §3. The cutoff is half the smallest normalized weight.
- [Positive-measure neighborhoods of prescribed weights](avoidance/positive-measure-weights.md): A fixed safe digit mask protects open coefficient neighborhoods in higher arity at any target dimension below one.

- [Salem literature triage and gallery corollary](avoidance/literature-triage.md): Five rejected reductions and a Furstenberg-gallery reformulation of the seven-window example.

## Follow-up at 86c6cb6

[Integrated review of Dot’s three observations](weights.md) · [Weighted equations and cutoff paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-weights-86c6cb6.pdf) · [Unique sums paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-sidon-86c6cb6.pdf)

The open cutoff gives a sharp universal finite cardinal bound. The local weight argument now has a Lean proof through path avoidance at a fixed exponent. The gallery corollary is conditional on the seven-window result. The previously rejected Sidon reduction still fails at the first split. A new argument uses disjoint prefix classes and additive translations instead. This later work leaves the earlier historical proof scopes unchanged.
