# Unique sums and Fourier decay · Internal referee report

**Verdict.** I found no gap in either bound in the [14 December draft](https://github.com/mikec-ai/fingerboard-game/blob/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/weights/Sidon.tex). I reconstructed both arguments from the manuscript before reading the associated code and tests. The subsequent quantitative construction and the bounds for mixed measures and countable fibers below are separate written arguments. All conclusions here are provisional under the research board’s verification standard. This review establishes neither external acceptance nor priority.

The draft has SHA-256 `448d50958b2dc96ba49dd3b48178b22e50e540779464d15c47641fa780e0d490`. Fix integers $d\ge1$ and $h\ge2$. A $B_h$ set permits repetitions and requires equality of the two multisets in any equality of $h$-term sums. Decay at parameter $s$ means $|\widehat\mu(\xi)|\lesssim(1+|\xi|)^{-s/2}$ for all real frequencies. The maximum Fourier dimension is $d/h$. One compact example has that Hausdorff dimension and a single full-support probability giving every strictly smaller power. Attaining the dimension leaves the pure endpoint power open.

## Why the original obstruction works

Lines 90–137 assume $\widehat\mu\in L^{2h}$. The convolution $\mu^{*h}$ then has a nonnegative $L^2$ density $f$ by Plancherel and uniqueness of Fourier transforms. An atom of $\mu$ would give one in this convolution. A diffuse probability on a Borel set admits equal-mass Borel partitions. For instance almost every linear projection is diffuse by applying Fubini to pairs of independent samples and the null hyperplane perpendicular to each nonzero difference. Split that projection at quantiles.

Partition the full-mass set into $K$ pieces, let $\mu_i$ be the restrictions and $f_i$ the densities when one convolution factor is $\mu_i$. Every positive submeasure of $f\,dx$ has a density bounded by $f$. In each piece take a countable union of compact sets carrying its entire measure. The corresponding sumsets are countable unions of compact sets, so off a common null set positivity of $f_i$ gives an actual representation using piece $i$. Taking the closure of the original set could introduce spurious representations. At most $h$ indices occur at a sum. Thus

$$
\sum_i\|f_i\|_2^2\ge\|f\|_2^2/h>0.
$$

Set $G_K=\sum_i|\widehat\mu_i|^2\le1/K$. Expand $G_K^h$ and apply Plancherel. The resulting squared norms belong to the ordered cell densities $g_I$, which are nonnegative and sum to $f$. Hence $\int G_K^h\le\|f\|_2^2$. Another application gives

$$
\sum_i\|f_i\|_2^2=\int|\widehat\mu|^{2h-2}G_K.
$$

On a ball this is bounded by its volume divided by $K$. Outside the ball Hölder gives at most $(\int_{\rm outside}|\widehat\mu|^{2h})^{1-1/h}\|f\|_2^{2/h}$. Choose the ball first and then $K$. This contradiction excludes $L^{2h}$ and therefore any $s>d/h$.

The extension on lines 294–306 is sound. Delete repeated-entry diagonals before taking compact subsets of the ordered cells. They have product measure zero. At a given sum choose one witness per positive cell and a maximal disjoint subfamily. If at most $g$ disjoint witnesses are possible, their union meets at most $hg$ pieces $J$. Every chosen witness touches $J$. Summing cell densities over positions gives $f\le h\sum_{i\in J}f_i$ by permutation symmetry. All finitely many identities hold off one null set. For $f>0$ this yields $\sum_i f_i^2\ge f^2/(h^3g)$ without any measurable selection.

## The draft’s compact example

**Alphabet and geometry, lines 142–214.** In characteristic $p>h$ the power sums through $h$ recover all elementary symmetric functions by Newton’s identities. The monic polynomial recovers the parameters with multiplicities over $\mathbb F_{p^d}$. Packing basis representatives coordinatewise in base $hp$ is injective since the first power is present, and $h(p-1)<hp$ prevents a carry. This gives $p^d$ symbols in the stated $d$-dimensional box. Taking independent scalar $B_h$ sets in each coordinate would allow different permutations in different coordinates.

The prefix label at level $j$ costs $\log B_j=O(j^{2/3})$. Eventually $B_j\le |S_j|$ and the label refers only to earlier levels. With the finite exceptions reset, every node branches into $L_j\ge |S_j|/(2B_j)$ children. Hence $\log P_j=(d/h)\log Q_j+O_{d,h}(j^{5/3})$ and $\log Q_j\asymp_h j^2$.

Each digit lies between $0$ and $M_j-1$ coordinatewise, so the telescoping remainder after $j$ lies in $[0,Q_j^{-1}]^d$. The series is continuous on a compact path space. Every nonempty open subset in the image has positive mass because its preimage contains an allowed cylinder. The $P_j$ prefix cubes give the Hausdorff upper bound by taking any exponent above $d/h$.

If earlier symbol multisets agree, every earlier translation sum and the current translation sum agree. This uses additivity in individual past symbols even when their matching permutations differ. After scaling by $Q_j$, each tail sum is in $[0,h]^d$, so the difference has sup norm at most $h$. The draft only needs $C>h$. The integer digit sums agree and the finite alphabet restores the multiset. The current symbol identifies the prefix of length $t_j$. Since these lengths are unbounded, take one long enough to distinguish all distinct paths in the two finite lists. Equality of prefix counts then gives one common permutation with repetitions.

**Randomness and frequencies, lines 218–292.** Freeze all vectors outside row $j$ and integrate the paths with a given prefix through $j-1$. The path law and future digit choices are independent of row $j$. Later shifts read the symbols alone. Removing $T_j/Q_j$ leaves coefficients of modulus at most one fixed under conditioning. In particular no coefficient can undo a singleton’s random phase.

For fixed $m,\eta$ choose maximal $j$ with $Q_j\le R^{1-\eta}$. Since $\log M_i=O_h(i)$, passing to $Q_{j-1}$ costs $O_h(j)$ in the logarithm. On $R/2\le|\xi|\le3R$ one singleton at coordinate $i$ contributes at most $O_A((2jR^{-\eta})^A)$ after integrating its independent vector. Normalization cancels the number of tuples. The chosen $A\eta>md/h+1$ suffices. For tuples without a singleton there are at most $(2m)^{2m}$ partitions per coordinate into at most $m$ blocks. The draft’s use of $|S_i|^m$ costs only $\exp(O_{m,d,h}(j^{5/3}))$ in total. One can even use $L_i^m$ after fixing all earlier columns, because the permitted common symbols for a block lie in the intersection of its extension classes.

For fixed $0<s<d/h$ choose $\eta$ and then $m$ as in lines 274–276. The lattice of mesh $R^{-d-1}$ in the enlarged annulus contains $O_d(R^{d(d+2)})$ points. The Markov bound is summable over dyadic $R$. Every frequency with $R\le|\xi|\le2R$ is within $O_d(R^{-d-1})$ of a net point. Compact support gives a $2\pi\sqrt d$ Lipschitz constant. A countable increasing sequence of $s$ suffices for one probability-one event and one measure. For $0<t<s$ the Riesz energy integral is finite, giving the Hausdorff lower bound.

## A quantitative construction with one random vector per fresh letter

This changes the deterministic recursion. Choose $C=2h+1$ and Bertrand primes

$$
h(i+1)^i<p_i<2h(i+1)^i.
$$

These primes increase. Keep $M_i=C(hp_i)^h$, $Q_i=\prod_{r\le i}M_r$ and the finite alphabets above. Let $A_i$ have $L_i=\lfloor p_i^d/2\rfloor$ letters. Inject $\{0,1\}\times A_i$ into $S_i$. Take fresh letters $a_i$ independently and uniformly. At level one use a constant bit. Starting at level two ask once for each nonempty finite fresh word whether it equals the initial segment of the path. Order questions by length and then lexicographically. At least one word exists at each shorter positive length, so the question always concerns a strictly earlier prefix. Encode the answer and $a_i$ together as $s_i$.

Take all $U_i(b)$ independent uniform vectors on $[0,1]^d$, independent of the letters. Use

$$
X(a)=\sum_{i\ge1}\frac{C s_i+U_i(a_i)}{Q_i}.
$$

The closed tail boxes persist. Earlier matched symbols recover earlier fresh letters, so their jitter sums cancel. The current jitter difference and remaining tail difference cost at most $h$ each after rescaling. Now $C>2h$ suffices. Equality of symbol multisets at each level gives the number of yes answers to every question. This identifies the path multiset. Asking only for the immediately preceding letter can fail. The pairs of paths $000\ldots,1010\ldots$ and $0010\ldots,1000\ldots$, continued by zeros, have the same adjacent-pair multisets at every level and different path multisets.

Let $Q_k\le R<Q_{k+1}$, $b=\lfloor d/(2h)\rfloor+1$ and $j=k-b$. For large $R$ and $i\le j$, the uniform cube characteristic function obeys

$$
\delta_i=\left|\widehat{\mathbf1_{[0,1]^d}}(\xi/Q_i)\right|
\le \frac{2\sqrt d\,Q_i}{\pi R},
\qquad
\delta_i\sqrt{L_i}\lesssim_d p_j^{d/2-hb}=o(1)
$$

on the enlarged annulus. Use the component of largest modulus for the first bound and $Q_k/Q_j\ge p_j^{hb}$ for the second. Discarding too few levels can fail. Replace $b$ by any smaller nonnegative integer with $d>2hb$. Take dyadic $R\in[Q_k,2Q_k)$ and $\xi=(Q_k+Q_j/2)e_1$. Then $\delta_j=1/(\pi(Q_k/Q_j+1/2))$ and $\delta_j\sqrt{L_j}$ diverges.

Expand $|\widehat\mu|^{2m}$ with $2m$ independent fresh paths. Freeze the paths and all jitters after $j$. Integrating each earlier vector yields a factor at the signed multiplicity of its fresh letter. A letter occurring once costs $\delta_i$ and all other factors are bounded by one. After taking absolute values the remaining bound factors over independent columns. No independence of the encoded symbols has been used.

For one column with $L$ possible letters, $r$ distinct letters and $q$ singletons, one has $q\ge2r-2m$. Choosing first occurrences and assigning the other positions gives at most $\binom{2m}{r}L^r r^{2m-r}$ words. When $r\le m$,

$$
L^r r^{2m-r}=L^m r^m(r/L)^{m-r}\le L^m(2m)^m.
$$

When $r>m$, use $L^r\delta^q\le L^m$ and $r^{2m-r}\le(2m)^m$. Summing binomial coefficients and dividing by $L^{2m}$ gives $(8m/L)^m$, valid even for $L<m$. Consequently for $P_j=\prod_{i\le j}L_i$,

$$
\mathbb E|\widehat\mu(\xi)|^{2m}\le (8m)^{mj}P_j^{-m}.
$$

Take $m=k$ and $D>d(d+2)$. At each net point the probability of exceeding $(8k)^{j/2}P_j^{-1/2}R^{D/(2k)}$ is at most $R^{-D}$. Start the dyadic nets sufficiently late that the sum of their failure probabilities is below one. Fix one successful realization. The interpolation error is smaller than the threshold since $P_j\le R^{d/h}$. Finally

$$
\log Q_k\asymp_h k^2\log k,\qquad
\log P_j=(d/h)\log Q_j+O_{d,h}(j),\qquad
\log(R/Q_j)=O_{d,h}(k\log k).
$$

All losses in the logarithm are $O_{d,h}(k\log k)$. The result at large $|\xi|$ is

$$
|\widehat\mu(\xi)|\le |\xi|^{-d/(2h)}
\exp\!\left(O_{d,h}\!\left(\sqrt{\log|\xi|\log\log|\xi|}\right)\right).
$$

The prefix cover and energy proof still give dimension $d/h$. In fact $P_j/Q_j^{d/h}$ tends to zero exponentially in $j$. The example has zero critical Hausdorff measure.

## Two measures on the same set

Let $\nu$ have finite $t$-energy for $0<t<d$ and let $\mu$ give decay at parameter $s$. Suppose both give a Borel $B_h$ set full mass and $t+(h-1)s\ge d$. Then $|\widehat\mu|^{2h-2}\lesssim|\xi|^{t-d}$ both near zero and at infinity. Partition $\nu$ into equal pieces $\nu_i$ as before. The Riesz identity gives $L^2$ densities $f_i$ of $\nu_i*\mu^{*(h-1)}$ with

$$
\sum_i\|f_i\|_2^2\lesssim\sum_i I_t(\nu_i)\longrightarrow0.
$$

Indeed the right side integrates $|x-y|^{-t}$ over the union of equal-cell products of $\nu\times\nu$ mass $1/K$. Absolute continuity of the integral suffices, with no nesting. Take separate compact exhaustions for $\nu_i$ and $\mu$. The same multiplicity argument gives the contrary lower bound $\|\sum_i f_i\|_2^2/h>0$, independent of $K$. Mutual singularity of the two laws causes no problem.

For Borel sets, Frostman’s lemma at any intermediate exponent between $t$ and $\dim_H E$ supplies a finite $t$-energy probability. Taking suprema yields $\dim_H E+(h-1)\dim_F E\le d$. Excluding finite energy at $t=d-(h-1)s$ uses actual decay at $s$, which a supremum alone need not supply.

## Countable ordered fibers and the Fourier spectrum

For **nonempty** Borel sets $E_i\subset\mathbb R^d$ suppose every sum has at most countably many representations in $\prod_i E_i$. Take $\theta_i\in[0,1]$ summing to one. Write $D_i$ for the set Fourier spectrum at $\theta_i$, capped at $d$, with Fourier and Hausdorff dimensions at zero and one respectively. The following argument gives $\sum_iD_i\le d$. For $E_i=E$ a $B_h$ set, there are at most $h!$ ordered representations.

**Frequency estimate.** If $\sum_iD_i>d$, choose $0<t_i<D_i$ for positive $D_i$ and $t_i=0$ otherwise, retaining $T=\sum_i t_i>d$. For positive $D_i$ pick probabilities $\nu_i$ on the sets with the corresponding finite spectral energies. On $A_n=\{\xi:2^n\le|\xi|<2^{n+1}\}$, $n\ge0$, use

$$
c_{i,n}=\left(\int_{A_n}|\widehat\nu_i(\xi)|^{2/\theta_i}
|\xi|^{t_i/\theta_i-d}\,d\xi\right)^{\theta_i}
$$

for $\theta_i>0$ and the supremum of $|\widehat\nu_i|^2|\xi|^{t_i}$ for $\theta_i=0$. For a zero-dimensional factor in the strict argument take $t_i=0$, any point mass and $c_{i,n}=1$. This avoids asking for integrability of $|\xi|^{-d}$ near zero. Bounded shell constants suffice when $T>d$. The same proof covers $T=d$ if **all** $t_i<d$ and the actual shell sequences belong to $\ell^{1/\theta_i}$, interpreted as boundedness at zero.

The $L^{1/\theta_i}(A_n)$ norm of $|\widehat\nu_i|^2$ is bounded by $C 2^{n(d\theta_i-t_i)}c_{i,n}$. For $|u_i|\le R$ and $|\xi|>2R$ each translated frequency $\xi-u_i$ stays in the same or an adjacent shell. Hölder on that part of $A_n$ bounds the integral of $\prod_i|\widehat\nu_i(\xi-u_i)|^2$ by

$$
C2^{n(d-T)}\prod_i(c_{i,n-1}+c_{i,n}+c_{i,n+1}).
$$

The tails vanish uniformly by geometric summation when $T>d$ and by sequence Hölder when $T=d$. With zero shifts this also gives an $L^2$ density $f$ for the convolution.

Average independently over $u_i$ uniform in $B_R$. On $|\xi|\le2R$ the averaged product integral is at most

$$
C R^d\prod_i\left(R^{-d}\int_{B_{3R}}|\widehat\nu_i|^2\right).
$$

Shell summation gives $O(R^{d-t_i})$ for the individual integrals when $t_i<d$, and $O(\log R)$ at $d$. For $T=d$ at least one $\theta_i>0$. Its $c_{i,n}$ tend to zero, giving $o(R^{d-t_i})$ by splitting off finitely many shells. Thus the entire average tends to zero in both cases.

**Physical estimate.** Disintegrate $\bigotimes_i\nu_i$ under addition on the standard Borel product. For $f(y)\,dy$ almost every $y$ the conditional probability $\lambda_y$ lives on the actual fiber in $\prod_iE_i$. Modulate the factors by $e^{2\pi i u_i\cdot x_i}$. Their convolution has density

$$
f_u(y)=f(y)\int e^{2\pi i\sum_i u_i\cdot x_i}\,d\lambda_y(x).
$$

This jointly measurable version is dominated by $f$. By Plancherel the preceding frequency average equals the average of $\|f_u\|_2^2$. Expand the conditional square using two samples $x,x'$. Averaging the characters produces normalized unit-ball transforms at $R(x_i-x'_i)$, tending to zero for any unequal coordinate and one on the diagonal. Dominated convergence against $f(y)^2\,dy$ and the conditional pair laws gives the limit

