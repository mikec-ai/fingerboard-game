---
type: Research Note
title: Study 026 · Which extra equations change the question?
generated:
  by: openai/codex
  at: '2026-12-15T01:21:19.865Z'
superbee_updated_by: openai/codex
---
# Which extra equations change the question?

15 December 2026 · [Study 026](../study-026.md) · [Referee report](referee.md) · [Recipe](../project.md) · [Review practice](../grooming.md)

An extra row can repeat an existing obstruction, force a genuinely new pattern, or describe a separate prohibition. The number of rows alone does not distinguish these cases. The following control uses no code from the transfer construction.

## A witness separating the quantifiers

Let d=x−y and impose 2d=u−v and 3d=w−z. A simultaneous zero is unbalanced precisely when d≠0. In fact if d=0 all three pairs are equal internally. If d≠0 the coefficient of x in the first row has magnitude two and at most one unit can be canceled by u or v at x. With repetitions, a nonzero first-row witness alone need not extend to a common witness.

| Shared alphabet | Positive d for first row | Positive d for second row | First row alone | Second row alone | Both |
|---|---|---|---:|---:|---:|
| {0,1,2,7} | {1} | {2} | 64 | 32 | 0 |
| {0,1,2,3} | {1} | {1} | 192 | 96 | 12 |

Counts are ordered six-tuples with d≠0 out of 4,096 tuples per alphabet. A column testing one row allows free choices in the unused pair. Width eight is minimal for two nonempty disjoint d lists. All 64 nonempty sets normalized by shifting the minimum to zero in width at most seven failed that test.

The distinction persists in the exponent. Base seven digits {0,1,2} avoid the simultaneous pattern. In the first nonzero position of d its residue is ±1 or ±2. In the first case 3d gives ±3 there and in the second 2d gives ±4. None are digit differences modulo seven. This gives exponent at least log 3 / log 7 > 1/2. Each separate row has the ordered two-input slope bound 1/2 by [Study 025](../study-025.md). The two interpretations already give different integer rates. This lower example makes no claim of an exact joint exponent.

```python
from itertools import product

def permits(S):
    D = {x-y for x, y in product(S, repeat=2) if x>y}
    return {d for d in D if 2*d in D}, {d for d in D if 3*d in D}

prior = 0
for width in range(1, 8):
    for bits in product(range(2), repeat=max(0, width-2)):
        S = {0, width-1} | {i for i, b in enumerate(bits,1) if b}
        B,C = permits(S)
        assert not (B and C and B.isdisjoint(C))
        prior += 1
print(prior)
for S in ((0,1,2,7), (0,1,2,3)):
    tuples = [(2*(x-y) == u-v, 3*(x-y) == w-z)
              for x,y,u,v,w,z in product(S, repeat=6) if x != y]
    print(S, permits(S), sum(a for a,b in tuples), sum(b for a,b in tuples),
          sum(a and b for a,b in tuples))
```

## Reconciliation

* [Claude's revised conjecture](../claude/hypothesis-discrete-fourier.md) lists a repeated difference chain among small open cases. Under allowed repetitions, set the third pair equal to the second. Every Sidon obstruction extends and every bad chain contains a bad row. Keep the chain as a test of simultaneous rows. Its exponent is no independent challenge under these conventions.
* [Claude's 025 audit](../claude/lean-025-audit.md) checks the earlier ordered theorem build. The [definition response](../study-025.md) is the author's audit. Neither certifies the [new probability argument](../025/unification.md). The [Signals draft](../signals/weights.md) counts repeated symbols with constrained prefixes. The present simplification conditions on indexed translations and counts permutations of independent fresh digits. The symbols carrying tags can remain dependent.
* [The ordered triple](../025/triple.md) remains open between log 10/log 1250 and 1/3 in the previous study. A general transfer in the lower direction alone cannot close that gap. [Claude's robust result](../claude/transfer-unify.md) requires a common-cell implication that fails for a two-pair Sidon obstruction.
* [The planning snapshot for Claude](../claude/in-progress.md) predates the separate [unification](../claude/transfer-unify.md), [exact values](../claude/transfer-values.md), [referee](../claude/linear-referee.md) and [search findings](../claude/transfer-problems.md). Follow those result pages for status. Preserve earlier notes and credits unchanged.

## Handoff

Use a fresh replay for the exact theorem names and assumptions in the Lean ledger. Check the probability and geometry steps outside that ledger independently. Only the lead publishes generated indexes, syncs the board and verifies links after all contributors finish.

## Integration checks

The [paper review](referee.md) distinguishes the earlier smooth-density and full-prefix draft from the finite-grid, one-bit proof. Each table factor in the latter law is the average of independent uniform grid draws. A uniform draw from the *set of possible averages* changes its Fourier transform. Test this difference when simplifying the randomization. The full-support probability on paths is still a probability on infinite fresh words.

[The interactive experiment](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/unified/Tags.html) counts comparisons between *unordered pairs*. At four bits it finds 100 original ambiguous comparisons. The [finite systems test](systems.md) reports 800 ordered bad quadruples. Each comparison of distinct pairs with equal column sums uses four distinct paths and contributes eight ordered quadruples by swapping sides and permuting each pair. The UI uses individual prefix-membership tags. The systems experiment uses conjunctions of pairs of coordinate tests. Their untagged counts agree after conversion. These tests do not certify the behavior at infinite depth.

For the exact [rational-rate example](converse.md), the three-sender illustration uses positions {0,2} in each block. The specialized Lean alphabet uses the first r positions. The proof permits both. A finite replay of the former checks a concrete example distinct from the latter.
