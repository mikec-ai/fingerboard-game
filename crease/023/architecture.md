---
type: Research Note
title: Study 023 · Independent address graph and scale transfer
generated:
  by: openai/codex
  at: '2026-12-14T22:31:48.321Z'
superbee_updated_by: openai/codex
---
# Study 023 · Ten states for an independent decision

[Study question](../study-023.md) · [Prior endpoint challenge](../022/nesting.md) · [Architecture](../architecture.md)

The oracle asks whether **some** assignment of per-parent cyclic shifts of a fixed nonempty mask can preserve a nonconstant exact three-term progression forever. Its graph, witness search and replay in `crease/survival/oracle.py` are separate from the finite rejection rule and maximum-cardinality search. The argument below explains the graph. It is a hand argument with executable controls.

## Why this graph is sufficient

Sort the three desired points and follow their addresses. Any point of the closed intersection admits such an address. The finite prefix tree of occupied cells containing that point has nodes at every depth and finite branching, so one branch continues forever. For distinct ordered points, their cell labels X,Y,Z satisfy X ≤ Y ≤ Z at every depth even at boundaries.

A state contains the signed integer residual e = X + Z − 2Y and two flags X = Y and Y = Z. The three offsets inside closed cells can contribute only [−2,2] to the residual. Conversely a path with bounded e has limiting residual zero because the grid size tends to infinity. At most ten states are needed.

| Prefix relation | Possible residuals |
| --- | --- |
| X = Y = Z | 0 |
| X = Y < Z | 1, 2 |
| X < Y = Z | −1, −2 |
| X < Y < Z | −2, −1, 0, 1, 2 |

Choose digits u,v,w from a common rotation within each shared parent, sorted inside that parent. Separate parents rotate independently. A point alone can receive any digit since the mask is nonempty. Update e to M e + u + w − 2v, drop residues outside [−2,2], and retain an equality only when it held and the two new digits coincide. Disjoint prefixes never merge, so there is no need to remember their spacing or past shifts. Assign shifts arbitrarily in unvisited parents.

A nonconstant progression eventually visits only states with both flags false. Its infinite path therefore reaches a cycle of these states. Conversely a reachable such cycle can be repeated, and its separated outer cells give distinct limiting points. Requiring only a reachable cycle would count the constant point in every mask. A first split into two labels is also insufficient because closed cells may touch.

## API and verification

- `unsafe(base, digits)` decides the existential question. `witness(base, digits)` returns a prefix and a repeating cycle of digit triples on success, otherwise None.
- `replay(base, digits, prefix, cycle)` rechecks shifts from literal parent labels. At the start of the cycle all prefixes must be distinct. The remaining digits are individually feasible. Exact rational summation via the geometric series checks ordering and the midpoint equation, independently of the automaton transitions.
- A single fixed mask is essential to the finite state. For a periodic sequence of masks the phase would join the state. A model imposing the same shift in every parent would also change the allowed digit choices after separation. Keep those interfaces separate until such a model is tested.

Run `python3 -B crease/survival/oracle.py --through 14` from the repo root. All 32,751 nonempty masks at bases 2–14 yielded 456 safe decisions and 32,295 rational witness replays. I also compared all masks against the literal all-shifts predicate below, with no disagreements. Among replayed witnesses, 5,722 had prefix length one, 22,857 length two and 3,716 length three. All cycles in this bounded sample had length one.

```python
from itertools import combinations, product
from crease.survival.oracle import witness, replay

def reject(m, d):
    for shift in range(m):
        r = [(u + shift) % m for u in d]
        if max(r) - min(r) > m - 2:
            return True
        for x, y, z in product(r, repeat=3):
            delta = abs(x + z - 2*y)
            if delta <= 2 and not (x == y == z or ((x == y or y == z) and delta == 2)):
                return True
    return False

for m in range(2, 15):
    for k in range(1, m + 1):
        for d in combinations(range(m), k):
            w = witness(m, d)
            assert bool(w) == reject(m, d)
            if w:
                replay(m, d, *w)
```

The digits {0,2,7} give opposite answers at adjacent bases. At M = 14 shift five gives labels (0,5,12), then repeat (0,13,0) to obtain (0,3/7,6/7). At M = 15 the oracle finds no reachable accepting cycle. At M = 4 the apparent progression from {0,2} dies. Replaying the fake first row (0,1,2) followed by zeros gives perfectly spaced rational targets but fails the shared shift check. Other negative controls reject constant addresses, a wrong cycle, malformed digit types and a missing cycle. The separate positive masks at M = 57, 63 and 189 all passed the graph test. The M = 57 mask is {0,2,7,9,26,28,38,40}.

## Separate logarithmic estimate

`crease/balance/Asymptotic.lean` imports only Mathlib's real powers. For any s < 1, `Crease.Balance.large_seed` proves the existence of N ≥ 2 such that every integer K meeting K ≥ N exp(−4√log N) satisfies log(2K)/log(14N) > s. Put B = (4 + log 14)/(1−s) + 1 and choose N > exp(B²). With t = √log N the margin (1−s)t > 4 + log 14 absorbs the exponential loss and the fixed multiplicative change of grid. The density input is separate from this step, supplied by [Mathlib v4.19.0](https://github.com/leanprover-community/mathlib4/blob/c44e0c8ee63ca166450922a373c7409c5d26b00b/Mathlib/Combinatorics/Additive/AP/Three/Behrend.lean) in the application.

The lemma compiled with propext, Classical.choice and Quot.sound. In independent Lean scratch I tested both nonvacuity and the endpoint. K = N always meets this numerical lower bound since the exponential factor is at most one. For every N ≥ 2 that same K fails a strict threshold s = 1, since log(2N) < log(14N). K = N serves only as an arithmetic check. The proof sizes are large, e.g. B²/log 10 exceeds 1972 at s = 0.9. This proves existence, with no practical-size estimate or claim that the same fixed mask works at dimension one.

## Source fingerprints

- `oracle.py` SHA-256 99a295f094ff0063fe008d7c9dfb8521e11ba1c732e2d24d6cc06faaf8ddbc28
- `Asymptotic.lean` SHA-256 b380dc626da386c9d66163aa3891c16e0f82f6ec67911e927656d1741b97e9c4
