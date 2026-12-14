# Shortest program with unknown signs: what can be proved

Independent work (Claude) on the open problem of Study 011: given a **unit** strip
with marks `1..n` (`N = n+1` panels), each `M`, `V` or `?`, find the minimum number
of simple all-layer turns. `opt(w)` is that minimum, `lg N = ceil(log2 N)`, `p` is
the number of pins (non-`?` marks). Every result below is for **unit strips**; the
unequal-width variant is only discussed in §8.

**The complexity question is not settled.** I found neither a polynomial algorithm
nor an NP-hardness proof. What I can offer is a set of proved partial results, a
measurably better exact solver, an audit of page 6, and a precise account of where
the hardness attempt stops.

Rerun everything: `sh crease/claude/mixed-opt/run.sh` (about 2.5 minutes;
`QUICK=1 sh run.sh` about 25 seconds with smaller bounds, and it overwrites `results/`). Recorded outputs are in
`results/`.

## 0. Summary table

| # | Statement | Status |
| --- | --- | --- |
| R | Restriction and pin monotonicity of `opt` | **Proved** (§2); also exhaustive `n<=12` |
| 1 | `lg N <= opt <= lg N + max(p-1,0)` | **Proved** (§3); exhaustive `n<=14` (7,174,452 words) |
| 2 | For `N=2^k`: `opt = k` iff every dyadic class of pins agrees with the regular paperfolding sign | **Proved** (§3; classical); exhaustive `N=4,8`, 4,000 random words `N=16` |
| 3 | A family with `n = 8m^2+12m` marks and `m` pins on which `2^(m-1)` legal histories reach the *same* interval with pairwise different canonical pin words. So the (interval, canonical word) state space is `2^Ω(√n)` | **Proved** (§4); machine-checked `m<=11` |
| 4 | The walk, capacity and singleton bounds are at most `lg N + 1` on `(MMVV)^*` while `opt >= n/2`; a variant with one fifth of the marks free has `opt >= n/4` | **Proved** (§5); checked to `n=256` |
| 5 | `opt(M^a ?^g (MV)^(a/2)) >= 2a-2` for all `g`. Every polynomial bound I know gives about `a` here | Lower bound **proved** (§5); bound values **measured** `a<=16` |
| 6 | New lower bound `B(w) <= opt(w)` (deep recursion), exact on fully pinned words | **Proved** (§6); exhaustive `n<=14` |
| 7 | Budgeted solver: 174 against 535 states on the 40 frozen inputs; 29,756 against 2,294,942 on the hardest random cell | **Measured** (§6); exact agreement exhaustive `n<=10`, sampled `n<=12`, random to `n=88` |
| 8 | Page-6 arguments (symmetry quotient, same-end dominance, capacity bound, singleton bound) | **No counterexample**, exhaustive `n<=14` (bounds, quotient) and `n<=11` (dominance, solver modes); proofs tightened in §7 except the singleton bound |
| 9 | Worst-case search effort of `shortestMixed` grows like `1.28^n` on hill-climbed inputs `n=16..32` | **Measured only**, weak evidence, no explicit family |
| 10 | Complexity of the problem (P or NP-hard) | **Open.** Attempt and obstacles in §8 |

## 1. Ground truth

`table.mjs` computes `opt` for **every** partial word of length `<= n` by plain
dynamic programming over base-3 codes in the reduced interval model: all legal
turns, no symmetry, no bound, no pruning. It imports nothing from Codex.
`check-brute.mjs` validates the table three ways:

- against a breadth-first search on physical vertex coordinates (`lib.mjs`,
  `bruteFull`), minimised over all completions: all words `n<=7` and one in seven
  for `n=8`;
- against the interval recurrence on each completion separately, `n<=8`;
- against a plain memoised forward search with pin transfer, `n<=9` (29,523 words).

