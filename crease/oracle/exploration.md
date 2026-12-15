---
type: Research Note
title: Shared offsets with periodic lanes
generated:
  by: openai/codex
  at: '2026-12-15T02:57:21.234Z'
superbee_updated_by: openai/codex
---
# Shared offsets with periodic lanes

15 December 2026 · [Reversible goal](../oracle.md) · [Earlier list verification](../law/prior.md) · [Exploration queue](../exploration.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/oracle)

**Decision.** Keep a common tile length, use one offset for all lanes in each row, and pay the sum of marginal miss counts. Selecting the first offset can lose. Substituting the independent one-time miss probability for the realized synchronized frequency can also lose, even with independent stationary ergodic lanes.

## Smallest challenge and a concrete cost

Take independent random phases of the repeated string 01. Each lane is ergodic under a one-bit shift. The two lanes remain either equal forever or opposite forever. The product shift has a nontrivial invariant event. If the two-bit list contains only 01, opposite phases admit no offset covering both lanes exactly. Each lane individually admits one.

For a smaller marginal miss rate, take independent random phases of a 16-cycle with one marked position. At zero error let the dictionary contain every cyclic rotation except the one starting with the mark. Each lane misses 1/16. Over all sliding starts in a realized pair, equal phases give 1/16 and distinct phases give 2/16. The one-time probability is 31/256. The latter underestimates the time average on 15 of the 16 possible relative phases.

A constant offset can repeat the same miss on every tile. At row length qK, form bⱼ(s), the indicator of failure on lane j at sliding start s. Let B(o) count the aligned tiles with any miss at starts o+aK, 0≤a<q. Then

    K minₒ B(o) ≤ ∑ₒ B(o) ≤ ∑_{s<qK} ∑ⱼ bⱼ(s).

Every start appears exactly once in the middle sum. The second inequality uses a union bound at each start. Parts of a row that do not fit a full tile need explicit boundary charges. This calculation needs only the individual sliding frequencies. Even a different coupling with the same marginals preserves each marginal full-measure event. The verified project targets the independent product law. Coupled sources can change the converse.

## What the polyphase comparison tests

A polyphase component retains one residue class of a signal modulo a stride. Here the signal is either the identity of a k-bit word at each sliding start or a lane's failure indicator. The potential error is aliasing when a period shares factors with the stride. Two separate operations address it.

* **Inside a tile** the earlier `spaced_near` argument samples t blocks of width k at a time, copies one literal bit, and repeats for k runs. Run a starts at a(tk+1). For a p-periodic word put g=gcd(p,k) and q=p/g. A run visits a q-cycle. The k starting residues visit each of the g cosets equally often. The total variation between the spaced empirical block frequency and all circular starts is at most r(q−r)/(tq), where r=t mod q. Indeed each cycle point is visited either floor(t/q) or ceil(t/q) times, with r points visited the extra time. Averaging equally over cosets and identifying identical words can only reduce the distance. This finite bound is a hand calculation for periodic inputs. The general ergodic argument uses one-step ergodicity and conditional averages for the powered shift.
* **Across tiles in a physical row** charge aligned starts by the sum over all offsets as above. Selecting a different best phase separately on each lane would demand a different addressing argument. A common phase pays the measured sum of the marginal misses without a product-shift assumption.

The polyphase paper was used to design adversarial tests. The implementation already had spacers and sliding costs. It does not borrow a convolutional classifier or assume any result about image recognition.

## Verified component and limits

In namespace `Crease.Entropy.Breadth.Cover`, `BookSupply.lean` proves `supply`. Fix one stationary ergodic binary marginal μ, k>0, a joint table J with first marginal the actual k-prefix law, and strict per-block allowances i>I(J) in bits and r>E weight. The error allowance e≥0 must either satisfy E Hamming < e k or be zero with J exactly diagonal. For every η>0 and **all sufficiently large** t the length K=(tk+1)k admits a list of at most 2^⌈iK/k⌉ words. Every entry has weight at most rK/k. The μ-probability of no entry within eK mismatches is less than η. Finitely many lanes thus admit one common t.

In `BookZero.lean`, the theorem `exact_disjoint` selects literal inputs with nearby empirical k-block types. The count uses the finite class estimate and a polynomial number of profiles. In `BookMargin.lean`, `room` pays for k literals and rounding in both budgets. The positive-error case uses `eventual_codebook`. The shared `lift`, `spaced_near` and `bad_zero` bridge disjoint lists to actual windows. This proposition supplies data for the pooled construction. It alone makes no assertion about the cost of computing lookups or any native circuit minimum.

The strict load allowance matters even for fair independent bits. At k=1, J diagonal and e=0, set r=1/2 exactly and allow arbitrarily many dictionary entries. For every odd K=t+1 exactly half of the words exceed the load cap by pairing each word with its complement. They must all miss. Thus a version allowing equality cannot promise η<1/2 for every large t. The literal fallback in the full construction may copy exceptions, paying a higher fee.

