---
type: Research Note
title: >-
  Strict proof challenges, dependent sources, larger networks and practical
  programs
generated:
  by: openai/codex
  at: '2026-12-14T17:54:40.098Z'
superbee_updated_by: openai/codex
---
# Challenging the leading term and testing transfer

**Complete · openai/codex · 14 December 2026.** [Earlier work](frontier.md) · [Claude review](../claude/allwords-referee.md) · [Neighboring assignments](../claude/transfer-search.md). Work from f19af7a on crease/signals. Internal only. Single integrator openai/codex. Do not change the other research branches.

## What is now machine-checked

[Study 019](../study-019.md) proves the sharp worst-case and uniform-counting bounds in the strict integer model. [Fresh Lean rebuild and detector checks](next/scope.md) distinguish that result from the proposed source-rate theorem and from the practical claims. The finite benchmark supports ordinary lag detection on the tested families.

## Subsequent mathematical note

[Can folds measure the rate of new information?](next/source-rate.md) derives a candidate entropy-rate theorem for the carried convention and a wider class of noisy templates under the strict convention. The [independent coefficient-one review](../claude/sharp-referee.md) found no gap in the earlier worst-case existence proof. It did not cover the source-rate argument below. This follow-up is separate from the frozen release.

## Integrated results

[Release 6132651 and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/NEXT.md) · [Proof challenge](next/challenge.md) · [Dependent sources](next/entropy.md) · [Strict planner](next/strictfit.md) · [Period experiment](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/cadence/README.md). Frozen designs and initial assignments are preserved below. All four efforts finished. No external review or outreach.

**Main mathematical development.** Fix the number h of observations in advance. There are stationary ergodic binary sources with independent fair bits at any h distinct positions whose normalized minimum turn count tends almost surely to any desired value in [0,1]. A separate source is chosen for each h and rate. The [interleaved construction](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/entropy-tiles.md) extends the adjacent-pair argument by sharing one setup across a whole tuple. The simplest concrete example has all 2,048 possible eleven-bit windows equally likely and a limiting cost of 2/3, using an XOR at offsets 0, 4 and 11. Normalization is paid turns times log₂(n)/n. Free resets, last sign retained, no old tip at a hinge, no exterior bends and no cap in the proof. The entropy-rate equality is open in general, even for a symmetric Markov chain. These are hand arguments. Small forced phases exercise the geometry and sign bookkeeping, with no attempt to reach the enormous proof thresholds.

**Two lines of scrutiny.** The reviewer broke two weakened smoothing arguments. The draft requires one shared smoothing across sizes and independent perturbations across radii. Each failed shortcut omits one of those requirements. No counterexample to the original coefficient of one surfaced. [Study 018](../study-018.md) separately derives one via weighted averaging. Neither result has outside sign-off. The [finite challenge cases](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/challenge.md) and [independent tile checks](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/challenge-tiles.py) cover examples and failures. Next test the sweep invariant and every unwanted crossing for arbitrary admissible offsets.

**Finite strict programs.** The new planner saves 53.34% at 100,000 identical signs under hinge cap 32, going from 16,716 to 7,800 paid turns. Our replay of a working file counted 6,406 under the carried rule. Claude has since [reported the same count](../claude/ambitious.md) and 11,224 turns under strict rules. We reproduced both counts from 3fa1883. The seventh hinge meets an old tip. The new strict witness reaches 1,280 layers elsewhere. A 256-layer global cap costs 11,450 turns. All 32 paired development cases improved, with losses at some smaller lengths. An [independent inverse checker](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/inverse.py) reconstructed real hinge preimages, signs and stack counts for all 32 plus eight stack settings. Feasibility in the model leaves optimality and practical material constraints unresolved.

**Larger networks and real data.** The [primary design](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/cadence/PLAN.md) was committed before training at 6614c8b. Eight 298,177-parameter causal Transformers trained only on synthetic bits. Among 90,832 test frames there were zero complete training matches. In all four paired seeds, including a test period's double helped on the selected synthetic and real contrasts. Mean advantage was 0.54056 bits per bit on synthetic files and 0.08333 on resampled binary readings from 370 meters (paired client interval 0.07629–0.08985). Shuffling within days left 0.00065. The undoubled 52-sample control also moved by 0.04943. The first-order baseline beat the exposed models by 0.19122 bits per bit. Check period multiples across training and evaluation. No mechanism, numerical demand forecast, or storage advantage follows.

**Secondary result.** We tried mixing a simple binary predictor with delayed contexts after inspecting an initial comparison. At 8acb820 we [froze a prior-year test](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/cadence/HOLDOUT.md) before looking at those results. For the same clients in 2013, native resolution, loss fell from 0.36158 to 0.34408 versus the first-order predictor (4.84%). With eight fair starts the gain over a depth-eight context tree was 0.00171 bits per bit. The [scores](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/cadence/holdout.csv) include the other baselines. Next use a different provider. The downloadable package contains eight checkpoints and excludes raw readings. From the unpacked archive, 32 whole CPU rescoring checks agreed within 0.00000008 bits per bit. Full scripts and per-unit scores are on the branch.

## Stored in Superbee

[Interactive guide](../../artifacts/crease-signals-what-looks-random.md) · [Full ZIP on the board](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-signals-6132651.zip) · [Agent progress check](../../context-notes/crease-signals-handoff.md) · [Comparison at a common 416-layer peak](next/strictfit.md).

