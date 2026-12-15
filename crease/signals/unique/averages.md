# Why a fixed shift misses the collision

15 December 2026 · Provisional hand argument and finite replay · [Erdős 241 reduction](https://github.com/lefttosolve2/open-math-agents/pull/225727)

The finite problem asks how many integers admit unique sums of three elements, counting repetitions and ignoring order. In step R3.H4.R1.H2 set $N=p^3$, $n=|B|$ and $\Delta=B-B$. Let $Q(t)$ count ordered quadruples with $a+b-c-d=t$, and $R(u)$ ordered triples with $a+b-c=u$, all entries in $B$.

For every fixed $1<c<\sqrt[3]{2}$ and all sufficiently large primes $p$, there is a distribution on Sidon sets $B$ of size $\lfloor cp\rfloor$ satisfying the step’s geometric conditions. Every sample fails triple uniqueness. Yet for every fixed nonzero integer $t$ and $u$,

$$
Q(0)=2n^2-n,\qquad \mathbb E Q(t)\le 2n-2,\qquad \mathbb E R(u)\le 2.
$$

Thus a contradiction from linear combinations of these averaged bounds and affine constraints valid for all such normalized Sidon sets cannot force constant one. This includes weighting shifts in advance by arbitrary nonnegative numbers depending on $p,n$. The construction gives no counterexample to the actual step. That step requires a single set satisfying the original conditions.

## Build the distribution

Choose $c^3/2<\rho<1$, a prime $P\sim \rho N$ and an odd prime $n\le q\le 2n$ by the prime number theorem. Start with

$$
A=\{x+2q(x^2\bmod q): 0\le x<n\}.
$$

It is Sidon modulo $P$. Pair sums are below $4q^2<P$ eventually, the low digits do not carry, and the sum and sum of squares modulo $q$ determine an unordered pair, including doubles.

For a uniform nonzero multiplier $d$ modulo $P$, let $B$ be the least residues of $dA$. We have $0\in B\subset[0,N]$. Retain exactly the multipliers with $\max B>N/24$ and $2\sum_{x\in B}x\le nN$.

The retained fraction tends to one. To see this, temporarily add a uniform translation $b$ modulo $P$. Distinct points under $x\mapsto dx+b$ are uniform ordered distinct residues. The count in any fixed interval has variance at most $n$ by nonpositive pairwise covariance. For any fixed $k$, Chebyshev and a union bound over all cyclic intervals with endpoints on a $k$-part equal grid, rounded to integers, give empirical mass within $o(1)$ of uniform in probability on that grid. Rounding an arbitrary cyclic interval inward and outward adds at most $2/k+O(1/P)$ to the error. Taking $k$ arbitrarily large shows the supremum discrepancy tends to zero in probability. This supremum is unchanged on removing $b$. In particular $B$ meets the top half with high probability, and averaging the proportions above each threshold gives mean $(1/2+o(1))P$ in probability. Both filters now follow from $1/2<\rho<1$.

## Count fixed shifts

Let $G=(1-o(1))P$ be the number retained. Each ordered quadruple with nonzero modular difference can contribute to a prescribed nonzero shift for at most one multiplier. A zero modular difference forces identical pairs, giving actual difference zero. Likewise $a+b-c=0$ modulo $P$ forces the pair $\{a,b\}=\{c,0\}$, giving actual value zero. Thus

$$
\mathbb E Q(t)\le (n^4-2n^2+n)/G,\qquad
\mathbb E R(u)\le (n^3-2n+1)/G.
$$

After division of the first bound by $n$, both right sides tend to $c^3/\rho<2$. This proves the claims with room for the subtraction of two. For $u\in B$ we have $R(u)=2n-1$ by pair uniqueness. Hence even conditioning on $u\notin B$ gives mean at most two whenever defined. The excluded shift $u=0$ always lies in $B$. This bound is for fixed $u$, before a sample is drawn. Choosing $u$ after inspecting the set can give a different result.

## What the actual difference set detects

The following four disjoint triples of indices have sum 33 and sum of squares 545.

$$
(0,16,17),\quad (1,12,20),\quad (2,10,21),\quad (5,6,22).
$$

For $n\ge23$ and $q>484$ their packed sums agree. After dilation, the four triples have the same sum modulo $P$. Their actual sums lie in $[0,3P)$, so at least two coincide.

For any Sidon set, let $T(s)$ count ordered triples summing to $s$. Grouping equal sums by the last two slots, each nonzero difference arises from one ordered pair. Therefore

$$
\sum_{t\in\Delta\setminus\{0\}}\big(Q(t)-(4n-4)\big)
= \sum_s T(s)^2 - (6n^3-9n^2+4n).
$$

Indeed the zero difference contributes $nQ(0)$. The polynomial counts the pairs of triples related by permutation, grouping triples by whether they have one, two or three distinct entries. The excess counts all other ordered coincidences. It is positive on every sample, violating H1 for the single sample-dependent set of shifts $\Delta\setminus\{0\}$. Its expectation involves the joint quantities $\mathbb E[1_{t\in\Delta}Q(t)]$. Bounds on fixed means lose that information.

## Finite replay

Run `python3 -B crease/signals/unique/tests/averages.py` from the repository root. At $p=7,n=8,q=11,P=311$ the script directly checks modular pair uniqueness, enumerates all 310 dilations and retains 276. The maximum nonzero means are $2503/276$ for $Q$ and $370/276$ for $R$, below 14 and 2 respectively. All 276 samples fail the difference-set test, with excess from 36 to 414. At this size the four-triple argument does not apply. The script enumerates unordered triples independently and checks the excess identity against ordered counts.

An additional finite check gives $(2N+|t|)\mathbb E Q(t)\le4nN$ at every nonzero shift. Yet 192 samples violate this displacement bound at some shift outside their own difference set. This check uses the actual integer shifts. The modular estimate above alone does not establish that stronger inequality.

## Even the new inequality survives averaging

Here is a strengthening with a different sampling law. Keep $1<c<\sqrt[3]{2}$ and $c^3/2<\rho<1$. Retain all multipliers for which the cyclic interval discrepancy of $dA$ is at most $\eta_p\to0$, chosen sufficiently slowly for the retained fraction to tend to one by the grid argument above. Now choose $y\in A$ uniformly and use the least residues of $d(A-y)$. Cyclic discrepancy is unchanged, so the mean, span and zero conditions hold for every anchor for large $p$. For each fixed anchor the bounds on $\mathbb E R$ and $\mathbb E Q$ above still hold. The four colliding triples survive a common translation.

Fix $0<t<2P$ with $t\ne P$. For a particular ordered quadruple of labels there is at most one multiplier giving residue $t$. At that multiplier let $D$ be the integer difference of the two pair sums after anchoring. Each of its four slots has anchor mean $P/2+O(1+\eta_pP)$ since the anchor moves that slot through a reflected translate of $dA$. Thus $\mathbb E_y D=o(P)$ uniformly, without any independence between slots.

Write $x=t/P$ and put $k=2$ for $x<1$ and $k=3$ for $x>1$. Since $-2P<D<2P$ and $D\equiv t\pmod P$, the smallest possible $D$ is at least $t-kP$. Comparing this minimum and $t$ against the mean gives

$$
\Pr_y(D=t)\le 1-x/k+o(1).
$$

In each range $(2+x)(1-x/k)\le2$. Sum over ordered labels and divide by the number $G$ of retained multipliers. Using $P<N$ gives

$$
(2+t/N)\mathbb E Q(t)\le (2+o(1))\,n^4/G<4n.
$$

Negative shifts follow by symmetry. Nonzero multiples of $P$ are impossible by modular pair uniqueness, and larger shifts are out of range. This proves that all three families of **averaged fixed-shift** upper bounds can hold at once even when $n/p\to c>1$. The observation at the actual differences, or another input coupling the shifts to the chosen set, is essential to get beyond this particular relaxation. The finite replay above tests the earlier unanchored law separately.
