# Every fixed number of observations can look fair at any folding rate

This is an extension of [the pair argument](entropy.md) using an interleaving suggested by the independent challenge reviewer. Same strict whole-line model, last sign retained, free complete resets. Set Cₙ=T(w) log₂ n/n. The rate here means this normalized minimum turn count.

**Result for review.** Choose any fixed integer h≥1 **before constructing the process**. For every e in [0,1/2] there is a stationary ergodic binary process in which the bits at any h distinct positions are independent fair coins, yet Cₙ converges almost surely to H₂(e). This includes zero and one and every intermediate coefficient. One process is specified for each choice of h and e. Independence for every finite order simultaneously would force the fair independent process.

The proof first gives a uniform bound for a particular partition into interleaved tuples. It makes no claim that arbitrary contiguous block entropy is attainable. It then gives a deterministic bound around polynomial sequences with arbitrary sign errors. Irrationality and randomness enter only when constructing the stationary examples and proving equality.

## 1. Interleaved tuples

Fix k≥2. Take nonnegative integer offsets d₀=0<d₁<…<dₖ₋₁ with all residues modulo k different. Require the successive differences of

    0, 1+d₀, 1+d₁, …, 1+dₖ₋₁

to increase strictly. A family for every k is

    dᵢ = i + k i(i+1)/2.

For one fixed residue class of starts x mod k, the sets {x+dᵢ} partition the integer line. Each site specifies i by its residue and hence x by subtraction. Keep only whole tuples in the length-n target. The number of omitted sites is bounded for fixed offsets. Let p be the empirical law of the k-bit tuples. Then uniformly in the target,

    Cₙ ≤ H(p)/k + o(1).

**Geometry.** Here are all changes to [the pair proof, §§1–4](entropy.md). Put A=1+dₖ₋₁. Use arbitrarily large periods Q divisible by 2k with Q>12A. Set P=2Q and split into the two row parities as before. In each complete row retain starts q in the prescribed class with 5A+2 ≤ q ≤ Q−dₖ₋₁. Process starts in **descending** order. This discards only Oₖ,ₐ(1) columns per row, since the number of retained tuples is Q/k−Oₖ,ₐ(1). The same columns are discarded in every row. They will be handled separately.

Use X(i)=A₀+Pi with A₀ equal to q or q+Q. In the dense construction take initial apex X(b)−1−2A+PΣhᵢ/2, first radii Prᵢ+A and second radii |P(bₗ−b)+A|. For sparse correction use apex X(b)−1−A+PΣhᵢ/2 and skip the first radii. For initialization use apex X(a)−1+PΣhᵢ/2 on a binary block starting at a and skip both lists of radii. Make the binary descents as before.

Replace the two-turn ending by k turns at depths 1+dᵢ measured from the last top. At each turn choose the opposite of the corresponding desired sign. The smallest radius of the second list divided by ten is ≥(P−A)/10>A. The band checks in §3 still apply with 4 replaced by A. In detail the band needed after each binary descent is at most 1.6P(wᵢ−1)+1.1A < Phᵢ/2, and the band needed after the first list is ≤1.6P|B|+1.1A < (Pr₁+A)/10 for large N. For initialization P/2>A. Ratios exceed four in both alignments and the old exterior estimates hold since (5A+1)/P<1.

Every later depth is strictly beyond the previous landing. Indeed a step from depth s to t moves the old upper part into depths [t,2t−s], and the next jump exceeds t−s. Hence each ending turn has just the original crossings at its depth on both sides of each final peak, with no old tip. The desired peaks sit at the selected starts minus one. Their right crossings are reversed and write exactly the requested tuples. Other peaks are displaced by −2A or −4A modulo Q. Every unwanted crossing, including setup, lies in columns q−5A−1 through q−1 by the same midpoint congruences as the pair construction. These columns have no finished sites because each earlier tuple started strictly to the right, and neither parity of the current start uses any such column. Some desired positions extend past larger starts. Uniqueness of the partition keeps them disjoint from all earlier desired positions. The sweep and this disjointness are both necessary.