During exploration I also compared with `shortestMixed` and
`review/oracle/vertex.mjs` on all 3,279 words `n<=7`: no difference.

Reduced model as used (verified by the first comparison above): in state `[l,r]`
with partial word `s`, a turn at `c` moves the shorter side; mirrored marks
`c-d, c+d` must not be equal pins; a moved pin lands negated on its mirror image;
the hinge is unconstrained; the survivor is the longer side.

## 2. Lemma R (restriction and pin monotonicity)

**(a)** If `J` is a sub-interval of `I`, then `opt(w|J) <= opt(w)`.
**(b)** Replacing a pin by `?` never increases `opt`.

*Proof.* (b) Every completion of the more pinned word is a completion of the less
pinned one. (a) Work in the physical model with a full completion `W` and an
optimal program. Follow only the material of `J`. At a turn at position `h`,
every layer of `J` present at `h` has a vertex there, and the straight `J`-marks
at `h` receive consistent senses because all marks do. If some straight `J`-mark
is at `h`, the same turn is legal for the folded `J` alone. Otherwise every
`J`-vertex at `h` is already bent or is an end of `J`. A connected folded strip
with no straight vertex at `h` and no panel across `h` lies entirely on one side
of `h`, so the turn moves all of `J` or none of it, a rigid motion. Delete that
turn. The remaining turns form a legal program for `W|J`, which completes `w|J`. ∎

(Codex cites this from Study 009. The argument above is self-contained.)

## 3. Theorems 1 and 2: what `p` pins can cost

**Theorem 1.** `lg N <= opt(w) <= lg N + max(p-1, 0)`.

*Proof.* Lower bound: the survivor of a turn is the longer side, so a turn at
best halves the panel count. Upper bound, by induction on `p`.
`p <= 1`: turn at `c = floor(N/2)` moving the left side. A conflict needs two
pins, so the turn is legal, the survivor has `ceil(N/2)` panels and at most one
pin, and `lg ceil(N/2) = lg N - 1`.
`p >= 2`: take the pin closest to an end of the strip, at distance `d <= N/2`
from that end. No other pin lies between it and that end. Turn at this pin,
moving that side. Nothing pinned moves, so the turn is legal. The hinge consumes
the pin. The survivor has `p-1` pins and at most `N` panels. ∎

The case `p = 0` is the unit-strip analogue of Cardinal et al., *Algorithmic
Folding Complexity*, Lemma 1 (between `lg(n+1)` and `1 + lg(n+1)` folds for
unassigned creases; see `../literature/DOSSIER.md`). In the present model the
value is exactly `lg N`. I claim no novelty for it.

Consequence: with `p` pins the answer lies in a window of `p` consecutive values.
The upper bound is attained for `p <= 2` (24 words with `p = 2`, `n <= 14`) and is
**not** attained for `3 <= p <= 6` up to `n = 14`. The best constant is unknown.

**Theorem 2 (power of two).** Let `N = 2^k`. Write a mark as `i = 2^a b` with `b`
odd and put `χ(b) = +1` if `b ≡ 1 (mod 4)`, `-1` otherwise. Then `opt(w) = k` iff
for every `a` the product `sign(i)·χ(b)` is the same for all pins `i = 2^a b`.
This is a linear-time test.

*Proof.* `k` turns force every turn to halve exactly. The first turn is at `N/2`
and ties `i` to `N-i` with opposite signs. Both have the same `a`, and for
`a <= k-2` the odd parts satisfy `b' = 2^(k-a) - b ≡ -b (mod 4)`, so `χ` flips.
Hence "opposite signs at `i` and `N-i`" is exactly "equal `sign·χ`". The survivor
is a strip of `2^(k-1)` panels whose pins are the merged ones. Induct. ∎

These are the regular paperfolding words. The result is classical; it is stated
because it is the exact answer to "which power-of-two strips fold in `lg N`
turns". For general `N` I have no polynomial test for `opt = lg N`.