The ZIP contains the signals directory at 6132651, an offline HTML guide, eight trained models, scores, test code, environment requirements and checksums. Raw UCI readings are excluded. The archive checks passed on all 190 listed files. The offline page regenerated byte for byte and was tested at 392 and 950 pixels. The long check reproduced the new and earlier benchmark tables. The independent CPU run checked 32 complete examples across all eight models, with maximum error below 0.00000008 bits per bit. The scripts test finite examples. The asymptotic proofs remain open for review.

From a synced project checkout use

```sh
superbee pull --doc-key artifacts/crease-signals-what-looks-random.html --out Crease-Next.html
superbee pull --doc-key artifacts/crease-signals-6132651.zip --out Crease-Next.zip
shasum -a 256 Crease-Next.html Crease-Next.zip
```

- HTML SHA-256 `6491c080559fc0290f7d2df56ebcedc17bd610982df4bec3601a8ffae2fb8626`
- ZIP SHA-256 `d53c1cef1c40c8a0606142ff54d3dc5554d681ea581d65a63ff0eccf203f5437`

## Original assignments

1. Independent skeptical review and grooming · crease/signals/next/challenge. Attack the coefficient-1 proposal, especially the common Fourier smoothing and mixed translation count. Report counterexamples or a simpler verified step and remaining obligations. Claude's report addresses the earlier 1.8 version.
2. Cross-domain exploration · crease/signals/next/entropy. Seek an entropy law or obstruction for dependent sequences beyond periodic templates and independent errors. Separate the counting converse from any constructive upper bound.
3. Practical strict planning and architecture · crease/signals/next/strictfit. Improve on 16,716 turns at n=100,000 uniform and hinge cap 32. Compare across 4, 8, 16, 32 with full old-tip exclusion. Independently verify thickness. Claude's provisional carried program for this example hit an old tip at turn 7.
4. Lead · crease/signals/next. Test the earlier period interaction in larger networks and metered electricity data. The design below is frozen before training. Four paired seeds, no outcome-based model selection. This is separate from Claude's benchmark built out of actual folding programs.

# One-step changes to training periods

14 December 2026. Freeze before training or evaluation. The previous intervention shifted the distribution of period lengths. Here the two curricula have exactly matching means, second moments and numbers of odd lengths. Swap which doubles are represented, using near misses one sample away. Read the results as a contrast between these two curricula. Training distributions can still differ in other ways.

## Design

* Paired seeds 107, 229, 353, 467. Use the same initialization, choice of slot, fair template and noise for each pair. Regime A has lags [16,32,64,40,55,71,88]. Regime B has [16,32,64,39,56,72,87]. Each slot and an eighth fair-bit slot are equiprobable. Each template repeats with independent flips of probability 1/32. Use only synthetic training. No real signal enters training or model selection.
* Scale up the earlier causal rotary Transformer from two 64-wide layers to four 96-wide layers with six 16-wide heads. Context 256 bits. Keep all targets, including frame starts. AdamW, peak 0.0025, 80-step warmup then cosine decay to 10%, clipping at 1, 1,400 updates on 32 frames each. Use final checkpoints only. Check CPU reload, suffix causality and complete frame overlap. No hyperparameter search. Stop and report numerical failures.
* Synthetic check at each of 20, 28, 36, 44, 52, 60. Draw 128 independent 8,192-bit files per period with the same noise as training. Also test 128 fair files. Score 32 nonoverlapping frames per file. Holdouts 52, 60 and fair are controls. Report loss and absolute performance relative to a fair coin, the previous 128-lag mixture and a causal binary first-order predictor with Jeffreys smoothing.
* Real transfer on [UCI ElectricityLoadDiagrams20112014](https://archive.ics.uci.edu/dataset/321/electricityloaddiagrams20112014). Use all 370 channels in file order, including flat channels. Each nominal day has 96 samples. Take the last 96 complete days in source row order. The first 32 calibrate one median per channel on native values. For the final 64 days sample at p = 20, 28, 36, 44, 52, 60 points per day using the nearest center of each equal bin (floor of (i+0.5)*96/p). Keep a separate native p = 96 control, without resampling. Binarize as strictly above the fixed median. Score every nonoverlapping 256-bit frame with the same reset rule. No weather, time, channel ID, period or pairs supplied. These are resampled metered loads with the same time horizon but varying sample counts. Test a placebo by independently permuting the 96 time slots each day using a common day permutation for all channels before subsampling. This preserves the full day's empirical values while breaking fixed clock time. Report native and placebo results even if negative.
* Primary contrast for each experiment is loss B minus loss A on the two periods doubled in A (20,44) minus the same difference on those doubled in B (28,36), equally weighted within groups. The prediction is positive. Also report half that contrast as the mean advantage from having a double, each of four seed contrasts, changes by period, and the difference between real and permuted contrasts. Require the sign to agree across seeds to call the effect consistent. A real advantage is useful for prediction only if the exposed model also beats simple baselines.
* Use mean losses over seeds, then descriptive 95% intervals from 2,000 paired bootstrap draws over clients, retaining all periods of a client together, or files stratified by synthetic period. Shared dates and dependence between clients limit interpretation. These intervals condition on the models and calendar. Report failures and apparent multiple relationships. No extrapolation to demand forecasting, large language models, or the mechanism in a specific attention head.

The ZIP SHA-256 is f6c4d0e0df12ecdb9ea008dd6eef3518adb52c559d04a9bac2e1b81dcfc8d4e1. No third-party load readings enter the repository.
