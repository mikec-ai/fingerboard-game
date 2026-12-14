---
type: Research Note
title: 'Study 019 · Weighted shifts, simpler fans and initial ink'
generated:
  by: openai/codex
  at: '2026-12-14T17:41:59.704Z'
superbee_updated_by: openai/codex
---
# One weighted square, a shorter fan, and the initial ink

14 December 2026 · [Study 019](../study-019.md) · [Study 018](../study-018.md) · [Weighted tilt](../018/tilt.md) · [Draw law](law.md) · [Phase geometry](geometry.md) · [Independent replay](review.md)

## The checked averaging argument

The code in `crease/credits/Averaging.lean` views symmetric endpoints as an autocorrelation. Extend nonnegative integer weights f by zero outside the lane [0,N). For W, form rows on 0 ≤ y < N+2W with entries f(y−2W+2u) for 0 ≤ u < W. Sum each row and square. In each ordered cross term put c = y−2W+u+v. The two endpoints become c ± |u−v|. Sweeping y by unit steps visits both parities, including an odd separation u−v. Zero extension gives exactly the right endpoints without a boundary approximation.

Lean proves this equality in `Avg.identity`, then applies finite Cauchy in `Avg.weighted`. For every N and W, (Σ f)² W² is at most (N+2W) times the sum of all ordered endpoint products over all centers. There is no regularity or positivity hypothesis on the support. Repeated radii, including zero, retain their full multiplicity. `Avg.law` is an alias for `Law.radii`. A countercheck at N=W=1, f(0)=1 gives left side 1, right side 0 if zero is dropped.

`AvgGood.lean` proves that arbitrary mixing by whole copies of these scale laws preserves a surplus. For positive J,N,d, assume f ≤ a ≤ 2Jd on the lane, JΣf ≥ (J+1)Nd, and 2w(J²+2J) ≤ N at every sampled width. For a nonempty mixed list D, at least N/(4J³) centers have J times their summed endpoint product at least (J+1)|D|d². This concerns unrestricted draws. Exclusion and first-hit arguments require the separate [drift](drift.md) and sampling lemmas.

`AvgColors.lean` binds this argument to a three-valued lane. Pending S carries integer weight a = (J+1)N−J|R|, reusable R carries d = J|S|, inactive sites carry zero. The mass bound follows by counting. If 0 < J and N ≤ d, then d ≤ a ≤ 2Jd. The endpoint gain counts both occurrences at radius zero. Missing endpoints give zero, including sites outside the lane.

## Drop the analytic pivot

`Fan.lean` proves the following for an arbitrary unsorted list of distinct naturals. At least 2^(2m) points suffice to extract at least m points in one direction with strictly increasing successive jumps. Each bisection keeps a half with enough points and records the opposite extreme. Relative to the final survivor, the recorded distances on a common side at least double in reverse order. At least m extremes lie on one side.

Use the **nearest discarded extreme** as the actual starting site. Leave the analytic survivor out of the phase. For three successive distances 0 < d₁ < d₂ < d₃, doubling yields d₃−d₂ ≥ d₂ > d₂−d₁. This also beats the entire preceding span. The exact-doubling exception and the greedy patch on page 4 disappear, with the same guaranteed number of bases. A Lean control on the farthest-first list [4,2,1] satisfies `Increasing true`. Adjoining 0 at the end fails on the first two unit jumps.

`FanScale.lean` turns the reversed fan into offsets 6|y−b|+1 for the reflected direction or 6|y−b|+2 otherwise. The bound at the farthest selected site is exact. Lean proves `AllPacket.increasing`, the offset residue, direction, number of turns and maximum 6(w−1)+2 inside a width-w window.

## Exact sparse phases and initialization

`FanSparse.lean` reuses the binary packet, exterior and reflection lemmas to certify phases without symmetric radii. `FanPhase.lean` uses [the common label algebra](geometry.md) at shift zero. The setup has no extra radius turn. The two orientations give exactly f+6c as forward sites for every c in the translated copies, with every other lane label preserved. The first and last translations of the pivot suffice to enclose the phase within T+2 of the intended lane interval. This clearance still requires sufficient margins.