## 4. Theorem 3: the inherited-pin state space is superpolynomial

`canonical` is Codex's quotient (flip each index parity so its first pin is `M`,
forget a lone pin of a parity).

**Theorem 3.** For `m >= 2` let `g = 8m`, pins `M` at `a_j = 1 + (j-1)g`
(`j = 1..m`), all other marks free, `L = a_m + g/2`, `N = L + 2g`, so
`n = 8m^2 + 12m`. For each `ε ∈ {2,4}^(m-1)` put `e_j = (-1)^j ε_j`,
`c_j = (a_j + a_{j+1} + e_j)/2` for `j < m`, and `c_m = L`. The `m` left-side turns
at `c_1 < ... < c_m` are legal, and they leave the interval `[L, N]` with exactly
`m` pins at positions `2L - a_m + (-1)^m (ε_{m-1} + ... + ε_i)`, `i = m, m-1, ..., 1`
(the empty sum for `i = m`). The `2^(m-1)` choices give `2^(m-1)` distinct canonical
words on the one interval `[L, N]`.

*Proof.* Invariant after turn `j < m`: the interval is `[c_j, N]`; its pins are
the original `a_{j+1}, ..., a_m` and `j` images at `a_{j+1} + q`, `q ∈ Q_j`, where
`Q_j = { e_j - e_{j-1} + ... ± e_i : 1 <= i <= j } = { (-1)^j (ε_j + ... + ε_i) }`.
The elements of `Q_j` are non-zero, of one sign, pairwise distinct and at most
`4j <= 4m-4` in absolute value.
Turn `j+1` at `c_{j+1}` from `l = c_j`:
(i) its depth is at most `g + 4`, and at least `2g` panels remain to its right;
(ii) `c_j <= a_{j+1} - 4m + 2` and `c_{j+1} >= a_{j+1} + 4m - 2`, so the pin
`a_{j+1}` and the whole cluster lie strictly inside the moving side;
(iii) a pin at `a_{j+1} + q` lands at `2c_{j+1} - a_{j+1} - q = a_{j+2} + e_{j+1} - q`
(for the last turn at `2L - a_m - q`, inside the free tail). These offsets from
`a_{j+2}` are non-zero and smaller than `g`, and every cluster pin was on the
moving side, so each landing mark is free. No mirrored pair of pins exists, the
turn is legal, and the invariant holds with `Q_{j+1} = e_{j+1} - (Q_j ∪ {0})`.
After turn `m` the pins sit at `2L - a_m - q`, `q ∈ Q_{m-1} ∪ {0}`. Read outward
from `2L - a_m` the consecutive gaps are `ε_{m-1}, ..., ε_1`, so the position set
determines `ε`. All `m >= 2` positions have one index parity, and `canonical`
neither adds nor removes a pin when a parity carries two or more, so distinct
position sets give distinct canonical words. ∎

`family.mjs` replays all `2^(m-1)` histories for `m = 2..11` (`n` up to 1,100)
and counts 2, 4, ..., 1024 distinct canonical words on `[L,N]`, none illegal.

What this does and does not show:

- Any exact method that tabulates all reachable (interval, canonical pin word)
  pairs can need `2^Ω(√n)` entries. The paper's bound `N^O(p)` cannot be replaced
  by a polynomial for the *reachable* state space.
- It does **not** show that `shortestMixed` is slow on this family. Its bounds
  certify the optimum after 6 to 9 states (`results/family.txt`). Nor are the
  states genuinely different in cost: for `m = 5, 6` all of them have the same
  remaining optimum (exploratory run, not in `run.sh`).
- Within designs where the whole cluster moves on every turn, `2^Θ(√n)` is the
  limit (the cluster needs width `>= m`, so depths grow linearly). Unrestricted
  enumeration of reachable states on "every fifth mark pinned" grew faster in
  exploration (997 words on one interval at `n = 36`, 2,290 at `n = 42`; rerun
  with `reach.mjs`). Whether the true maximum is `2^Θ(n)` is open.

