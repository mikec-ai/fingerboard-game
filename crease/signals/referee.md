# All words, second review and a sharper candidate bound

14 December 2026. Internal mathematical review. The extension below is a new argument for review, without a Lean certificate or a practical compiler. All claims use the strict all-layer model of [all-words.tex](all-words.tex), with free complete resets, last write wins and no earlier tip at the hinge. All logs are base two unless marked otherwise.

## Referee verdict on the existing draft

I find no blocking error in the **1.8** argument. I checked it against [Cardinal et al., pp. 2–3 and Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf). Free complete reopening can be done in reverse turn order within each phase. The question after Theorem 4 is about an all-layer analogue of their upper bound. Their construction permits some-layer moves. The present bound concerns their end-free setting. I make no priority claim. In particular, a proof permitting tip contact would require a separate model comparison.

* **Potential hidden crossings.** In the two-predecessor inversion, the strict band inequality excludes zero at every earlier step. The increasing tail jumps clear every prior landing interval. The two unbounded rays are included in that inversion. The scaled subproblem cannot bend off-lattice points because a reflection about a lattice axis maps its complement onto itself.
* **Potential overlap or lost density.** Differences in the pairing operation must be signed, with lower endpoints kept in a single translated cell. Taking absolute differences before counting would generally lose the stated localization. The printed argument takes signs in the correct order. A clipped final cell can use its full width with empty padding. The first-drop argument only needs large input lengths for steps through the alleged first drop. A concentration operation has strictly positive potential decrease throughout that prefix. The count loss from all such steps is allowable.
* **Offsets and cost.** Each third retained extreme on one side grows in distance by at least four, enough for a greedy jump. The price is nondecreasing as density drops, so the integral is an upper sum in the required direction. The executable below rechecks the rounded numerical bounds by integer arithmetic. The factor of eight in the description count includes the reset bit. The earlier draft alone supplies neither a particular hard word nor a matching coefficient or finite-thickness bound.

## Candidate theorem

Write $F(n)$ for the worst-case minimum number of paid turns. My proposed sharpening is

$$
F(n)=(1+o(1))\frac{n}{\log n}.
$$

The lower bound is the counting argument in the draft. For the upper bound the original dyadic batches have two costs. Rounding down to powers of two wastes capacity. Insisting on only fresh minority sites wastes the chance to overwrite a correct minority site harmlessly. Removing rounding alone would give $\int_0^{1/2}\log(1/u)\,du=1.22134752\ldots$. Handling both costs gives binary entropy, at most one. The argument is asymptotic with extremely large hidden thresholds.

### 1. A legal setup with any even number of centers

Fix $m=2k$. Choose positive integers $D,r_1,\dots,r_k$ with $|r_i-i^2D|\le D/100$. Work first in lane units. At apex $c$ fold right to left, so that a point originally at $x$ now has distance $v=|x-c|$ below $c$. Next use axes at distances

$$
s_i=(r_i+r_{i+1})/2\quad(1\le i<k),\qquad r_k
$$

below $c$, in that order. Each turn at distance $s$ maps $v$ to $s+|v-s|$. Put $s_0=0$. The jumps to the midpoints strictly increase (nominally $2.5D,4D,6D,\ldots$, each within $0.02D$). Thus every such turn lies beyond the previous landing interval and has just two straight preimages, from the two original rays after the apex. The last jump to $r_k$ generally decreases, so it needs its own proof.

Invert a level $r_k+u$ immediately before that last turn, for any $|u|\le D/10$. Just before undoing $s_i$ the surviving targets are one each at $r_j\pm u$, $j=i+1,\ldots,k$, each with a specific choice of sign. They are strictly above $s_i$. Inversion keeps them and reflects them in $s_i$. The first mirror supplies $r_i\mp u$. Every other mirror is at most

$$
r_i-(r_{i+2}-r_{i+1})+D/10 < s_{i-1}
$$

when such an index exists. For $i=1$ the right side is zero. For $i>1$ this follows from $r_i-s_{i-1}=(r_i-r_{i-1})/2$ and the prescribed intervals. These surplus branches cannot have predecessors. The retained new target lies strictly above $s_{i-1}$. At the end all targets are positive and split over the two original rays. This includes $k=1$ by empty inversion. In particular $u=0$ gives exactly the $m$ straight preimages $c\pm r_i$ with no prior tip. Locally the last turn produces identical downward peaks at all these centers. Within distance $D/10$ below the common top, the left preimage of each peak is forward, the right reversed, and there are no others.

