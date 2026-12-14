# When does choosing cheaper recomputation actually save time?

**Research note · 14 December 2026 · Crease, Signals.** The best reason to try this scheduler is a chain of expensive, uneven, state-dependent steps with a fixed number of checkpoints. On a small trainable network and real rating batches it took **4.66–5.05% less time** than the project's binomial scheduler, including planning. A cheap size-aware heuristic captured most of that gain. The remaining advantage was **1.48–1.80%**. A cheaper classifier lost. If keeping every state is affordable, that was fastest.

## What this tests

A gradient through a training run asks how a change in the *initial* weights would affect the final validation loss. With few places to save intermediate weights, the calculation must repeat some updates. The planner can choose to repeat more cheap updates if doing so avoids enough costly ones. This is a test of differentiating through optimization, not elapsed time for ordinary training, accuracy, or recommendation quality.

The connection to folding is the sequence of splits, saves and reverse visits studied in [Study 016](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/016/weighted.md). Its weighted optimizer replaces the original literal folding schedule. [Prior work on heterogeneous checkpointing](https://arxiv.org/abs/1911.13214) already optimizes recomputation under memory constraints. This experiment makes no claim to have invented that idea or to outperform those implementations. It is separate from the [folding and grammar result](https://github.com/mikec-ai/fingerboard-game/blob/3ccd7d9344c860edbf5ee74879f5bb44217b7e92/crease/signals/HARD.md).

## Results

**Original synthetic check.** We reproduced 10,200 → 5,952 forward example visits, down 41.65% on the periodic case. Both also processed 4,048 examples in reverse. The original literal folding controller needed 13,888 forward visits. Binomial and weighted replay medians were 11.45 and 8.70 ms. The Python optimizer took another 20.88 ms. A single run with it lost.

**MovieLens 100K.** Each method used at most eight suspended parameter arrays. Each made one reverse pass through 90,570 training ratings. Forward visits include the initial pass and every replay. Each validation rating is scored once per method.

| Schedule | Forward updates | Forward example visits | Change in visits from binomial |
|---|---:|---:|---:|
| Study 015 binomial | 2,397 | 230,560 | — |
| Greedy by batch size | 2,419 | 210,668 | −8.63% |
| Study 016 weighted | 2,519 | 194,097 | −15.81% |

The table shows **median milliseconds including planning** for three separate processes per model. Percent changes compare weighted with binomial, with negative values indicating less time. The last row uses the same network with ten training ratings per user. Each entry is a measurement on the same machine.

| Model | Binomial | Greedy | Weighted | Change |
|---|---:|---:|---:|---:|
| Learned hidden layer | 245.98 / 247.90 / 243.75 | 237.84 / 238.93 / 235.89 | 233.56 / 235.38 / 232.40 | −5.05% / −5.05% / −4.66% |
| Fixed features recomputed | 354.76 / 354.63 / 348.39 | 337.17 / 337.83 / 330.66 | 323.48 / 325.49 / 319.46 | −8.82% / −8.22% / −8.30% |
| Fixed features cached | 22.51 / 22.74 / 22.16 | 22.69 / 22.89 / 22.12 | 25.19 / 25.94 / 24.56 | +11.91% / +14.07% / +10.84% |
| Linear | 17.19 / 17.46 / 16.72 | 17.46 / 17.63 / 16.89 | 19.87 / 20.16 / 19.05 | +15.63% / +15.45% / +13.95% |
| Learned, equal batches | 78.81 / 78.77 / 78.15 | 79.51 / 79.36 / 78.93 | 81.07 / 80.73 / 80.51 | +2.87% / +2.49% / +3.01% |

The [paired timing table](ratings-times.csv) contains 72 rows across the three runs per model. The learned and recomputed models each beat both alternatives in 27 of 27 paired totals. The weighted plan lost to binomial for all four equal-batch controls in every run. These are repeated timing comparisons on one workload. They do not establish generalization across machines or datasets.

**Reuse and overhead.** In the first learned run, binomial, greedy and weighted took 245.73, 237.23 and 230.49 ms with the plan already available. Generating the weighted schedule cost 144.29 ms in Python and 2.79 ms for the C specialization, including conversion. Precomputing the fixed features took a common 110–121 ms outside the cached timings. Even allowing for that setup, caching them easily beat repeated generation. The learned model changes its hidden weights at each update, precluding the same shortcut.

**Memory caveat.** Eight saved arrays of 2,688 doubles occupy 168 KiB versus 2,667 KiB for 127 on a full-length learned window. The full-storage time in the first learned run was 157.02 ms. The native planner separately allocates 132,096 bytes of tables, released before replay, plus a prefix array, stack and commands. The budget excludes the current state, derivatives, working arrays, data, optional features, runtime and control structures. The reference and validation checks also hold extra data. We have measured checkpoint capacity only. A claim about total memory or production speed needs a separate test.

## Design and checks

- The [Superbee record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/ratings.md) initially specified the linear test. Its loss motivated the exploratory fixed-feature and cached variants and native planner. The follow-up network was specified there before timing it. Keep this sequence in mind when interpreting positive results.
- Use the MovieLens 100K ua split. Use 943 users in ascending ID order in seven windows of 128 and one of 47, resetting each window to the same starting parameters. Every user supplies one update. Ten held-out ratings per user give 9,430 validation examples. The control takes the first ten training ratings per user.
- Predict rating ≥4 using the 19 genre indicators and a constant. Each step uses mean logistic loss and learning rate 0.12. Start linear and fixed-feature weights at zero. Fixed features use 256 seeded random cosines. The learned model uses a seeded 20 × 128 input matrix, tanh hidden layer and 128 output weights, all updated. Differentiate held-out mean loss in each window with respect to its initial parameters.
- Use the pinned binomial control, a greedy split ending the prefix at the largest batch among feasible binomial cuts, and a C implementation of the Study 016 stack-split recurrence weighted by batch length. The last minimizes example visits in that schedule class. Length omits fixed per-step overhead. No elapsed-time optimality follows.
- The C version handles 1–128 steps, one to eight slots, integer weights 0–10,000 and zero rent. Compare both the price and complete instruction sequence to Python for 300 deterministic cases and every measured block. Check the live stack and visits against an independent profile.
- Each timed schedule matched the full-storage loss and gradient exactly. The reverse pass uses analytical Hessian-vector products. An independent forward computation with central differences in a fixed unit direction produced absolute discrepancies below 1e−11 for all windows. This is a directional check, not a test of each coordinate.
- Time nine rotations per block. Sum matching repeat indices across eight blocks, then take the median. Each total includes plan construction, instruction conversion, the initial pass, recomputation, validation and reverse steps. Exclude compilation, loading, grouping, warm-up, correctness checks and optional common feature setup. The script sets single-thread environment variables. Tested with arm64, Python 3.12.12, NumPy 2.3.5, Apple clang 21.0.0 and Node 26.12.1.

## Reproduction

Obtain the original archive from [GroupLens](https://grouplens.org/datasets/movielens/100k/) subject to its [research terms](https://files.grouplens.org/datasets/movielens/ml-100k-README.txt). No ratings are redistributed. SHA-256 must be 50d2a982c66986937beb9ffb3aa76efe955bf3d5c6b761f4e3a7cd717c6a3229.

In the standalone package, run the following from the extracted directory. The results folder preserves the three recorded runs. The second command reads them without the dataset or NumPy.

```sh
sh run.sh /path/to/ml-100k.zip
python3 -B summarize.py results/*.json
python3 -B summarize.py linear.json stream.json cached.json learned.json synthetic.json
```

From a source checkout with the Study 016 commit available and ml-100k.zip in the current directory, these commands independently run the rating tests.

```sh
ref=7a16d17bc4947d787af4f253b10ca85c4164d29e
mkdir -p study
git show "$ref:crease/universal/weighted.py" > study/weighted.py
git show "$ref:crease/transfer/adjoint.py" > study/adjoint.py
cc -O3 -std=c11 -Wall -Wextra -fPIC -shared crease/signals/ratings-plan.c -o planner.so
for mode in linear stream cached learned; do
    python3 -B crease/signals/ratings.py study ml-100k.zip "$mode" planner.so > "$mode.json"
done
```

The bundle also includes weighted_bench.py, adjoint_slots.mjs, adjoint_binomial.mjs and construction/slots.mjs from the same commit for the synthetic replay. The next useful comparison is against an established heterogeneous checkpointing implementation at a measured total memory ceiling, including planning, data transfer and temporary allocations.

**Data acknowledgment.** MovieLens 100K, GroupLens Research Project, University of Minnesota. F. Maxwell Harper and Joseph A. Konstan (2015), [The MovieLens Datasets. History and Context](https://doi.org/10.1145/2827872). Research use only under the linked conditions. No endorsement is implied.
