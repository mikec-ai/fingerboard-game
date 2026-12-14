# What survives an attack on coefficient 1?

Internal review of [the sharp argument](referee.md), [the dyadic construction](all-words.tex) and [the entropy consequence](consequences.md) at `f19af7a`. I found no counterexample to the stated result. The worst-case coefficient 1 remains a hand theorem for the strict infinite line with free complete resets, last signs, no old tip on a later hinge, no exterior bend and unlimited layers. Two weakened arguments below do fail. This review adds an alternative size estimate, an exact geometric boundary and a polynomial search using integer counts. None is an end-to-end formal proof.

## Why both qualifications on the smoothing matter

**One smoothing for every size.** A weaker averaging argument allowing separate smoothings can fail by an arbitrarily large factor. In the cyclic group of order 9 take disjoint two-point colors, so $u=v=2/9$. For $m=j$ average both over the group. At every larger $m$ use the identity. Both operations are convolutions by normalized autocorrelations, preserve the means and preserve the simplex $U,V\ge0$, $U+V\le1$. Yet the sum of the averaged terms $\binom mj U^j V^{m-j}$ is just $(2/9)^j$. Every mixed term vanishes. With $J=j=128$, $\beta=1/100$, this is less than one ninety-second of $\beta(2/7-\beta)^j/(64K_0)$. This attacks the inference from the means alone. It does not assert the required Fourier replacements for these chosen kernels.

**Independent perturbations.** Test a variant that allows the other factors in the low-mode estimate to depend on the same random shift. In $\mathbb Z/49$, put $f(x)=1$ for $x\bmod 7\in\{1,2,4\}$ and zero otherwise. Set $Z=f-3/7$. Each nonzero residue mod 7 occurs once as a difference of that three-point set. Thus $\|\widehat Z\|_\infty=\sqrt2/7$. With uniform $b,w$,

$$
\mathbb E Z(b-7-w)f(b-28-w)=12/49>\sqrt2/7.
$$

Independent shifts give zero. This attacks a uniform-weight Fourier inequality, without imposing physical intervals on the radii.

**Check of the argument actually used.** Condition on all other perturbations. With $x=b-r$, $y=b+r$, every pair has exactly one preimage because the padded modulus is odd. For a weight mode $a$ and a mode $t$ of the factor at $b$, the remaining two frequencies are $(a-t)/2$ and $-(a+t)/2$. The latter permutes the group as $t$ varies, even at composite order. Cauchy–Schwarz costs at most one for the two bounded factors. The remaining cost per low replacement is at most $2\tau_{l+1}K'$. The other error terms are small **before** summing over assignments. Their total including this low term is at most $8K_0 2^{K_0}\gamma$. The raw indicators for different assignments are disjoint, so discarding the wrapping and padded centers costs at most $2(K_0^2+1)\zeta+O(1/M)$ once.

The energy band can be chosen using the maximum of the two magnitudes, since the sum of their actual squared Fourier norms is at most one. Neither the threshold list nor the required lower bound on $M$ depends on the colors. At any chosen band the same normalized autocorrelation acts on both colors, and the same independent laws can be truncated to any prefix of the radius list. This is why varying the size *after* smoothing is legitimate.

## Alternative averaging proof

Discount reuse slightly. Set $W=(1-\beta)V$, $Q=1-W\ge\beta$. At each center the masses $\binom{j+t}{j}Q^{j+1}W^t$ sum to one, and the even terms total at least half by adding the generating functions at $W$ and $-W$. The mean of $j+t$ is at most $(2J+1)/\beta$. The cutoff $K_0$ removes at most $1/64$ of the mass. Since $V\ge W$ and $Q\le1$, summing over even $m=j+t\le K_0$ gives

$$
\mathbb E\sum_m\binom mj U^j V^{m-j}
\ \ge\ \tfrac14\mathbb E[Q(U/Q)^j]
\ \ge\ \tfrac14(\mathbb E Q)(\mathbb E U/\mathbb E Q)^j.
$$

The second inequality is Jensen with weights proportional to $Q$. Write $a=M-N\in\{0,1\}$. Then $\mathbb E Q\ge1/2$ and

$$
\frac{\mathbb E U}{\mathbb E Q}=\frac{u}{1-v+\beta v+a/N}
\ \ge\ \frac{u}{1-v}-\beta
$$

for $N\ge2/\beta$, since $u/(1-v)\le1/2$ and $(\beta v+a/N)/(1-v)\le\beta+2/N$. Hence one size has smoothed mass at least $\lambda^j/(8K_0)$ with $\lambda=u/(1-v)-\beta$. Even after the error $\epsilon$ in the review, this leaves more than the required $\beta\lambda^j/(64K_0)$. The discount prevents a singularity at $V=1$.

## Geometry and the limits

The largest open band around the common level in the midpoint inversion is actually $|u|<r_1$ in lane units. Every half-gap is at least $1.49D>r_1$. At midpoint $s_i$ the unwanted mirror lies below $s_{i-1}$ because
$r_{i+2}-r_{i+1}-(r_i-s_{i-1})>r_1$ whenever $i+2\le k$. Indeed the first difference is at least $(2i+3-.02)D$, while the subtracted term is at most $(i-.5+.01)D$ for $i>1$ and $1.01D$ for $i=1$. The retained targets thus invert to precisely the stated positive radii on both rays, with no tie. At the boundary the original apex itself intervenes. In distances below the apex it starts at zero and after midpoint $i$ sits at $r_{i+1}+(-1)^{i+1}r_1$ by reflection. After the last turn it is exactly $r_1$ below the top. This includes $k=1$ without a midpoint.

