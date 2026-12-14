---
type: Project Plan
title: Study 015 · Reverse a heated strip
generated:
  by: openai/codex
  at: '2026-12-14T05:16:05.042Z'
superbee_updated_by: openai/codex
---
# Reverse a heated strip with the folding scheduler

[Checkpoint traversal](../014/slots.md) · [Discovery](../014/discovery.md)

**Protocol.** Study 015 exploration owner. Baseline df9d6f72e98850fc5d8f525c39495b78ab3a4ae3. Run the actual Study 014 slots callback trace backwards through a nonlinear finite-difference evolution using reverse-mode differentiation. Compare to a full tape, restart from the input and a binomial controller under equal retained-state capacity. Predict that the folding schedule uses fewer steps than restart for T=32 but more than a capacity-matched optimized controller. Reject on the first wrong derivative or excess state count. The one-step target distinguishes whether the final state or the last input belongs on the tape. Check independent complex perturbations and a tiny exhaustive cost calculation. No novelty or external runtime claim.

Fixed performance cases use 24 interior cells and horizons 32, 243, 512 and 1024. Score total forward calls, recomputations beyond the original T calls, peak retained primal doubles, and the median and spread of five paired replay times. Ignore planning in replay timings and record that choice. The demo uses T=32 with adjustable binomial storage. Freeze the time-step formula before observing benchmark comparisons. The stop condition is validated numerical gradients and a documented cost comparison, including failures.

## Result

[Study 015](../study-015.md) · [Interactive demo](demo.md)

At 32 time steps, the original folding traversal retained five numerical states and made 81 forward calls. The equal-capacity binomial schedule needed only 69. Restarting from scratch needed 497. The full tape needed just 32 calls but saved 31 states. The folding schedule lost to the binomial schedule on all four measured horizons. A sharper statement holds for long chains. Within the explicit split model below, the folding controller's relative excess shrinks as O(T^(−1/5)), and this order is attained along perfect fifth powers.

## What was differentiated

A heated strip occupies 24 equally spaced interior samples. Both ends are clamped at zero. The model is a dimensionless explicit time step of diffusion with a fixed heater at each sample and nonlinear cooling. It is a numerical experiment without a calibration to a physical material.

    x_0 = 0
    x'ᵢ = xᵢ + 0.16(xᵢ₋₁ − 2xᵢ + xᵢ₊₁) − 0.008 xᵢ³ + 0.01 hᵢ
    J = Σᵢ (x_T,ᵢ − targetᵢ)² / (2 · 24)

The deterministic heater and two target peaks are in adjoint.py, function strip. With these inputs every temperature stays between 0 and 1.1. All partial derivatives with respect to neighboring temperatures are nonnegative in this box. The largest next temperature is bounded by 1.1−0.008·1.1³+0.01·0.95<1.1. Replay a fresh primal step with identical arithmetic each time.

The terminal adjoint is (x_T−target)/24. For each step backwards, add 0.01 times the current adjoint to the heater gradient, then apply the transpose tridiagonal Jacobian. Its diagonal is 0.68−0.024xᵢ² and its off-diagonal entries are 0.16. Thus the pullback needs the **input** state x_t of step t→t+1 and requires no separate forward evaluation to reconstruct stages. It gives all heater derivatives together.

The independent numerical check rewrites diffusion as adjacent flux differences, extends the polynomial loss without conjugation, and perturbs one heater at a time by 10⁻²⁰ i. A separate symmetric real finite difference checks a signed direction at 32 steps. These tests check the derivative of the discretized objective. They do not certify convergence to a continuous PDE.

## What transfers

Study 014's scheduler traverses powers of two in decreasing exponent order. Set m=T+1. The power 2^a now stands for the state x_a. Doubling becomes one forward numerical step. The controller can restore a lower state after a branch but cannot obtain x_(a−1) by dividing x_a by two. That shortcut works for powers and fails for a dissipative update.

- adjoint_slots.mjs calls the original slots function. Each create stores the current lower state, then integrates to the new exponent. Each halve uses the top state for the next pullback. Drop restores the preceding saved state. The code rejects missing levels, invalid IDs or a stale primal.
- Only suspended states occupy saved checkpoint space. The top state is the current working primal. The input x₀ counts as one checkpoint while saved. The final x_T is evaluated once for the loss and seed. At T=1 this requires zero saved states.
- Full tape suspends every state before x_(T−1). Restart retains only the input and performs 1+T(T−1)/2 forward calls. All methods do exactly T pullbacks and share the numerical kernel. The reverse pass does not allocate a full trajectory unless explicitly preparing viewer data.
- For the matched comparison, the binomial controller receives the original traversal's actual peak saved-state capacity. The optional demo budget changes this controller only. The elapsed-time comparison excludes plan creation, launching Node, checking derivatives and serializing traces. The byte count is the peak numerical payload of saved double arrays. It excludes the working primal, temporary step arrays, adjoints, target, heaters, Python container overhead and the O(T) offline plan. In particular these figures do not imply a corresponding reduction in process RSS.

