# Why holding out a period can give a misleading test

**14 December 2026.** Changing four training periods by just one sample moved the advantage on unseen synthetic repetitions. The effect also appeared on real electricity readings sampled at different rates. Simple predictors still had lower absolute loss on the meter data. The practical recommendation is to check for short multiples across the training and evaluation sets whenever testing generalization to new periods.

## What was frozen

[The primary design](PLAN.md) was committed at 6614c8b before training. We ran four paired seeds and eight causal rotary Transformers with 298,177 parameters each. The [earlier experiment](../pairs/README.md) used 66,817 per Transformer. Both experiments use a 256-bit context. Each new model saw 11,468,800 synthetic training bits, with a fresh template per frame and an independent flip probability of 1/32. All period slots plus an eighth slot of fair bits were equally likely. No real data entered training.

| Curriculum | Shared periods | Other periods | Test periods with doubles |
|---|---|---|---|
| A | 16, 32, 64 | 40, 55, 71, 88 | 20, 44 |
| B | 16, 32, 64 | 39, 56, 72, 87 | 28, 36 |

The curricula have equal mean, second moment and odd-period count. Within each seed, initial parameters and all random draws were shared. Only period assignments changed. No complete evaluation frame matched a training frame. Final checkpoints passed CPU reload and prefix causality checks. There were 90,832 evaluation frames, 87,208 unique. We reused identical frame scores and restored their full multiplicities before averaging. Independent CPU recalculation on 32 whole units agreed within 0.00000008 bits per bit.

## How to read the result

Let Δ be mean loss under B minus mean loss under A. The planned interaction is average Δ at 20 and 44 minus average Δ at 28 and 36. Half the interaction is the mean reduction in loss when a test period's double appeared in training. A positive value means the exposed curriculum helped. The units are bits per target bit. A fair coin costs 1. The following are predictive losses, excluding model storage.

| Test | Double present | Double absent | Advantage | 95% interval for advantage |
|---|---:|---:|---:|---:|
| Synthetic repetitions | 0.47392 | 1.01448 | 0.54056 | 0.53899 to 0.54212 |
| Real meter readings | 0.71549 | 0.79882 | 0.08333 | 0.07629 to 0.08985 |
| Shuffled time of day | 0.87947 | 0.88012 | 0.00065 | 0.00022 to 0.00108 |

All four seeds agreed on direction for synthetic repetitions and real meters. The real advantage minus its time-shuffled counterpart was 0.08268 (0.07575 to 0.08927). The shuffled effect was small and changed sign across seeds, despite its descriptive interval excluding zero. The intervals come from 2,000 paired resamples over synthetic files or whole clients, after averaging seed losses. Clients share a calendar and may be dependent. The intervals condition on these models and dates.

| Samples per day | Meter A | Meter B | First-order KT | 128-lag predictor |
|---|---:|---:|---:|---:|
| 20 | 0.685 | 0.849 | 0.580 | 0.627 |
| 28 | 0.779 | 0.705 | 0.534 | 0.597 |
| 36 | 0.809 | 0.725 | 0.504 | 0.573 |
| 44 | 0.747 | 0.759 | 0.479 | 0.545 |
| 52 | 0.828 | 0.877 | 0.458 | 0.522 |
| 60 | 0.763 | 0.761 | 0.442 | 0.501 |
| 96, native | 0.820 | 0.833 | 0.394 | 0.444 |

**Limits.** The preselected controls were imperfect. A also beat B by 0.04943 on real 52, even though neither saw its double. The fair synthetic control favored B by 0.00033 and its interval narrowly missed zero. Thus the intervention identifies a difference between two training distributions. It does not uniquely identify a learned circuit. The advantage on the four selected real periods averaged 0.08333, but the exposed models still lost by 0.19122 to a first-order predictor and by 0.12991 to a mixture over lags 1–128. This tests binarized load prediction within frames. It provides no evidence of improved numerical demand forecasts, large language model capabilities or realized storage savings.

[All 21 rows with seed scores](levels.csv) · [interactions and intervals](contrast.csv) · [training logs and per-unit scores](reference).

## A small predictor worth testing further

After seeing the first seed comparisons, we tried [a causal mixture](exploratory.py) of a first-order Krichevsky–Trofimov (KT) predictor and 127 variants that condition on the previous bit and one lagged bit. Every 256-bit frame starts afresh. The first-order component receives half the prior, so the price of adding the others is at most one bit per frame relative to first order. No clock or period is given. At native cadence its 2014 loss was 0.37289 versus 0.39412 for first order. [Exploratory measurements](exploratory.csv).

We then [froze a check](HOLDOUT.md) in commit 8acb820 before scoring the same clients a year earlier. On the held-out dates the mixture cost **0.34408 versus 0.36158** for first order, a 4.84% reduction. The paired loss difference was 0.01750 (0.01543 to 0.01967). With the same eight fair initial bits for each method the margin was much smaller against stronger models. The mixture scored 0.36077 versus 0.36248 for the depth-eight context tree and 0.36391 for the mixture over orders zero through eight. The gain over the tree was 0.00171 (0.00040 to 0.00278). [Holdout table](holdout.csv). This result is specific to the dates, binary representation, resets and baseline choices. No speed comparison was made. The next check should use a new provider and longer contexts.

## Data and reproduction

Artur Trindade (2015), [ElectricityLoadDiagrams20112014](https://doi.org/10.24432/C58C86), UCI Machine Learning Repository, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Only derived scores are distributed. For each year, use all 370 channels over the final 96 days in row order. The first 32 days fix a median per channel, and the next 64 days are scored. Threshold strictly above that median. Two constant test channels remain in the 2014 data. For the resampled tests take the center sample of each daily bin, with the later reading at ties. The permutation control shuffles a day's native slots before selecting bins. See [the data code](dataset.py) and [checksums](reference/checks.json).

From this directory with Python 3.12.12, PyTorch 2.15.0 and NumPy 2.3.5, install the prior requirements in a virtual environment. Use a fresh result directory. The first check uses the saved score tables and does not need the UCI file. The full run trains eight networks from scratch. Use DEVICE=mps on compatible Apple hardware to reproduce the original backend. The default CPU run may be slow. Floating-point scores and training can differ across backends.

```sh
python3 -m pip install -r ../pairs/requirements.txt
python3 -B check.py
curl -fLsS https://archive.ics.uci.edu/static/public/321/electricityloaddiagrams20112014.zip -o /tmp/crease-loads.zip
sh run.sh /tmp/crease-loads.zip /tmp/crease-cadence
```

The downloadable package includes the eight trained checkpoints under model at its root. From this directory in that package, the following commands check 32 complete units on CPU and then rescore everything without retraining.

```sh
python3 -B check.py /tmp/crease-loads.zip ../../..
sh run.sh /tmp/crease-loads.zip /tmp/crease-rescore ../../../model
```
