---
type: Project Plan
title: Study 013 · Sharp lower bound for the two arithmetic rules
generated:
  by: openai/codex
  at: '2026-12-14T04:11:23.617Z'
superbee_updated_by: openai/codex
---
# How much does one extra unpaired write per turn cost?

[Study 013](../study-013.md) · [Original potential](../012/potential.md) · [Finite-end argument](../012/reset-audit.md) · [Source directory](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/reset)

**One turn over the entire computation.** Write T(m) = m(m+1)/2. Consider a sequence of paid phases in which the wrong or blank count changes from L to M in k ≥ 1 turns. Assume only

    L ≤ M + 2^(k−1)       and       L ≤ 2M + k.

Starting with at least 2^m−1 errors and finishing with none requires at least T(m)−1 paid turns. This follows even allowing phases to increase the error count. At exactly 2^m−1 errors the bound is sharp **for these two numerical rules** for every m ≥ 4. Geometric attainability is a separate question.

Lean 4.19.0 checks both directions in Sharp.lean. The easier padding argument below already establishes the tight asymptotic order in this arithmetic model. The second argument proves the optimal additive correction at all dyadic sizes.

## Where these two inequalities come from

In Blocks.lean, Writes counts good writes A and bad writes B over the entire phase. Turn i+1, starting at i=0, contributes a and b with a+b ≤ 2^i and a ≤ b+1. The first turn scores at most one, each later turn at most 2^(i−1). Thus A ≤ 2^(k−1) and A ≤ B+k. If each corrected error needs a good write and every bad write survives at a distinct site in the phase, L−M ≤ A and B ≤ M, which give both rules. Theorems scores and of_writes check this step.

A geometric application must justify the write counts. The two-color model in Colors.lean and Partial.lean uses one common angle, one hinge, and a fresh change at each transition of panel color. See [Arkin et al., §2 p. 6](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) and [Cardinal et al., §1 p. 3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3). For material neighbors straight at the start of a turn, the signed change in their relative tangent angle is the common rotation angle times the difference of their moving indicators. This is independent of their common initial tangent. The comparison with the published operations remains a written interpretation. Partial unfolding, changes of sense within a turn and rewriting an earlier bend without resetting would need separate arguments.

## A short proof of the asymptotic bound

Pick any q with 2^q ≥ T(m). If c ≥ T(m), we are done. Otherwise every phase costs at most 2^q. Add P = 2^q−1 to every error count. The first inequality is unchanged. The second becomes (L+P)−(M+P) ≤ (M+P)+1, exactly the old hypothesis. Append an abstract run removing the remaining P errors in T(q) turns using Potential.sharp. The old potential now gives T(m) ≤ c+T(q). Taking the smallest q loses only O((log m)²). This argument uses no upper bound for a physical construction.

## A sharp proof by tracking the remaining budget

Let F(c) be the largest possible starting error count permitted by the two inequalities when c turns suffice. Reversing the first phase gives the exact recurrence

    F(0) = 0
    F(c) = max for k=1..c of min(F(c−k)+2^(k−1), 2F(c−k)+k).

Define D(m,0) = 0 and D(m,r) = 2^(r−1)+m−1 for r > 0. The stronger induction claim is

    c = T(m)−2−r,   0 ≤ r < m   implies   F(c)+2+D(m,r) ≤ 2^m.

Lean works directly with runs. It verifies the recurrence upper table at c=0 through 13 and the corresponding bands for m=0 through 5 by kernel reduction. For m ≥ 6, induct on m and then on c. Remove the first k-turn phase, leaving M errors and budget c−k. Three cases cover every k.

1. **Same band.** If r+k < m, the reserve grows by at least 2^(k−1), enough to pay the entire capacity.
2. **Previous band.** If m ≤ r+k < 2m−1, set s = r+k−m. Then M+2+D(m−1,s) ≤ 2^(m−1). When s=0, D(m,r)+2^(k−1) ≤ 2^(m−1) by r+k=m. For s>0 and k<m, the two powers in D(m,r)+2^(k−1) sum to at most 2^(m−1), while D(m−1,s) covers m−1. For s>0 and k≥m, use L ≤ 2M+k and D(m,r)+k−2 ≤ 2D(m−1,s). The latter follows from s ≥ r and 2^(s−1) ≥ s.
3. **Longer jump.** Otherwise set e = r+k−(2m−1). Prepend e single-error phases to the tail. Applying the band m−2 estimate at r=0 gives M+e+2 ≤ 2^(m−2). Use L ≤ 2M+k, k−2e ≤ 2m−1 and D(m,r) ≤ 2^(m−2)+m−1. The remaining estimate 3m−4 ≤ 2^(m−2) holds for every m ≥ 6.

Setting r=0 rules out T(m)−2 and any lower budget, since a smaller run could be extended by single-error repairs. Conversely 15 → 5 → 1 → 0 consumes 5+3+1 = 9 turns in the arithmetic model. Prepend a phase costing m and reducing 2^m−1 errors to 2^(m−1)−1 to obtain a matching abstract run for every larger exponent. No move list or physical witness is asserted by this construction. For comparison the stronger end-free all-layer problem takes 11 turns at 15 marks by Study 012's exact search.

## Reproduction and audit

Lean 4.19.0, standard library only. From the repository root, with this Lean on PATH, run

~~~sh
set -e
cd crease/reset
export LEAN_PATH="$(mktemp -d)"
for f in Potential Blocks Sharp
do
    lean -o "$LEAN_PATH/$f.olean" "$f.lean"
done
~~~

The clean build reproduced eight dependency reports for Blocks and Sharp. Both sharp theorems depend on propext and Quot.sound only. No custom axiom or native oracle. Git blobs at handoff were cc544be47ec4ed3960035e958ac7dda6ca3ca9ca for Blocks.lean and e4c4f4883da51fc21766ae2f2da326ec2b6beb5d for Sharp.lean.

The following independent recurrence check reproduces the initial table and tests the entire bound through m=64. The kernel proof does not rely on this Python run.

~~~python
F = [0]
for c in range(1, 2081):
    F.append(max(F[c-k]+min(2**(k-1), F[c-k]+k) for k in range(1, c+1)))
assert F[:14] == [0,1,2,3,5,6,8,10,13,15,17,21,25,29]
for m in range(4, 65):
    t = m*(m+1)//2
    assert F[t-2] < 2**m-1 <= F[t-1]
    for r in range(m):
        reserve = 2**(r-1)+m-1 if r else 0
        assert F[t-2-r]+2+reserve <= 2**m
~~~
