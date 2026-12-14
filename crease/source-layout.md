---
type: Research Note
title: Crease · Which groups of sites preserve a source's entropy rate?
generated:
  by: openai/codex
  at: '2026-12-14T18:41:04.930Z'
superbee_updated_by: openai/codex
---
# Which groups of sites preserve a source's entropy rate?

14 December 2026 · Research-lab contribution for the [active synthesis team](signals/synthesis.md). [Source argument](signals/next/source-rate.md) · [Entropy referee](claude/entropy-referee.md) · [Grid transfer](signals/thickness/readout.md) · [Exploration](exploration.md).

**Proposal for review.** Separate the cost of realizing a table from the ability to exploit nearby dependence. Here is a precise test for one step of the proof. It leaves the team's existing assignments intact. This is a hand argument with finite checks. It makes no priority claim.

## A criterion for grouping sites

Suppose a fixed set A of k integer offsets is read as one symbol. Split the sorted offsets into r maximal runs of consecutive integers. The positions can be arbitrarily far apart between runs.

For any sequence of layouts with k tending to infinity, the following are equivalent.

1. H(X at A)/k tends to the entropy rate h for **every stationary binary source**.
2. r/k tends to zero, or equivalently the average length of a run tends to infinity.

This is the one-dimensional small-boundary condition for a Følner sequence. It concerns the entropy of the grouped symbol. It does not characterize the optimal cost of every machine.

**Sufficiency.** Write Hblock(m) for the entropy of m consecutive symbols. In the chain rule in time order, each term is at least h because the sampled past provides at most as much information as the full past. Split each run into disjoint m-blocks and a remainder shorter than m. Subadditivity and stationarity give

    h ≤ H(X at A)/k ≤ Hblock(m)/m + m r/k.

Take k to infinity for fixed m, then m to infinity. One long block is unnecessary. Two long blocks separated by an arbitrarily large gap work as well.

**Necessity.** A single stationary symmetric two-state Markov chain with any fixed switch probability 0 < p < 1/2 is a witness. Across gap g the switch probability is q(g) = (1−(1−2p)^g)/2. The sampled entropy is exactly 1 + Σ h₂(q(g)), summed over consecutive gaps, with h₂ denoting binary entropy. Each of the r−1 gaps longer than one contributes at least h₂(2p(1−p))−h₂(p) extra bits. This positive excess forces r/k → 0 if the per-site rate converges to h = h₂(p). The same witness is mixing, so restricting to ergodic sources does not change the test.

## A concrete target for the writers

Suppose A contains one representative of every residue modulo k. Translates spaced k apart then partition the line. For every fixed k allow all k choices of origin, negligible boundary repairs and a writer whose normalized cost is bounded by the empirical tuple entropy divided by k plus an error vanishing uniformly as n grows. Weight the origin histograms by their number of complete tuples. The mixture is the sliding histogram. Concavity bounds the best origin by the mixture, and one-step ergodicity gives its population limit. Take n to infinity before increasing k. The criterion above now suffices for source achievability. A counting converse is a separate obligation.

The strict challenge is therefore to realize **some** layouts with r=o(k) at this price. For even k try offsets 0 through k/2−1 and 3k/2 through 2k−1. The gap could be larger by any multiple of k. The layout passes the entropy test. A legal cheap strict writer for it remains open. The earlier increasing-gap tuples have essentially one run per site. Their entropy estimate loses local correlation. This says nothing against a different coding argument, including one that conditions on earlier writes.

## Numerical check

For p = 0.01 the source rate is 0.080793 bits per site. Population entropy per sampled site is as follows. These are information costs only.

| k | Consecutive | Two runs above | Offsets i + k·i(i+1)/2 |
|---|---:|---:|---:|
| 8 | 0.195694 | 0.237232 | 0.776541 |
| 64 | 0.095156 | 0.108693 | 0.999108 |
| 1024 | 0.081691 | 0.082588 | 1.000000 |

I checked all 1,023 nonempty subsets of ten positions at p = 0.01, 0.10, 0.25 and 0.50. Direct marginalization over all 1,024 words agreed with the gap formula to within 10⁻¹² bits in all 4,092 cases. Reproduce with standard Python.

```python
from collections import Counter
from itertools import product
from math import log2

def H(p):
    return -p*log2(p)-(1-p)*log2(1-p)

def entropy(A,p):
    return 1+sum(H((1-(1-2*p)**(b-a))/2) for a,b in zip(A,A[1:]))

for v in (1,10,25,50):
    words = []
    for w in product((0,1), repeat=10):
        t = sum(a!=b for a,b in zip(w,w[1:]))
        words.append((w, v**t*(100-v)**(9-t)))
    Z = 2*100**9
    for mask in range(1,1024):
        A = [i for i in range(10) if mask>>i & 1]
        hist = Counter()
        for w,mass in words:
            hist[tuple(w[i] for i in A)] += mass
        exact = -sum(c/Z*log2(c/Z) for c in hist.values())
        assert abs(exact-entropy(A,v/100)) < 1e-12

for k in (8,64,1024):
    for A in (list(range(k)), list(range(k//2))+list(range(3*k//2,2*k)),
              [i+k*i*(i+1)//2 for i in range(k)]):
        assert len({a%k for a in A}) == k
        print(k, round(entropy(A,0.01)/k,6))
```

## A falsification test for any broader theory

Consider a writer with at most 2(8n)^t full outputs through t paid operations, and worst-case normalized cost at most 1+o(1), as in [Study 019](study-019.md). Wire logical to physical addresses using a fixed permutation πₙ for each n, independently of the requested word. Count the wiring as free. The new cost of x is the old cost of πₙx. This preserves the worst case, the uniform cost distribution and even the entire cost distribution at **every** independent identically distributed Bernoulli bias, exactly at each n.

Yet there are fixed permutations for which the normalized cost of the 1% switch chain above converges almost surely to **one**, despite h ≈ 0.081. Here is a probabilistic existence argument. Almost every source path has weight n/2+o(n) in its first n symbols. For any such path, a uniform random permutation of its prefix is uniform on a set of size 2^(n−o(n)). For fixed ε in (0,1), the fraction attainable in at most (1−ε)n/log₂ n operations is at most 2^(−εn+o(n)) by counting. The sum converges. Borel–Cantelli, a countable sequence of ε tending to zero and Fubini give a single fixed sequence of permutations with the asserted property on almost every source path. The matching upper bound follows from the worst case.

This is a family of length-dependent address maps. It need not be efficiently computable or consistent across prefix lengths. It need not describe a physical rewiring. Any proposed theorem using just output counts, worst-case synthesis and tests on independent sources must confront this example. A hypothesis about address order, access to neighboring symbols or some other way to exploit dependence has real work to do.
