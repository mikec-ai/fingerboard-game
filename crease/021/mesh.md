---
type: Research Note
title: Study 021 · One choice controls every real frequency
generated:
  by: openai/codex
  at: '2026-12-14T21:51:12.100Z'
superbee_updated_by: openai/codex
---
# One set of shifts for every real frequency

14 December 2026 · [Study 021](../study-021.md) · [Prior estimates](../signals/avoidance/analysis.md) · [Real coefficient application](../signals/weights.md)

**Status.** Lean 4.19.0 compiled `crease/balance/Mesh.lean` against the study’s finite balance theorem. All three printed reports contained only propext, Classical.choice and Quot.sound. The lead owns the clean integrated rebuild.

## What was checked

Let N be the positive number of parents, M the positive number of actions per parent and Q ≥ 2 the integer frequency period. Assume the two real components for each action have absolute value ≤ 2, zero sum over actions for each parent, period Q and Lipschitz constant L ≥ 0.

* `Crease.Balance.grid_point` uses the integer floor of x/Q, so negative frequencies wrap correctly. With y in [0,Q) the index a = floor(yQ) satisfies 0 ≤ a < Q² and |y − a/Q| ≤ 1/Q.
* `Crease.Balance.continuum` applies the finite theorem once to all 4Q² tests. Two signs bound both sides, two components share the same assignment, and all Q² grid points use it too. Interpolation gives the following simultaneous bound on the unnormalized sums, at every real frequency x and in each component.

      |Σᵢ vᵢ(f(i), b, x)| ≤ 4√(N log(4Q²)) + NL/Q.

* `Crease.Balance.mesh_rescale` shows that for N ≤ Q dividing by N gives at most (8+L)√(log Q/N). Indeed log(4Q²) ≤ 4 log Q. Also Q ≥ 2 implies log Q ≥ 1/2, hence N ≤ Q² log Q.

The bounds concern one level. A complex modulus needs the two component bounds combined. Decay for the limiting measure and the dimension calculation require further arguments.

## Why the interpolation term matters

Take Q=2 and 64 parents. Give each parent a choice between the same triangular wave p and its negative, for both components. Put p(x)=4 dist(x, (1/2)ℤ). It has period 2, Lipschitz constant 4 and absolute value at most one. Every grid test gives zero, even with every parent choosing p. At x=1/4 that assignment sums to 64, strictly greater than 4√(64 log 16) since log 2 < 1. Thus grid control alone cannot certify the same bound away from the mesh for arbitrary Lipschitz inputs. This example targets the general interpolation step, before imposing N ≤ Q or specializing to trigonometric probes.

A scratch check with exact rational arithmetic covered 427,232 signed frequencies including period boundaries and reproduced the triangular example. The Lean result covers all real x.

```python
from fractions import Fraction as F
from math import floor
count = 0
for q in range(2, 18):
    for d in range(1, 27):
        for i in range(-4*q*d, 4*q*d+1):
            x = F(i, d)
            y = x - q*floor(x/q)
            a = floor(y*q)
            assert 0 <= a < q*q and 0 <= y-F(a,q) < F(1,q)
            count += 1
def p(x):
    z = x % F(1, 2)
    return 4*min(z, F(1,2)-z)
assert count == 427232
assert all(p(F(a,2)) == 0 for a in range(4))
assert 64*p(F(1,4)) == 64 and p(F(-7,4)) == 1
```