## 5. Theorems 4 and 5: how far the lower bounds are from the optimum

**Theorem 4.** Let `w = (MMVV)^*` cut to `n` marks. Then `opt(w) >= n/2`, while
the walk bound is 2 and the capacity and singleton bounds are at most `lg N + 1`.
Let `u` be `w` with every mark `i ≡ 0 (mod 5)` replaced by `?`. Then
`opt(u) >= n/4` with the same three bounds.

*Proof.* In `w`, `s(i+4) = s(i)`, so marks `c-2, c+2` are equal pins and every
turn has depth at most 2 and removes at most two panels. In `u` the pair
`c±2` contains a free mark only if `c ≡ 2, 3 (mod 5)` and the pair `c±4` only if
`c ≡ 1, 4 (mod 5)`. Original pins never disappear from the surviving interval,
so no turn has depth 5 or more. Each index parity of `w` alternates, so both
walk ranges are 1 (freeing marks cannot raise them); `capacityBound` and
`singletonBound` return at most `max(lg N, d_o + d_e) + 1` by construction. ∎

Measured: `opt(w) = floor(n/2) + 1` for `n = 8..256`; `opt(u) = 4, 6, 11, 21` for
`n = 8, 16, 32, 64`. So the gap of the page-5 bounds is `Θ(n)` additively and
`Θ(n / log n)` multiplicatively, already on fully signed input.

**Theorem 5.** For even `a >= 2` and any `g >= 0`,
`opt(M^a ?^g (MV)^(a/2)) >= 2a - 2`.

*Proof.* Work in the interval model and label pins `A` (the constant run and its
images) and `B` (the alternating run and its images). A turn removes at most one
pin at its hinge; every other loss of a pinned position is a *merge* (a moved pin
landing on a stationary pin). So turns `>= 2a - (number of merges)`.
*Runs stay runs.* A hinge strictly inside a constant or alternating run has equal
pins at `c-1, c+1`, so its depth is 1 and it sits at an end of the interval.
Hence each run stays a block of consecutive pins, constant or alternating after
reflection, eroded only at its ends, moved or kept as a whole.
*No merge inside one run.* If one run has pins on both sides of `c`, then `c` is
inside it and the depth is 1.
*First A–B merge.* A constant block cannot lie on an alternating block in two
adjacent positions. The two blocks therefore overlap in at most one position `x`,
giving one merge, and the union `U` is a block: constant part, `x`, alternating
part.
*Second merge.* A later merge needs pins of `U` on both sides of the hinge `c`,
so `c ∈ U`. If `c ≠ x`, then `c` is interior to the constant block `A ∪ {x}` or
the alternating block `B ∪ {x}` and the depth is 1. If `c = x`, the pair `x±1`
may be opposite, but `s(x-2) = s(x-1)` and `s(x+2) = -s(x+1) = s(x-1)`, so `x±2`
cannot both be pins: one part of `U` is a single pin, exactly one merge happens,
and the surviving pins form a single constant or alternating block.
*No third merge.* A single block has none. ∎

Measured (`results/theorems.txt`, `results/blocks.txt`): `opt = 2a-2` exactly for
`g = a`, `a = 4..16`, while the deep-recursion bound of §6 gives `a` and the
capacity and singleton bounds give `a` or `a+1`. So on a mixed family every
polynomial-time bound in this project, including my new one, is off by
`a - O(1) = Θ(n)`, a factor tending to 2. A hill-climb for the gap
`opt - max(B, capacity)` found 3, 5, 8, 10 at `n = 16, 24, 32, 40`
(`results/gap.txt`). Whether the *ratio* can be unbounded is open, and I know no
polynomial algorithm with any constant-factor guarantee.