$$
\int f(y)^2\sum_x\lambda_y(\{x\})^2\,dy>0.
$$

The sum denotes diagonal mass, which is measurable directly from the pair kernel. A probability on a countable fiber has an atom. No uniform bound on fiber sizes is needed. The positive limit contradicts the frequency estimate.

Two boundaries matter. With one empty set and two cubes every fiber is empty while the dimension sum is $2d$. At the equality endpoint a cube with Lebesgue measure and all other sets singletons has singleton fibers. Taking $\theta_1=1$, $t_1=d$ and all other parameters zero gives finite energies by Plancherel. Thus removing the strict $t_i<d$ hypothesis would make the endpoint assertion false.

### Stronger consequence for disjoint representations

When all $E_i=E$, even a countable bound on the size of a mutually disjoint family of distinct-entry representations at each sum suffices for $\sum_i D_i\le d$. To see this, suppose the strict reverse inequality holds. The set then has positive Hausdorff dimension. In fact the spectral shell bound and Hölder imply finite Riesz energy for every positive exponent below each $t_i>0$. Choose diffuse probabilities also for factors with $t_i=0$, using one of the positive-energy probabilities on $E$. Boundedness of their transforms still suffices.

Repeat the modulation argument for one coordinate $k$ at a time, leaving all other shifts zero. The uniform tail estimate persists. On $|\xi|\le2R$ the averaged $k$th factor is $O(R^{-t_k})$. The integral of the remaining product on $A_n$ is at most

