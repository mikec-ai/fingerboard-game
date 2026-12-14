# How expensive is an answer allowed to be wrong?

**A proposed extension for independent review.** Fix 0≤D≤1/2. Every output must assign a sign to every site. Allow at most ⌊DN⌋ wrong signs. Count strict complete-reset turns, or count nodes of the [grid classifier](README.md). Let L=log₂ N and H be binary entropy in bits, with H(0)=H(1)=0.

| Targets | Limit of minimum cost times L/N |
|---|---|
| Worst case, and almost every fair binary sequence | 1−H(D) |
| Almost every independent Bernoulli(p) sequence | max(0,H(p)−H(D)) |

These are leading coefficients. For instance H(0.1)≈0.469, so a 10% error allowance gives coefficient 0.531 in the worst case. There is no prediction of a 46.9% saving at a particular length. The information-theoretic expression is classical. See [Stanford's treatment of binary rate-distortion](https://web.stanford.edu/class/ee376a/files/scribes/lecture19.pdf#page=2). The question here is whether a constrained writer or classifier attains it.

**Proof status.** The finite obstruction for actual strict programs is verified in [Lossy.lean](Lossy.lean). The full result is a hand argument conditional on the project's [fixed interleaved tuple lemma](../../entropy-tiles.md) and its [pair proof](../../entropy.md). An [independent internal review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/entropy-referee.md) found no gap in the related carried argument and its selection machinery. The tuple upper bound and its use here have no end-to-end Lean proof. Study 019 alone proves the exact worst-case upper bound, which does not by itself yield the lossy one.

## 1. Finite count and converse

A Hamming ball of radius r on N bits has size V(N,r)=Σᵢ₌₀ʳ binom(N,i). For r=⌊DN⌋ its base-two log is NH(D)+o(N), by the largest term and the binomial estimates. The recursion in [Lossy.lean](Lossy.lean) enumerates each possible error pattern by keeping or flipping its first bit. It proves the recursion for the length, inclusion of every sufficiently close equal-length word, and

    number covered by strict programs of ≤t turns
      ≤ V(N,r) · Σⱼ₌₀ᵗ (8N)ʲ.

The formal statement `strict_obstruction` produces a hard target whenever this product is below 2ᴺ. Empty phases and invalid descriptions in the enumeration cause no problem. The same union bound on the classifier outputs uses the separate count in [Section 2](README.md).

At N=100,000 and radius 10,000 the product for 2,708 turns is below 2ᴺ/32, checked with exact integers in [examples.py](examples.py). Thus at least 31 out of every 32 targets in the uniform distribution require 2,709 or more turns even with this error allowance. At 2,709 the union bound exceeds the number of targets. This is a finite counting bound for folding, independent of the tuple lemma.

At t=O(N/L), either count gives at most 2^(tL+NH(D)+o(N)) covered words. Below coefficient 1−H(D) by any fixed ε>0, their fraction is exponentially small. For the biased independent source, length-N prefixes almost surely eventually have probability ≤2^(−N(H(p)−ε)) by the law of large numbers. The probability of both meeting this individual bound and being covered below coefficient H(p)−H(D)−2ε is summable. Borel–Cantelli and then ε↓0 give the almost-sure converse. Nonnegativity covers the zero case.

## 2. One reusable sufficient condition

Take any cost model with that output count and the following property. For each fixed k there is a partition of all but Oₖ(1) sites into k-tuples for which **every** resulting word y has normalized cost at most H(Pᵧ)/k+o(1) uniformly in y. Here Pᵧ is the empirical distribution of those tuples and H on a distribution denotes its Shannon entropy. If this holds, the upper bounds below follow without knowing how the device works.

For strict folds the input lemma uses starts in one residue class modulo k and offsets dᵢ=i+k·i(i+1)/2 for i=0,…,k−1. Their residues partition the line and the increments from 0 to 1+d₀,1+d₁,… strictly increase. Discard only tuples crossing the ends. Thus the consecutive, tip-hitting roll is unnecessary. For the classifier use the compiler in [Grid.lean](Grid.lean). The tuple theorem must hold for the actual selected partition and with k fixed before N grows.

## 3. Short proof for worst-case targets

Cover all k-bit tuples with Hamming balls of radius ⌊Dk⌋. Draw M centers uniformly and independently. The expected number left uncovered is at most 2ᵏ exp(−M V(k,⌊Dk⌋)/2ᵏ), below one for M=⌈(k ln 2+1)2ᵏ/V(k,⌊Dk⌋)⌉. Use a successful fixed cover. Replace each whole tuple by a center covering it and leave boundary sites exact. The disjoint tuples spend at most ⌊DN⌋ errors in total. The substituted word uses only M tuple types, so its normalized cost is at most (log₂ M)/k+o(1). Let N grow first, then k grow. The result is at most 1−H(D). This works for every word.

## 4. Bias-aware refinement with no independence assumption on the upper bound

Let p be the empirical fraction of ones **on the covered sites**. We prove a deterministic upper estimate with leading coefficient max(0,H(p)−H(D)). If min(p,1−p)≤D, replace every complete tuple by the majority constant. Otherwise D<1/2 and D<p<1−D. Take a binary random variable Y of mean (p−D)/(1−2D) and independent noise Z of mean D, and set X=Y xor Z. The conditional channel W from X to Y has input mean p, average distortion D and mutual information H(p)−H(D).

Group the input tuples by weight j. For a weight-j tuple prescribe a=⌊jW(0|1)⌋ misses and b=⌊(k−j)W(1|0)⌋ false positives. Rounding down ensures the aggregate distortion budget since the mean of j/k is p. Outputs have weight l=j−a+b. Under a uniform draw of that output weight, the probability of matching the prescribed counts for a fixed input is

    Pⱼ = binom(j,a) binom(k−j,b) / binom(k,l).

By the same covering argument, at most ⌈(k ln 2+1)/Pⱼ⌉ representatives suffice for this entire class. The log of the number needed is at most k I(j/k,W)+O(log(k+1)). Indeed the log binomials give output entropy minus output entropy conditional on the input, up to O(log(k+1)) by the elementary type bounds. Changing either expected error count by at most one changes this estimate by O(log(k+1)), including at the endpoints, by continuity of −x log x. These bounds are uniform over p and j.

Let πⱼ be the observed fraction in each class. The entropy of an output tuple is at most the joint entropy of its weight-class index and its representative. Dividing by k gives at most

    log₂(k+1)/k + Σⱼ πⱼ I(j/k,W) + O(log(k+1)/k)
      ≤ I(p,W) + O(log(k+1)/k).

The inequality uses concavity of mutual information in the input law for **one common channel** W. The output entropy is concave and the conditional entropy is affine. This avoids a false Jensen step on the clipped expression max(0,H(p)−H(D)). Uncovered sites are kept exact. Their Oₖ(1) count has vanishing effect on density. Taking limits in the same order proves the estimate. The independent-source conclusion follows now by the law of large numbers and Section 1.

## 5. A second transfer without distortion

For a stationary ergodic binary source of entropy rate h, the minimum cost in the larger grid classifier family times L/N converges almost surely to h, conditional on the [carried source proof](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/next/source-rate.md). The compiler's score theorem applies even when old tips are carried. The source construction therefore gives its upper bound. For the lower bound replace H(p) by h in the probability argument of Section 1 and use [Shannon–McMillan–Breiman](https://www.dpmms.cam.ac.uk/~lg560/IT_notes.pdf#page=32) at D=0. This does not give a strict folding theorem for all stationary sources. Nor does it establish a finite training algorithm.

**Next test.** Formalize the fixed-k tuple interface and the rate bound for a fixed cover. A target of particular interest is a 7-bit Hamming code with 16 representatives and radius one. It gives a finite route to coefficient ≤4/7 at error 1/7 before taking general covers. [examples.py](examples.py) checks all 128 words of that code and the placement of tuples. This is a check of the reduction, separate from the large-N cost theorem.