The proof of Theorem 5 suggests the missing ingredient: the bounds take a maximum
over rigid pieces, while the true cost is close to additive unless the pieces are
mirror-compatible (`M^a ?^a M^a` costs `a + 2`, not `2a`).

## 6. Proposition 6 and a better exact solver

**Proposition 6 (deep-recursion bound).** Call a turn *pin-legal* if no two
pins of the current word at mirrored positions are equal (ignore transfers).
Define `B(empty) = 0` and
`B(s) = 1 + min( B(s|[cL, r]), B(s|[l, cR]) )`,
where `cL` (`cR`) is the deepest pin-legal hinge whose left (right) side moves
and `s|J` keeps only the pins of `s`. Then `B(s) <= opt(s)`, with equality when
`s` has no `?`.

*Proof.* Induction on length. Let an optimal first turn be at `c`, left side
moving. It is pin-legal, so `c <= cL`. Its child contains the pins of `s|[c,r]`
plus transfers, so by Lemma R(b) and then R(a),
`opt(s) - 1 >= opt(s|[c,r]) >= opt(s|[cL,r]) >= B(s|[cL,r])`. Symmetrically on
the right. For a full word no pin is ever transferred and, by R(a), the deepest
legal turn on each end is optimal, so the recursion is exact. ∎

`B` costs `O(n^2)` in the worst case with precomputed radii and is usually far
cheaper (two children per interval, memoised). **Caveat.** `B` is not the optimum
of a relaxed game and is not monotone under restriction: `B(M^a ?^a) < B(M^a)`.
I first believed otherwise; the measured table in `results/blocks.txt` exposed
it. `boundWithRuns` therefore also takes the maximum of `B` over maximal `?`-free
factors, which is sound by Lemma R(a).

Tightness on all 7,174,452 words `n <= 14`: width 12.6%, capacity 57.0%, singleton
66.6%, `B` with runs 66.8%, `max(B, capacity)` 79.5%, `max(B, singleton)` 81.6%.
Largest gap of the best combination: 3.

**Solver** (`solver.mjs`, `solve(word)`). Changes relative to `shortestMixed`:

1. the key is the canonical word alone, further identified with its reversal
   (on a unit strip the cost does not depend on the offset `l`);
2. iterative deepening with a `[lo, hi]` memo per state. `shortestMixed` solves
   every child it enters *exactly*, whatever the parent still needs; here a child
   is searched only up to the remaining budget and returns a raised lower bound;
3. lower bound `max(capacity, B with runs, pattern database)`, the database being
   the exact table for all factors of length `<= 12` (sound by Lemma R(a); it
   helps little once `B` is on);
4. the same same-end dominance as page 6, re-implemented.

Correctness evidence: equal to the exhaustive table for all words `n <= 10` and
every seventh word for `n = 11, 12`, under four option sets (759,200 runs); 7,848
returned plans replayed on `crease/mixed/oracle.mjs` and on the vertex oracle;
equal to `shortestMixed` on every benchmark input below, with every plan replayed.

State counts (non-terminal states expanded; `results/bench.txt`):

| Input set | `shortestMixed` | budget only | + `B` | + `B` + database |
| --- | ---: | ---: | ---: | ---: |
| 40 frozen inputs of `review/ablation.json` | 535 | 215 | 186 | 174 |
| random `n=40`, `q=0.3` (10 words) | 11,793 | 1,815 | 791 | 689 |
| random `n=40`, `q=0.5` | 13,654 | 402 | 192 | 171 |
| random `n=56`, `q=0.3` | 41,235 | 6,547 | 1,706 | 1,652 |
| random `n=56`, `q=0.5` | 399,572 | 6,913 | 3,124 | 2,967 |
| random `n=72`, `q=0.3` | 66,247 | 17,898 | 8,166 | 7,983 |
| random `n=72`, `q=0.5` | 1,206,077 | 42,256 | 10,755 | 10,629 |
| random `n=88`, `q=0.3` | 251,413 | 56,882 | 20,414 | 20,265 |
| random `n=88`, `q=0.5` | 2,294,942 | 91,207 | 30,052 | 29,756 |

