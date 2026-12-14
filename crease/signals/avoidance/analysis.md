---
type: Research Note
title: A regular Salem measure from one finite mask
generated:
  by: openai/codex
  at: '2026-12-14T20:50:18.929Z'
superbee_updated_by: openai/codex
---
# A regular Salem measure from one finite mask

[Campaign](../avoidance.md) · [Baseline at ac0a347](https://github.com/mikec-ai/fingerboard-game/blob/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/problem/StudyFSY.tex) · Written analysis, 14 December 2026

## Fixed base

Let $P\subset\mathbb R$ be finite of diameter $D>2\varepsilon>0$. Take a digit set $X\subset\{0,\ldots,M-1\}$ of size $L\ge2$ with this **geometric hypothesis**. For every cyclic shift of $X$, if points $y_p\in[b_p,b_p+1]$ with shifted digits $b_p$ satisfy $|y_p-a-\lambda p|<e\lambda$ for all $p\in P$, where $\lambda>0$ and $a\in\mathbb R$, then all the $b_p$ coincide. Here $\varepsilon<e<D/2$ is fixed and hits may repeat.

For each fixed $0<s\le\log_M L$ there is a compact set $F\subset[0,1]$ with a probability measure $\mu$ of support $F$ satisfying
$$
\begin{aligned}
\max_{p\in P}\operatorname{dist}(a+\lambda p,F)&\ge e\lambda>\varepsilon\lambda,\\
\mu(B(x,r))&\asymp r^s \qquad (x\in F,\ 0<r\le1),\\
|\widehat\mu(\xi)|&\lesssim (1+|\xi|)^{-s/2}\sqrt{\log(2+|\xi|)}
\qquad(\xi\in\mathbb R).
\end{aligned}
$$
Thus $F$ is $s$-Ahlfors regular and Salem. Constants can depend on the mask, exponent and realization.

**Construction.** Put $h_n=\lfloor ns\log M/\log L\rfloor$ for $n\ge0$. Subdivide each retained closed interval into $M$ equal closed children. At step $n+1$ retain $X$ if $h_{n+1}-h_n=1$ and $\{0\}$ otherwise, in either case translated cyclically by an independent uniform digit for each parent. The level counts satisfy
$$
M^{ns}/L<N_n=L^{h_n}\le M^{ns}.
$$
Let $F$ be the intersection of the nested unions. Every point has an infinite retained address by finite branching. A violation at $e$ would give hits that cannot all be equal since $D>2e$. Choose addresses and rescale their first common parent at which they split to $[0,M]$. A singleton cannot split and the other choice contradicts the hypothesis. This covers boundary points even if addresses are ambiguous.

Give each path equal conditional weights among retained children, and project to $F$. A point has mass at most $2/N_n$ at every level, since at most two grid cells contain it. Thus each retained cell has exactly its cylinder mass $1/N_n$. For $M^{-n}\le r<M^{1-n}$ the closed ball about $x\in F$ contains a retained level-$n$ cell and meets at most $2M+2$ grid cells there. This proves the ball bounds and full support. Level covers give dimension at most $s$, and the mass bound applied to any cover gives the reverse inequality.

## Direct Fourier estimate for the same measure

Write $\widehat\nu(\xi)=\int e^{-2\pi i\xi x}\,d\nu(x)$. Let $\mu_n$ spread each level-$n$ mass uniformly on its cell, starting from Lebesgue probability on $[0,1]$. Then $\mu_n\to\mu$ weakly by coupling in cells of length $M^{-n}$. Put $Q=M^{n+1}$. In each retained parent compare the uniform probability on its selected child left endpoints with the uniform probability on **all** its child left endpoints. Let $A_n$ be the Fourier transform of the average of these signed differences over the $N_n$ parents. Spreading the atoms over intervals of length $1/Q$ gives exactly
$$
\widehat\mu_{n+1}(\xi)-\widehat\mu_n(\xi)
=A_n(\xi)\int_0^1 e^{-2\pi i\xi t/Q}\,dt.
$$

Given the tree through level $n$, the summands of $A_n$ are independent, centered by uniform inclusion probabilities, and bounded in modulus by $2/N_n$. Hence
$$
\Pr(|A_n(\xi)|>u\mid\text{tree through }n)\le4\exp(-N_nu^2/16).
$$
Indeed each real or imaginary component $Y$ of a summand has $\mathbb E e^{tY}\le\cosh(2t/N_n)\le e^{2t^2/N_n^2}$ by convexity and centering. Multiply, use Markov at $t=N_nu/(4\sqrt2)$ and test both signs of each component at $u/\sqrt2$.

The atoms lie on $Q^{-1}\mathbb Z\cap[0,1]$, so $A_n$ has period $Q$ and Lipschitz constant at most $4\pi$. On the $Q^2$ mesh points $j/Q$ of one period, taking $u=8\sqrt{\log Q/N_n}$ bounds the failure probability by $4Q^{-2}$ after a union bound. This is summable. The interpolation error $4\pi/Q$ is absorbed since $N_n\le Q$. Enlarging a random constant for finitely many exceptions yields, almost surely, simultaneously at all levels and all $\xi\ne0$,
$$
|\widehat\mu_{n+1}(\xi)-\widehat\mu_n(\xi)|
\lesssim \sqrt{\log Q/N_n}\min(1,Q/|\xi|).
\tag{1}
$$
For $M^k\le R=|\xi|<M^{k+1}$ with $k\ge0$, sum (1) over $n<k$ and $n\ge k$. The two bounds are
$$
\frac{M\sqrt{k+1}}R\sum_{n<k}M^{n(1-s/2)}
\quad\text{and}\quad
\sqrt{k+1}M^{-ks/2}\sum_{j\ge0}\sqrt{j+1}M^{-js/2},
$$
up to constants. Both are $O(\sqrt{k+1}R^{-s/2})$. The initial transform is $O(R^{-1})$. This gives every exponent below $s$ on one event. The usual Fourier dimension upper bound then gives equality with Hausdorff dimension.

## Scope and checks

* **Supremum.** If the geometric argument furnishes such masks with $\log_M L$ approaching the Hausdorff supremum $d>0$, choose one with $\log_M L>s$ for each $0<s<d$. This suffices for [Fraser–Shmerkin–Yavicoli, Question 4.2](https://arxiv.org/pdf/1910.10074#page=12), using [their conventions](https://arxiv.org/pdf/1910.10074#page=8). For $d=0$ a singleton suffices. No common realization across distinct $s$ is required.
* **Exact Fourier exponent at a subcritical dimension.** With strict slack $s<\log_M L$, take $h_n=\lfloor(ns\log M+\log(1+n/c))/\log L\rfloor$ for $c\ge1$ large enough that $\log(1+1/c)<\log L-s\log M$. The increments remain zero or one. Now $N_n\asymp(n+1)M^{ns}$, so (1) sums without the square root of the logarithm. The same cell argument gives $\mu(B(x,r))\asymp r^s/\log(2/r)$, losing the Ahlfors lower bound. Covers and the upper mass bound still give dimension $s$. These two analytic alternatives appear without avoidance in [Chen, Theorems 1–2](https://arxiv.org/pdf/1305.5584#page=2).
* **Attainment at $d$.** For successive masks with ratios tending to $d>0$, repeat mask $j$ a finite positive number of times until the log cumulative base is at least $j$ times the log of the next mask's base. With $B_n$ the product of the first $n$ bases and $N_n$ the product of counts, $\log B_{n+1}/\log B_n\to1$ and $\log N_n/\log B_n\to d$ by weighted averaging. Formula (1) holds unchanged with $Q=B_{n+1}$. For $0<t<d$, $\sqrt{\log Q/N_n}\lesssim_t Q^{-t/2}$. Sum at $Q\le R$ and $Q>R$ using successive growth by at least two to get $O_t(R^{-t/2})$. Level covers give the upper dimension $d$. The first split still gives strict avoidance at $\varepsilon$ even for margins $e_j-\varepsilon$ tending to zero. This argument gives neither a uniform margin nor Ahlfors regularity at $d$.
* **Negative control.** Sharing one shift per level breaks cancellation even with correct inclusion probabilities. In base four, $\{0,2\}$ becomes either $\{0,2\}$ or $\{1,3\}$, so the resulting law is a translate of the unshifted law. At every $2\cdot4^k$, $k\ge0$, its Fourier modulus is $\prod_{j\ge1}|\cos(4\pi/4^j)|>0$ by summability of the squared angles. The first factor has modulus one. This corrects the initial frequency $4^k$, where the transform vanishes. This tests independence in the Fourier step alone.

## Attribution

[Shmerkin, §2.1 and Theorem 2.1](https://arxiv.org/pdf/1510.07596#page=4) assumes independent parent choices, fixed cardinality $1\le L_i\le M_i$ with $M_i\ge2$, digit inclusion probability $L_i/M_i$, slow base growth as above and a strictly subcritical positive exponent below the liminf count ratio. It gives integer-frequency bounds. His [proof of Theorem A, (2.8)](https://arxiv.org/pdf/1510.07596#page=9) already balances full masks and singletons for regular Salem sets avoiding exact triples. [Fraser–Shmerkin–Yavicoli, Proposition 3.2](https://arxiv.org/pdf/1910.10074#page=8) uses independent cyclic shifts for approximate progressions at one explicit dimension for $0<\varepsilon\le1/12$. The issue here is access to masks near the optimum at fixed tolerance. Estimate (1) adapts the same concentration argument directly to real frequencies. Multiplication by a smooth cutoff supported in $(0,1)$ could change the support or lower mass bound.
