# Prior work on unique sums and Fourier decay

15 December 2026 · Internal literature review of [Sidon.tex at dbef5ab](https://github.com/mikec-ai/fingerboard-game/blob/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/weights/Sidon.tex) and the proposed extension to countable fibers.

**Verdict.** Credit Cruz for stating the real-line Sidon lower bound. His dissertation also gives the ingredients for the compact real-line upper bound for **every** order $h$. Mattila's earlier intersection theorem implies even the mixed bound on the line. The strongest candidates for further review are the construction for arbitrary $d,h$ and the dimension of fibers for a fixed sum map with different input measures. I found no exact predecessor for either general statement in the sources checked. Priority remains unsettled.

Here $B_h$ permits repeated summands. Only permutations of the same multiset count as the same representation. Write $H$ and $F$ for Hausdorff and Fourier dimensions. A Fourier parameter $s$ means decay of order $s/2$.

## What follows from Cruz

[Cruz, 2024, Theorem 2 and Question 1](https://arxiv.org/pdf/2411.06302v1#page=2) explicitly discusses attainment at $1/2$. Theorem 1 forces *some* equation. The fixed equal-coefficient upper bound follows separately from [Proposition 1 and (2.3)](https://arxiv.org/pdf/2411.06302v1#page=4). Definition 3 lists only one pairing for genus two. Proposition 1 excludes both orderings, as required here.

There is a stronger source. [Cruz's June 2025 dissertation](https://doi.org/10.14288/1.0449173), [UBC full text](https://oc-index.library.ubc.ca/collections/24/items/1.0449173), **Proposition 6.3.2, p. 47**, treats arbitrary numbers of real variables. Set $n=m=h$ and $s_i=t_i=1/h$. Affinely place the compact set inside $(0,1)$. If $F>1/h$, a probability $\mu$ on it has decay of order $\beta>1/(2h)$, so $\widehat\mu\in L^{2h}$. The configuration measure in (6.2.5) and (6.3.5) has mass

$$
\lim_{\varepsilon\downarrow0}\|\mu_\varepsilon^{*h}\|_2^2
=\int_{\mathbb R}|\widehat\mu(\xi)|^{2h}\,d\xi>0 .
$$

Indeed, test with one and use $z=\sum x_i$ in place of $x_h$ with unit Jacobian. The two integrations at fixed $z$ give identical mollified convolution densities. Plancherel and dominated convergence give the limit. Parts (b) and (c), equations (6.3.3)–(6.3.4), put the measure on actual solutions and give zero mass to any coincidence among the first $2h-1$ entries. Every permutation solution has such a coincidence since $h\ge2$. This proves the compact line obstruction from the stated proposition alone. The same calculation at $h=2$ applies to the 2024 preprint.

Theorem 1.2.1 on p. 4 fixes positive integer coefficients on the right. Taken literally, choosing $h$ ones forces $h$ ones on the left when $n=m=h$. The proof in §7.2 varies normalized rational coefficients. In general the literal fixed-integer formulation would even allow $n>m$ with all right coefficients one, when the totals cannot match. The proposition above avoids that ambiguity.

## The first split in the construction

[Cruz, Lemma 7 and §§4.2–4.3](https://arxiv.org/pdf/2411.06302v1#page=20) infer that a solution lies in one retained child. Test any two occupied cells with distinct labels $a,b$. Take

$$
(x,y,u,v)=\frac1N(a+1/4,\ b+3/4,\ a+3/4,\ b+1/4).
$$

All four points are distinct and interior. Both sums equal $(a+b+1)/N$. An exact rational check of distinctness, cell membership and equality passed for all 43,680 choices $2\le N\le64$, $0\le a<b<N$. The integer equation in (4.6) can pair two labels without forcing all labels equal. The same issue arises in the dissertation's use of (7.3.8) on pp. 78–81. Its Definition 7.1.3 calls any repetition trivial, so Theorem 1.2.2 alone would also leave $x+x=y+z$ unchecked. This test refutes the inference at a single split. It leaves open whether such a configuration survives all later levels of that random construction. Independent prefix recovery addresses the particular failure.

## Which analytic bounds were available?

* [Mattila, 2017, Theorem 4.1(a), p. 617](https://www.acadsci.fi/mathematica/Vol42/vol42pp0611-0620.pdf#page=7) gives $H+(h-1)F\le1$ for compact $B_h$ sets on the line. Otherwise choose $0<\gamma,t<1$ with $\gamma<(h-1)F$, $t<H$, $\gamma+t>1$. Take the $(h-1)$-fold convolution of a probability on $E$ with squared Fourier decay exponent strictly above $\gamma/(h-1)$ and a finite $t$-energy probability on $-E$. The first law meets both the spherical average and finite $\gamma$-energy conditions. The theorem gives positive-dimensional $(h-1)E\cap(z-E)$ for a positive-measure set of $z$. Each such intersection has at most $h$ points by uniqueness. The same contradiction works for countable fibers. In higher dimensions the stated fixed-orientation hypothesis is $\gamma+t>2d-1$. The [2023 survey, Theorem 7.3](https://arxiv.org/pdf/2301.13478#page=12) records the Salem case.
* A short adaptation of [Mattila's identity (3.4), p. 614](https://www.acadsci.fi/mathematica/Vol42/vol42pp0611-0620.pdf#page=4) handles the mixed estimate in every dimension. Fix the identity rotation. If the first law has squared transform bounded by $C|x|^{-\gamma}$, then the inner integral is bounded by a constant times $\int|x-z|^{u-d}|x|^{-\gamma}\,dx=C'|z|^{u-\gamma}$ for $z\ne0$ and $0<u<\gamma<d$. Take $u=\gamma+t-d>0$. The remaining integral is bounded by the second law's $t$-energy. This substitution uses pointwise decay in place of a spherical average.
* Internally, the [two-input energy calculation](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/avoidance/sum-fiber-extensions.md) and [fixed-translation check](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/weights/linear-review.md) already give the mixed bound by grouping $h-1$ inputs. Their measure argument works on actual full-mass carriers by disintegration. Passing from a Borel carrier to its closure can destroy uniqueness.
* [Fraser, §1.2, Theorem 1.1](https://arxiv.org/pdf/2210.07019v4#page=4) defines the Fourier spectrum $D_\theta$ and gives monotonicity for sets and concavity for measures. [Theorem 6.1, Lemma 6.2 and Corollary 6.5](https://arxiv.org/pdf/2210.07019v4#page=20) already give weighted Hölder estimates for convolutions, their iterates and positive Lebesgue measure of sumsets. Positive output measure alone does not control how many inputs have that output. For example, the even and odd binary digits separately generate compact sets whose sum fills $[0,1]$ with at most two representations at each point. The additional step in the proposed result is to bound typical conditional measures on the ordered fibers at this **fixed** map. This would force $\sum_iD_{\theta_i}(E_i)\le d$ for nonempty Borel inputs with countable fibers when $\theta_i\ge0$ and $\sum_i\theta_i=1$. Fraser uses topological support contained in the set. A proof with full-mass carriers covers this convention as well.

## Benchmarks for the lower bound

* [Körner, Theorem 2.4](https://www.numdam.org/item/10.5802/aif.2464.pdf#page=5) gives avoidance of nonzero integer relations on $q+1$ distinct points of the circle with near-power decay at $1/(2q)$. [Denson, Theorems 1.4 and 3.1, Remark 3.2](https://doi.org/10.1017/prm.2025.10097) treat integer patterns on the torus. At $n=2h$ and zero target the general dimension is $d/(2h-1)$. Repeated entries can be grouped by subtracting their multiplicities, dropping zero coefficients and imposing the resulting shorter nonzero forms too. The published Theorem 1.4 corresponds to [preprint Theorem 1.3](https://arxiv.org/pdf/2110.09592v2#page=4).
* For [Liang and Pramanik, (1.3)–(1.4), Theorems 1.2 and 1.5](https://arxiv.org/pdf/2006.10941v1#page=4), one variable equals a convex average of the others. Their finite-family avoidance result does not cover the four-distinct-input Sidon equation. [Bailleul and Riblet, Theorem 3.1](https://arxiv.org/pdf/2503.22630v3#page=2) study Sidon bases by transfinite selection and do not give the required compact Fourier measure.
* [Ruiz and Trujillo, Theorem 1](https://arxiv.org/pdf/1302.0071v2#page=3) supply the field moment curve in characteristic zero or $p>h$. Even the sharp continuous $h=2$ examples for $d=2,4$ follow from classical methods. Take $z\mapsto(z,z^2)$ on a compact interval or disk over $\mathbb R$ or $\mathbb C$. A pair's sum and sum of squares recover its quadratic polynomial. For a smooth interior density the quadratic phase has nonsingular Hessian for nonzero quadratic frequency. Stationary phase when that frequency is comparable to the total and integration by parts otherwise give decay $O(|\xi|^{-d/4})$. These special cases attain the endpoint power. The general construction claims all strictly smaller powers.

## A consequence for the spectrum

Conditional on the two general bounds under review, the **pointwise** maximum of $D_\theta(E)$ among compact $B_h$ sets is $\max(d/h,d\theta)$. At $1/h$ use $h$ copies in the proposed inequality. Below $1/h$ use monotonicity. Above $1/h$, if a probability had finite Fraser energy at $s>d\theta$, the integral of $|\widehat\mu|^{2/\theta}|\xi|^{s/\theta-d}$ outside the unit ball would dominate that of $|\widehat\mu|^{2h}$, contradicting the obstruction in the draft.

The Salem witness gives the first branch. For the second, [Máthé, Theorem 2.3](https://arxiv.org/pdf/1201.0548v1#page=5) gives a compact set of Hausdorff dimension $d$ avoiding all nonzero integer linear forms in the first coordinates of distinct points. Group multiplicities to see it is $B_h$. Fraser's measure concavity and the energy characterization of Hausdorff dimension give $D_\theta\ge\theta H$. These branches require different examples, since $H=d$ forces $F=0$ under the mixed bound. [Keleti's real-line precedent](https://doi.org/10.2307/44153003) concerns Hausdorff dimension. I verified its bibliographic record and used Máthé's primary theorem for this deduction.

## Scope of the search

Checked arXiv titles and abstracts on Fourier dimension, Salem sets, pattern avoidance and Fourier spectra, Crossref titles and OpenAlex citations. [Including repository records](https://api.openalex.org/works?filter=cites:W4404401120,include_xpac:true) found both Cruz's thesis and [Zhu's 2025 thesis](https://doi.org/10.14288/1.0448447), which summarizes the four-variable result on p. 19. The default citation query returned neither. The [Fraser citation list](https://api.openalex.org/works?filter=cites:W4393987891,include_xpac:true&per_page=100) included work on projected dimensions, restrictions and convolution inequalities. This is a limited search. Alternate terminology in slicing and spectral multiplicity, unindexed theses and later corrections still warrant specialist review. No external review or formal verification of these deductions has occurred.
