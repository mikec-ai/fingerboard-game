# The anchored algorithm: statement and proof

Status of every statement here: **theorem with a written proof** (not machine-checked), plus the
exhaustive/random checks listed in `REPORT.md`. Code: `anchored.mjs`. Nothing below uses the
lab's normalisation lemma, closure argument, or rectangle-stabbing structure; it does reuse two
facts the lab also proves (restriction, density) and one counting lemma from `method.tex` p.4,
all re-proved here.

## 0. Model and notation

Unit strip, boundaries `0..N`, marks `1..n`, `n = N-1`, signs `s[1..n]`.
`rad(h)` = the largest `k <= min(h, N-h)` with `s[h-j] != s[h+j]` for all `1 <= j < k`
(`rad(h) >= 1`). A state is an interval `[l,r]`, width `w = r-l`.

* left jump `l -> h` (`l < h < r`), size `d = h-l`: legal iff `d <= rad(h)` and `d <= r-h`;
* right jump `r -> h`, size `e = r-h`: legal iff `e <= rad(h)` and `e <= h-l`.

So **a jump is legal iff its size is at most the radius of its hinge and at most the width that
remains after it.** `F(l,r)` = minimum number of jumps to reach width 1. `F` is finite because a
jump of size 1 is always legal when `w >= 2`.
`hL(l,r)` / `hR(l,r)` = the deepest legal left / right hinge (largest / smallest `h`).

## 1. Basic lemmas

**Lemma 1 (restriction).** `F(l+1,r) <= F(l,r)` and `F(l,r-1) <= F(l,r)` for `w >= 2`.

*Proof.* Induction on `w`. Let an optimal program for `[l,r]` start with a left jump `l -> h`
of size `d` (the right case is the mirror image).
(a) `[l+1,r]`: if `d = 1` this is the child itself. Otherwise `l+1 -> h` has size `d-1`, passes
the radius test and has the same remaining width, so `F(l+1,r) <= 1 + F(h,r)`.
(b) `[l,r-1]`: if `r-1-h >= d` the same jump is legal and by induction
`F(h,r-1) <= F(h,r)`. Otherwise `r-h = d`. If `d = 1` then `[l,r-1]` has width 1. If `d > 1`,
the right jump `r-1 -> h` has size `d-1 <= rad(h)` and remaining width `d`, so it is legal and
leaves `[l,h]`. The intervals `[l,h]` and `[h,r]` are mirror images about `h` with complemented
interior signs (that is the radius test, `s[h-j] != s[h+j]`, `1 <= j < d`). Reflection composed
with complement maps legal jumps to legal jumps, so `F(l,h) = F(h,r)`. ∎

**Lemma 2 (two candidates).** `F(l,r) = 1 + min(F(hL(l,r), r), F(l, hR(l,r)))`.
*Proof.* Any legal left hinge `h <= hL` gives `[hL,r] ⊆ [h,r]`; apply Lemma 1. ∎

**Lemma 3 (swap).** Let `r -> y` (size `e`) be legal in `[l,r]` and then `l -> c` be legal in
`[l,y]`. If `c <= y - e`, then `l -> c` is legal in `[l,r]` and `r -> y` is legal in `[c,r]`.
*Proof.* Radius tests are unchanged. `r - c >= y - c >= c - l`, and `y - c >= e`. ∎

**Lemma 4 (density; also Lean `Ordinal.density`).** If `a < b < c` and all three radii are
`>= t`, then `c - a >= t`. Hence at most `2⌈N/t⌉` hinges have radius `>= t`, and
`Σ_h rad(h) = Σ_{t>=1} #{h : rad(h) >= t} <= 2N(1 + ln N) + 2N`.
*Proof.* If `c - a < t`, the marks `p = a+b-c`, `q = a+c-b`, `u = b+c-a` exist, `p,q` are
mirror about `a` at distance `c-b < t`, `q,u` about `c` at distance `b-a < t`, `u,p` about `b`
at distance `c-a < t`; so `s[p] != s[q] != s[u] != s[p]`, impossible with two signs. ∎

