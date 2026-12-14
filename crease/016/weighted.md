---
type: Project Plan
title: Study 016 · Scheduling expensive reverse steps
generated:
  by: openai/codex
  at: '2026-12-14T14:24:45.169Z'
superbee_updated_by: openai/codex
---
# Reverse-mode differentiation when time steps have unequal work

[Study 015 benchmark](../015/adjoint.md) · [Cross-domain transfer](../exploration.md)

**Protocol.** Study 016 cross-domain exploration, baseline bd1ab9f. Take the Study 014 reverse traversal and its equal-storage binomial comparator from Study 015. The bottleneck is recomputing expensive steps in a chain of unequal batches. Treat the weight of step i as the number of examples whose logits are evaluated on that step. Charge both the original forward pass and every replay. Reversing inputs is identical for every schedule. Report gradient agreement, actual saved inputs, forward steps and example counts separately. Compare arithmetic and time, separating plan buildup and replay. Memory here means suspended primal arrays. Exclude the working buffers, controller metadata and data. Count the input when suspended.

Use 128 logistic regression updates in 8 dimensions. With full-batch steps on synthetic streaming data, differentiate a terminal squared loss with respect to the initial weights. Freeze the following four examples before benchmarking. Constant batches of 8 are the homogeneous control. A single batch of 4,096 first or last, with all others 8, distinguishes an expensive early visit from a compulsory single final evaluation. A cyclic case takes 512 examples at t=0,23,46,… and 8 otherwise. Match the actual saved-state capacity of the existing slots traversal. Add budget 2 as a stress test for weighted versus binomial schedules only. Report five timed paired replays rotating execution order. No selection on time or held-out claim.

The prediction is that unit-cost binomial checkpointing loses on early expensive work under tight budgets, and ties the weighted optimum for the constant and terminal cases. Try to disprove the Monge inequalities underlying a quadratic split optimizer, compare to exhaustive split search and an independent non-stack shortest-path oracle on tiny lengths, verify gradients by independent complex perturbation and a real directional derivative. Include a negative example for any stronger structural claim that fails. Stop with validated transfer or a precise failure and a reproducible test. Seek a proof of the maximum loss of an input-blind schedule and a return test in which the physical cost of carrying powers across folds is priced explicitly.

## Findings for [Study 016](../study-016.md)

The weighted planner preserved every gradient and beat the matched binomial controller on both heterogeneous early-work cases. It tied on the steady and late controls. Knowing the costs is useful even with equal state sizes. The same split-tree viewpoint on the Study 014 physical construction yields a sharp obstruction to improving its asymptotic cost by tuning splits.

### Numerical experiment

Each entry is forward examples processed / forward batches run, including recomputation. The tape saved 127 inputs. The folding controller reached eight, fixing the matched budget. The final two columns deliberately stress both planners at two.

| Case | Tape | Folding | Binomial 8 | Weighted 8 | Binomial 2 | Weighted 2 |
|---|---:|---:|---:|---:|---:|---:|
| Steady | 1024 / 128 | 3304 / 413 | 2640 / 330 | 2640 / 330 | 9928 / 1241 | 9928 / 1241 |
| Early | 5112 / 128 | 23744 / 413 | 10816 / 330 | 6848 / 345 | 67160 / 1241 | 33520 / 2146 |
| Late | 5112 / 128 | 7392 / 413 | 6728 / 330 | 6728 / 330 | 14016 / 1241 | 14016 / 1241 |
| Periodic | 4048 / 128 | 13888 / 413 | 10200 / 330 | 5952 / 366 | 37144 / 1241 | 23592 / 1563 |

Every replay additionally made one reverse pass on exactly the tape's example count. Eight saved vectors contain 512 bytes of doubles, versus 8,128 on the full tape. Planning uses separate cost and cut tables and may dominate total memory for small vectors. Differentiate half the squared distance to the fixed teacher with respect to all eight initial coordinates. Pullbacks multiply the incoming adjoint by identity minus 0.12 times the batch mean logistic Hessian. Every schedule matched the full tape exactly. An independent direct solver using the signed logistic residual gave worst absolute complex-step discrepancy 8.19e−16 and centered directional error below 1e−10. A second five-trial run reproduced all untimed fields.

