# Exact affine cubes with prescribed approximate edges

14 December 2026 · Internal proof for the [cube handoff](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/midpoint/cube-constraints.md) · [Arithmetic checks](cubes.py) · [Reflection manuscript](../../midpoint/Patterns.tex)

The key step is to split a cube by inserting an intermediate parallel face. It gives a shorter proof of the prescribed-shift estimate for reflection and an extension to cubes of any fixed rank. The result is a written argument pending review. No priority claim is made.

## Statement

Use $[b]=\{0,\ldots,b-1\}$. Fix $1\le s\le d$ and independent vectors $p_1,\ldots,p_s\in\mathbb R^d$ of maximum Euclidean norm one. A cube here means an affine image of the vertices of $[2]^s$. Its edges need not be perpendicular or have the same length. Let $0<\varepsilon<1$ and decrease it if needed so that perturbing each $p_i$ by less than $\varepsilon$ preserves independence.

Suppose $A\subset[N]^d$ has density $\alpha>0$. Put
$$
\eta=\big(16\cdot4^s5^d(16s)^{sd}\big)^{-1},\qquad
L=\left\lceil\max\{8(s+1)d/\eta,64s\sqrt d/\varepsilon\}\right\rceil,
\qquad J=\left\lceil\frac{2^s(\log_2(1/\alpha)+d)+1}{\eta}\right\rceil.
$$
If $N\ge L^J$, there is a scale $\lambda=\lfloor N/L^j\rfloor/(16s)$ for some $0\le j<J$, an integer base $x$ and integer edges $v_i$ satisfying
$$
x+\sum_i\omega_i v_i\in A\quad(\omega\in\{0,1\}^s),\qquad
\|v_i-\lambda p_i\|_2<\varepsilon\lambda.
$$
Every two-dimensional face is an exact parallelogram, with parallel opposite edges shared across faces. For vertex tolerance relative to $\lambda$, replace the edge tolerance by the desired tolerance divided by $s$. Taking a largest color class gives a polynomial side length in the number of colors. The exponent is $O_{s,d}(\log(1/\varepsilon))$ as tolerance decreases.

## Counting cubes

An ordered cube has arbitrary integer base and increments, including degenerate ones. Let $E_s(B)$ count such cubes inside $B$, and write $D_b=E_s([b]^d)$. In one coordinate choose $j$ nonzero increments and their signs. For positive magnitudes of sum $t$, there are $(b-t)_+$ base choices. Summing by stars and bars gives
$$
D_b=\left(\sum_{j=0}^s 2^j\binom{s}{j}\binom{b}{j+1}\right)^d.
$$
Indeed the base and the unused space supply two nonnegative slack variables with sum $b-1-t$. Independent coordinates multiply. In particular $D_b\le b^{(s+1)d}$, since a base and its $s$ immediate neighbors determine the cube.

For $B\subset[b]^d$,
$$
E_s(B)\ge |B|^{2^s}/(2b)^{(2^s-s-1)d}.
$$
Start from $E_0(B)=|B|$. Sum the previous-rank bound over $B\cap(B-h)$ for the last increment $h$. Their cardinalities sum to $|B|^2$ and at most $(2b)^d$ increments contribute. Jensen gives the claim. Thus $M_b=\max_I E_s(A\cap I)/D_b$, over integer translates of $[b]^d$, has $M_N\ge(\alpha/2^d)^{2^s}$.

