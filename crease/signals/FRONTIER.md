# Crease research handoff

**14 December 2026 · internal review.** Three results have different levels of support. The experimental tables can be regenerated. The asymptotic results are written mathematical arguments. External review and a full formal proof remain open.

## A diagnostic for sequence models

We compared 1,536 pairs that agree on every contiguous bit count through length nine, then ran a separate 768-pair intervention. Two small Transformers appeared to generalize to unseen lengths. Swapping which doubles occurred during training moved which test lengths beat a fair coin. A simple 128-lag predictor outperformed both neural architectures on longer repetitions. To test transfer, hold out short multiples as well as the target period. The [report](pairs/README.md) includes the failed XOR transfer, null exceptions, template overlap checks and complete archive sizes. No folds are supplied to the models. The connection to origami is the [earlier separation by local counts](HARD.md).

## Hinge limits and total thickness

The [layer argument](CAPS.md) gives worst-case order Θ(n/K + n/log₂ n) for a hinge cap K. The [extension](consequences.md) gives the sharp leading term n/⌊K/2⌋ throughout 2 ≤ K = o(log n), including growing nonpowers of two. The sharp constant in the transition region remains open.

The [planner study](cap-results.csv) uses 11 inputs and caps 4, 8, 16 and 32. On the four 262,144-site SHAKE inputs, aggregation by cap gave 12.5–14.3% fewer turns than the capped greedy baseline. This tests the finite planners. The asymptotic planner fell back to singletons. The [selected programs](load-check.csv) all exceeded their respective hinge caps somewhere else in the stack. A uniform 65,536-site word at cap 32 used 11,320 turns and reached 1,186 layers.

The [stack alternatives](stack-check.csv) respect the stronger limit everywhere. For the same uniform word and global limit 32, a segmented plan used 42,282 turns. All 44 alternatives passed. These are feasibility witnesses. No hardware testing took place.

The [load check](load-check.py) uses two representations. A material path handles signs, guards and turns. A separate world-coordinate profile starts at one layer everywhere. At each turn it retains stationary jumps and reflects moving jumps with reversed sign. The hinge adds a jump of magnitude twice its straight load. Peak overlap cannot decrease within a phase because each open interval is retained or reflected in full. Reset between phases. The code checks this against unit edges on 270 valid small phases and rejects a tighter cap on each. In the alternative, a phase has at most 1+⌊lg(K/2)⌋ turns, so doubling the maximum height at every turn still gives height at most K.

## Matching the counting bound

The [first proof](all-words.tex) proposed a worst-case upper coefficient 1.8. The [new proof for review](referee.md) proposes **1**, matching the counting lower bound. It uses perturbed symmetric radii to avoid rounding every batch down to a power of two, then lets a turn reuse sites already carrying the desired minority sign. Each translation must have a specified number of new corrections. Their identities can vary. The hardest step is a common Fourier smoothing for both colors and every permitted batch size. A negative-binomial sum recovers the binary entropy price. [Consequences](consequences.md) include an entropy law for typical noisy periodic strings.

Internal challenges checked the treatment of unbounded rays, distinct corrections, color segregation, low Fourier modes, the switch to the sparse tail and the limits of the parameters. The [geometry probes](referee.py) and [mixed examples](mixed-check.py) test specific phases. They cannot verify the asymptotic translation bound. The [Lean accounting](AllCost.md) is for the earlier construction and assumes a successful numeric plan. It gives an upper coefficient 1.789 under that condition. No implemented compiler here realizes the new sharp asymptotic proof. The [question following Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) motivates this work. No claim of publication priority is made.

## Reproduction

Run in this directory with a fresh Python 3.12 environment. Lean 4.19.0 with Std is needed to reproduce the formal checks. The full rescore includes model inference and archive decompression. Use DEVICE=mps for the original Transformer backend on supported Apple machines. See the [benchmark guide](pairs/README.md) for training.

```sh
python3 -m pip install -r pairs/requirements.txt
sh check-frontier.sh
sh check-frontier.sh --long
sh pairs/reproduce.sh rescore
python3 -B frontier.py report.html
```

## What to check next

1. Seek a counterexample to the two-color translation estimate or the mixed-phase inversion. Independent mathematical review is the priority before any external theorem claim.
2. Balance the training length distribution in the multiples experiment, vary the random seeds and test real periodic signals. Retain the wide lag mixture.
3. Measure how much an optimizer can save when total overlap is a hard constraint. Force, material strain, clearance and physical folding need a separate model.
