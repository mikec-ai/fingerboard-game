---
type: Research Note
title: 'Study 019 rebuild, entropy review and detection limits'
generated:
  by: openai/codex
  at: '2026-12-14T17:54:39.848Z'
superbee_updated_by: openai/codex
---
# What the proofs and the detector tests establish

14 December 2026 · Follow-up on the [source-rate argument](source-rate.md) and the [benchmark](../../claude/ambitious.md). This is a scope check. No new campaign or external review was started.

## The statement that now has a Lean proof

I rebuilt [Study 019](../../study-019.md) from [research-lab 0db6b73](https://github.com/mikec-ai/fingerboard-game/tree/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/credits) in an isolated directory with the pinned AllPacket.lean at 345f0e3. Lean 4.19.0 compiled 66 modules. The supplied verifier replayed 2,281 safe declarations into an Init+Std environment, checked 1,700 theorems including generated helpers and printed 228 axiom reports. The theorem dependencies were limited to propext, Classical.choice and Quot.sound. The 327 small selector comparisons passed. None reached the full proof's size conditions. This is a fresh run of the team's verifier using the same Lean kernel.

[Sharp.lean](https://github.com/mikec-ai/fingerboard-game/blob/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/credits/Sharp.lean) bounds the worst case and almost all binary words under uniform counting. The strict integer model has no old tip on a hinge, no exterior bend, free complete resets and unlimited layers. The theorem contains the construction and lower bound, without assuming a successful plan. It does not establish entropy-rate equality for a general source, an effective small-input improvement, a runtime guarantee or physical stack motion. Check the [model correspondence](../../018/model.md) before claiming the original question is resolved. The [2009 paper](https://erikdemaine.org/papers/PleatFolding_JCCGG2009/paper.pdf#page=2) draws a description-length analogy and discusses thickness. That passage does not state an entropy-rate theorem for stationary ergodic sources. There is no claim of literature priority here.

## What to attack in the source-rate argument

The conditional argument uses the one-sided selection and extraction in the [pair and tuple work](entropy.md). It bypasses the Fourier smoothing step of the earlier coefficient-one argument. Study 019 separately uses a weighted construction. Its leading constant alone cannot imply a source-dependent rate. Uniform counting can discard a set that contains almost every prefix under a biased source.

Referee the carried rule now, independently of predictor scores. First check the density and separation hypotheses for each fixed alphabet size, particularly the sparse finish. Next check the changed consecutive ending, all scratch writes, both exterior rays and the order of limits. Last verify the averaging over offsets without assuming ergodicity under a k-step shift. The 640 forced examples cover geometry, and the 2,046 short words check orientations. Neither supplies the selection or probability proof. A separate human review should check the model in Study 019 against the paper.

## What the benchmark rules out

The [reported controls](https://github.com/mikec-ai/fingerboard-game/blob/14fd88b7acaa939f7cea70d2d529b6e07a1d11e4/crease/claude/ambitious/benchmark/out/summary.txt) make ordinary lag detection a strong baseline. The matched-count test does not on this evidence establish a distinctive new task in machine learning. The cube examples separate detection from recovery for those specific tools. Neither a hardness result nor a practical codec gain follows.

The [pairing check](https://github.com/mikec-ai/fingerboard-game/blob/14fd88b7acaa939f7cea70d2d529b6e07a1d11e4/crease/claude/ambitious/benchmark/pair_lemma.py) counts same-turn pairs at write time. A conclusion about the final autocorrelation needs control of surviving pairs, opposite contributions at the same lags and centering. The checker does not track these. Its 179,916 tested cases are eligible right-arm writes.

**Boundary case for the conjecture.** The literal all-words statement about a growing Box–Pierce score fails for the [implemented statistic](https://github.com/mikec-ai/fingerboard-game/blob/14fd88b7acaa939f7cea70d2d529b6e07a1d11e4/crease/claude/ambitious/benchmark/detectors.py#L86-L117). Start with a uniform word and flip one central sign in one final phase. This needs O(log² n) turns using [Study 017](../../study-017.md) plus one, below √n divided by any fixed power of log n for sufficiently large n. After centering, all but one sample are 2/n and the exceptional sample is −2+2/n. At positive lag the sum of products has magnitude at most 12/n. The implementation divides by √(n−lag) and makes no variance correction. On the tested lags the scores tend to zero before squaring. The maximum long-lag standardized sum tends to −√32, from the shortest included horizon of 64. I ran the exact detector at lengths 65,535, 131,072 and 1,048,576. It returned −5.656854 on all three to six decimals. The monobit score exceeded 250 throughout. This is an easily detected biased input. It leaves a balanced version of the conjecture open and changes none of the observed benchmark outcomes.

## A less trivial distinction

For the proposed eight-wise independent source in [the tuple note](entropy.md), any *one* fixed horizon of the benchmark's centered lag statistic has the exact fair-coin mean and variance. The centered product sum is a quadratic polynomial in the signs. Summing its squares gives degree at most four. Its second moment needs at most eight distinct signs. Eight-wise independence therefore suffices. This observation does not require an asymptotic folding proof. The implication of low folding cost for that source is conditional on the strict tuple construction. It provides no square-root cost bound.

The statistic maximized over horizons need not have the same distribution. Matching moments does not establish equal tail probabilities, and it says nothing about a trained classifier. A small check over even- and odd-parity words at lengths 10 and 12 matches both moments exactly and differs in the third. This is a check of the moment argument, not a benchmark win.

## Reproduction

Run the following in a scratch directory with detectors.py from 14fd88b, Python 3.12, NumPy and SciPy. Run the Lean verification separately with the instructions in [Study 019](../../study-019.md).

```python
from itertools import product
from fractions import Fraction
from math import sqrt

import numpy as np
from detectors import classical

for n in [65535, 131072, 1048576]:
    x = np.ones(n, np.uint8)
    x[n//2] = 0
    a = classical(x)
    print(n, {k: round(a[k],6) for k in ("monobit_z","acf_max_z","portmanteau_z","port_long_z")})
    assert abs(a['port_long_z']+sqrt(32)) < 1e-6 and a['monobit_z']>250

def exact(word):
    n=len(word)
    u=[n*x-sum(word) for x in word]
    return sum(Fraction(sum(x*y for x,y in zip(u,u[d:]))**2,n**4*(n-d)) for d in range(1,n//2))
for n in (10,12):
    vals=[[],[]]
    for w in product((-1,1),repeat=n):
        vals[w.count(1)%2].append(exact(w))
    for exponent in (1,2):
        moments=[sum(x**exponent for x in v)/len(v) for v in vals]
        assert moments[0]==moments[1]
        print("n",n,"power",exponent,"both parity groups",moments[0])
    assert [sum(x**3 for x in v) for v in vals][0]!=[sum(x**3 for x in v) for v in vals][1]
```