$$
C2^{n(d-T+t_k)}\prod_{i\ne k}c_{i,n}.
$$

Apply Hölder with the additional factor one in $L^{1/\theta_k}$. For $t_k>0$ the sum through radius $2R$, multiplied by $R^{-t_k}$, tends to zero since $d-T+t_k<t_k$. For $t_k=0$ the remaining product is integrable globally. At each fixed frequency the averaged $k$th factor tends to zero by the same normalized-ball argument applied directly to the diffuse law $\nu_k$. Dominated convergence suffices.

On the physical side the limiting diagonal mass now tests equality of the $k$th coordinates alone. Thus all conditional marginals are diffuse simultaneously for almost every sum under the convolution. Distinct entries also have full conditional probability by independence and diffuseness before conditioning. Take a maximal disjoint family of distinct-entry representations by inclusion, using unions of chains. Under the stated hypothesis the family is countable. Its countable union hits every such representation. Each conditional marginal gives that union mass zero, a contradiction. This argument needs diffuse laws for every coordinate. A singleton factor in a product of different sets can prevent any two disjoint representations.

## The pointwise maximum spectrum

For compact $B_h$ sets the maximum at each $\theta$ is $\max(d/h,d\theta)$. Two different compact sets attain the two branches. Here is a direct derivation using the $L^{2h}$ obstruction.