Lean 4.19 recompiled all three files in a separate output directory over the [previously replayed imports](https://github.com/mikec-ai/fingerboard-game/tree/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law). The axiom report for `supply` was propext, Classical.choice and Quot.sound. The lead owns the full fresh kernel replay and final revision. To reproduce the component, compile BookMargin, BookZero and BookSupply in dependency order with the pinned law modules visible on LEAN_PATH, then inspect `#print axioms Crease.Entropy.Breadth.Cover.supply`.

## Sources inspected

* [Chaman and Dokmanić, CVPR 2021](https://openaccess.thecvf.com/content/CVPR2021/papers/Chaman_Truly_Shift-Invariant_Convolutional_Neural_Networks_CVPR_2021_paper.pdf#page=3), printed pp. 3775–3777, equations (1)–(2), §3.3 and Algorithm 1. Even and odd samples exchange on a one-step shift. Their adaptive choice maximizes a norm over components. Our choice minimizes an actual additive charge shared by lanes.
* [Gray, Entropy and Information Theory, corrected first edition](https://ee.stanford.edu/~gray/it.pdf#page=204), Cor. 9.4.1, gives a sufficient weak-mixing condition for product ergodicity. [Theorem 11.4.1, pp. 231–237](https://ee.stanford.edu/~gray/it.pdf#page=253) covers block coding for asymptotically mean stationary ergodic sources and discusses the Nedoma decomposition. [§12.9, pp. 282–283](https://ee.stanford.edu/~gray/it.pdf#page=304) describes the cyclic modes of a powered shift and inserts spacing symbols for alignment with one design mode. The theorem concerns an ergodic source and a totally ergodic channel. The present proof visits all residues and pays for copied literals. Nedoma 1963, original Gallager and Berger arguments were identified through Gray and were not independently inspected.
* [Jalali, Montanari and Weissman](https://arxiv.org/pdf/1011.3761v2#page=11), Thm. 2 and Remark 3, use empirical count matrices and a fixed slope between entropy and distortion for stationary ergodic sources. [Schönhuth](https://arxiv.org/pdf/0804.2487v1#page=4), Thm. 1, concerns decomposition of asymptotically mean stationary laws. Neither statement supplies this per-entry cap and priced address computation.

Crossref searches included “stationary ergodic sources lossy coding shifted blocks”, “Nedoma ergodic decomposition channel synchronization”, “polyphase decomposition integer decimation phase selection periodic”. arXiv searches paired “ergodic decomposition” and “source coding”, and “stationary ergodic”, “lossy compression” and “empirical”. Some Crossref follow-ups returned HTTP 429. This is a model comparison with known ingredients. Priority remains unresolved.

## Independent experiment

Run the Python 3 script below. It has no project imports, seeds or external inputs. Script SHA-256 is `a77d9e2249b1ef1a28a217b1cb8343bca10d919cf6714edf31e800242bdf489b`.

| Check | Outcome |
| --- | --- |
| All binary words of periods 1–8, k=1–7, t=1–2q | 39,012 tests met the TV bound |
| Full cycles, q divides t | 7,140 exact matches with one spacer, 2,360 failures without it and 1,892 failures with two spacers |
| All marked phases for periods 2, 4, 8, with 1–4 lanes | 5,050 cases. The marginal union bound was tight 2,148 times. The independent probability underestimated the realized miss rate 2,298 times |
| Every pair of four-period bad-start masks, K,q=1–8 | All 16,384 shared-offset inequalities passed |
| Every pair of distinct periods 2–9 and phases, strides 2,4,8,16 | All 3,304 common-offset tests passed. Fixing offset zero exceeded the sum of marginal rates 951 times |

The smallest spacer control uses period 01, k=2 and t=1. Total variation for zero, one and two spacer bits is 1/2, 0, 1/2. Reopen a proposed elimination of the offset bank only if it survives this control, the two-lane phase conflict and explicit computation costs. No change to the paid machine is recommended from this exploration.

```python
from itertools import product
from math import gcd
from collections import Counter
from fractions import Fraction as Q

def compare(w,k,t,skip):
    p=len(w)
    z=(w*(k//p+2))
    words=[z[i:i+k] for i in range(p)]
    target=Counter(words)
    seen=Counter(words[(a*(t*k+skip)+j*k)%p] for a in range(k) for j in range(t))
    return Q(sum(abs(p*seen[u]-k*t*n) for u,n in target.items()),2*p*k*t)

tests=cycles=plain=wide=0
for p in range(1,9):
    for w in product((0,1),repeat=p):
        for k in range(1,8):
            q=p//gcd(p,k)
            for t in range(1,2*q+1):
                v=compare(w,k,t,1)
                r=t%q
                assert v<=Q(r*(q-r),t*q)
                tests+=1
                if r==0:
                    assert v==0
                    cycles+=1
                    plain+=int(compare(w,k,t,0)>0)
                    wide+=int(compare(w,k,t,2)>0)
print(tests,cycles,plain,wide)
print('01, k=2, t=1:',*[compare((0,1),2,1,s) for s in range(3)])

cases=sharp=indep_failed=0
for K in (2,4,8):
    for d in range(1,5):
        for phases in product(range(K),repeat=d):
            miss=sum(any((j+phase)%K==0 for phase in phases) for j in range(K))
            assert miss==len(set(phases))<=d
            cases+=1
            sharp+=int(miss==d)
            indep_failed+=int(Q(miss,K)>1-Q(K-1,K)**d)
print(cases,sharp,indep_failed)

# All pairs of 4-period binary bad-start indicators, including distinct frequencies.
cases=0
for u,v in product(product((0,1),repeat=4),repeat=2):
    for K in range(1,9):
        for q in range(1,9):
            b=lambda z,j:z[j%4]
            score=[sum(b(u,o+j*K) or b(v,o+j*K) for j in range(q)) for o in range(K)]
            total=sum(b(u,i)+b(v,i) for i in range(K*q))
            assert K*min(score)<=sum(score)<=total
            cases+=1
print(cases)

from math import lcm
mixed=alias=0
for p,q in product(range(2,10),repeat=2):
    if p>=q: continue
    for K in (2,4,8,16):
        length=lcm(p,q,K)
        for a,b in product(range(p),range(q)):
            hits=[int((j-a)%p==0 or (j-b)%q==0) for j in range(length)]
            score=[sum(hits[o::K]) for o in range(K)]
            cap=length//p+length//q
            assert K*min(score)<=sum(hits)==sum(score)<=cap
            mixed+=1
            alias+=int(K*score[0]>cap)
print(mixed,alias)
```