`q` is the probability that a mark is free; seed 77. Wall time on this machine
for the last row: 17.0 s against 1.9 s. Time per state is higher in my solver
(string keys, bound evaluation), so the time ratio is smaller than the state
ratio; on `n=88, q=0.3` it is only 1.6×. State counts measure search effort, not
speed. Both solvers still grow steeply with `n`; nothing here suggests
polynomial behaviour.

**Adversarial inputs** (`hill.mjs`, 6 restarts × 400 mutations, seed 5, maximising
states): `shortestMixed` 123, 341, 980, 2,531, 6,271 at `n = 16, 20, 24, 28, 32`,
a factor of about 2.6 per four marks (`≈ 1.28^n`). The budgeted solver, attacked
the same way: 17, 46, 97, 237, 315. Five points from a local search are weak
evidence; I could not turn the worst words (pinned period-2 clusters, free
stretches between) into an explicit family with a growth proof. `(MM??)^q` and
similar regular families grew only polynomially for both solvers in exploration.

## 7. Audit of page 6

`audit6.mjs`, against the exhaustive table:

| Claim | Check | Bound | Violations |
| --- | --- | --- | ---: |
| walk, capacity, singleton bounds `<= opt` | every word | `n <= 14` | 0 |
| `opt(canonical(w)) = opt(w)`; flipping one index parity preserves `opt` | every word | `n <= 14` | 0 |
| dominance: `weaker(deep, shallow)` implies `opt(deep) <= opt(shallow)` | all 1,093,530 same-end pairs | `n <= 11` | 0 |
| `shortestMixed` under six option sets equals the table | every word (265,719) | `n <= 11` | 0 |

I found **no unsound step**. Tightened arguments:

- *Parity flip.* Mirrored marks `c-d, c+d` have equal index parity, so "not equal
  pins" is invariant under negating one parity class. Legal scripts are the same.
- *Lone pin.* A pin moves only onto its mirror image, which has the same parity.
  If a parity carries one pin, it carries at most one pin in every later state,
  and a conflict needs two pins of one parity. So the pin never matters.
- *Dominance.* If the deeper child's pins all occur in the shallower child with
  one fixed sign relation per parity, flip those parities of the deeper child
  (no change in `opt`), then apply Lemma R(b) and R(a). The special case "a deeper
  turn that adds no pin closes that end" is R(a) alone.
- *Walk bound.* Unfolding one turn prepends the reversed, negated prefix of the
  survivor's walk. On the non-hinge parity the new arm visits heights
  `h_j, ..., h_0` of the old walk, so the range is unchanged; on the hinge parity
  the retraced heights are shifted by the hinge step, so the range grows by at
  most 1. Correct as written.
- *Capacity.* A parity whose turns have unfold indices `i_1 < ...` holds at most
  `Σ 2^(t-i)` marks and needs at least `d_p` turns. The test in the code checks
  two necessary conditions only, so it is sound.
