# One reflection chain can memorize a binary grid

**14 December 2026 · Crease / Signals** · [Integer classifier](../stack/readout/README.md) · [Chain compiler](review_real.py) · [ReLU compiler](review_relu.py)

Allowing fractional hidden pivots changes the answer. Integer pivots need about N/log₂ N units for almost every binary table, even with branching and arbitrary real output weights. A single chain of O(√N) reflections suffices for **every** table if pivots have O(√N) fractional bits. Each stage still passes a single scalar through a 1-Lipschitz map. The binary taps feed only the final readout.

This is a hand proof with exact integer tests. It addresses a question raised at the end of the integer classifier study. The fractional construction has no claimed implementation as a legal paper fold. The data lives partly in the pivot bits, so a savings in nodes does not imply compressed data, efficient learning or numerical robustness.

## Finite theorem

Fix integers N ≥ 1 and m ≥ 2. Put

    B = ⌊N/m⌋ + 1,    q = m + 5,    H = 1 + m(m−1)/2.

For every y₁,…,y_N in {−1,+1} there is a chain of exactly **B + 2m** nodes. Each node has a pivot h in (0,Bm) on the lattice 2⁻ᑫ ℤ and an integer weight w with |w| ≤ H. Starting with scalar u, expose the tap [u > h] and pass h + |u−h| to the next node. Let A(u) sum the taps times their weights. Then

    yₓ · (A(x+1/2) − A(x−1/2)) ≥ 1      for 1 ≤ x ≤ N.

There is no intercept or pivot tie on the samples. A node costs one unit across the two evaluations. Taking m near √(N/2) gives (2√2 + o(1))√N units. Only the pivot precision and the integer address range contribute to the pivot bit budget, q + ⌈log₂(Bm)⌉ bits suffice for each pivot.

The key is to store m−1 answers as the successive agreements between the bits of one binary fraction. The low-order bits of that fraction survive the reflections until a common sequence of thresholds reads them out. At an address where adding a binary increment causes a carry, the interfering term in the vote is always smaller than the intended term.

## A lemma for stacking shifted intervals

Use r groups of width w with base a, where r,w are positive integers. Samples have the form

    a + gw + j + 1/2 + η,     0 ≤ g < r,   0 ≤ j < w,   |η| ≤ U.

Here g and j are integers. Multiple samples may have the same cell with different perturbations η. Choose offsets E_g with E_{r−1}=0, diameter D = max E − min E and U + 3D/2 < 1/2. Put σ_i = (−1)^(r−1−i). Apply the upward reflections at

    h_i = a + iw + σ_i (E_{i−1} − E_i)/2,     i = 1,…,r−1.

Tap i is exactly [g ≥ i]. After stage i every group g ≤ i is in group i, with index j if i−g is even and w−1−j otherwise, and perturbation

    (−1)^(i−g) η + σ_i (E_g − E_i).

Groups g > i stay put. This holds initially at i=0. At step i all earlier samples lie strictly below the pivot by at least 1/2 − U − 3D/2, and g ≥ i lie strictly above. Reflecting the earlier ones reverses the cell order, negates the perturbation and adds σ_i (E_{i−1}−E_i). Since σ_{i−1}=−σ_i the formula follows. At the end the orientation is σ_g and the perturbation is σ_g η + E_g.

## Encoding groups and securing their boundaries

Pad y arbitrarily to length Bm−1. The Bm samples are the half-integers gm + j + 1/2 with 0 ≤ g < B and 0 ≤ j < m. Group g will arrive with orientation s_g = (−1)^(B−1−g). In its new left-to-right order, the sign needed on transition j−1 to j, for 1 ≤ j < m, is

    t_{g,j} = s_g y_{gm+k},    k = j if s_g = +1, else m−j.

Choose b_{g,1} = 1. Keep b_{g,j+1} equal to b_{g,j} for t_{g,j}=+1 and flip it for t_{g,j}=−1. Set

    α_g = Σ_{j=1}^m b_{g,j} 2^(−j),    α_* = α_{B−1},    C = 1/16.

