# How much structure can a short test miss?

14 December 2026 · Crease Signals · Internal research, open for review

Take two independent fair bits. Write them at positions 0 and 4, and put their XOR at 11. Repeat with fresh bits every three positions and randomize the starting alignment. This fills a strip without overlaps. **Every eleven-bit window is distributed exactly like eleven fair coin tosses.** But a twelve-bit window has even parity at those three positions with probability 2/3. We give a written argument that the strip costs two thirds as much to fold as a random one in the limit.

## Four results and their limits

1. **[Hidden structure](entropy-tiles.md).** Pick a finite number of observations in advance. We construct stationary ergodic sources that look exactly like independent fair coins at any such set of positions, yet achieve any chosen limiting coefficient from 0 to 1. The source depends on the observation count and coefficient. The key is to share one setup across many copies of a group of signs. [The adjacent-pair proof](entropy.md) also gives upper and lower bounds for general stationary ergodic sources. They still differ even for a simple Markov chain.
2. **[Proof challenge](challenge.md).** The reviewer broke two shortcuts in [the earlier argument for coefficient one](referee.md) using exact counterexamples. Both shortcuts drop assumptions the draft actually uses. No fatal flaw surfaced. [Study 018](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06afb75c5fd62094e982d934165e880bd62/crease/referee/README.md) separately develops a shorter argument using weighted averaging. The proofs need independent scrutiny. The finite tests check selected steps and failure cases.
3. **[Strict folding programs](strictfit.md).** At 100,000 identical signs with at most 32 straight layers bent per turn, we cut 16,716 paid turns to **7,800**. A provisional carried-tip comparison took 6,406, but its seventh turn hit a previous tip under the strict rule. The new strict program uses up to 1,280 layers elsewhere. Limiting the whole stack to 256 costs 11,450 turns. [Independent inverse replay](inverse.py) checked signs, crossings, layer counts and program hashes for [32 comparisons](strictfit.csv) and [eight stack settings](strictfit-stacks.csv). All 32 improved, but the old planner wins on some shorter strips. These are feasible programs in an ideal model. Optimality and physical feasibility remain open.
4. **[Prediction on electricity data](cadence/README.md).** For eight small Transformers, training on twice a test period improved average loss on four resampled daily cycles by **0.08333 bits per bit**. Shuffling within days reduced the difference to 0.00065. A separate control also moved, and simple predictors beat both training regimes on real data. Check short multiples when splitting train and test periods. An exploratory lag predictor subsequently beat a first-order predictor by 4.84% on a [frozen prior-year test](cadence/HOLDOUT.md) of the same clients. The gain over a stronger context tree was only 0.00171 bits per bit with matched starts. These are losses on thresholded signals. No numeric demand forecasting or storage benefit was measured. The models trained on synthetic sequences without folding programs.

## What the coefficient means

Fold an infinite strip at integer hinges, moving every layer on one side. A turn cannot bend the exterior or put an old tip on the hinge. Complete resets are free and the last sign written wins. For n requested signs, normalize the minimum paid turns by multiplying by log₂(n)/n. The mathematical results concern this limit with unrestricted layers. A zero coefficient still allows an increasing turn count. The practical planner imposes separate finite limits on hinge load and total stack height.

## Reproduce

Use Python 3.12 in a fresh environment. From this directory run

```sh
python3 -m pip install -r pairs/requirements.txt
sh check-next.sh --long
python3 -B next.py Crease-Next.html
```

The checks regenerate the folding programs, exercise adversarial examples and reconstruct prediction tables from saved scores. The [experiment guide](cadence/README.md) gives the data attribution, training commands and CPU checks with the eight checkpoints in the downloadable package. The repository stores scores and hashes. It excludes the raw meter readings and model weights.

**Next decisive test.** Try to break the interleaved construction by independently deriving every unwanted crossing for an arbitrary admissible tuple, then formalize the sweep invariant. A controlled test on a second electricity provider would separately establish whether the small prediction gain travels.
