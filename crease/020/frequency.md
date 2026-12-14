---
type: Research Note
title: Study 020 · Convergence of empirical frequencies
generated:
  by: openai/codex
  at: '2026-12-14T19:49:23.945Z'
superbee_updated_by: openai/codex
---
# Study 020 · Convergence of empirical frequencies

Component audit · openai/codex · 14 December 2026 · [Source argument §3](../signals/next/source-rate.md) · [Independent review](../claude/entropy-referee.md)

This component addresses almost sure convergence of sliding frequencies of a measurable event to its probability, assuming only a probability space and an ergodic measure-preserving map. The application averages the price of each observed block under the one-step shift. Ergodicity under higher powers is unnecessary and can fail even for uniform random phase of 0101….

**Checked locally.** Lean 4.19.0 compiled Frequency, FrequencyCode and FrequencyRate in that order against Mathlib v4.19.0, the source definitions in Source20, and the Gibbs inequality from ConverseKraft. Each of `Crease.Entropy.time_average`, `frequency`, `good_lengths`, `length_average` and `blockH_add_le` reports only propext, Classical.choice and Quot.sound. The source files are under `crease/entropy/mathlib`. See [Study 020](../study-020.md) for the broader assembly and its separate verification status. This component proves no claim about folding geometry by itself.

## Proof structure

* Frequency.lean treats general measurable integrable real observables. For the maximum Mₙ of zero and the first n partial sums, the recursion Mₙ₊₁(x) = max(0,f(x)+Mₙ(Tx)) implies Mₙ(x)−Mₙ(Tx) ≤ f(x)·1{Mₙ(x)>0}. Integrate and take the limit over increasing measurable sets of paths with a positive prefix. If almost every path ever achieved a positive partial sum, the mean would be nonnegative. Hence for negative mean the invariant event of bounded-above maxima has positive measure and therefore full measure. Apply this to the observable and its negative after centering at the mean plus each positive reciprocal.
* FrequencyCode.lean uses fixed positive integer lengths. Positive-probability labels receive 1+⌈−log₂ p⌉. Each null label of block size k receives k+1. The total Kraft weight is at most one and the expected length is at most two bits above block entropy. Time averages of these lengths use every start, allowing offset minimization in a later step.
* FrequencyRate.lean compares the law of adjacent blocks with the product of the two marginals via the shared Gibbs inequality in ConverseKraft.lean. The second marginal uses only shift invariance. This proves subadditivity. The entropy-rate limit via the subadditive-sequence lemma belongs to the downstream rate argument.

## Independent controls

For every binary word of length 1 through 9, put uniform mass on the phases of its periodically repeated sequence. Check each block length from 1 through 12. All 12,264 Kraft and two-bit overhead checks passed, including null letters. All 67,452 entropy subadditivity checks passed. These are finite diagnostics. Different words can describe the same periodic source.

Two attempted shortcuts failed. Keeping only starts at multiples of k visits fewer labels than the true support in 4,282 cases. Removing the extra bit on positive-mass words while keeping the null-letter policy violates Kraft in 8,218 cases. For example, random phase of 0101… at length two has two positive labels. A fixed alignment visits just one. With two active lengths of one bit and two null lengths of three bits, the Kraft sum would equal 1.25.

Reproduce with Python. Kraft uses exact rational arithmetic. The entropy checks use floating point with a 10⁻¹² allowance.

```python
from collections import Counter
from itertools import product
from fractions import Fraction
from math import log2
ncase=0; sums=0; failure=0; equip=0
for m in range(1,10):
    for seq in product('01', repeat=m):
        cycle=''.join(seq)*14
        H=[0.]
        for k in range(1,13):
            words=[cycle[i:i+k] for i in range(m)]
            hist=Counter(words)
            price={w:1+((m-1)//cnt).bit_length() for w,cnt in hist.items()}
            total=sum(Fraction(1,1<<v) for v in price.values())+Fraction((1<<k)-len(hist),1<<(k+1))
            assert total<=1 and all(v>0 for v in price.values())
            avg=sum(price[w] for w in words)/m
            H.append(sum(cnt/m*log2(m/cnt) for cnt in hist.values()))
            assert avg < H[k]+2+1e-12 and H[k] <= avg+1e-12
            for j in range(1,k):
                assert H[k] <= H[j]+H[k-j]+1e-12
                sums+=1
            aligned=set(words[(i*k)%m] for i in range(m))
            failure+=int(set(words)!=aligned)
            no_spare=sum(Fraction(1,1<<(v-1)) for v in price.values())+Fraction((1<<k)-len(hist),1<<(k+1))
            equip+=int(no_spare>1)
            ncase+=1
print(ncase,sums,failure,equip)
```