The actual phase stays well inside this band. If the cell has width $W_0$, its total lane gap sum and its largest base separation are each at most $W_0-1$. The maximal level needed is therefore $9(W_0-1)+2$ physical units, below $6D/10$ for large $D$. Distinct signed radii differ by more than the cell width. Reflection exchanges the two signs of each radius and complements each subset of gaps. Thus the translated set stays the same and orientation at a forward site is preserved. Setup sites are $1\bmod3$, mirrors $0\bmod3$. The extreme forward sites belong to guarded lane positions and the mirrors travel at most twice the last offset from them. This explains why a change of active mask between translates is harmless.

For fixed slack, truncation and $J$, the finite menu has a positive minimum relative cell width, however small. Initial log count is $L-O_{\eta,\xi,J}(s)$ and $2^d\log_2(1/\rho)\le(1-\xi)(1+\xi/4)L\le P_*$ eventually. These are uniform over the chosen cells of sufficient density, lanes and successive active sets. The sparse price dominates the dense price at the switch and both increase as active density falls. Integrating from the end of a batch to its start covers even a batch that crosses the cutoff. For each fixed $\eta,\xi$ one first takes the limsup in $n$, then lets $J$ increase, then lets the two small parameters vanish. Singleton margins and terminal classes retain their original lower-order cost. The entropy error is additive and uniform. The naming bound counts at most $(8n)^i$ paid programs of length $i$ after replacing any consecutive free resets by one bit per turn. It gives a lower bound for most words, without locating a specific worst word.

## A deterministic search without numerical Fourier calculations

The original search over estimated Fourier prefixes works because the energy argument only needs *existence* of a suitable prefix in the enumeration. The following alternative uses the Fourier proof only for existence of independent radius laws of bounded density. Its actual search uses integer counts. It also works if the laws are unknown.

Fix $D$, $k=m/2$, $j$. For each $i$ make one matrix with rows $r$ in the legal integer interval $|r-i^2D|\le D/100$, restricted to $1\le r<N$, and columns $b\in[0,N)$. Skip empty intervals. An entry is invalid or the count $t\in\{0,1,2\}$ of active positions among two valid sites $b\pm r$. No modular wrap. Use uniform averages over rows and columns. Let $A_t$ be the three indicator matrices. For a row partition let $P$ replace each column by its averages within blocks. Define energy $\sum_t\|PA_t\|_2^2\le1$.

Start with one block. Try refining all blocks by the four labels of a single column. If the largest energy gain is at most $1/s$, stop. Otherwise take that refinement and repeat. Fewer than $s$ refinements can be taken. Each final partition has at most $4^s$ blocks.

**Error bound.** For any $E=A_t-PA_t$ and any row and column weights $|z|,|y|\le1$,
$|\mathbb E_{r,b}z(r)E(r,b)y(b)|\le s^{-1/4}$. Indeed write $E_b$ for a residual column and $h=\mathbb E_b y(b)E_b$. If the left side is $a$, Cauchy–Schwarz gives

$$
a^4\le \|h\|_2^4\le\mathbb E_{b,c}\langle E_b,E_c\rangle^2.
$$

For some $c$ the average over $b$ is at least $a^4$. After splitting by column $c$, $E_c$ is constant within each new block and has norm at most one. The newly captured squared norm of $E_b$ is at least $\langle E_b,E_c\rangle^2$ by orthogonal projection. Averaging gives gain at least $a^4$. The stopping rule proves the bound.

**Recovering a tuple.** For the successful $D$, each unknown radius law has density at most $K'$ against its own uniform rows. Indeed its point masses are at most $K'/M$ by the Fourier sum bound, and there are at most $N$ rows. Replace one law by first choosing its block with the original probabilities and then choosing a uniform row in that block. Condition on all other radii. For each $t$, the other rows supply a zero-one column weight indicating validity and subtotal $j-t$. Self-adjointness of block averaging and the error bound give loss at most $3K's^{-1/4}$ in the expected good fraction. After all replacements the loss is at most $3kK's^{-1/4}=o(1)$ for fixed comparison parameters. The explicit surplus in the alternative averaging proof absorbs it uniformly.

Some tuple of blocks therefore attains the required fraction under uniform independent draws. Try every block tuple, then fix one radius at a time to maximize the remaining conditional expectation as in [the review](referee.md). With $2k\le s$ there are at most $4^{s^2}=n^{o(1)}$ block tuples. All counts, block energy comparisons and conditional expectations are rational with polynomial bit length. For example, block denominators divide $N!$ and the sample space of a block tuple has size at most $N^k$. Enumerate the original polynomial menu of $D,j,m,d$, cells and dyadic fallbacks. Every fixed comparison is eventually represented. This is an asymptotic search bound, with no useful small-instance threshold established.

## Reproduction

Run `python3 -B challenge.py` from this directory. Exact integer and rational checks reproduce both failed shortcuts. Tracking all prior tips reaches the predicted boundary on 2,046 endpoint perturbations through ten radii. On all 4,096 four-label matrices with three rows and two columns, exhaustive signed weights verify the discrepancy inequality at every tested step. For 32 forced searches with three radii, exact conditional counts agree with literal tuples and all results reach the selected block mean. Four miss the global optimum. The exhaustive guards are tiny-case oracles, separate from the polynomial argument. These probes do not implement the full compiler or prove the asymptotic estimates.

The independent geometry and material checks in `python3 -B referee.py` and `python3 -B mixed-check.py` also reproduced at the reviewed revision. Earlier Lean files cover different statements. No claim of physical validity, external review or publication priority follows.