If $0<\theta\le1/h$ and spectral energy is finite at $t>d/h$, Hölder on shell $A_n$ gives $\int_{A_n}|\widehat\mu|^{2h}\lesssim 2^{n(d-ht)}c_n^h$, a summable bound. For $\theta\ge1/h$ and $t>d\theta$ the weight $|\xi|^{t/\theta-d}$ is at least one outside the unit ball and $|\widehat\mu|^{2h}\le|\widehat\mu|^{2/\theta}$. Both contradict the obstruction. At zero use the original upper bound. The Salem example supplies finite spectral energies at every $0<t<d/h$ by taking a slightly larger decay parameter.

For the other branch use the same scheduled yes or no prefix questions, with answers $b_i$. Let the fresh letters $a_i$ now range over the entire grid $\{0,\ldots,2^i-1\}^d$. Use no random translations and put

$$
C=h+1,\qquad M_i=C(h+1)2^i,\qquad
s_i=((h+1)a_{i,1}+b_i,a_{i,2},\ldots,a_{i,d}),\qquad
X(a)=\sum_i C s_i/Q_i .
$$

The digits $C s_i$ are in the same closed boxes as before. Equality of sums forces equal digit sums at each level by $C>h$. Reduce the first coordinate of each sum of $s_i$ modulo $h+1$. This recovers the exact number of yes answers, a value between zero and $h$. All prefix multiplicities are determined, so the compact image is $B_h$ even though the fresh grid permits collisions.

