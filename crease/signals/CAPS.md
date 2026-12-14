# Folding with a cap on simultaneous bends

**Extension.** [A progression count and binary refinements](consequences.md) give the sharp leading term for all growing K below logarithmic order. [Independent stack-limited controls](FRONTIER.md) cover the same 44 inputs and caps.

14 December 2026 · Mathematical result for internal review and reproducible signed witnesses. [Cardinal et al., p. 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=4) suggest restricting the number of layers bent simultaneously. Here the stricter whole-side model of [the draft](all-words.tex) also excludes contact with old tips, outside bends and partial resets. A paid turn bends every straight crossing at one integer axis. Complete reopening between phases costs zero. The last sign at each of the n sites survives.

Let H(K,n) be the maximum over targets of the minimum number of paid turns with at most K straight crossings **at the hinge** per turn. Write lg for log base 2. The following are written proofs. No formal verification of these bounds is claimed.

* Uniformly for integers K ≥ 1, H(K,n) = Θ(n/K + n/lg n).
* For every fixed K ≥ 2, H(K,n) ~ n/⌊K/2⌋. For powers of two K ≥ 2 with K = o(lg n), H(K,n) ~ 2n/K. For K = 1, 2, 3 the worst case is exactly n.
* Even the first result has no implication that a stack anywhere else is thin. At K = 32 one tested program reached 1,186 layers. A separate bound below addresses global stack height.

## Lower bounds

The first turn of each phase bends one site. Afterwards both unbounded material rays go to the same infinity. Each new fold sends both ends to its stationary side. With earlier tips forbidden on the axis, the crossings alternate in orientation and have even cardinality. Thus cap 2m+1 is equivalent to 2m for m ≥ 1. For the all-M target every turn writes at most m correct signs, even allowing overwrites. This proves the lower bound ⌈n/m⌉. For K = 1 only first turns are possible. Singletons suffice for every K.

Independently, given a prefix and the choice to reopen, there are at most n possible next axes because some marked site must bend. There are two sides and two signs. At most the sum of (8n)^j for 0 ≤ j ≤ t words have programs with ≤t turns. Covering all 2^n words requires t ≥ (1−o(1))n/lg n. Taking the larger bound yields the claimed uniform lower order.

## Uniform construction

This proof uses the separated phase and localized extraction arguments of [Sections 1–5](all-words.tex). The modification is to skip the expensive majority initialization, then write each sign's requests separately. The implementation is policy `proof` in [capfold.py](capfold.py).

For K ≥ 4 and sufficiently large n take b = ⌊lg min(K,n)⌋, L = ⌊lg n⌋, s = ⌊lg L⌋+1, C = L⁴, P = L−⌊L/⌊√s⌋⌋. At each node finish the lanes 2 and 5 modulo 6. For a lane of length N, handle the first and last 2⌈N/C⌉+1 sites singly. In turn for each sign let δ be the number of its uncompleted interior requests divided by N. While δ ≥ L⁻², use

    a = max(1, lg(1/δ))
    d = min(b−1, ⌊lg(P/a)⌋).

**Why extraction still works.** The draft considers minority densities. Here δ may exceed 1/2 and the depth may be smaller. Its mass argument needs d ≥ 1, d ≤ s, 2^d ≤ L and 2^d lg(1/δ) ≤ P, all uniform here for large n. In detail, for current negative log density A and i pairings, the nonnegative potential 2^(d−i) A starts ≤ P. Until a first drop below L/(2√s) bits of log count, the current interval dominates every polynomial in L. A pairing sends A to at most 2A+O(1/s), losing ≤ A+O(s) bits of log count. A concentration drops A by Ω(s) and loses O(lg s) bits. Total potential increases are O(2^d/s), so there are O(L/s) concentrations. The pre-pairing A values sum to at most P+O(L/s). From L−O(s) initial bits of log count this leaves at least L−P−O(s²+L lg(s)/s), contradicting a first drop. The extreme-point selection therefore still supplies r ≥ s² offsets.

**Geometry.** The packet uses d+1 setup turns with loads 1,2,…,2^d doubling each time. Each of its r increasing-jump tails has exactly 2^(d+1) crossings, at most K. These consist of one forward and one reversed site at each of 2^d centers. The chosen forward sites are distinct requests. Setup and reversed writes land in the deferred classes 1 and 0 modulo 3. The same margins and reflected alternatives as in Section 5 apply. Recompute δ after each batch, then finish any residual singly. Finite search failures use the same fallback. Recurse on positions 3i and 3i−2 separately. A reflection at a lattice point preserves its complement, so scaling changes neither the number of crossings nor the completed signs.

**Cost.** Per resolved request the packet costs at most

    (1+(s+1)/s²) 2^(−d) ≤ (1+o(1)) (2/2^b + 2a/P).