**Accounting.** Sort the 2ᵏ types by decreasing frequency. The most frequent has mass at least 2⁻ᵏ. At a later type with active density u and frozen density F, the same price log₂((F+u)/u) works. For precision in the density proof keep λ=u/(1−v)−β. Replace β by γ=4·2⁻ᵏβ in the remaining size and score estimates of §1, including K, ε, M and the stopping bound. The score mean is at least γ/4. In the price estimate use the original β in λ and enlarge the fixed J for the new K. The k ending turns cost Oₖ(1) per phase, absorbed since t≥s². There are only 2ᵏ−1 sparse finishes for fixed k. Their total error goes to zero with η. The same integral telescopes to H(p) for the full alphabet. Concavity combines lanes, counting omitted whole tuples as singleton groups in this comparison. Each discarded column is one arithmetic progression, handled at cost O((n/Q)/log(n/Q)) for fixed Q by the original draft. An incomplete row costs O(Q). Take n large first and Q arbitrarily large for **fixed** k. These estimates give the stated bound. No effective threshold uniform in k is required.

## 2. A source with a hidden XOR

Take k=3 and offsets (0,4,11). Independently at each start x=3j write U,V,U xor V at x,x+4,x+11, using two independent fair bits per start. Randomize the initial shift uniformly in {0,1,2}. All pairs of bits are independent fair coins even conditioned on the shift. Every window of length 11 has the fair independent law because it contains at most two sites of each tuple. A window of length 12 has even XOR at its offsets 0,4,11 with probability 2/3, averaging one aligned case and two unaligned cases.

The process is stationary. An invariant event is invariant under shifting by three, which on each alignment is a shift of independent tuples, and a shift by one permutes alignments cyclically. Hence it is ergodic. At the true alignment the empirical law converges to four equally likely tuples, giving limsup Cₙ≤2/3. Conditioned on alignment, any prefix has probability at most 2^(−2n/3+O(1)) from its complete tuples. By the usual turn count, each fixed positive shortfall has summable probability. Thus Cₙ→2/3 almost surely.

## 3. Polynomial phases and arbitrary error masks

Let P(t) be any fixed real polynomial of degree at most h. The clean bit at integer t is 0 for fractional part in [0,1/2), 1 otherwise. Even if each length n uses a different polynomial of that degree and an **arbitrary** mask toggling fraction eₙ of its signs,

    limsup (Cₙ − H₂(eₙ)) ≤ 0.

To see this, fix k and use the offsets in §1. At a translated start x expand P(x+z) in powers of z. Reduce each of the h+1 coefficients modulo one, which leaves values modulo one unchanged at integral z. In this unit cube of coefficients, the threshold changes at a given dᵢ lie on hyperplanes

    Σⱼ cⱼ dᵢʲ = m/2   for integer m.

There are at most 2(h+1)(1+dₖ₋₁)ʰ+2 relevant m per offset. In total there are M=Oₕ(k^(3h+1)) hyperplanes. Their complement has at most the sum of binom(M,j) for 0≤j≤h+1 regions. To verify the bound add one hyperplane at a time. Each region cut in two meets it in a distinct region of the arrangement induced there. This gives Pascal's recurrence with initial count one in dimension zero or with no planes. Intersecting each convex region with the cube cannot split it. Tied values introduce no new patterns because increasing the constant coefficient sufficiently little preserves all threshold assignments, including ties, and avoids every boundary. Thus **all** possible clean tuples have empirical entropy Oₕ(log k).

The empirical observed tuple is the XOR of the clean tuple and the error tuple at a uniformly chosen complete start. Its entropy is bounded by the sum of their entropies, without independence. Subadditivity across error coordinates and concavity bound the error entropy by kH₂(eₙ)+o(1) for fixed k, since the omitted boundary has bounded size. Apply §1, take limsup in n and only then take k arbitrarily large. This proves the mask claim.