Write $P_j=\prod_{i\le j}2^{di}$. The uniform law gives mass $1/P_j$ to each length-$j$ cylinder. Distinct cylinders are separated by at least $(C-1)/Q_j$ in sup norm, using the first differing digit. For $Q_j^{-1}\le r<Q_{j-1}^{-1}$ a ball of radius $r$ therefore meets at most a bounded number of parent cylinders. Since $\log P_{j-1}=d\log Q_j+O_{d,h}(j)$ and $\log Q_j\asymp j^2$, its mass is $O_\varepsilon(r^{d-\varepsilon})$ for every $\varepsilon>0$. This gives finite energy for every $0<u<d$. Taking $u=t/\theta$ and using $|\widehat\mu|^{2/\theta}\le|\widehat\mu|^2$ gives finite spectral energy for $0<t<d\theta$. The mixed inequality forces this example to have Fourier dimension zero, while its Hausdorff dimension is $d$.

## Verification scope

I reran `python3 -B verify.py` in `crease/signals/weights`. All four finite suites passed, including the 120 path sums, the untagged rectangle and the 192 singleton fourth-moment tuples. Separately I enumerated all $L^{2m}$ words, weighting each by $L^{-q/2}$, for $(L,m)$ equal to $(1,1),(1,3),(4,2),(4,4),(4,5),(9,3),(25,2)$. The averages obeyed the bound above. For $(25,2)$ the exact average was $152569/9765625$ against $256/625$. These are finite controls. The earlier `SidonCore.sum_rigid` assumes the earlier additive recursion and prefix recovery from a single symbol. The one-bit construction changes both hypotheses. This report includes no Lean replay and makes no formal verification claim for the analytic steps.
