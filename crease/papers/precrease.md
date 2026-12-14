---
type: Project Plan
title: Why five mountains can take four folds
generated:
  by: openai/codex
  at: '2026-12-14T03:54:53.689Z'
superbee_updated_by: openai/codex
---
# Why five mountains can take four folds

[Research atlas](../atlas.md)

A1 asks for the shortest all-layer sequence that collapses a finite strip of n assigned, equally spaced creases to one panel without unfolding. In precreasing, the output is a pattern of marks. A temporary wrong bend can be useful. Keep these objectives in separate benchmark tables. Page numbers below refer to the linked author PDFs.

## Three primary sources

**Cardinal et al., [Algorithmic Folding Complexity](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf) (2011).** Section 1, pp. 2–4 defines zero-thickness integer folds. The last fold at each crease determines its mark. Unfolding is free. Full unfolding resets geometry, reverse unfolding undoes a suffix of moves. Their constructions are end-free, meaning they work on an infinite strip without marking outside the target.

- Theorem 1, p. 4 gives O(log² n) folds for uniform and alternating marks with all-layer folds and full unfolding. Theorem 2 and Corollary 1, pp. 5–7 give Ω(log² n / log log n) even with some-layer folds under full unfolding.
- Theorems 3 and 4, pp. 7–9 give Ω(n / log n) with high probability for random strings and O(n / log n) for every string under some-layer folds and reverse unfolding. These are move counts. The authors flag exact complexity on p. 4 and the all-layer counterpart of the upper bound on p. 9. Those are historical questions under their rules. This review establishes no present open status.
- **A1 consequence.** The elementary lower bound ⌈log₂(n+1)⌉ applies because the width can shrink by at most half per fold. Proposition 1, p. 6 gives a parity constraint. In A1 every reflection x ↦ 2h − x preserves integer parity. Flip all even-indexed M/V assignments and invert exactly the even-hinge world senses in a certificate. The same hinge sequence still works. This also holds for odd indices. Uniform and alternating strips each need exactly n A1 folds. Every overlap of two or more panels pairs equal signs at distance one on opposite sides of the hinge, so only single-panel end folds can succeed. The equal-neighbor contradiction holds for arbitrary positive widths too. Whenever such a strip folds it requires one turn per mark. Unequal widths can also prevent a solution.

**Akitaya et al., [Infinite All-Layers Simple Foldability](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf) (2020).** Section 3, pp. 4–6 encodes spacings and signs as a string. Theorem 1 decides 1D fully assigned or wholly unassigned feasibility in deterministic linear time. Its substring reduction explains why interval states suffice for assigned A1. Choosing any safe hinge preserves existence. It gives no guarantee on shortest length.

**Akitaya et al., [Complexity of Simple Folding of Mixed Orthogonal Crease Patterns](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf) (2023).** Section 3, Fig. 3, Lemma 3.1 and Theorem 3.2, pp. 9–12 explain how a reflected mark can assign an unknown crease and destroy future feasibility on a general strip. Testing the geometrically plausible hinge nearest an end yields an O(n³) decision procedure in the proof. Theorem 3.2 states polynomial time and the footnote on printed p. 1036 sketches O(n²). For equal spacing the outermost hinge is always available. To optimize mixed strips, carry induced assignments or equivalent constraints in the search state. A useful small oracle enumerates all completions of the unknown signs and minimizes their assigned A1 costs.

## Testable extension · Finite full unfolding

Here is a derived example for an explicitly **finite** precrease model with all-layer folds and free complete resets. The target is five mountains. Use fixed world coordinates 0 through 6, always turning the left portion, always folding in world sense M.

| Hinge | Resulting vertex positions | Marks in original order |
|---|---|---|
| 2 | 4 3 2 3 4 5 6 | ?M??? |
| 4 | 4 5 6 5 4 5 6 | ?M?M? |
| 5 | 6 5 6 5 6 5 6 | MMVMM |
| Full reset | 0 1 2 3 4 5 6 | MMVMM |
| 3 | 6 5 4 3 4 5 6 | MMMMM |

Four folds are optimal here. With no intermediate reset, marking every crease forces a unit stack, so the A1 lower bound for a uniform strip applies. Three folds split by a reset can mark at most four unique creases. A two-fold phase marks at most 1 + 2, and a one-fold phase adds at most one. A final reset preserves all marks. The construction uses a finite boundary and does not establish an end-free result.

Next test a verifier tracking geometry and last marks separately. Enumerate short strings by breadth-first search, allowing a full reset immediately before each paid fold. Test that the four-fold example succeeds only under the new rules and apply the parity transformation to every witness.

## Citation check

Screened [journal citations](https://api.openalex.org/works?filter=cites:W2783369107) and [conference citations](https://api.openalex.org/works?filter=cites:W1498164696) on 14 December 2026. Two adjacent publisher abstracts optimize different quantities. [Uehara](https://doi.org/10.1007/978-981-96-6561-7_26) aligns a polygonal line for one cut. [Doan et al.](https://doi.org/10.1007/978-3-032-42866-0_7) count creases in a final cross-section. This limited screen found no directly comparable shortest A1 benchmark and cannot establish novelty.