With independent Bernoulli(e) flips, independent of the clean sequence, the normalized minimum converges almost surely to H₂(e). The strong law gives the upper bound. Conditional on the clean sequence and the number of flips, the corrupted prefix is uniform on a Hamming sphere of size binom(n,neₙ) ≥ 2^(n H₂(eₙ))/(n+1). A description of at most t turns has at most the sum of (8n)ⁱ over 0≤i≤t possibilities. Consequently the probability of Cₙ < H₂(eₙ)−ε is at most 2^(−εn+o(n)) uniformly in those conditions. Summability and the strong law give the lower bound. At e=0 nonnegativity suffices. This counting argument does not require the polynomial to be known to a decoder.

## 4. Making any h observed bits fair

Fix irrational α, for instance √2. On all integers use

    P(t) = α tʰ + sum of Uⱼ tʲ over 0 ≤ j < h,

where the h lower coefficients U₀,…,Uₕ₋₁ are independent uniform circle variables. Apply the threshold and independent flips of §3. The rate conclusion already follows from §3. The following checks establish the distributional claims.

* **Independence.** At any h distinct integer times the matrix on the lower coefficients is an integer Vandermonde matrix with nonzero determinant. It maps the h-dimensional torus onto itself by real linear inversion followed by reduction modulo one. The image of uniform measure is translation invariant, hence uniform. The fixed leading terms only translate this distribution. Thresholding yields h fair independent bits and independent flips preserve their law.
* **Stationarity and ergodicity.** Time shift by one acts on the coefficients by expanding P(t+1). The linear part is triangular integral with diagonal one, so this affine map preserves uniform measure. For background on the related iterated skew shift see [Tao, Lecture 9, Proposition 1 and Exercise 8](https://terrytao.wordpress.com/2008/02/04/254a-lecture-9-ergodicity/). In detail, for a Fourier frequency vector m let j be its lowest nonzero index. If j<h−1, after shifting by an integer l the frequency at j+1 is mⱼ₊₁+(j+1)l mⱼ. Thus its orbit is infinite. An invariant square-integrable function has Fourier coefficients of equal magnitude along the orbit, so these vanish by square summability. A frequency supported only at h−1 acquires factor exp(2πi mₕ₋₁ hα) at one shift. For nonzero frequency this differs from one. Thus invariant functions are constant.
* **Independent noise.** On the product of this coefficient space and the independent flip sequence take a square-integrable invariant function. Its inner product with any product of a bounded coefficient function and a centered finite-coordinate noise function is zero. Indeed average the shifted test functions over many shifts. Their squared norm tends to zero because disjoint noise windows have zero correlation and only O(N) of N² pairs of shifts have overlapping windows. Invariance preserves the inner product. Such products span densely the subspace with zero conditional mean given the coefficients, by finite-coordinate approximation. The invariant function therefore depends only on coefficients and is constant by the previous step. The observed process, a factor, is stationary ergodic.

This also identifies the ordinary source entropy rate. The clean prefix has only polynomially many possible values by the hyperplane argument on consecutive offsets. Its entropy is Oₕ(log n). Conditioning on the clean prefix gives exactly nH₂(e) bits of noise entropy, and including it costs at most Oₕ(log n) extra. One can therefore vary the common source and folding coefficient continuously while preserving every specified h-point marginal. The value of h stays fixed as n increases. Infinite-precision real coefficients define a probability law, with no finite-precision randomness claim.

## 5. Finite challenge

Run `python3 -B crease/signals/entropy-tiles-test.py` from the repository root. The [two-ray simulator](referee.py) checked 44 forced phases, k=2 through 12, taking the smallest admissible period and both extreme eligible columns. Enumerating latent bits confirmed all 2,048 eleven-bit windows equally likely and the 2/3 XOR probability. Integer arithmetic on the hyperplane estimate gives at most 420 bits of clean tuple entropy for h=2 and k=2²⁰. This is a support bound. Neither it nor any tested k predicts the turn count on a particular finite input.

Two cautions surfaced. On a grid of denominator eight, linear polynomial coefficients reach only 32 of the 64 pairs of grid values at times 0 and 2. The continuous torus argument needs its stated probability space. Also, using exact integer square roots to threshold √2 t², all 2,048 sampled 96-tuples were different. Asymptotic sparsity of support can be invisible at small k. The tests exercise selected mechanisms and identities, without sampling a continuous law or certifying an asymptotic optimum.