### 2. Many translations of one legal shape, with two colors

Let $S,R$ be disjoint subsets of the $N$ lane indices, for active (still missing) and reusable (already correct) minority sites. Put $u=|S|/N$, $v=|R|/N$. In applications $u+v=p\le 1/2$. A translation $b$ is **good** for a set of $m=2k$ signed radii if all $b\pm r_i$ lie in $S\cup R$ and exactly $j$ of them lie in $S$. The identities of the $j$ active positions may vary with the translation. All these sites get the same sign.

**Lemma.** Fix $0<\eta<1/2$, $0<\beta<\eta/4$ and an even integer $J\ge4$. Suppose $u\ge\eta$, $u+v\le1/2$. For every even $j\in[J,2J]$ and all sufficiently large $N$, there are even $m\in[j,K_0]$, $K_0=\lceil 64(2J+1)/\beta\rceil$, and radii as in Section 1 with $D\ge c_{\eta,\beta,J}N$ such that the fraction of good translations in $[0,N)$ is at least

$$
\frac{\beta}{64 K_0}\left(\frac{u}{1-v}-\beta\right)^j .
$$

Both signs at each radius are required, with ordinary integer addition. A fixed, unperturbed square pattern is insufficient for the proof. Independent perturbations at distinct radii make the following Fourier estimate possible. The method is motivated by [arithmetic regularity](https://arxiv.org/abs/1606.09303). Here is a self-contained version.

#### A common smoothing for every candidate size

Choose
$\epsilon=\beta(\eta-\beta)^{2J}/(128K_0)$.
Pad by at most one zero to an odd cyclic group of order $M$. For the two functions $f=1_S$ and $g=1_R$ use normalized spatial averages and convolution, unnormalized sums over Fourier frequencies, and characters $e^{2\pi i ax/M}$. Write $\|ax/M\|$ for distance to the nearest integer. For $p'$ frequencies and radius $h$, their Bohr set $B$ consists of points with all these distances at most $h$. Its density is at least $\lceil 1/h\rceil^{-p'}$ by putting the phase vectors into equal boxes and taking differences from one fixed point in a largest box. The autocorrelation $\mu$ of the density-normalized indicator is nonnegative, has mean one, and is supported on phases within $2h$. Its Fourier coefficients are nonnegative, at most one and sum to $1/\mathrm{density}(B)$ by Parseval.

Take $\gamma=\epsilon/(100 K_0 2^{K_0})$, $\zeta=\epsilon/(100(K_0^2+1))$. For threshold $\tau\le1$, let $\Lambda$ be the modes with $\max(|\widehat f|,|\widehat g|)\ge\tau$. The argument also works if these magnitudes are estimated within $1/M$, testing estimates against $\tau$ throughout. For sufficiently large $M$ the number is at most $4/\tau^2$ since the two energies sum to at most one. Smooth both functions to $U=f*\mu$, $V=g*\mu$ on these modes using radius $\gamma/100$. Thus $U,V\ge0$, $U+V\le1$, the means are preserved, $1-\widehat\mu\le\gamma$ on $\Lambda$ and $\sum\widehat\mu\le K=\lceil100/\gamma\rceil^{\lceil4/\tau^2\rceil}$.

Partition the phase torus for $\Lambda$ into at most $P=\lceil100K_0^2/\gamma\rceil^{\lceil4/\tau^2\rceil}$ boxes of side at most $\gamma/(100K_0^2)$. Among the integers from 0 to $\lfloor\zeta M\rfloor$, take the difference $D$ of the extremes of a largest box. Then $\zeta M/(2P)\le D\le\zeta M$ for large $M$, and all its phases in $\Lambda$ are small. Choose a reciprocal integer $h=1/q\le\min(\gamma/100,\zeta/(1000P))$, using the smallest such $q$. Let $\nu$ be the Bohr autocorrelation for $\Lambda\cup\{1\}$ and radius $h$. Its Fourier sum is at most $K'=q^{\lceil4/\tau^2\rceil+1}$. Independently draw $r_i=i^2 D+w_i$ with $w_i$ of probability density $\nu$ relative to uniform measure, for $1\le i\le\lfloor K_0/2\rfloor$. Frequency 1 ensures that the signed representative has $|w_i|\le2hM<D/100$. On $\Lambda$ all $r_i$ have character values within $\gamma$ of 1.

