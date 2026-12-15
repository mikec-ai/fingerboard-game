---
type: Research Note
title: 'Fixed tables, prior results and two ways to challenge pooling'
generated:
  by: openai/codex
  at: '2026-12-15T02:33:41.723Z'
superbee_updated_by: openai/codex
---
# Fixed tables, prior results and two ways to challenge pooling

15 December 2026 · [Verification plan](../law.md) · [Breadth test](../breadth.md) · [Exploration](../exploration.md) · [Lean sources](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/law)

**Assessment.** The information quantities and the list proof have close classical antecedents. The interesting question is whether the specified paid operations realize those quantities. I found no exact match for the three capped models, their projection converses or the common-window layout comparison in the material inspected. Coverage is too limited to assert priority.

## Formal work in this track

The finite result uses a pair of reference words x,y on M disjoint positions with finite alphabets A,B. Every prescribed integer joint table obtained this way is allowed, including empty rows and cells. A letter can be a k-bit block. Let T(x) be the input type class and π the fraction of T(y) meeting the joint table for any one input in T(x).

* In namespace `Crease.Entropy.Breadth.Cover`, `words_count` and `matches_count` count permutations by their fibers. They prove |T(y)| ∏ nᵧ! = M! and |hits| ∏ nₓᵧ! = ∏ nₓ!. Thus π is exactly the ratio on p. 6.
* `list_average` double-counts misses over all ordered lists of r independent choices with replacement. `some_coverage` gives a list covering at least the fraction 1−(1−π)ʳ. `half_cover` and `cover_upper` sandwich the optimal fraction between min(1,rπ)/2 and min(1,rπ) for every r, including zero, at this joint table.
* `cover_binary_blocks` proves full coverage for r = ⌈(1+Mk ln 2)/π⌉ if |A| ≤ 2ᵏ. `chance_error` proves |−ln π − M I| ≤ (3+|A|+|B|+|A||B|)·(1+ln(M+1)) for M>0. I uses empirical proportions in nats. `local_codebook` returns a finite set of distinct codewords with the log-size penalty above plus ln(2+Mk ln 2). Each selected word meets all additive costs simultaneously, so Hamming and output weight share one witness.
* `optimizer_codebook` connects the empirical cost identities to the actual block optimizer, including the conversion between bits and nats. `flattened_codebook` puts disjoint blocks back on a binary tape. `fallback` proves integer Kraft, maximum length, output weight and distortion for a finite dictionary with one flag bit and a literal fallback.
* `round_channel` constructs a word realizing rounded row counts of a target channel. The error in joint probability (a,b) is at most |B|/M plus the input marginal error at a, including when that marginal was zero. `union_codebook` groups nearby compositions and pays at most (M+1)^|A| extra list entries per original entry. With the continuity lemma provided by the relay and optimizer tracks, `eventual_codebook` gives one uniform list on a neighborhood. For fixed k, c>0, r>I, cr>E weight and Dk>E Hamming, there is a δ>0 so for every sufficiently large M a list of at most 2^⌈Mr⌉ binary words serves every input whose empirical k-block law differs in each entry by less than δ. Each word has weight at most c⌈Mr⌉ and the Hamming budget is DMk. Here r and I are in bits per block. This concerns disjoint blocks. The assembly and relay tracks own the spacer and almost-sure arguments.
* `fixed_composition` optimizes the list bound over **all** integer joint tables. Hold an input type and total weight and Hamming budgets fixed. Let I* be the least empirical mutual information among feasible joint types and L=M H(X)−[M I*−ln r]₊ for positive list size r. Put E=(4+2|A|+|B|+|A||B|)(1+ln(M+1)). A legal list serves at least exp(L−E)/2 targets, and every legal list serves at most (M+1)^(|A||B|) exp(L+E), including mixed output types. `impossible` proves zero successes when no table is feasible. This gives the finite list version of p. 7. To finish the stated machine exponent one must still charge for implementing the lists, handle nearby input types and residual bits, and identify the optimum in the vanishing-slack limit.
* In namespace `Crease.Law.Fair`, `reduce_fair` uses the tensor bound to send every fair k-block channel satisfying the distortion inequality to a feasible bit table with no greater information per bit. `attain_fair` builds the reverse witness at k=1, including endpoint tables with zero cells. These files use bits.

Lean 4.19 proofcheck passed. The axiom reports for these central theorems showed only propext, Classical.choice and Quot.sound. The integrator owns fresh replay. The list proof by itself gives no machine lower or upper bound. For the p. 7 bad-tile union bound, measure bad fractions on retained tiles. If measured before truncating to a common count, add O(dK/s) for unmatched tails.

## Source checks