## 2. Theorem A: a one-sided recurrence

For `w >= 2` let `y = hR(l,r)`, `e = r - y`, and define

```
Q(l,r) = 1                      if y - l = 1
       = 1 + F(l,y)             if hL(l,y) >  y - e        ("critical": the next left jump lands
       = 1 + Q(l,y)             if hL(l,y) <= y - e          inside the mirror image of (y,r])
```

**Theorem A.** `F(l,r) <= Q(l,r)` and `F(l,r) = min(1 + F(hL(l,r), r), Q(l,r))`.

*Proof.* Induction on `w`. `Q(l,r) >= 1 + F(l,y) >= F(l,r)` because `Q(l,y) >= F(l,y)`
inductively. So `F <= min(…)`. Suppose `F(l,r) < 1 + F(hL(l,r),r)`. By Lemma 2,
`F(l,r) = 1 + F(l,y)`. If `Q(l,r)` is given by one of the first two lines we are done. Otherwise
`c := hL(l,y) <= y - e` and it suffices to show `F(l,y) = Q(l,y)`. By induction
`F(l,y) = min(1 + F(c,y), Q(l,y))`. If `F(l,y) = 1 + F(c,y)`, Lemma 3 makes `l -> c` then
`r -> y` legal from `[l,r]`, so `F(c,r) <= 1 + F(c,y) = F(l,y)`; and `hL(l,r) >= c`, so by
Lemma 1 `1 + F(hL(l,r),r) <= 1 + F(c,r) <= 1 + F(l,y) = F(l,r)`, a contradiction. ∎

Unrolled: let `y_0 = r`, `y_{i+1} = hR(l,y_i)` (the *forced right run*; it does not depend on
any `F` value) and let `j*` be the first `j >= 1` at which `[l,y_j]` has width 1 or is critical.
Then `Q(l,r) = j* + F(l,y_{j*})`, and for every `1 <= j <= j*`

```
(sandwich)        F(l,r)  <=  j + F(l,y_j)  <=  Q(l,r).
```

**Lemma 5 (critical states are anchored).** `y_{j*} - l < 2 rad(y_{j*})`.
*Proof.* Width 1 is trivial. Otherwise with `y = y_{j*}`, `e = y_{j*-1} - y <= rad(y)`,
`c = hL(l,y) > y - e` and `c - l <= y - c` (legal), so `y - l <= 2(y-c) < 2e`. ∎

Consequence: exact values are only ever needed on **right-anchored** states
`S = {(l,r) : r - l < 4 rad(r)} ∪ {(l,N)}`. `S` is closed under `(l,r) -> (hL(l,r), r)`, and
`|S| <= N + 4 Σ rad = O(N log N)` (Lemma 4). (Constant 4 rather than 2 is used in §3.)

## 3. Skipping the forced run with one scale per width class

Fix `b = 2^t`. Hinges with `rad <= b` are *light*, the others *heavy*. *Class b* means
`2b <= w < 4b`. `gR_b(y)` = the smallest light hinge `h < y` with `y - h <= rad(h)` (or none);
its jump has size `<= b`, hence is legal from every state `[l,y]` with `y - l >= 2b`. The *light
chain* of `y` is `y, gR_b(y), gR_b(gR_b(y)), …`; `dep_b(y)` is its length.

For a class-`b` pair `(l,y)` define `W_b(l,y)` as the minimum of the following candidates.

* **(H_h)** for each heavy hinge `l < h < y`: let `u` be the first node of the light chain of
  `y` with `u <= min(h + rad(h), 2h - l)`. If it exists, `u > h` and `u - l >= 2b`:
  `dep_b(y) - dep_b(u) + 1 + F(l,h)`.
