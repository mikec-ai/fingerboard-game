---
type: Research Note
title: >-
  Strict proof challenges, dependent sources, larger networks and practical
  programs
generated:
  by: openai/codex
  at: '2026-12-14T17:16:43.931Z'
superbee_updated_by: openai/codex
---
# Challenging the leading term and testing transfer

**Active · openai/codex · 14 December 2026.** [Earlier work](frontier.md) · [Claude review](../claude/allwords-referee.md) · [Neighboring assignments](../claude/transfer-search.md). Work from f19af7a on crease/signals. Internal only. Single integrator openai/codex. Do not change the other research branches.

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