**Mixed counts.** Give every vertex its own finite set. In any one direction freeze all fine increments in the other $s-1$ directions. For each opposite face, let a vector indexed by those increments count its admissible bases. The mixed cube count is their inner product. Any two face bases determine the last increment, without any periodic identifications. Squaring a face norm amounts to using that same face twice. By Cauchy–Schwarz we can replace both faces by the better one without decreasing the count. Do this in every direction. Former duplications persist, so the mixed count is at most the maximum single-set energy. This is the indicator version of [Gowers–Cauchy–Schwarz, Green and Tao, §5, (5.5)](https://arxiv.org/pdf/math/0404188#page=12).

## Two scales

Set $n=\lfloor N/L^j\rfloor$, $m=\lfloor n/L\rfloor$ at the first $j<J$ for which $M_n>(1-\eta)M_m$. Otherwise $M_N\le\exp(-\eta J)<(\alpha/2^d)^{2^s}$. Translate the maximizing part of $A$ to $B\subset[n]^d$. Put $\Lambda=M_mD_m>0$. Decompose every cube $X$ in $B$ as $Y+Z$ for **every** cube $Z$ in $[m]^d$, subtracting vertex by vertex. Thus $Y$ ranges in $[1-m,n-1]^d\cap\mathbb Z^d$, a box of side $n+m-1$. For fixed $Y$ the number $C(Y)$ of decompositions is the mixed count on masks $(B-y_\omega)\cap[m]^d$. Each mask has energy at most $\Lambda$, so $\delta(Y)=\Lambda-C(Y)\ge0$.

Since $n\ge L\ge2s$, every factor in the ratio of corresponding nonzero binomial coefficients in $D_{n+m-1}$ and $D_n$ is at most $1+2/L$. Consequently
$$
D_{n+m-1}\le e^{2(s+1)d/L}D_n\le(1+\eta)D_n,\qquad
\sum_Y\delta(Y)=\Lambda D_{n+m-1}-M_nD_nD_m<2\eta\Lambda n^{(s+1)d}.
$$

## Splitting along a direction

In the face representation, place a parallel intermediate face at any coarse displacement $a$ from the initial face, with its own masks. Denote the three face vectors by $u,v,w$. All have squared norm at most $\Lambda$ by the mixed bound applied to doubled faces. Therefore
$$
\Lambda-\langle u,w\rangle
\le 2\big(\Lambda-\langle u,v\rangle+\Lambda-\langle v,w\rangle\big).
$$
Indeed twice each deficit is the squared distance plus the two nonnegative norm deficits. Apply $\|u-w\|^2\le2\|u-v\|^2+2\|v-w\|^2$. No collinearity or order of the three displacements is needed. The same intermediate face occurs in both new cubes.

Round $\lambda p_i$ to $t_i$ coordinatewise. Choose the coarse base $z$ uniformly in $[\lfloor3n/8\rfloor,\lfloor5n/8\rfloor)^d\cap\mathbb Z^d$, and each intermediate displacement $a_i$ independently uniformly in $[1+\lfloor n/(16s)\rfloor]^d$. Split the cube $(z;t_1,\ldots,t_s)$ once in each direction at displacement $a_i$, using the same $a_i$ in all branches. All vertices lie inside $[n]^d$ since each is $z$ plus a sum choosing $0,a_i$ or $t_i$ per direction, of total sup norm at most $n/16+s/2$.

There are $2^s$ final cubes, each with coefficient $2^s$. For a fixed branch $U\subset\{1,\ldots,s\}$ its base is $z+\sum_{i\in U}a_i$. Its increments are $t_i-a_i$ on $U$ and $a_i$ elsewhere. This map is injective in the free parameters $z,a_1,\ldots,a_s$, even for degenerate cubes. The parameter space has size at least $(n/5)^d(n/(16s))^{sd}$. Averaging gives
$$
\mathbb E_z\delta(z;t_1,\ldots,t_s)
\le 2\eta 4^s5^d(16s)^{sd}\Lambda=\Lambda/8.
$$
Hence some such cube has a fine completion. Adding its fine cube and undoing the translation gives exactly the required vertices. Each edge changes from the desired one by at most $\sqrt d(m-1+1/2)<\varepsilon\lambda$. This proves the claim.

## Shorter transfer for the earlier reflection proof

In [Sections 3–4 of the earlier manuscript](../../midpoint/Patterns.tex), the four points $z-t,z-w,z+w,z+t$ form an ordered square based at $z-t$ with increments $t-w,t+w$. Split both directions as above, using independent intermediate displacements in $[-\lfloor n/8\rfloor,\lfloor n/8\rfloor]^d\cap\mathbb Z^d$. Every new vertex lies within $5n/16+1$ in sup norm of $z$, hence remains inside the cube. Both displacements and the base translation each have at least $(n/5)^d$ choices. The expected deficit is at most $32\eta5^{3d}\Lambda$, improving the bound obtained there with Fourier transfer. This proof also allows coincidences. The rest of the simultaneous pair extraction is unchanged.

This replacement uses incidence of the masks along common faces. It does not assert the stronger scalar inequality for unrelated complex numbers with factor four. The affine-cube proof uses joint counts, so the previously recorded negative example with many independent pairs but no compatible face does not contradict it.

## A common theorem for both problems

The counting argument uses independence of the $p_i$ only to conclude that the final edges are independent. Drop that conclusion. Then for **any** fixed number $s$ of prescribed vectors in $\mathbb R^d$ of norm at most one, including $s>d$, the same proof places every binary subset sum in the chosen color with exact affine face relations. No lower bound on a determinant occurs. The resulting map from the Boolean cube need not be injective on all vertices. Whenever the desired vertices are separated by $\gamma$ times the scale, taking edge error less than $\gamma/(2s)$ times the scale ensures that those vertices are distinct.

This gives another proof of the qualitative reflection result. Write the nonzero target offsets as $\pm p_i$ for $1\le i\le k$ with $\|p_i\|\le1$. Take $s=k+1$ and prescribe the generators
$$
  p_1/k,\ldots,p_k/k,\quad -\sum_{i=1}^k p_i/k .
$$
They have norms at most one and total zero. For actual edges $v_i$, take the $k$ singletons and their complements. Each pair sums to $2x+\sum_i v_i$. With center $\mu=x+\tfrac12\sum_i v_i$, the $i$th singleton differs from $\mu+(\lambda/k)p_i$ by at most $(1+s/2)$ times the edge error bound. Choose the edge tolerance below $\varepsilon/[k(1+s/2)]$ and small enough for distinctness. This yields the required approximately placed opposite pairs at one exact center. The center itself need not belong to the set. The base is merely close to the center. Setting them equal would wrongly insert an exact three-term progression.

The reduction is useful for a common statement. Its dependence on $k$ is much worse than the direct argument with two-dimensional faces and simultaneous pair extraction. Neither argument prescribes exact lengths or a fixed orientation with zero tolerance. [Face.bridge](../transfer/Face.lean) checks the real-vector step over any finite index set. The decomposition and applications remain hand proofs.