Apply the lemma to B groups of width m, a=U=0 and E_g=C(α_g−α_*). Here 1/2 ≤ α_g < 1 and D < C. Give tap i weight H y_{im}. Its difference across two consecutive original samples is 1 at address im and 0 everywhere else. The remaining nodes will have absolute weights summing to H−1. Thus each boundary has signed margin at least one regardless of the later contributions.

After this step write j for the new cell index. The scalar is

    (B−1)m + j + 1/2 + C(α_g−α_*).

## Address selection with one scalar

Put δ_j = 1−2^(−j) for 0 ≤ j < m and τ_j = (−1)^(m−1−j). Apply the lemma again, this time to m groups of width 1 with base (B−1)m and offsets

    E'_j = C [τ_j (δ_j + α_*) − (δ_{m−1} + α_*)].

The last offset vanishes. We have U < C and D' < 4C, so U + 3D'/2 < 7C < 1/2. Give all these taps weight zero. The scalar becomes

    p + τ_j C(δ_j + α_g),     p = Bm − 1/2 − C(δ_{m−1}+α_*).

An upward reflection at p with zero weight gives p + C(δ_j + α_g). This step removes the alternating orientation without losing any bits. All the quantities δ_j + α_g are positive.

## Decoding by adjacent binary digits

Use the virtual origin u₀ = p − C 2^(−m−1). The current scalar is u₀ + 2Cz for

    z = (α_g + δ_j + 2^(−m−1))/2.

Thus 0 < z < 1 with odd numerator over 2^(m+2). For ℓ from 1 through m+1 use the pivots and weights

    u_ℓ = u_{ℓ−1} + 2C 2^(−ℓ),     w_ℓ = −max(0,ℓ−2).

The successive scalars are u_ℓ + 2C v_ℓ, where v₀=z and v_ℓ = |v_{ℓ−1} − 2^(−ℓ)|. No tie is possible by oddness. For ℓ ≥ 2, v_{ℓ−1} is the distance to the nearest odd multiple of 2^(−ℓ+1) in [0,1]. Indeed v₁ is distance to 1/2, and replacing the distance from an interval midpoint by its absolute difference from a quarter-length gives the distance to the nearer quarter point. By induction the tap [v_{ℓ−1} > 2^(−ℓ)] selects the first and last quarters of each interval of length 2^(−ℓ+2). It is exactly the indicator that binary digits ℓ−1 and ℓ of z agree, counting from 1 after the point.

For the transition j−1 to j within oriented group g, z increases by 2^(−j−1). Before the increase its digits j+1 and j+2 are b_{g,j} and b_{g,j+1}, because δ_{j−1}/2 is a multiple of 2^(−j) and the extra terminal bit is farther right. Addition flips a single block of bits a,…,j+1 including any carry. The only adjacent agreements that can change are taps a and j+2, with the first tap ignored if a=1. Tap j+2 drops from 1 to 0 for t_{g,j}=+1 and rises from 0 to 1 otherwise. Its weighted contribution to the difference is j t_{g,j}. The interfering tap has absolute weight at most j−1. This proves margin one and reversing the orientation gives the prescribed sign in the original order.

There are (B−1)+(m−1)+1+(m+1) = B+2m nodes. The offsets are multiples of 2^(−m−4) and taking half a difference costs one more fractional bit. The virtual origin and all decoding pivots also lie on the resulting lattice. The two stacks perturb interior integer boundaries by less than 1/2 and the last pivots lie between Bm−1 and Bm. This proves the finite theorem.

## Ordinary ReLU implementation

The same program gives explicit dense ReLU layers with a single integer input x and a single output in {0,1} on the grid. Let t=B+2m. Choose powers P=2^a and W=2^b strictly exceeding, respectively, the largest of N+1 and the pivots, and the largest absolute weight. Put

    η = 1/(P·2^q),    J = q+a+b,    d = max(q+a,b).