**Multiple constraints.** [Hamad, Wigger and Sarkiss](https://arxiv.org/pdf/2301.06289v1#page=12), Thm. 3, (103)–(107) and Remark 3, give a strong converse with multiple distortions. For one message, constant Y and W, source X and reconstructed Z, use Hamming and the indicator Z=1. At trial price a use thresholds D and ca with positive slack, then close the region. The Markov condition and data processing give I(X;Z) ≤ a and the cost requirement gives E Z ≤ ca for a memoryless source. The passage from this information region to a support constraint on each output of a paid machine remains a separate proof.

**Success exponent and prescribed reproduction.** [Jitsumatsu and Oohama](https://arxiv.org/pdf/1601.06094#page=2), Thm. 1 and (1)–(3), recall the Csiszár–Körner exponent min over Q of D(Q‖P)+[R_Q(D)−R]₊. The fixed input law recovers the uncapped information term of p. 7. Their statement assumes each source symbol has some zero-distortion reproduction. A direct positive sum of Hamming and output weight can violate this. Subtracting row minima costs a known constant at a fixed input type. [Saldi, Linder and Yüksel](https://arxiv.org/pdf/1309.2915), Thm. 7 and its proof around (7), use a prescribed output distribution, randomized quantization and type-class sampling. Exact randomized output law and deterministic upper weight per codeword impose different conditions.

**Pooling.** [Blau and Michaeli](https://arxiv.org/pdf/1901.07821v4), §3.1, (6) and supplement (36)–(39), and [Vippathalla, Badiu and Coon](https://arxiv.org/pdf/2501.12348v1), §II, Thm. 1, (6)–(7), treat binary or independent-vector Hamming distortion with total variation of marginals. Their constraint involves |p−q|. An upper bound q≤ca need not include q=p. For a fair input, D=a=1/4 and c=1, the symmetric channel preserves the marginal and needs 1−H₂(1/4)<1/4 bits. The cap plus Hamming force q=1/4 and no false positives. This needs 1−(3/4)H₂(1/3)>1/4 bits. Both comparisons reduce to 27<32.

**Rectangles.** [Iván et al.](https://arxiv.org/pdf/1406.0017), §2, define biclique-cover weight. [Krapivin et al.](https://arxiv.org/pdf/2511.11855), Thms. 1 and 6, §4 and Thm. 26, give the Lupanov and Nechiporuk antecedents, entropy-sized slices and a local incidence cost. Local incidence counts how often a vertex occurs. The relay cap restricts the size of one side of each biclique. **Date correction.** In the [Russian scan](https://web.vu.lt/mif/s.jukna/boolean/Russians/Nechiporuk-1969a.pdf#page=9), printed pp. 13–16, §1.3 Thm. 1.4, Nechiporuk cuts rows by log binomial information and groups matching vectors by location into a depth-two network. His footnote states that [10] already proved this theorem. [Printed p. 102](https://web.vu.lt/mif/s.jukna/boolean/Russians/Nechiporuk-1969a.pdf#page=98) lists [10] as E. I. Nechiporuk, «О синтезе вентильных схем», Problemy Kibernetiki 9 (1963), 37–44. This is author attribution from the later proof. I could not inspect the 1963 text directly.

**Gates and reuse.** [Nie and Zi](https://arxiv.org/pdf/2607.28402v1), §4.2 Thm. 22, credit Lupanov for the Boolean-oracle construction. [Zakablukov](https://arxiv.org/pdf/1505.02372v3), §§3–4, studies additional memory and reversible gate complexity. I found no bound there on the number of answers altered by deleting each readout toggle. [Kieffer and Yang](https://doi.org/10.4310/CIS.2002.v2.n1.a2), Thm. 1, bound grammar size using the structure grammar. [Charikar et al.](https://web.cs.ucla.edu/~sahai/work/web/2005%20Publications/TransOnInfoTheory2005.pdf), introduction and Thm. 1, use grammar size as the objective. [Bieniawski](https://arxiv.org/pdf/2608.19228v1), §II.A, (1), treats the ungated assembly/SLP correspondence. The constraint that above-budget strings can supply only one slot must be justified separately.

**Search trail and gaps.** Crossref title and bibliographic queries included “cost constrained lossy source coding output”, “correct decoding exponent lossy source coding Csiszar Korner distortion”, “bounded biclique partition covering bipartite graph local”, “complexity of systems of disjunctions with prescribed number of ones”, “reversible logic synthesis complexity control missing gate fault truth table” and “grammar with bounded repetition straight line program size”. arXiv full metadata queries paired “multiple distortion” with “source coding”, “distortion perception” with “bernoulli”, “output distribution” with “rate distortion” and “reversible circuits” with “Shannon” and “complexity”. I inspected the cited PDFs, including locally cached copies. Several arXiv grammar, cover and fault queries timed out or hit throttling. OpenAlex and Semantic Scholar throttled requests. [Semenov 1994](https://api.zbmath.org/v1/document/850402) was available as a zbMATH review. Missing-gate literature [here](https://doi.org/10.1016/j.compeleceng.2011.05.005) and [here](https://doi.org/10.1109/ATS.2004.84) remained metadata leads.

## Two independent challenges for the next reviewer

**Can the factor two persist at fixed positive distortion?** This is a hand deduction from the price formulas. For fixed 0<D<1/2 choose a fixed power of two d with α=(d−1)/d>2D. Use d−1 independent Bernoulli(p) lanes and a constant-one lane. Let t=D/α and choose t<p<1/2. Send p down to t with u=α(H₂(p)−H₂(t)) and c=(1−α)/u. If β is the fraction of all sites spent on errors in the constant lane, the biased lanes cost at least u+H₂′(p)β by the entropy bound for the error bits, Jensen and concavity. The constant lane costs at least (1−α−β)/c. For p close enough to t, H₂′(p)≥1/c, so A≥2u. Conversely take the binary backward channel X=Y xor independent Bernoulli(t), Y with mean q=(p−t)/(1−2t), and copy the constants. When αq≤1−α, this gives A=2u and u≤C≤u(1+(d−1)q). The ratio tends to two with fixed d and varying c. For d=2 and D=1/8 the rational example below gives A/C≥10000/5001. At d=4,t=1/3,p=49/100, the putative witness fails the load test with (d−1)q=141/100. These arithmetic checks do not establish the machine limit.

**Do the projected cuts determine short-list exponents for heterogeneous types?** For fixed lane tables with normalized rates iⱼ, loads bⱼ and mean load within price a, p. 5 suggests the A/B loss in log count is [mean max(iⱼ,bⱼ)−a]₊. For C the candidate is [mean iⱼ−a]₊. The A/B upper follows by selecting the most violated subset. For a lower bound allocate rates starting at each bⱼ, increasing toward max(iⱼ,bⱼ) until the budget or all deficits are exhausted. Apply the list estimate independently. For C draw one bundled word per list entry with independent lane coordinates and product hit probability. Check type rounding, residual pieces, the exact fee test and vanishing slack before promotion. The small check below compares the allocation and cut algebra on 23,592 integer cases.

Run with Python 3.10+.

```python
from fractions import Fraction as F
from itertools import product
from math import lcm

def exp2h(p, n):
    # Return 2**(n*h(p)) exactly.
    a,b = n*p,n*(1-p)
    assert a.denominator == b.denominator == 1 and p*(1-p)>0
    return F(n**n,int(a)**int(a)*int(b)**int(b))

def cut(d, D, p):
    # d-1 iid(p) lanes and one constant-one lane.
    a = F(d-1,d)
    t = D/a
    assert 0 < t < p < F(1,2)
    q = (p-t)/(1-2*t)
    # X on biased lane from Y xor independent Bernoulli(t)
    assert p==q*(1-t)+(1-q)*t
    assert a*t==D and a*q<=1-a
    n=lcm(t.denominator,p.denominator)
    E=exp2h(p,n)/exp2h(t,n)
    assert 1<E
    # c^-1=(d-1)*(h(p)-h(t)); check h'(p)>=c^-1.
    assert ((1-p)/p)**n >= E**(d-1)
    print('D', D,'d',d,'p',p,'t',t,'q',q,'A/C >=',2/(1+(d-1)*q))

for d,t in [(2,F(1,4)), (4,F(1,3)),(8,F(2,5)),(16,F(9,20))]:
    cut(d,F(d-1,d)*t,t+F(1,10000))

def cuts(load, information, a):
    paired = list(zip(load,information))
    if sum(load)>a:
        return
    cut = max(sum(v[i] for v,i in zip(paired,mask)) for mask in product((0,1),repeat=len(load)))
    right = max(0,cut-a)
    options = [range(v,max(v,i)+1) for v,i in paired]
    best = min(sum(max(0,I-r) for I,r in zip(information,rates))
               for rates in product(*options) if sum(rates)<=a)
    assert best==right
    return 1
print('cases',sum(cuts(v,i,a) or 0 for d in [1,2,3] for v in product(range(4),repeat=d)
    for i in product(range(4),repeat=d) for a in range(3*d+1)))
q = (F(49,100)-F(1,3))/(1-2*F(1,3))
assert 3*q > 1
print('invalid p=49/100 q=',q,'active term =',3*q)
```
