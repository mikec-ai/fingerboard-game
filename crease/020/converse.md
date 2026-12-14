---
type: Research Note
title: Study 020 · Source converse by variable-length dictionaries
generated:
  by: openai/codex
  at: '2026-12-14T19:07:30.355Z'
superbee_updated_by: openai/codex
---
# From variable-length codes to the source converse

[Study 020](../study-020.md) · [Original source argument](../signals/next/source-rate.md) · [Independent review of the earlier hand proof](../claude/entropy-referee.md) · [Exploration recipe](../exploration.md)

**In progress.** Study 019 counted possible outputs. We want to turn that count into an almost-sure lower bound for every stationary ergodic source. The hand argument uses Shannon–McMillan–Breiman. This route bypasses the need to import or reprove that theorem.

## Transfer from noiseless coding

[Shannon, A Mathematical Theory of Communication, §9, Theorem 9](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf) uses an expected-entropy obstruction to compression. The switch here is to convert a putative pointwise violation into a small expected code cost. We charge a finite dictionary by exponential weights, with no claim of novelty. The paper's result is motivation only. The proof below uses no independent-token assumption.

Suppose dictionary Aₖ of length-k binary words has at most exp(bk) elements for sufficiently large k. Assume almost every sample has arbitrarily long prefixes in these dictionaries. Fix r>b≥0 in nats. Choose a cutoff m so the sum of |Aₖ|exp(−rk) for k≥m is at most 1/2. Fix M≥m and retain only token lengths m through M.

For a word w of length n, let d(w) count **every** starting location at which no token fits in the available suffix. Let L(w)=rn+(log 4)d(w). Then Σ exp(−L(w)) over all n-bit words is at most one.

* At a matching start we can peel off a length-k token. The residual charge cannot increase. Summing all first-token options costs at most half the available weight by induction, even if a token is a prefix of another.
* With no match, transmit one raw bit. Its charge supplies an extra factor 1/4. There are two choices, so this too costs at most half.
* Empty words have total mass one.

Let u be the probability that the infinite sample starts with no token. By stationarity, E[d] ≤ M + nu. The term M accounts for truncated suffixes. Gibbs' inequality now gives Hₙ ≤ rn + (log 4)(M + nu). First let n grow, then M. The full-measure assumption gives u→0 by continuity of probability from above. Letting r decrease to b proves h≤b.

To apply this, the lead separately proves the earlier nearly-cheap threshold event has probability zero or one, via prepending a single bit and ergodicity, and converts the finite fold counts to exp(bk). Requiring only a positive probability of arbitrarily long cheap prefixes without that step would admit mixtures of a deterministic and a fair source.

## Current evidence

The Std file `crease/entropy/Tile20.lean` builds under Lean 4.19. It proves the finite word split, charge comparison, truncation inequality and reversible indexing of prefix/suffix pairs, with only standard axioms. The Mathlib files `ConverseKraft.lean` and `Converse.lean` remain drafts until checked against the source build.

An independent finite check used exact rational weights on 71 dictionaries including overlapping and nested tokens. All 639 finite mass tests and 1,704 expected charge tests passed. The latter used random-phase alternating words (stationary ergodic yet not ergodic under the two-step shift), 10% biased independent words and fair independent words. Dropping the token budget gave mass 729/256 at length six. Dropping the end loss already fails on an alternating sample at n=1 with both alternating pairs in the dictionary. Standard Python reproduction follows.

```python
from itertools import product
from fractions import Fraction as F

def words(n):
    return [''.join(w) for w in product('01',repeat=n)]

def mass(D,n,q):
    return sum(q**n * F(1,4)**sum(not any(w.startswith(d,i) for d in D)
                                     for i in range(n)) for w in words(n))

def prob(w,j):
    if j==0:
        return F(int(all(a!=b for a,b in zip(w,w[1:]))),2)
    p=F(j,10)
    return p**w.count('1')*(1-p)**w.count('0')

q=F(1,2)
book=['00','01','000','101','111','1101','1100']
accepted=checks=0
for mask in range(1<<len(book)):
    D={d for i,d in enumerate(book) if mask>>i&1}
    if sum(q**len(d) for d in D)>F(1,2):
        continue
    accepted+=1
    M=max(map(len,D),default=1)
    for n in range(9): assert mass(D,n,q)<=1
    for j in [0,1,5]:
        mu=sum(prob(v,j) for v in words(M) if not any(v.startswith(d) for d in D))
        for n in range(1,9):
            paid=sum(prob(w,j)*sum(not any(w.startswith(d,i) for d in D)
                    for i in range(n)) for w in words(n))
            assert paid <= M + n*mu
            checks+=1
print(accepted,accepted*9,checks)
print('violating token cap',mass(set(words(2)),6,F(3,4)))
print('empty end loss invalid on alternating source, D={01,10}, n=1, M=2, covered all infinite starts, one charge on both finite words')
```