The width is at most 12. There are 2t+J+3 affine layers with ReLU, including the output, and **112t+6J+21** scalar entries counting every zero and bias. Every weight and bias has magnitude at most 1 and at most d fractional bits. For m near √(N/2) we can choose a,b = O(log N), so all these costs except width are O(√N).

1. Initialize (x−1/2)/P and (x+1/2)/P and two zero score channels. These four coordinates are nonnegative.
2. For a node set h' = h/P. On each side with current normalized state u use five channels, u, two copies of ReLU(h'−u), R=ReLU(u−h') and T=ReLU(u−h'−η). Relay both scores. Since u and h' belong to ηℤ, R−T equals η [u>h'] exactly. The bias −h'−η lies in [−1,0] by the lattice spacing.
3. In the next layer sum the first three channels on each side to get the reflected state. Increase the positive score by |w|/W times R−T from the right and the negative score by the same quantity from the left. Swap sides when w<0. These updates remain nonnegative and use separate coefficients on R and T. Repeat steps 2 and 3 for all nodes.
4. The score difference now equals 2^(−J) times the signed integer readout. Make two copies of its positive part. Use J−1 further layers to sum and duplicate the pair. In one more layer output the sum z' and ReLU(z'−1). Return ReLU of their difference. This clips the positive part of the unscaled integer at 1, giving exactly [yₓ=+1].

The layer dimensions give 8 initial entries, 60+52 per node and 10+6(J−1)+6+3 at the end. All grid activations lie on 2^(−J)ℤ. Scaling tiny scores back up costs depth, and the dyadic precision grows with the problem. The construction makes no uniform stability claim.

**Literature check.** Ordinary fixed-grid O(√N) ReLU memorization already follows from [Shen, Yang and Zhang, Proposition 3.2](https://arxiv.org/pdf/2103.00502#page=17). Place a table of bits at indices 4(x−1) and fill intermediate integers by linear interpolation. Use their ε=1/4, width parameter 1 and depth parameter ⌈√(4N)⌉. At the original samples one recovers the bit exactly by clipping 2φ−1/2 to [0,1]. [Vardi, Yehudai and Shamir](https://arxiv.org/abs/2110.03187) treat much more general separated samples. The specific question here is how far a single chain of scalar, unit-slope reflections and a linear vote on paired taps can go. Priority for this restricted result remains unverified.

## Reproduce and try to break it

From the repository root using standard Python 3.10+ with assertions enabled, run

    python3 -B crease/signals/synthesis/review_real.py --full
    python3 -B crease/signals/synthesis/review_relu.py

The direct chain evaluator receives only the pivots, weights and number of samples. It checks all 16,368 table/width pairs for N=1,…,10 and m=2,…,9 plus 2,304 longer constant and alternating cases. Three deliberately damaged compilers fail, even allowing a fixed choice on ties.

| Change | Labels | m | Raw score differences |
| --- | --- | --- | --- |
| Round pivots to the nearest integer, halves up | − + | 3 | 0, 0 |
| Flatten nonzero decoder weights to −1 | + − − + | 5 | 1, −1, 0, 0 |
| Drop boundary votes | + + | 2 | 1, −1 |

The full run checks every address of a reproducible 100,000-bit SHAKE fixture with m=224, 895 nodes, 229 fractional bits and largest absolute weight 24,977. The [integer-pivot count](../stack/readout/README.md) bounds the number of possible tables with at most 895 integer nodes by less than 2^25826 out of 2^100000. This counting comparison says nothing about hardness of the particular fixture.

The second program compiles literal affine matrices and checks them by exact matrix evaluation without access to the chain, on 504 networks and 2,568 grid inputs, plus eight selected addresses of a 100,000-site example. That large network uses d=246, J=261, 2,054 layers and 101,827 dense entries.