* **(E)** let `u` be the first node of the light chain with `u - l < 2b` (if the chain gets that
  far): `dep_b(y) - dep_b(u) + X(l,u)`, where `X(l,u) = F(l,u)` if `(l,u) ∈ S`, and
  `X(l,u) = W_{b/2}(l,u)` otherwise.

**Lemma 6.** `F(l,y) <= W_b(l,y) <= Q(l,y)`.

*Proof.* Induction on `b` (for `b = 1` the exit state has width 1, in `S`).
*Lower bound:* each candidate is the cost of a legal program. Chain steps start at width
`>= 2b` and have size `<= b`. In (H_h) the last jump `u -> h` has `u - h <= rad(h)` and
`u - h <= h - l`. In (E), `u - l >= b >= 1` and `X >= F` by induction.
*Upper bound:* follow the forced run `y_0 = y, y_1, …` and let `i` be the first index at which
either `y_i - l < 2b`, or the forced step from `y_i` is not `gR_b(y_i)`. No landing before `y_i`
is critical, because a critical landing `v` has `v - l < 2 rad(v) <= 2b` when `v` is light
(Lemma 5), i.e. it is already an exit. So `i <= j*` in the first case and `i + 1 <= j*` in the
second.
 - Exit at `y_i = u`: if `i = j*` then `(l,u) ∈ S` by Lemma 5 and the candidate is
   `i + F(l,u) = Q(l,y)`. If `i < j*` then `Q(l,y) = i + Q(l,u) >= i + X(l,u)`, since
   `X(l,u)` is `F(l,u) <= Q(l,u)` or `W_{b/2}(l,u) <= Q(l,u)` by induction.
 - Otherwise the forced step from `y_i` goes to a hinge `h` deeper than every light target, so
   `h` is heavy and legal from `[l,y_i]`: `y_i <= min(h + rad(h), 2h - l)`. Hence the node `u`
   of (H_h) is `y_i` or earlier on the chain, `u >= y_i > h`, `u - l >= 2b`, and the candidate is
   `<= i + 1 + F(l,h) <= Q(l,y)` by the sandwich with `j = i+1`. ∎

**Corollary 7 (the recurrence the code runs).** For every state of class `b`,
`F(l,r) = min(1 + F(hL(l,r), r), W_b(l,r))`, and
`hL(l,r) = max(gL_b(l), heavy hinges h in (l,r) with h - l <= min(rad(h), r - h))`.
*Proof.* Theorem A and Lemma 6. The deepest legal left hinge is light or heavy; if light it is
`gL_b(l)` (every light candidate is legal in a class-`b` state). ∎

### Which values are looked up, and that they are stored

* `F(hL(l,r), r)` for `(l,r) ∈ S`: in `S` (same `r`, smaller width).
* `F(l,h)` in (H_h): `h - l <= 4b - 2` and `rad(h) >= b + 1`, so `(l,h) ∈ S`.
* (E): `u` was entered by a `gR_b` jump of some size `k <= rad(u) <= b` from width `>= 2b`, so
  `u ∈ Dest(gR_b)` and `2b - rad(u) <= u - l < 2b`. If `(l,u) ∉ S` then `u - l >= 4 rad(u)`,
  so `rad(u) < b/2`. Therefore the run values needed at scale `c = b/2` are exactly on
  `T_c = {(l,u) : u ∈ Dest(gR_{2c}), rad(u) < c, 4c - rad(u) <= u - l < 4c}`,
  and a `T_c` state only ever needs `W_c`, never a left move. This asymmetry is what removes the
  two-dimensional query of the lab algorithm.

**Lemma 8 (counting `T`; `method.tex` p.4 "Size", re-proved).** For any threshold,
`Σ_{u ∈ Dest(gR)} rad(u) <= 32 N`. Hence `|T_c| <= 32N` per level.