- *Singleton bound.* The one-line justification in `span.mjs` ("an earlier
  opposite pivot already occupies one of the two endpoints") I could not turn
  into a proof. It is sound on all words `n <= 14`. **Status: exhaustively
  checked, unproved.**

Two non-errors worth recording: the memo key carries the offset `l`, which is
unnecessary on unit strips, and reversal symmetry is unused (both exploited in
§6); and the search is not budgeted, which is where most of the 535 → 215
reduction comes from.

## 8. The complexity question: reformulation and where the hardness attempt stops

**Reformulation (proved, elementary).** Nodes are intervals `[l,r]`; a turn is an
edge to the longer side; an edge with hinge `c` and depth `k` carries the
equations `x_{c-d} ≠ x_{c+d}`, `1 <= d < k`, over sign variables. Each moved
straight mark is thereafter identified with its mirror image, so every mark is
the moved member of at most one equation: the equations of a path form a
**forest**, and a path is feasible iff no tree contains two pins with the wrong
relative sign. The problem is a shortest path in the interval graph subject to
label consistency. General label-constrained shortest paths are NP-hard, but this
graph and labelling are very special, and I could not exploit either direction.

**Observation (not implemented, proof sketch only).** If all turns are restricted
to depth `<= D`, transferred pins stay within `D` marks of the moving end, so the
state is (interval, two windows of `D` marks) and the restricted optimum is
computable in `N^2 · 9^D · poly` time. Any hardness proof must therefore use turns
of unbounded depth, and Theorem 1 shows it must use many pins.

**Why I could not build gadgets on unit strips.**

1. *Rigidity against choice.* To control the optimum one wants a rigid, densely
   pinned background. But two alternative full-radius hinges `c` and `c + δ`
   force period `2δ` on the pins, and then the pair at distance `δ` conflicts:
   the residue classes of `c` and `c + δ` modulo `2δ` must be free. Alignment
   choices therefore need free marks exactly where rigidity needs pins. With
   sparse pins nearly every turn is legal and I have no lower-bound technique
   beyond §5.
2. *Memory is a rigid cluster.* In the Theorem 3 mechanism all inherited pins
   move together, a rigid set that is reflected at every turn. A new turn can
   interact only with the end of the cluster nearest the hinge, and reading a
   pin (testing it against another pin) either merges it or blocks the turn. I
   could not design a clause test that leaves the other literals intact at equal
   cost.
3. *Costs.* On Theorem 3's family every one of the `2^(m-1)` states has the same
   remaining cost for `m = 5, 6`. I did not find a tail that separates them, so I
   have no fooling-set argument either.

No reduction was completed and no gadget was machine-checked. I regard both
outcomes (polynomial, NP-hard) as live.

**Unequal widths.** Not attacked computationally. Two remarks only. A unique
widest panel never moves and splits the instance into independent sides, so
widths can force scripts that pins cannot. And alternative alignments need
palindromic *widths* about two centres, which, unlike signs, is consistent with
fully specified widths (for example `(a a b b)^*`). A hardness proof there looks
more approachable than on unit strips, but I have nothing verified to report.

## 9. Files

| File | Purpose |
| --- | --- |
| `table.mjs` | exhaustive optimum for all words up to a length (ground truth) |
| `lib.mjs` | physical BFS, per-completion recurrence, plain forward search |
| `check-brute.mjs` | cross-validation of the ground truth |
| `solver.mjs`, `relax.mjs` | budgeted solver; bound `B` |
| `check-solver.mjs` | solver against table and two replay oracles |
| `audit6.mjs` | page-6 audit |
| `theorems.mjs` | checks for Theorems 1, 2, 4, 5, Proposition 6, Lemma R |
| `family.mjs` | Theorem 3 family and its machine check |
| `bench.mjs`, `hill.mjs`, `gap.mjs`, `blocks.mjs` | measurements |
| `reach.mjs` | reachable-state enumeration used in exploration |
| `results/` | recorded outputs of `run.sh` |

## 10. What I am unsure of

- Theorem 5's proof is a case analysis written by hand; the statement is
  confirmed numerically only for the listed `(a, g)` pairs up to `a = 16`.
- The growth claims in §6 (random and hill-climbed) are measurements on small
  ranges; polynomial and exponential fits are both possible for the random
  inputs.
- The singleton bound is unproved.
- The depth-`D` observation in §8 is a sketch without code.
- A few exploratory numbers (marked as such) are not regenerated by `run.sh`.
- Novelty: Theorems 1 and 2 are elementary or classical. I have not searched
  the literature for Theorems 3 to 5 or Proposition 6 beyond the dossier, which
  reports no published treatment of this objective.