## Prior results and accounting

The problem has strong prior art. This is a transfer experiment. The following sections were checked against the linked PDFs.

- [Gruslys et al., Memory-Efficient Backpropagation Through Time, 2016, §3.1 equations 1–3](https://arxiv.org/pdf/1606.03401#page=4), arXiv v1, SHA-256 1e3860b8d62c615f591e767045b428949e33aa6f16d2a058f3f1ecaf2e14e3a9. Their base case costs one RNN forward call per leaf. Our split cost below excludes this unit and adds only the terminal evaluation once.
- [Zhang and Constantinescu, Optimal Checkpointing for Adjoint Multistage Time-Stepping Schemes, §§2.2 and 3, propositions 2.1 and 3.1](https://arxiv.org/pdf/2106.13879#page=3), [published version](https://doi.org/10.1016/j.jocs.2022.101913). PDF checked at arXiv v2, SHA-256 22db227d02690d791bb009a3b9e87f4b31afe16b290cb48049bbffa58603f8a2. Their equation 4 attributes the conventional formula to [Griewank and Walther, Algorithm 799, 2000](https://doi.org/10.1145/347837.347846). Only the abstract and metadata of the latter were checked directly. Equation 7 subtracts T−1 replays in a model that retains stages.
- In the example T=10, B=3, conventional recomputations are 15. Our analytic pullback uses a saved primal directly, so it incurs 6 recomputations, or 16 forward calls in total. This coincides numerically with equation 7. No multistage storage is needed here. The binomial comparison is an independent schedule in the same arithmetic and memory convention. No performance claim against the Revolve or CAMS software follows.

## An exact matched baseline

For n inputs to visit in decreasing order and B suspended states, let F(n,B) be the minimum forward distance before adding the terminal evaluation. Consider schedules that save the current input, advance k steps, process the upper interval with one fewer free save, then restore and process the lower interval. The current input is available on entry. Base cases are F(1,B)=0 and F(n,0)=∞ for n>1.

    F(n,B) = min_{1≤k<n} [ k + F(n−k,B−1) + F(k,B) ].
    F(n,B) = max_{r≥1} [ rn − binom(B+r,r−1) ],  B≥1.

Here is a proof for this split class. Consecutive lines in the maximum differ by n−binom(B+r,r). Thus the first r with binom(B+r,B)≥n maximizes it. For B=1 only k=n−1 is feasible and both formulas give n(n−1)/2. When n≤B+1, k=1 recursively gives n−1, the minimum distance to the last input. Otherwise B≥2 and r≥2. By induction, taking the r−1 line in the lower child and the r line in the upper gives the parent r line as a lower bound, by Pascal's identity.

To attain this bound choose

    k = max{ binom(B+r−2,B), n−binom(B+r−1,B−1) }.

Indeed binom(B+r−1,B)<n≤binom(B+r,B). Pascal's identity puts k between binom(B+r−2,B) and binom(B+r−1,B), and n−k between binom(B+r−2,B−1) and binom(B+r−1,B−1), endpoints included. Both chosen child lines are maximizers. This also shows that the controller realizes the optimum under these rules. A separate 0–1 shortest-path search allows arbitrary eviction and restore order without imposing a stack discipline. It gave the same costs for n≤8, B=1…4. That finite comparison is the extent of our independent unrestricted check.

An early prototype used the two-child formula even when all states fit. At n=2 and B=2 this proposes k=0, so the split never shrinks. The retained branch k=1 whenever B≥n−1 fixes the fault. Exhaustive split costs are checked at n=1…96 and B=1…11. The smallest loss of the borrowed schedule is T=5, B=2. Its forward count is 8 versus the optimum 7. The count agrees for T=1…4.

## How the borrowed schedule approaches the optimum

For T≥2 the actual retained peak B satisfies 1≤B≤5(ceil(T^(1/5))−1) by [the five-level traversal](../014/slots.md). Every multichild traversal is a legal sequence of binary splits. Peel off each first child while grouping its remaining siblings. The total distance in forward steps is at most 5T by the per-depth bound, so the number of forward calls including the terminal evaluation is at most 1+5T. The r=5 line of the matched optimum gives the following two bounds.

    Opt ≥ 1+5T−binom(B+5,4) = 5T−O(T^(4/5)).
    0 ≤ Slots−Opt ≤ binom(B+5,4) = O(T^(4/5)).

The ratio is 1+O(T^(−1/5)). This limit need not imply a small gap at practical T. For T=b⁵ the saved peak is exactly 5(b−1) and Slots=1+5(b−1)b⁴. If b≥27 then binom(5b−1,4)<b⁵ and binom(5b,5)≥b⁵. For the second inequality, count choices of one object from each of five groups of b. Thus r=5 is optimal and

    Slots−Opt = binom(5b,4)−5b⁴.

Its leading term is (625/24−5)b⁴, strictly positive. Hence the additive exponent 4/5 and the relative exponent −1/5 are sharp along this subsequence for this controller. This is a consequence of the known checkpointing tradeoff and the specific borrowed traversal. No claim of a new general lower bound is intended.

## Returning to the folding API

adjoint_binomial.mjs exposes binomialSlots and compatible slots and slotCount exports. It first measures the original controller's peak using a dry traversal, then splits the same exponent interval using the formula above. The unchanged slotCount retains the physical grid's previous upper bound. The Python audit reimports all callback events, requires the same save and reverse commands as its own independent arithmetic implementation and compares gradients on 14 horizons through 3125. The unit test includes malformed schedules and verifies the optimum cannot exceed the original's work. Fewer exponent doublings by themselves do not prove fewer legal folds. A physical claim requires compiling and accounting for the changed addresses, grid spacing and clipping.

## Reproduction and numerical results

Run from the repository root. Python 3.12.14, Node 24.22.3, AMD EPYC 9V74 guest on shared infrastructure. No package install. Five timed rounds rotate the replay order within each horizon. The results measure Python kernels with no separate warmup. Timings are local observations with noticeable scheduling noise.

    python3 -B crease/transfer/adjoint_test.py
    python3 -B crease/transfer/adjoint_bench.py
    python3 -B crease/transfer/adjoint.py --demo 32 --budget 5
    node crease/transfer/adjoint_slots.mjs 5 --binomial

| T | Method | Saved states | Payload bytes | Forward | Recomputed | Median ms [min, max] |
| ---: | --- | ---: | ---: | ---: | ---: | --- |
| 32 | full | 31 | 5952 | 32 | 0 | 0.466 [0.404, 0.553] |
| 32 | slots | 5 | 960 | 81 | 49 | 0.812 [0.651, 0.926] |
| 32 | binomial | 5 | 960 | 69 | 37 | 0.673 [0.608, 1.935] |
| 32 | restart | 1 | 192 | 497 | 465 | 3.060 [2.786, 3.168] |
| 243 | full | 242 | 46464 | 243 | 0 | 2.999 [2.983, 3.486] |
| 243 | slots | 10 | 1920 | 811 | 568 | 5.907 [5.711, 6.561] |
| 243 | binomial | 10 | 1920 | 652 | 409 | 5.081 [4.905, 6.006] |
| 243 | restart | 1 | 192 | 29404 | 29161 | 142.528 [141.858, 148.165] |
| 512 | full | 511 | 98112 | 512 | 0 | 6.712 [6.394, 10.216] |
| 512 | slots | 13 | 2496 | 1793 | 1281 | 13.006 [12.739, 14.735] |
| 512 | binomial | 13 | 2496 | 1417 | 905 | 10.946 [10.608, 12.258] |
| 512 | restart | 1 | 192 | 130817 | 130305 | 645.585 [636.913, 664.543] |
| 1024 | full | 1023 | 196416 | 1024 | 0 | 14.436 [13.101, 17.722] |
| 1024 | slots | 15 | 2880 | 3841 | 2817 | 27.730 [26.741, 34.344] |
| 1024 | binomial | 15 | 2880 | 3128 | 2104 | 26.479 [23.286, 30.320] |
| 1024 | restart | 1 | 192 | 523777 | 522753 | 3073.780 [2669.153, 3836.836] |

All methods returned the same loss and gradient components. Maximum absolute errors against the independent complex-step derivatives at the four horizons were 1.52e-18, 1.08e-16, 1.01e-16, 1.18e-16, respectively. The largest differences are at the scale of floating-point roundoff. T=1024 saves 98.5% of the retained numerical payload versus full tape with the borrowed schedule. At the same 15-state peak, the binomial controller removes 713 forward calls. These are fixed development examples with no held-out generalization claim.

Source identities from git hash-object at replay. The original slots.mjs is at the baseline above.

    f12a17e6ce88139b9a1caed90ae5c743e98052a5 adjoint.py
    fc88ceb90c21304a1a52a26390264d06ee904b11 adjoint_bench.py
    7798b7dac53048a12b4188126437772ebf63b840 adjoint_binomial.mjs
    cdb39bd76cdef063bb86c23d2c7de70d69862ddf adjoint_slots.mjs
    3afbe4c587551621607509efb2c410e2729322f6 adjoint_test.py

The next useful test would assign different costs to time steps and to saving each checkpoint. Equal forward distance ceases to imply equal cost on that workload. Any claim of improvement would need a controller and an independent optimum in that weighted model.