*Proof.* Write `end(u) = u + rad(u) <= N`. A destination `u` is the smallest light hinge
covering some `y ∈ (u, end(u)]`. For destinations `u < u'` we have `end(u) < end(u')`, otherwise
`u` wins everywhere `u'` could. Form groups from the right: let `x` be the largest destination
not yet grouped; its group is `x` together with all ungrouped destinations `u < x` with
`end(u) > x`. Because ends increase with `u`, a group is a run of consecutive destinations.
In a group, the members with `t <= rad(u) < 2t` satisfy `x - 2t < u <= x`: a window of `2t`
positions, which holds at most 4 hinges of radius `>= t` (Lemma 4), contributing less than
`8t`. Let `span = end(x) - (smallest member)`; every member has `rad(u) <= span`, so summing
over `t = 1, 2, 4, … <= span` the group contributes less than `16·span`. If `x'` is the largest
destination of the next group and `x''` of the one after, then all members of the first group
exceed `x'`, while `end(x'') <= x'`; so the intervals `[smallest member, end(x)]` of groups two
apart are disjoint, and `Σ span <= 2N`. ∎

## 4. Theorem B (running time)

**Theorem B.** The optimum and an optimal program of a unit strip with `N` panels can be
computed in `O(N log N · α(N))` time and `O(N log N)` space on a word RAM (and in `O(N log N)`
time if the union–find is replaced by the Gabow–Tarjan linear-time structure for a union tree
known in advance, which is the situation here).

*Proof.* Radii by direct expansion: `O(Σ rad) = O(N log N)`. There are `⌊log2 N⌋` levels. Per
level: both light maps and the destination set in `O(N)` (each position is assigned once);
states of the level are the `S`-states of class `b` and `T_b`; over all levels that is
`|S| + Σ|T_b| = O(N log N)`. A state issues one query for (E) and one per heavy hinge strictly
inside an interval of fewer than `4b` positions, i.e. at most 8 (Lemma 4 with `t = b+1`). All
queries of a level have the form "first node on the light chain of `y` at position `<= θ`".
Positions decrease along chains, so sweeping `θ` downward and contracting node `θ+1` into its
parent answers each query by one `find`; queries are bucketed by `θ`, states by width. Values
are then filled in increasing width with `O(1)` work per candidate; every looked-up value
belongs to a narrower state. Reconstruction replays stored choices and light chains: `O(N)`
moves plus the stored maps. ∎

## 5. Lemma C: when two one-sided chains can be interleaved

Independent of the algorithm, the same "legal iff size <= remaining width" view gives:

**Lemma C.** Let `0 = l_0 < … < l_a = p` and `N = r_0 > … > r_b = p+1` be chains whose jumps
pass the radius test. They can be interleaved into a legal program **iff** there is no left jump
`x -> h` (size `d`) and right jump `y -> h'` (size `e`) with `h' - h < min(d, e)`. Hence
`F(0,N)` is the minimum of `a + b` over such conflict-free pairs.

*Proof.* A left jump of size `d` into `h` is legal exactly while the right end is `>= h + d`, so
it must precede every right jump landing below `h + d`; symmetrically for right jumps. A
schedule exists iff these precedences together with the two chain orders are acyclic. A cycle
alternates chain segments and cross constraints; take the cross constraint `L_i ≺ R_j` on it
with `i` maximal; the cycle continues along the right chain to some `R_{j'}`, `j' >= j`, then
uses `R_{j'} ≺ L_{i'}` with `i' <= i`. Since landings are monotone along chains, `R_{j'} ≺ L_i`
and `L_i ≺ R_{j'}` hold directly: a mutually blocking pair. Conversely such a pair is a 2-cycle. ∎

Checked by brute force over all chain pairs for every word of 1–14 marks (`check_small.mjs`).
A by-product used nowhere else: adjacent opposite-side jumps `K, J` with `size(K) <= size(J)`
can always be swapped to `J, K`.
