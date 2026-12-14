# Values of d(k,eps): notes, statements, proofs

Status tags: **PROVED** (written proof below), **CERTIFIED** (machine certificate, exact
rational check by an independent verifier; regenerate with `run.sh`), **CONJECTURED**.
"Draft" = `signals/avoidance/Salem.tex` (Theorem 1: r_k(eps,N) ≍ N^{d(k,eps)} for open and closed
windows; estimate Q_n <= C B^{nd} of its §3.2). Results that use the draft say so. No novelty claimed.
Work was cut short by the coordinator; unfinished runs are listed in §9.

Notation: 0<eps<1/2, theta = 1/2-eps, rho = (1-2eps)/(1+2eps) = theta/(1-theta).
Open hit: b_0<=...<=b_{k-1} with |b_i-a-i*D| < eps*D for some a, D>0. Closed hit: with <=.
"Avoider" = set with no open hit (the class defining d(k,eps)); closed-avoiders are a subset.

## 1. Basic lemmas

**Lemma C (criterion). PROVED; checked against LP brute force (`criterion_check.py`).**
b is an open hit iff max_{i<j} d_ij/(j-i+2eps) < min_{i<j} d_ij/(j-i-2eps), d_ij=b_j-b_i
(closed: <=). Proof: for fixed D the admissible a form the intersection of the intervals
(b_i-iD-eps D, b_i-iD+eps D); intervals on a line intersect iff they do pairwise, i.e. iff
|d_ij-(j-i)D| < 2 eps D for all i<j; then eliminate D. For k=3 this is |b_0-2b_1+b_2| < 2eps(b_2-b_0),
equivalently: both gap ratios lie in (rho,1/rho). So a k=3 avoider is a set in which every triple
x<y<z has y-x <= rho(z-y) or z-y <= rho(y-x).
Consequence used by the provers: a k-tuple is NOT an open hit iff some "option" (A,B), A != B index
pairs, satisfies d_A(span_B-2eps) >= d_B(span_A+2eps).

**Lemma U (cuts give upper bounds). PROVED.** Suppose every compact avoider E with hull [0,1] can be
partitioned into pieces E∩[l_i,r_i] (l_i,r_i in E, hulls disjoint, each of length <= lambda<1) with
sum (r_i-l_i)^s <= 1. Each piece, rescaled, is again an avoider, so iterating gives covers of E by
intervals of length <= lambda^j with s-cost <= 1; hence H^s(E) <= 1 and d(k,eps) <= s.

**Lemma L (interval IFS give lower bounds). PROVED.** Let I_1<...<I_m be disjoint closed intervals in
[0,1] such that no k points taken from at least two different intervals form an open hit. Then the
self-similar set E = U f_i(E) (f_i increasing affine onto I_i) is an avoider (look at the smallest
cylinder containing a k-tuple) and dim E = s with sum |I_i|^s = 1. `lbk.py` checks the sufficient
condition "one option holds on the whole ordered box" exactly.

**Lemma G (largest gap). PROVED.** A compact avoider with hull of length l has a gap >= 2eps*l/(k-1):
otherwise each open interval of radius eps*D around l_0+iD, D=l/(k-1), contains a point of E, an open hit.

## 2. k=3: exact value on [1/20, 1/2)

s_2(eps) := log 2 / log((3-2eps)/(1-2eps)).