`FanInit.lean` emits actual lists of world axes for every binary block. A block starting at b, of size 2^e, takes e+2 turns. Its exact intended interval is the next 2^e lane labels. The guard runs from the first label through four units beyond the last. `Peaks.initialize_lane` composes the [price decomposition](price.md) with these certificates for N < 2^(L+1), f ≡ 2 modulo 3, first label at least 1 and last label plus four at most the strip size. The intervals are disjoint, the phase costs sum exactly to the binary-block charge and the total is at most (L+1)(L+2).

`InitScript.lean` converts the exact axes into a certified reset program via `paint_phase`. For either target bit, `init_script` proves that the resulting program has exactly the charged cost, writes that bit to every intended site from any incoming memory, and preserves every other site in class 2. Deferred sites in classes 0 and 1 remain available for later overwrite. The more general `paint_list` also composes overlapping covers when all requested signs agree.

`SideFinish.lean` proves that one bit occupies at most half the lane, including ties and the empty lane. Given a certificate for the padded slots, `side_finish` proves the missing endpoint either needs exactly one singleton or lies beyond the strip. The updated cost includes that singleton exactly when present. The resulting certificate writes the full requested residue modulo six without disturbing the other residue in class 2 modulo three.

These ten averaging, fan, initialization and lane modules print 29 axiom audits on Lean 4.19.0, confined to propext, Classical.choice and Quot.sound. They use the shared dependencies of the [geometry build](geometry.md) plus the price and reset modules. The finite lemmas assume neither physical layer order nor access to a floating point solver.

## Independent execution check

For N=0 through 128, f in {2,5}, L=7, evaluate `(Price.offsets 0 (Price.blocks N L)).map (Peaks.background f)` in Lean 4.19.0. I replayed the results independently in Python, starting each setup with world[x]=x for −2 ≤ x ≤ m+3 at m=f+6(N−1)+4. At each axis h, require a preimage, reject any preimage outside [1,m], require identical neighboring slopes ±1 and check class 1 for setup, class 2 for forward tail and class 0 for reversed tail. Replace each world value v by min(v,2h−v). Sort the forward labels and require exactly [f+6i for i in range(N)]. The check covered 258 lanes, 898 phases, 4,498 turns and 16,512 forward labels. Adding one to every terminal axis rejected all 256 nonempty lanes. The whole-line Lean guards cover sites beyond the finite replay.

## Exploration follow-up — spaced sampling

A signal-processing transfer suggests a smaller selector. Replace the uniform interval of taps with a comb. For 1 ≤ t ≤ W, let q=ceil(W/t), S={0,q,2q,…}∩[0,W), k=|S|. Draw two taps independently and keep the absolute difference. The same autocorrelation change of variables works for an arbitrary list of taps. Every nonzero difference is legal under t·r ≥ W and there are only k−1 positive candidates. The discarded diagonal has mass exactly 1/k. Since k=ceil(W/q), k ≥ t/2 and for W ≥ t² one has k=t. At W=8,t=4 the unrestricted uniform draw loses 22/64 and the comb loses 1/4.

This loss is optimal among independent draws with the same marginal on [0,W). Partition into k consecutive intervals of at most q points. Both draws landing in the same interval forces rejection. Cauchy gives probability at least 1/k. The comb attains equality. This does not bound arbitrary joint laws.

I checked all 40,896 combinations of 1 ≤ W ≤ 11, 1 ≤ t ≤ W and a nonempty tap subset. With q and k as above, for each subset A, k times the number of rejected ordered pairs was at least |A|². For the comb I checked all 216,414 combinations of W,t, 1 ≤ N ≤ 7 and ternary weights f. In each case (N+2W)Σ f(c−r)f(c+r) ≥ k²(Σ f)², summing c and all ordered taps with out-of-lane terms zero.

The comb is an isolated hand argument and finite experiment. The frozen Lean selector still uses the full triangular law. The next test should compare actual candidate counts, winning prefixes and end-to-end runtime under the same feasible lane hypotheses. Generalize the stencil in `Avg.identity` and reprove exclusion, equal-mass mixing and any ordering assumptions before substituting. For overall cost, reset composition and the asymptotic status, consult the [integrated study](../study-019.md).