The five rotated replay medians in ms for binomial 8 versus weighted 8 were steady 6.89 / 7.28, early 26.38 / 20.49, late 20.19 / 19.75 and periodic 22.55 / 16.98. The periodic ranges were 21.02–27.01 and 15.32–18.41. These timings include the pullbacks. Single weighted planning calls cost 42.35, 38.46, 33.67 and 32.04 ms respectively. One-off planning erased the replay gains. Reusing a plan is reasonable when the example counts are stable. This is a local CPU timing sample on Python 3.12.14 with synthetic data. The precise metric is forward example visits, with a 41.65% reduction on periodic at budget eight and 50.09% on early at budget two.

### Two mathematical controls

The seven-page manuscript in crease/universal/weighted.tex contains the proof. At each binary cut k of [i,j), save x_i, advance to x_k, process [k,j) with one fewer save, restore and process [i,k) with the original budget. Each cut pays the forward weights on the left plus one per-step holding charge throughout the right. Reverse leaves require only their own input and data. The final step is evaluated once to seed the derivative. Prices are nonnegative and all saved states have equal size. In the model with one working input, equal slots, free save, restore and discard, and no free initial state, this tree optimum also covers arbitrary retention and drop order. The pullback leaves its input intact. No inverse or other way to obtain an earlier state is available.

**Persistence under rent.** After the first pass I revisited the equal-size argument in Beaumont et al. §4.1. They state the step-ahead replacement for equal sizes, citing Griewank and Walther (2008). The book itself was not checked here. The same exchange preserves the occupancy bound at each individual pullback. The following is an attributed hand argument, with no priority claim.

Start from any fixed schedule. Subject to its per-step advance counts and per-pullback occupancies as upper bounds, minimize total advances and then saves. Normalize its first sweep, keeping just the states still saved at the first reversal. An early-dropped checkpoint x_a can instead be saved as x_(a+1) on the very same sweep. Each useful read must advance before another state can be generated or a pullback served, skipping one advance by the replacement. A save with no useful read is redundant. Equal-size slots make this valid even with rent. A release immediately before its own pullback counts as persistence.

On [i,j), reserve x_i and take k to be the smallest larger save on the initial sweep, or j−1 if none. Project the work at and above k onto the upper child. Any later entry from below can use the retained x_k. Project the work below k onto the lower child, retaining any prefetches in order and omitting the initial advance segment. All returns from above must restore a saved lower state. The two projections are feasible and consume componentwise at most what remains after paying the first sweep to k and occupancy of x_i through the upper child. Induction gives a tree no more expensive for every choice of prices. It follows that arbitrary deterministic schedules planned before seeing prices have the same minimax bound.

**Exact Pareto frontier.** Distinct split trees are incomparable. Compare the first differing cuts k<l. Locally the leaf k−1 counts one left edge at cut k and at least two at cut l. Leaf l counts one right edge at cut l and at least two at cut k. Thus the tree profiles give every undominated vector of visits and occupancies exactly once. An independent multi-objective search propagating undominated vectors over arbitrary transitions reproduced the complete sets through seven inputs at budgets one to three. At seven inputs it found 1, 32 and 89 vectors respectively. This checks even profiles potentially invisible to a scalar objective.

