# How much can the single-scale test improve?

An internal hand proof, 14 December 2026. See the [referee report](README.md), [exact controls](check.py) and [reflection manuscript](../../midpoint/Patterns.tex). Two obstructions concern the dependence on the number of pairs. Neither is a lower bound for the full multiscale Ramsey problem.

## Result

In dimension one write $M_b$ for the maximum additive energy in an interval of $b$ integers, divided by $D_b=(2b^3+b)/3$. For arbitrarily large numbers $k$ of opposite pairs there exist integer sets $A\subset[0,n)$ of density tending to $1/2$ with

$$
M_n\ge (1-O(1/k))M_m
$$

and **no** exactly reflected approximate progression of $2k$ terms at **any** radius in $[n/32,n/16]$, at **any** center. The normalized shape, tolerance and integer ratio $n/m$ are compatible with the single-scale test of the manuscript. In particular a sufficient test of the form $M_n>(1-\eta)M_m$ cannot take $\eta=\omega(1/k)$ along this family. The manuscript's $1/k$ dependence is of the correct order for this step. Wider scale ranges or additional hypotheses may evade the obstruction.

## Residue masks

Let $q$ tend to infinity over primes congruent to 3 modulo 4. Infinitely many exist, since four times the product of any finite list of such primes minus one must have a prime factor of this type outside the list. In the field modulo $q$, put $C$ equal to the nonzero squares and $K=|C|=(q-1)/2$. The element $-1$ is a nonsquare by Fermat's little theorem, so $C+C$ misses zero.

Every nonzero difference occurs $(q-3)/4$ times. Indeed the count is invariant under scaling by a nonzero square and under negation, which exhaust the two classes of differences. Divide $K(K-1)$ by $q-1$. The cyclic energy of any translate is therefore

$$
V=K^2+(q-1)((q-3)/4)^2=(q-1)(q^2-2q+5)/16.
$$