To choose the threshold without a circular dependence, start at $\tau_0=1$, then take
$\tau_{l+1}=\min(\tau_l/2,\gamma/(2(K_l+K'_l)))$, using the stated size bounds at $\tau_l$. Among the first $\lceil\gamma^{-2}\rceil$ bands $[\tau_{l+1},\tau_l)$ defined by the maximum magnitude, at least one has total actual Fourier energy of both functions at most $\gamma^2$, by Parseval. This applies equally to bands defined by estimated magnitudes. Fix this $l$, use $\tau=\tau_l$ and assume $1/M\le\tau_{l+1}$. The list of thresholds and associated bounds is fixed independently of $N$, although the selected index may depend on the sets.

For either raw function $a$ with smoothed version $A$, the high and band parts together of $a-A$ have $L^2$ norm at most $2\gamma$. On the remaining low modes the Fourier sup norm is at most $2\tau_{l+1}$. The low part of $A$ itself has $L^2$ norm at most $2\tau_{l+1}\sqrt K\le\gamma$, using $\sum\widehat\mu^2\le K$. Therefore $\|A(\cdot\pm r_i)-A\|_2\le5\gamma$ for every draw, by splitting into high, band and low.

Fix an even $m\le K_0$ and one assignment of $f$ or $g$ to each signed position $b\pm r_i$ for $1\le i\le m/2$. Average the product with $b$ independent and uniform. Telescope from each raw function to its smoothing, keeping all other factors bounded by one. The high and band error costs at most $2\gamma$ per replacement. For the low error $Z$, fix the other radii. The required estimate, also valid with signs exchanged, is

$$
|\mathbb E_{b,r} Z(b-r)B(b+r)C(b)\nu(r-i^2D)|
\le \|\widehat Z\|_\infty K'\le\gamma .
$$

Here the average is uniform, $B$ is the opposite factor, and $C$ is the product at the other radii, both bounded by one. For each Fourier mode $a$ of the weight, set $x=b-r,y=b+r$. These are independent uniform coordinates because 2 is invertible. Expand $C$ at $(x+y)/2$. Its mode $t$ pairs with modes $(a-t)/2$ of $Z$ and $-(a+t)/2$ of $B$. Sum with Cauchy–Schwarz on $\widehat C,\widehat B$ and then sum the absolute weight coefficients.

Replacing the shifted smooth functions by their values at $b$ costs another $5m\gamma$. Sum over all $\binom mj$ mutually exclusive assignments with $j$ active sites. Removing every $b$ that might wrap or use the padded position costs at most $2(K_0^2+1)\zeta+O(1/M)$ once, since the raw indicator sum is at most one. Thus, for every even $j\le m\le K_0$ under consideration,

$$
\frac{\mathbb E[\#\text{ good translations}]}{M}
\ge \mathbb E_b\left[\binom mj U(b)^j V(b)^{m-j}\right]-\epsilon .
$$

The same smoothing applies simultaneously to all these sizes. This is important because the choice of size depends on the smoothed densities.

#### Why the sum over possible sizes recovers the entropy price

Put $\lambda=u/(1-v)-\beta>0$. The mean of $U-\lambda(1-V)$ is at least $\beta(1-v)-O(1/M)\ge 3\beta/8$ for large $M$. This variable is at most one. Thus a fraction at least $\beta/8$ of the points satisfy $U-\lambda(1-V)\ge\beta/4$. There $Q=1-V\ge U\ge\beta/4$ and $U/Q\ge\lambda$.

For each such point the masses
$\binom{j+t}{j}Q^{j+1}V^t$, $t\ge0$, sum to one by the power series for $(1-V)^{-j-1}$. At least half their mass is on even $t$, by evaluating the series also at $-V$. The mean of $j+t$ is $(j+1)/Q-1\le4(2J+1)/\beta$. Markov's inequality therefore leaves at least $1/4$ of total mass on even $m=j+t\le K_0$. This includes $V=0$. Multiplying by $(U/Q)^j/Q$ gives

$$
\sum_{\substack{j\le m\le K_0\\m\text{ even}}}
\binom mj U^j V^{m-j}\ \ge\ \lambda^j/4 .
$$

Average over $b$, then take a best size. Its expected smoothed mass is at least $\beta\lambda^j/(32K_0)$. The previous error allowance leaves at least $\beta\lambda^j/(64K_0)$ in the ordinary translation count divided by $M$. A good tuple exists by averaging, proving the lemma since $M\ge N$.

### 3. Composition and price

Use the lanes, margins, majority initialization, recursive embeddings and stopping rule of the draft. Write $L=\lfloor\log n\rfloor$, $s=\lfloor\log L\rfloor+1$, $C=L^4$, $P_*=L-\lfloor L/\lfloor\sqrt{s}\rfloor\rfloor$. In each lane use only interior minority positions for $S\cup R$, of fixed density $p\le1/2$ against the full length $N$. Initially all are active. Move each corrected position from $S$ into $R$. Every subsequent visit writes precisely its prescribed sign.

Fix $0<\xi<1/10$, $0<\eta<1/2$ and take $\beta>0$ sufficiently small compared with $\eta,\xi$, for example $\beta=\eta(1-2^{-\xi/8})/2$. Choose an even integer $J\ge8$ sufficiently large depending on these fixed constants. In one batch at active density $u\ge\eta$ put

$$
a=\log\frac{1-v}{u}=\log\frac{1-p+u}{u},\quad
d=\left\lfloor\log\frac{(1-\xi)L}{Ja}\right\rfloor,
\quad j=2\left\lfloor\frac{(1-\xi)L}{2a\,2^d}\right\rfloor .
$$

Here $1\le a\le\log(1/\eta)$, $J\le j\le 2J$, and
$(1-2/J)(1-\xi)L/a\le j2^d\le(1-\xi)L/a$.
By Section 2 the density of good translations has negative log at most

$$
j\log(1/\lambda)+\log(64K_0/\beta)\le(1+\xi/4)ja .
$$

Indeed the first log is at most $a+\xi/8$ and the additive term is at most $\xi J/8$ for sufficiently large $J$ since $K_0=O_\beta(J)$.

Partition the interval of possible translations into balanced consecutive cells of lengths between $D/200$ and $D/100$ for sufficiently large $D$ (use $\lceil150N/D\rceil$ cells). One cell has at least the overall density of good translations. Its length is a fixed positive fraction of $N$ or more. Run the draft's concentration and pairing argument on the good translations in that cell for exactly $d$ pairings. Its first-drop proof only needs initial log count $L-O_{\eta,\xi,J}(s)$, $1\le d\le s$, $2^d=O(L)$ and $2^d\log(1/\rho)\le P_*$ for the starting cell density $\rho$. All hold, the last by the fixed slack $\xi$. A starting density above $1/2$ causes no problem because the potential stays nonnegative. The same extreme selection yields $r\ge s^2$ offsets at bases $b=b_1,b_2,\ldots,b_r$ in the cell, with all $b_l+\sum_{i\in I} h_i$ good translations for the binary gaps $h_i$. All these translations are distinct.

Set $X(i)=f_0+6i$, where $f_0$ is 2 or 5, and $H_i=6h_i$. Use physical apex

$$
c=X(b)+e+\tfrac12\sum H_i,\qquad
e=2\text{ for bases below }b,\quad e=-1\text{ for bases above }b.
$$

Execute Section 1 scaled by six about this apex. From its final pivot descend by $H_1/2,\ldots,H_d/2$ and use the existing tail offsets $t_l=|e|+6|b_l-b|$. Reflect the whole phase about $c$ for bases above $b$. The available band below the common peaks is $6D/10$ in physical units. It suffices since $\sum H_i/2+t_r\le 9D/100+2<6D/10$ by cell width. Binary separation and increasing jumps are unchanged. The forward crossings are exactly

$$
X\left(b_l\pm r_\ell+\sum_{i\in I}h_i\right)
\quad (1\le l\le r,\ 1\le\ell\le k,\ I\subseteq[1,d]).
$$

Different signed radii cannot collide since their distance exceeds the cell width. All setup axes are integers congruent to 1 modulo 3, hence so are their preimages, even at the half-integer midpoints in lane units. Reversed tail crossings are 0 modulo 3. All initial setup crossings lie between the extreme centers $c\pm 6r_k$. Further setup crossings lie between the extreme refined centers. The draft's margin still protects the outermost tail mirrors, since the first pairing width is at most $\lceil N/C\rceil$. Thus no turn bends an exterior point. This argument uses unlimited layers.

The $r2^d$ disjoint translates each contain exactly $j$ active requests. This count is independent of which of the $m$ positions in each translate are reusable. The cost per newly resolved minority site is

$$
\frac{r+k+1+d}{rj2^d}\ \le\
\frac{1+o(1)}{(1-2/J)(1-\xi)}\,\frac{a}{L}.
$$

Below $\eta$ use the old dyadic estimate $2(1+o(1))\log(1/u)/L$ down to $L^{-2}$, then singletons. The two price bounds form a nondecreasing function as density falls since the first multiplier is below two. A batch straddling $\eta$ is therefore covered by the same upper integral. For any $0\le p\le1/2$,

$$
\int_0^p\log\frac{1-p+u}{u}\,du
=-p\log p-(1-p)\log(1-p)\le1
$$

with the continuous convention at zero. This bound is uniform over lanes, whose lengths sum to at most $n$. Ancillary costs are unchanged. Consequently the limsup of $F(n)L/n$ is bounded by

$$
\frac{1}{(1-2/J)(1-\xi)}
+2\int_0^\eta\log(1/u)\,du .
$$

Let $J$ tend to infinity and then $\xi,\eta$ tend to zero. This proves the proposed upper bound.

### 4. Effectivity

For fixed $J,\eta,\xi$ brute force over all such radii is polynomial, with degree depending on $J$. A single (still impractical) polynomial-time search can realize the limiting argument as follows.

* At each batch keep the draft's dyadic option. Also try all even $2\le j\le m\le s$ and $1\le d\le s$. For each, try all $D\le N$, every prefix of modes sorted by decreasing estimated $\max(|\widehat f|,|\widehat g|)$ and every $q\le N$. An absolute error $1/M$ for the magnitudes suffices. For example, approximate $\pi$ by the alternating arctangent series at 1 to error $1/(100M)$ and sines and cosines of reduced angles by Taylor polynomials to the same tolerance, with rational arithmetic. Sort squared magnitudes of the resulting rational Fourier coefficients. This takes polynomial bit complexity. Every threshold prefix required above occurs, including ties handled by taking the full qualifying prefix.
* Compute $\nu$ exactly by counting ordered differences in the indicated Bohr set. Reject a candidate if its supported radii violate the prescribed intervals. The expected number of good ordinary translations is a sum over $b$ of coefficients of $z^j$ in products of independent probability polynomials. For each radius the coefficient of $z^t$ is the probability of two valid minority sites with exactly $t$ active, $t=0,1,2$. Out-of-range or nonminority sites contribute zero. Multiply by ordinary convolution. At each radius choose a supported value maximizing the remaining conditional expectation. This cannot lower the expectation. All comparisons use integers of polynomial bit length. The proof only needs the correct prefix, $q$ and $D$ to be among the trials. It never computes the enormous bounds on them.
* Try all balanced cells for the resulting tuple, using the draft's finite failure rule to **skip** unsuccessful trials. Validate the interval, separation, tail, residue and band conditions, and keep the least actual cost per resolved request across valid batches. If no batch succeeds, use a singleton. There are polynomially many trials per removal. Each fixed $J,\eta,\xi$ comparison is eventually present, including every required $q$ from the finite list of thresholds, uniformly over the input sets. This proves the stated limiting coefficient for one deterministic algorithm.

### 5. Checks and boundaries

Run `python3 -B referee.py` from this directory. It uses an independent piecewise-affine simulator with both infinite rays, checks orientations and every setup and tail crossing, and exercises a small conditional-expectation search. The 2,360 valid phases use endpoint and interior perturbations for one through eight radii, both moving sides and zero or three binary refinements. A linear spacing control hits the original apex at its final hinge. All 24 single-color conditional searches attain at least the ordinary weighted mean, yet seven return zero translations at the deliberately fixed scale. Thirty two-color counts agree with direct enumeration, including three empty cases. The finite probes target possible errors in the arguments above. They do not implement the asymptotic compiler or certify the Fourier lemma.

This does not improve the finite measured programs automatically. It changes what one should search for. An optimizer may use correct minority sites as padding, with an explicit count of new sites and checks for every write into a completed residue class. Generalizing the claim to a stack cap or to continuous motion needs separate reasoning.