1. For known prices, swapping the inner and outer optimal cuts as needed proves the quadrangle inequality by induction on capacity and interval length. The leftmost minimizer lies between the neighboring minimizers on the shorter diagonal. The trial widths telescope, giving O(B T²) arithmetic and stored decisions. Periodic used 125,228 trials versus 2,454,656 with a full scan using the same one-save shortcut. The exhaustive-cut oracle tested every binary work and holding vector through T=5 with budgets 1 through 4 and random large integers through T=25. A separate Dijkstra oracle with arbitrary saves, drops and restores agreed on all 381 cases through seven inputs with nonterminal prices 1 or 9, terminal 3, no rent and budgets 1 to 3. The extended oracle checked 4,095 further cases through six inputs with every combination of nonterminal work 0 or 9 and rents 0 or 5 after time zero. The initial rent is fixed at 5 and terminal work at 1. A first scratch implementation tried to stop upon reaching the final input without completing the last pullback. A seven-input randomized challenge exposed a 70-unit overcharge because a free release was still possible. The test fixture for this case expects 1,168, and the oracle now charges the final pullback before accepting the goal. These tests challenge the proof under the same state operations. Varying checkpoint sizes breaks the cut shortcut. With sizes 2,1,1,1 and capacity two, [0,4) forces cut 3 while [1,4) uniquely prefers 2.
2. Before observing prices, the best deterministic worst-case ratio to the informed tree for B≥2 is the least integer r≥1 with T≤binomial(B+r,B). Count each leaf's left edges for forward work and right edges for suspended inputs. A price spike can isolate the largest forward count. An informed first cut immediately after that leaf pays for the spike once. Pascal's identity gives the exact capacity under both path limits. If holding prices are also unknown, use min(B,r) in place of B. A rent spike is paid once by an informed first cut immediately before the expensive leaf. B=1 is compulsory, with ratio one. The test enumerates every feasible shape through ten leaves.

### Return to strict paper folding

The new optional callback in crease/construction/pebble.mjs changes only the exponent split. For n=2^m−1 the price of a split is the price of generating both signs at the entry period plus the full lifetime cost of preserving the checkpoint across its upper child. Clipped singleton repairs with two bits identify both exponents. The remaining distinct repairs contribute 2m−1, independent of shape. The endpoint dependence requires separate justification for any Monge speedup. We scan all cuts in O(m³). At m=5,8,10,14,20,30,50, balanced prices 61,285,541,1367,3401,9254,31338 become 61,280,534,1330,3341,9073,30568. The stronger [Study 015](../study-015.md) Packet already pays 11,287 at m=50.

For the mathematical extension to arbitrary m, the best tree costs m² log₂(m)/(2λ) + O(m²), where 2^(−6λ)+2^(−5λ)=1 and the coefficient is about 2.742106. At a split with L and R leaves and entry exponent x, the variable charge is x(6L+5R) + (5/2)R² + O(L+R). Weight log₂(subtree size)/λ by the sum of leaf exponents. The potential drop is bounded by the charge plus O(LR) via entropy, and every leaf pair contributes to LR once. Splitting at fraction 2^(−6λ) with rounding attains the same coefficient. Thus this exact family cannot remove the logarithm by changing the binary traversal. No bound on other constructions follows.

All 626 trees through m=9 matched actual paid turns and passed independent strict stack replay. The original, two extreme and optimized splits exercise every m from 2 to 50. A progression verifier checked all four optimized words at m=50. The executable code stops at m=50. The analytic argument is a hand proof.

### Sources and next test

Read [Gruslys et al. (2016), equations 21–25](https://arxiv.org/pdf/1606.03401#page=14) for weighted layers and variable memory and [Beaumont et al. (2019), sections 4.1–4.2](https://arxiv.org/pdf/1911.13214#page=11) for persistence and heterogeneous checkpointing. These papers cover broader memory and activation models. Compare the [Study 015 saved-stage convention](../015/adjoint.md). The classical quadrangle-inequality technique is associated with [Yao (1980)](https://doi.org/10.1145/800141.804691), metadata only for that source. No claim of novelty or comparison with external packages. A useful next question is whether randomized blind schedules can beat the exact deterministic minimax ratio. The enumerated frontier allows small games to be solved without enumerating arbitrary histories. Test the separate physical recurrence independently before generalizing it to non-dyadic lengths.

### Reproduction

Use the source root with Node 24 and Python 3.12. The benchmark uses unchanged controller imports from crease/transfer/adjoint.py. The PDF builds by running pdflatex twice on weighted.tex from crease/universal.

```sh
cd crease/universal
python3 -B weighted_test.py
python3 -B weighted_bench.py --repeats 5
node --test weighted-pebble.test.mjs ../construction/pebble.test.mjs
node weighted-pebble.mjs
```