As density falls this upper price can only increase. Integrate across each batch's density decrease, separately for the two signs. The initial densities sum to at most one. Since a decreases with δ, the sum of its two integrals from zero to the initial densities is largest at a half each, giving 1+1/ln 2. Stop recursion at the least level j with (2/3)^j ≤ L⁻². Rounding contributes O(2^j) = L^O(1) sites. The terminal sites, margins and residuals together cost O(n/L² + L^O(1)). All lane lengths sum to at most n. Hence

    H(K,n) ≤ (1+o(1)) n (2/2^b + (2+2/ln 2)/L) + o(n/L).

This proves the uniform order and sharp power-of-two result. It leaves room for improvement when K is comparable to lg n. One extra charge per inter-phase reset is negligible here for K ≥ 4 because a batch has ≥ s² paid turns and all singleton costs are o(n/L).

## Fixed caps, including odd numbers of forward writes

Here is a second argument independent of the density extraction lemma. It adapts the midpoint geometry of [the separate review](referee.md) with a **negative first radius** when m = ⌊K/2⌋ is odd. This removes the rounding loss at every fixed m ≥ 2. [cap-ap.py](cap-ap.py) emits and checks one such phase. This is an asymptotic existence argument with very large possible thresholds.

Fix r ≥ 1 tails. In a lane take a long arithmetic progression of requests of one sign with physical step B = 6q, q ≥ 1. Write F(j) = j(j+1)/2, D = 12B(F(r)+1), k = ⌈m/2⌉. Use k radii R in increasing order

* for even m, D, 4D, …, k²D
* for odd m, −B, D, 4D, …, (k−1)²D.

Take a progression of 2A+1 terms, A = R_k/B + F(r)+1, centered at X. Set c = X+2. Fold right to left at c and then at axes c−v with v successively the adjacent midpoints S_i = (R_i+R_{i+1})/2, followed by R_k, followed by R_k+t_j with t_j = 2+B F(j), 1 ≤ j ≤ r. All setup axes are 1 modulo 3. The original material interval needed fits within the progression's endpoints because B ≥ 6 and 4+B F(r)+R_k ≤ AB.

After the apex, each distance y = |x−c| evolves by y ↦ v+|y−v|. Midpoint jumps from 0 strictly increase, so each midpoint has two straight crossings. To invert a level R_k+u just before the R_k turn, take u = 0 or ±t_j. We have |u| < D/10. Undoing S_i retains the existing candidates R_l±u for l ≥ i+1 (one sign each) and adds the mirror of the nearest, R_i∓u. All other mirrors are below S_{i−1} (take S_0=0), since

    R_i − (R_{i+2}−R_{i+1}) + D/10 < S_{i−1}.

For i ≥ 2 the new candidate exceeds S_{i−1} because half the preceding gap exceeds D/10. At i = 1 discard any negative candidate. None can equal zero because t_j > B. When k = 1 the midpoint list is empty and inversion is immediate.

Thus u = 0 yields two crossings per positive radius, exactly 2⌊m/2⌋, and no old tip. For a tail, combining the two signs of u gives paired distances R_i±t_j at every positive radius. In the odd case there is exactly one additional positive distance t_j−B. Each distance splits across the original two rays. The forward material sites are c±R_i−t_j for positive radii and, if odd, c+B−t_j. Their world slope is positive since both material and world decrease with t. The reversed sites are c±R_i+t_j and, if odd, c−B+t_j. The forward positions lie on the progression, distinct by spacing. All reversed ones are 0 modulo 3. The increasing jumps prevent earlier tail landings from altering these crossings. This proves exactly 2m crossings per tail, with no exterior bend.