This is the classical [Paley difference set](https://www.combinatorics.org/ojs/index.php/eljc/article/download/v20i1p38/pdf/#page=11). We use it to assign different missing sums to different pairs.

Here is an integer lift used twice below. Take two masks periodic modulo $q$ on $[0,qH)$, each a translate of $C$ in residue coordinates. Let $u_a,v_a$ count ordered pairs of their canonical residues summing to $a,a+q$ respectively, for $0\le a<q$. With $T(l)$ the sum histogram of two copies of $[0,H)$, the pair count at $ql+a$ is

$$
u_a T(l)+v_a T(l-1).
$$

The squared norm of this histogram is
$$
D_H\sum_a (u_a+v_a)^2 -2H\sum_a u_av_a,
$$
because $\sum_l(T(l)-T(l-1))^2=2H$. In particular, each individual mask has integer energy at most $D_H V$. This calculation accounts for carries at the digit boundary.

## First obstruction, at one coarse center

Let $f_1,\ldots,f_q$ be nonnegative rows of squared norm at most $\Lambda>0$, and $F$ their mean. If every column misses at least one row, Cauchy–Schwarz on at most $q-1$ nonzero entries gives

$$
\|F\|^2\le (1-1/q)\Lambda.
$$

This threshold for nonempty common support is asymptotically sharp even for actual pair histograms. Pair a mask $C$ with $i+C$ for each residue $i$. The corresponding row vanishes on every sum congruent to $i$. Put $H=q$ and let $\Lambda$ be the largest integer energy of these masks. The mixed count inequality bounds each row's squared norm by $\Lambda$. Averaging the cyclic histograms yields the constant $K^2/q$. The integer lift formula applied to the **averages** of $u_a,v_a$, using $4uv\le (u+v)^2$, gives

$$
\|F\|^2\ge (D_H-H/2)K^4/q,
\qquad
\frac1q\le 1-\frac{\|F\|^2}{\Lambda}
\le \frac{(q+1)^2}{q(q^2-2q+5)}+\frac{3}{4H^2+2}.
$$

Thus the loss is $(1+o(1))/q$. The masks can occur in a single integer set by putting each pair in windows at opposite offsets from a fixed coarse center, with gaps of at least the window width between consecutive windows. No window of that width then sees two masks. This first argument alone would leave other coarse centers uncontrolled.

## Second obstruction, at every center

Use the following integer widths and scale.

$$
k=64q,\quad W=4q,\quad m=q^2,\quad R=64qm,\quad
\lambda=(k-1/2)R,\quad n=16\lambda,\quad \varepsilon=256m/n.
$$

Use the normalized progression with radii $(j+1/2)/(k-1/2)$ for $j=0,\ldots,k-1$. The separation is $R/\lambda$. At radius $\lambda'\in[\lambda/2,\lambda]$ the pairs have ideal radii $(j+1/2)r$ with $r=R\lambda'/\lambda\in[R/2,R]$. The allowed error $\varepsilon\lambda'\le16m$ is less than one quarter of $R$. The manuscript's second lower bound on $L$ is exactly $n/m$. This eventually dominates the first, since $n/m$ is quadratic in $q$ and the first bound is linear. We do not assume or require the much larger multiscale lower bound on $N$.

Group consecutive cells of length $R$ into blocks of $W$ cells, so each block has length $B=WR$. Use a binary sequence of period seven on the **blocks**. Its set of ones is $S=\{0,1,3\}$ modulo seven, which has no reflection axis. Indeed, if $s-S=S$, summing gives $3s=8\pmod 7$, forcing $s=5$, but $5\notin S$.

For every integer cell index $a$ define its active part and its residue shift by
$$
I_a=[aR+32m,(a+1)R-32m),\qquad
h(a)=\begin{cases}a & \lfloor a/W\rfloor\bmod 7\in S,\\
0 & \text{otherwise}.\end{cases}
$$
Take in $I_a$ precisely the integers with residues in $h(a)+C$ modulo $q$, then restrict to $[0,n)$. The density is $p(1-1/q)$ with $p=K/q$, by divisibility of the interval lengths and because $R$ divides $n$.

**Why every center fails throughout the radius interval.** Suppose an exactly symmetric copy has center $\mu$, with $2\mu$ integral. The ideal and actual points at each position lie in the same length-$R$ cell, by the $32m$ margins. If a pair has its ideal left coordinate $x$ in a cell $a$ of a one-block, and its ideal right coordinate $2\mu-x$ in a zero-block, then its actual sum cannot have residue $a$ modulo $q$, since $C+C$ misses zero.

Write $2\mu/B=T+u$, $T$ integral and $0\le u<1$. For a left coordinate $x=(i+v)B$, $0\le v<1$, the right block has index $T-i$ when $v\le u$, and $T-1-i$ otherwise. Fix the longer of these two ranges of $v$. Throughout that range the right index is $s-i$ for a fixed $s\in\{T,T-1\}$. Choose a residue class of $i$ modulo seven in $S$ with $s-i\notin S$, possible by the absence of reflection symmetry.

Inside $[\mu-8B,\mu)$ there is a complete block of this class, since the interval contains at least seven consecutive complete blocks. In that block the chosen fractional range has length at least $B/2=2qR$ in the original coordinates. Even allowing for open endpoints it contains $q$ consecutive whole cells of width $R$.

The ideal left points $x_j=\mu-(j+1/2)r$ meet every such cell. Indeed, the infinite arithmetic progression meets every half-open interval of length $R\ge r$. Points in $[\mu-8B,\mu)$ have $0\le j<k$ because $kr\ge kR/2=8B$. These $q$ consecutive cells forbid all residues for the common sum, including $2\mu\bmod q$. This contradiction holds for every allowed $r$.

**Why the energies are close.** Every interval of width $m$ meets at most one active interval. After translating to the origin its set is contained in a periodic residue mask as above. Hence
$$
M_m\le\frac{D_q V}{D_{q^2}}
\le \left(1+\frac{1}{2q^2}\right)\frac{V}{q^3}
= p^4\left(1+\frac{1}{2q^2}\right)
  \left(1+\frac{(q+1)^2}{(q-1)^3}\right)
$$
where the final equality refers to the last upper bound.

Write $I=[0,n)\cap\mathbb Z$ and $w(x)$ for the number of triples in $I^3$ with $x+y=u+v$. Then $\sum_I w=D_n$, $w\le n^2$ and $|w(x+1)-w(x)|\le n$ by the triangular sum counts. On each active block of $q$ consecutive integers the count in $A$ is $pq$, so replacing its indicator by $p$ costs at most $q^2 n$ in the weighted sum. The gaps omit $n/q$ integers. Consequently
$$
\sum_{x\in A} w(x)\ge pD_n-qn^2-pn^3/q.
$$
The mixed energy bound applied to $(A,I,I,I)$ gives $\sum_A w\le E(A)^{1/4}D_n^{3/4}$. As $D_n\ge 2n^3/3$, this proves
$$
M_n^{1/4}\ge p-\tfrac32(q/n+p/q).
$$
Combining the inequalities yields $M_n/M_m\ge 1-7/q+O(1/q^2)$, as claimed.

## What the example leaves open

The intervals contain many smaller exact progressions. The example says nothing against a better dependence on the length obtained by tracking several scales, choosing the radius over a wider range or using other properties of the set. The single-center example addresses the leading constant in the support-only inequality. The all-center example addresses the order in the number of pairs, without optimizing constants.
