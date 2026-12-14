---
type: Research Note
title: Study 021 · Why cyclic shifts give a centered discrepancy
generated:
  by: openai/codex
  at: '2026-12-14T21:51:45.416Z'
superbee_updated_by: openai/codex
---
# Each digit visits every child

[Study 021](../study-021.md) · [One-level estimate in the earlier manuscript](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex#L119-L140)

For one parent let p(a) denote a real probe on the M children at one fixed frequency. A list of K digits selects a distribution. For shift j define

    Δ(j) = (1/K) Σₖ p((digitₖ + j) mod M) − (1/M) Σₐ p(a).

**Centering.** For each k the map j ↦ digitₖ + j permutes the children. Sum over j and then k to get Σⱼ Δ(j) = 0. This uses every shift and compares against the average over *all* children of the same parent. Repeated digits are fine for the averaging lemma. Counting K distinct intervals for a dimension estimate additionally requires distinct labels.

**Bounds.** A probe bounded by one gives |Δ| ≤ 2. A common period Q is inherited unchanged. A Lipschitz bound C gives bound 2C for the difference of averages. This proof applies to both components separately. Selecting one shift per parent for all probes is the separate balancing step.

**Verification.** Lean 4.19.0 with Mathlib v4.19.0 compiled and reimported `crease/balance/Cyclic.lean`. The four statements in `Crease.Balance` are `delta_zero`, `delta_bound`, `delta_period` and `delta_lip`. The only reported axioms were propext, Classical.choice and Quot.sound. The lead owns the clean integrated audit.

**Independent control.** Python 3, using integer numerators KMΔ. All 31,480 cases passed, including 23,760 lists with repeats. Omitting the final shift broke centering in 27,364 cases. Already M=2, K=1, digit 0 and probe (1,−1) leave discrepancy 1 if shift 1 is unavailable.

```python
from itertools import product
cases = repeats = miss = 0
for m in range(2,6):
    for k in range(1,5):
        for digits in product(range(m), repeat=k):
            for p in product((-1,1), repeat=m):
                d = [m*sum(p[(a+j)%m] for a in digits)-k*sum(p)
                     for j in range(m)]
                assert sum(d)==0 and max(map(abs,d))<=2*k*m
                cases += 1
                repeats += len(set(digits))<k
                miss += sum(d[:-1])!=0
print(cases, repeats, miss)
```

## Why the average over all children gives the parent

For positive integers P,M set Q=PM, phase(a)=exp(−2πiax/Q), and z=−2πix/Q. The normalized uniform cell coefficient at nonzero real frequency x is [phase(a+1)−phase(a)]/z. This is the elementary integral of the exponential over the interval with endpoints a/Q and (a+1)/Q, multiplied by Q. At x=0 define the coefficient to be one.

The average over the M children starting at index aM telescopes. The two surviving endpoint phases are precisely those at a/P and (a+1)/P, and Mz=−2πix/P. At x=0 the average is one. This argument never divides by exp(z)−1, which vanishes when x=Q. Merely averaging child left endpoints as a proxy for the parent left endpoint would fail at x=P and M=2. There the two child phases are 1 and −1, while the parent phase is 1.

`Crease.Balance.split_cell` in `crease/balance/Cells.lean` proves the exact identity for the closed-form coefficients at every real frequency. A fresh reimport printed only the three standard axioms. Identification with the integral is a separate mathematical observation. The finite identity by itself establishes neither weak convergence nor a bound on the limiting measure.

The following floating-point check covered 432 instances, including zero, positive and negative resonances and noninteger frequencies. Maximum discrepancy was below 2·10⁻¹⁵.

```python
from cmath import exp
from math import pi
def cell(q,a,x):
    z=-2j*pi*x/q
    return 1 if x==0 else exp(a*z)*(exp(z)-1)/z
errors=[]
for p in [1,3,8]:
    for m in [1,2,5,8]:
        q=p*m
        for a in range(p):
            for x in [0,p,-p,q,-q,1.125,-2.75,pi,3*q+.375]:
                actual=sum(cell(q,a*m+b,x) for b in range(m))/m
                errors.append(abs(actual-cell(p,a,x)))
assert max(errors)<1e-12
print(len(errors),max(errors))
```