By [Szemerédi's theorem in finite form](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/A8F67E92DC546D9F27F4B71797F974C4/S0013091505000325a.pdf/an-inverse-theorem-for-the-gowers-dollaru3gdollar-norm.pdf#page=2), for fixed m,r and η > 0 each sign's remaining lane requests contain this fixed-length progression whenever their density is ≥ η and N is sufficiently large. The step q may vary. Each phase resolves mr requests for k+1+r turns. Continue until fewer than 2ηN sites remain, then use singletons. The same recursion as above has minimum nonterminal lane length tending to infinity. Thus limsup H(K,n)/n ≤ (k+1+r)/(mr) + 2η. Let η decrease to zero and r increase without bound. This proves the fixed-K claim. This argument alone supplies no rate uniform in growing m.

## Stack height

Let R limit the maximum number of layers across any open unit interval at any time. A hinge with h crossings makes 2h layers immediately to one side, since old tips are excluded. Thus K ≤ ⌊R/2⌋ is necessary for the **actual peak hinge load** of such a program. It is insufficient as a planning rule. In the other direction, a phase of t turns has at most 2^t layers. Halving blocks with hinge cap ⌊R/2⌋ therefore suffice for R ≥ 2.

A second theoretical option gives O(n lg R/R + n/lg n) turns under a global stack cap R ≥ 2. In the uniform proof truncate the offsets to r = d+1 and select the largest d allowed there also satisfying (d+2)2^(d+1) ≤ R. For R < 12 use singletons. After setup the stack has height at most U = 2^(d+1). Before every tail the stationary half has height at most U because every earlier tail landing lies strictly on the moving side. A tail therefore adds at most U to the peak. The total is ≤ (r+1)U. The price is 2·2^(−d) per request. If the height constraint binds then R < (d+3)2^(d+2), giving O(lg R/R). Otherwise integrate as above. A matching global-stack lower bound beyond the hinge and counting bounds remains open here.

## Finite results and controls

In [cap-results.csv](cap-results.csv) each of 44 rows has four replayed candidate programs. The seven established families at length 65,536 and four SHAKE streams at 262,144 were fixed by a manifest digest in [cap-study.py](cap-study.py). The selector minimizes paid turns in this tie order.

1. `base` greedily tiles by the largest feasible blocks of length 2^(j+1)−1, j ≤ b. Each uses j+1 exact halvings, majority signs per turn and a singleton repair at every mismatch.
2. `fast` searches regular packet strides in the full residue 2 modulo 3. Each tail can take a different sign. The intersection mask requires all forward sites for that tail to be unassigned and agree. For window width w the gaps are 6w times descending powers of two and T ≤ 3w−1. Right-to-left packets in the first window have room to their right by 2w·2^d ≤ N−2. Later windows start at ≥ w and use the reflected orientation. Small subproblems use capped halving.
3. `segments` minimizes paid turns exactly among tilings of the same halving blocks and repairs. A suffix dynamic program tries every feasible first block. For spacing s, alternating suffix sums of signs in stride 2s give the vote imbalance by subtraction for each even vote count. The central vote always succeeds. Repairs equal half the difference between the vote count and absolute imbalance per turn. Time O(n(b+1)²), space O(n(b+1)). The optimum concerns only this restricted family.
4. `proof` implements the uniform construction. It used only singletons on all 44 rows. Its fallback thresholds are impractical here.

| Input, n = 65,536 | K | Greedy | Fast | Segments | Selected phases | Selected writes | Peak stack | Stack ≤ K alternative turns |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| SHAKE0 | 4 | 44,454 | 44,554 | 38,600 | 20,349 | 73,445 | 8 | 49,069 |
| SHAKE0 | 8 | 37,771 | 40,274 | 32,342 | 18,678 | 77,292 | 16 | 38,600 |
| SHAKE0 | 16 | 33,973 | 40,355 | 29,229 | 19,481 | 80,803 | 32 | 32,342 |
| SHAKE0 | 32 | 32,199 | 40,124 | 27,975 | 20,861 | 83,613 | 64 | 29,229 |
| Uniform | 4 | 56,174 | 38,746 | 56,174 | 6,742 | 129,618 | 260 | 65,536 |
| Uniform | 8 | 48,060 | 23,586 | 48,060 | 5,939 | 132,285 | 520 | 56,174 |
| Uniform | 16 | 42,282 | 15,683 | 42,282 | 5,479 | 135,993 | 848 | 48,060 |
| Uniform | 32 | 38,492 | 11,320 | 38,492 | 5,309 | 139,587 | 1,186 | 42,282 |

The fast policy won 10 rows and lost to greedy on 26. Segmentation won 34 rows and tied greedy on the eight uniform and alternating rows. The selected turn count beat greedy on every row, including if one charge per complete reopening is added to both (phases minus one). Reversing every operation individually would be another cost model. On uniform K = 32 the improvement also increases writes from 97,783 to 139,587. The rotation word takes more turns at K = 32 than 16 under this heuristic. The optimum is monotone in K, the heuristic is not.

[Independent hinge and stack replay](load-check.csv) checks the selected programs by matching SHA-256 over compact JSON phases. All 44 exceed stack height K. [Stack-capped alternatives](stack-check.csv) use segmentation at half the numerical budget. These figures measure signed turns, resets, writes and geometrical multiplicity. Material fatigue, creep, forces, collision clearance and machine cycle time remain untested.

## Reproduce from this directory

```sh
python3 -B cap-test.py
python3 -B cap-ap.py
python3 -B cap-study.py | diff -u cap-results.csv -
```

The first test checks all 2,047 words through length 10 at eight caps with five policies (81,880 replays), literal hinge traces, an exhaustive tiling reference, 108 longer boundary programs, invalid inputs and four artificially lowered proof thresholds. The second probes every prefix in 192 signed arithmetic-progression packets with m = 2 through 17. See [load-check.py](load-check.py) for the independent peak audit.

```python
from capfold import compile_word
stats = {}
phases = compile_word("MVVMMMMVM", 4, stats=stats)
```

A phase is a list of triples (world axis, moving side, face-up sign). The planner imports geometry and arithmetic from [allfold.py](allfold.py). Both [signed replay](all-audit.py) and the independent layer profiler consume the triples without access to assumed supports. A new planner can share this contract. A new physical model would need its own oracle and explicit physical assumptions.