**Theorem A. PROVED.** d(3,eps) >= s_2(eps) for all 0<eps<1/2, and d(3,eps) = s_2(eps) for
eps > (sqrt5-2)/2 = 0.11803...
Proof. Lower bound: Lemma L with the pieces [0,1/q],[1-1/q,1], q=(3-2eps)/(1-2eps) (Theorem K, k=3).
Upper bound: E avoider, hull [0,1]. The triple (0,y,1) forces E ⊂ [0,theta] ∪ [1-theta,1]. Let
x = max(E∩[0,1/2]), 1-z = min(E∩[1/2,1]), G = 1-x-z >= 1-2theta. The triple (0,x,1-z) gives
x <= rho*G or G <= rho*x. The second needs 1-2theta <= rho*theta, i.e. theta^2-3theta+1 <= 0,
i.e. theta >= (3-sqrt5)/2. Below that, x <= rho*G and likewise z <= rho*G, so x+z <= 2rho/(1+2rho) = 2/q
and x^s+z^s <= 2 q^{-s} = 1 at s = s_2. Lemma U.
(The draft's Corollary needed G >= max(x,z), i.e. eps >= 1/6; nothing happens at 1/6.)

**Theorem B. CERTIFIED (9 certificates, `certs/k3_case2_*.json`, verifier `verify3.py`).**
d(3,eps) = s_2(eps) for all eps in [1/20, 3/25]; with Theorem A: for all eps in [1/20, 1/2).
Structure of the proof. Fix [e_lo,e_hi], rho_b = rho(e_lo). For eps in the interval an avoider is a
rho_b-avoider. Case 1: x <= rho G and z <= rho G: cost <= 1 at s_2(eps) as above (exact). Case 2:
otherwise, by the triple (0,x,1-z) or its mirror, G <= rho x <= rho_b x (or the mirror image, which is
the same statement for 1-E). Certificate: every rho_b-avoider with G <= rho_b x has a cut of its
midpoint-gap tree with sum len^s <= 1 for s = s_2(e_hi) rounded down (<= s_2(eps)); pieces have length
<= 1, so the cost at s_2(eps) is also <= 1. Lemma U.
The certificate is a case tree: S (split a piece at the gap containing its midpoint; children have
length <= theta_b * parent), T (a triple of tree endpoints satisfies one of the two avoider
inequalities), H (hyperplane h<=0 / h>=0), L (leaf: tangent lines alpha+beta*l >= l^s and LP
multipliers proving the bound by weak duality, all in exact rationals; the only non-rational step is
a 60-digit evaluation of (1-s)(s/beta)^{s/(1-s)} with margin 1e-40). Tree sizes: 3 to 193 leaves.

Consequences: d(3,.) is real-analytic and strictly decreasing on [1/20,1/2); e.g. d(3,1/10) =
log2/log(7/2) = 0.55329, d(3,1/20) = log2/log(29/9) = 0.59240. At eps*=(sqrt5-2)/2 a new avoider
skeleton {0,theta,1-theta,1} (gaps 1:rho:1) appears, but it costs strictly less than 1.

**Below 1/20.** s_2(eps) <= d(3,eps) (PROVED). Upper: d(3,eps) <= d(3,0.048) <= 0.594949 for all
eps >= 0.048 (CERTIFIED, `k3_full_48-1000_margin0.001.json`, s_2(0.048)+0.001). Runs for the
intervals [0.046,0.05] and for eps = 0.045 ... 0.01 with larger margins did not finish before the
stop (search heuristics, not evidence of a transition). CONJECTURED: equality continues well below
1/20. Evidence: optimizer `lbopt.py` found no interval IFS beating s_2 at eps = 1/20, 1/25, 3/100,
1/50, 1/100, 1/200 (4-piece "1:rho:1" skeletons give 0.48-0.57 < s_2); at rho=1 all AP-free skeletons
in [0,13) with >= 5 pieces and the extremal ones up to n=18 tie exactly at log2/log3. Equality must
fail for very small eps since d -> 1; uniform digit sets from exact AP-free sets need eps <~ 1e-3.
The first transition was NOT located.

## 3. General k: two-piece lower bound; k=4

**Theorem K. PROVED (and exact machine check for k=3..7).** For k >= 3, 0<eps<1/2 and J in {2..k-1} the
pieces [0,x], [1-z,1], x=(J-1-2eps)/(k-2eps), z=(k-J-2eps)/(k-2eps), gap G=(1+2eps)/(k-2eps), are
admissible; so d(k,eps) >= s with x^s+z^s=1. Best J is balanced:
 k=2j+1: d(k,eps) >= log 2 / log((k-2eps)/(j-2eps));
 k=2j:   d(k,eps) >= s, ((j-2eps)/(k-2eps))^s + ((j-1-2eps)/(k-2eps))^s = 1.
Proof. A k-tuple with i points left and k-i right. If i >= J (so i >= 2): the option A=(gap between
the clusters), B=(first..last left point) needs G(i-1-2eps) >= x(1+2eps), true since i-1 >= J-1.
If i < J: the mirror option needs G(k-i-1-2eps) >= z(1+2eps), true since k-i-1 >= k-J.
For odd k this equals the FSY2017 formula with k replaced by k+1 (strictly better); for k=4 it is
0.3480, 0.4034, 0.4884, 0.5614, 0.6293 at eps = 9/20, 2/5, 3/10, 1/5, 1/10 (FSY2017: 0.2277, 0.2891,
0.3869, 0.4727, 0.5533).

**k=4 near 1/2. CERTIFIED at two points** (`certs/k4_full_*.json`, `verifyk.py`, largest-gap tree,
Lemma G): 0.403408 <= d(4,2/5) <= 0.403509 and 0.347989 <= d(4,9/20) <= 0.348090.
**CONJECTURED:** d(4,eps) = s_4(eps) (the k=2j formula, pieces (2-2eps)/(4-2eps), (1-2eps)/(4-2eps)) on
some interval [eps_4,1/2). An exact interval statement as in Theorem B is not available by this method:
for k=4 there is no dichotomy separating the extremal case from the rest.
**CERTIFIED: the formula fails at eps=3/10**: three clusters [0,2/17], centre of length 13/153, [15/17,1]
(shrunk by 1e-6) are admissible, d(4,3/10) >= 0.489821 > s_4(3/10) = 0.488360
(`certs/k4_lower_3-10_threecluster.json`). So eps_4 is in (0.3,0.4). No upper bound at 3/10 was obtained
(runs at s=0.490, 0.495 cut short). k=5 upper-bound runs at 9/20 cut short: nothing known beyond Theorem K.

## 4. Small eps / FShY Question 4.1

delta_k(n) := log(n/r_k(n))/log n.

**Prop 3.1. PROVED.** If m >= 2, c >= 3 are integers with c(k-1-2eps-4eps(m-1)) >= 2(k-1-2eps)+4eps,
then d(k,eps) >= log r_k(m)/log(c(m-1)+1). E.g. m-1 = floor((k-1-2eps)/(8eps)), c=5 (eps <= (k-1)/10).
Proof. Digits c*A, A ⊂ {0..m-1} k-AP-free, base M=c(m-1)+1 (Lemma L). An open hit y_i in [c a_i, c a_i+1]
with labels not all equal has D < M/(k-1-2eps) and |c(a_i-2a_{i+1}+a_{i+2})| < 4eps D + 2 <= c, so the
labels form a non-constant AP in A. (FShY 1.1(a) has 12*floor(1/(12eps)); here m ~ (k-1)/(8eps).)

**Prop 3.2. PROVED.** With m = floor(1/(2eps))+1 and any L >= 1: d(k,eps) <= log(m r_k(L))/log(mL),
i.e. 1-d >= delta_k(L) log L / log(mL). L=m gives 1-d >= delta_k(m)/2 (FShY 1.1(b) shape, m ~ 1/(2eps)
instead of 1/eps); L=k gives the FSY2017 shape.
Proof. mL cells; for each residue j mod m the occupied cells qm+j have q-set k-AP-free, since an AP of
difference t >= 1 gives points within 1/2 < eps*t*m of an AP of gap t*m. Iterate in each cell.

**Prop 3.3 (the 1/2 is the limit of one-scale counting). PROVED.** Let F(N) = max |S|, S ⊂ {0..N-1} with
no k-AP of common difference >= m (the only property of occupied cells used above). Then
m r_k(floor(N/2m)) <= F(N) <= m r_k(ceil(N/m)): take S = {2m a + j : a in A, 0 <= j < m}.

**What this says about Question 4.1.** Literally (d ~ log r_k(n)/log n, n=floor(1/eps)) it is true and
empty: both sides tend to 1. For the deficit: delta_k(m)/2 <= 1-d(k,eps) <=
(log(m'/r_k(m'))+log 5)/log(5m'-4), m=floor(1/(2eps))+1, m'=floor((k-1-2eps)/(8eps))+1. If delta_k is
regular (delta_k(Cn)/delta_k(n) -> 1 for fixed C; not known) this is
1/2 - o(1) <= (1-d(k,eps))/delta_k(1/eps) <= 1 + o(1). The factor 2 is NOT closed; by Prop 3.3 it cannot
be closed by counting occupied cells at one scale. A multi-scale argument was attempted and failed (§9).

## 5. Structure

**Monotone.** eps -> d(k,eps) is nonincreasing. PROVED (trivial).
**Theorem C (continuity). PROVED assuming the draft.** d(k,.) is continuous on (0,1/2).
Right: a digit set safe for closed eps-hits is safe for eps+eta for some eta>0 (finitely many compact
boxes, the closed-hit relation is closed in (y,eps)); safe digit ratios approach d(k,eps) (draft).
Left: for fixed n, Q_n^{open}(eps-eta) <= Q_n^{open}(eps) for small eta (limit of separated
(eps-eta)-avoiders of fixed size is an eps-avoider); then d(eps-eta) <= log(2Q_n(eps))/(n log B)
<= d(eps) + log(2C)/(n log B) by the draft's Q_n <= C B^{nd}.
**Theorem D (computability). PROVED assuming the draft.** For rational eps, d(k,eps) is a computable
real. Lower approximations: enumerate (M, D ⊂ [M]) and decide by exact LPs whether some box with two
distinct labels contains a closed hit; sup of log|D|/log M is d. Upper approximations: for rational
eta and N, d(k,eps) <= log(L r_k^{closed}(eps-eta,N))/log(LN), L=ceil(1/eta) (same residue argument as
Prop 3.2; rounding error 1/2 < eta*D*L); the infimum is d(k,eps-) = d(k,eps). No explicit rate.
**Prop P (submultiplicativity). PROVED.** P(K) = max size of an avoider with gaps >= 1 and diameter <= K
satisfies P(K1 K2) <= P(K1)P(K2) (greedy left-to-right clustering), so d <= log P(K)/log K for every
K>1. Dually the best number of unit pieces in [0,K] of an admissible IFS is supermultiplicative.

## 6. Data
`data/r3_*.txt`, `data/r4_*.txt`: exact r_k(eps,N) (closed criterion) with witnesses; files marked
PARTIAL were cut short (each printed line is still exact). For eps = 2/5, 3/10, 1/5, 1/6, 1/8 the exact
r_3 equals the integer two-cluster recursion for every N computed (up to 250, 200, 96, 85, 110); for
eps = 1/50 it does not (small-N effects, first difference at N=20). r_4 witnesses show the predicted
shapes (e.g. eps=3/10, N=86: three equally spaced triples). The data are consistent with, but far too
small to test, the exponents.

## 9. What failed / was not done
- First transition point for k=3 not found; no rigorous statement in (0, 0.048) beyond
  s_2 <= d <= 0.594949 and monotonicity. Case-2 runs for [0.046,0.05], [0.048,0.05] and full runs at
  0.045, 0.042, 0.04, 0.035, 0.03, 0.02, 0.01 were terminated unfinished or hit the point limit.
- k=4: no exact interval; no upper bound at eps <= 7/20 (runs at 7/20, 3/10, 1/4, 1/5 cut short or
  failed at the point limit). k >= 5: only Theorem K.
- Q4.1 factor 2: a three-level counting heuristic that seemed to give 2/3 was wrong (period-2
  structures satisfy every two-level constraint); no improvement proved.
- General-k prover on k=3 with the largest-gap tree is much weaker than the midpoint tree (did not
  finish at eps=1/10).
- The memory rule "sync to Superbee after each milestone" was not followed: the task forbade posting,
  and the Superbee connector was down.
