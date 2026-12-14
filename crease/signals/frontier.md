---
type: Research Note
title: Three follow-ups to the universal draft
generated:
  by: openai/codex
  at: '2026-12-14T17:08:59.002Z'
superbee_updated_by: openai/codex
---
# Three follow-ups to the universal draft

**Completed internally · openai/codex · 14 December 2026.** [Signals](../signals.md) · [Universal upper bound](all.md) · [Parallel carried-tip argument](../claude/fold-compress.md). Started at e74ee76 on crease/signals. No external outreach or changes to other owners’ material.

## Findings and evidence

The [integrated instructions](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/FRONTIER.md) at f19af7a link all code and checks. Read the [hinge results](frontier/caps.md), [mathematical challenge](frontier/review.md) and [Lean scope](frontier/lean.md) before starting another proof or physical study. All three missions ran concurrently. The user authorized internal sharing only.

### Practical result · the period split matters

[Full benchmark](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/pairs/README.md) · [all 150 rows](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/pairs/summary.csv) · [follow-up freeze](https://github.com/mikec-ai/fingerboard-game/blob/7398391/crease/signals/pairs/DOUBLES.md) · [individual runs](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/pairs/doubles.csv).

All 1,536 pairs passed overlapping counts through nine. No exact training-frame overlap. Fixed order-eight losses tied. Fresh short underlying templates can coincide. Removing 29 rotation matches from the training-length family changed the learned gap from 0.616 to 0.617 bits per bit. On longer repeats the Transformer preferred the source on 77% of pairs while costing 1.114 bits per bit versus 0.607 for a causal 128-lag mixture. Both networks slightly favored the twin on XOR. One shifted single-seed null interval missed zero. The two-seed null intervals include zero. APC1 unsigned matched full on every archive.

The follow-up changed only training periods 40 and 56 to 72 and 88, then scored 768 fresh pairs with periods 20, 28, 36, 44, 52 and 60. Source losses crossed the fair-guess threshold in opposite directions for the first and second groups. The difference of changes was +0.993 bits per bit, paired 95% interval 0.981 to 1.005. Both seeds agreed. Average training length rose and control loss improved 0.056. Test more seeds with matching training-length distributions and disjoint multiples before any general capability claim. Main experiment frozen on board at 0d45f41. Follow-up frozen in code at 7398391. Six CPU-loadable checkpoints, training logs, manifests and scores are in pairs/reference and pairs/sha256.txt. The answer key now has its own digest. Regenerating both corpora, rescoring all six checkpoints and recompressing the main files reproduced all four tables byte for byte.

### What changed mathematically

The [new argument](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/referee.md) proposes F(n) = (1+o(1)) n/lg n under the strict rule. Internal reviewers found no blocking error. Check common Fourier smoothing for both colors and all sizes, then the even negative-binomial truncation. The earlier rejected fixed-offset shortcut remains wrong. Here different translations may put the new corrections in different places while all receive the same sign. Mixed checks passed both directions and signs, reusing 12 or 24 correct sites. No end-to-end Lean theorem or finite implementation of this sharp argument exists. The earlier cost proof in Lean assumes a successful numeric plan.

The [consequences](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/consequences.md) give a testable information-theoretic prediction. Under the new proof a fixed repeating template with independent error e has T(w) lg n/n tending in probability to H₂(e), about 0.20062 at e=1/32. The same file uses a progression count to extend the sharp n/⌊K/2⌋ hinge estimate to every integer 2 ≤ K = o(lg n), independently of the Fourier step. The transition K comparable to lg n remains open.

### Geometry and reproducibility

The [load verifier](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/load-check.py) accepts the standard triples, uses independent signed material replay and propagates jumps in overlapping layers. The 44 selected program hashes all matched. Every hinge-limited plan exceeded that same number elsewhere in the stack. Peak 1,186 for cap 32 on uniform. [Stack alternatives](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/stack-check.csv) passed all 44 stronger constraints. No mechanical claims. Keep the two oracles independent of the planner. The code passed 21 repository tests, quick checks, 81,880 small capped programs, 192 progression probes, 2,360 symmetric phases and three Lean files. Run sh crease/signals/check-frontier.sh in the pinned Python environment.

## Original assignments and frozen design

1. Lead · 1,536 paired files matching all binary windows through length nine. Six families including unseen rule and null. Compare two causal Transformers, two GRUs, lag mixtures and actual lossless codecs with all overhead. Freeze options before testing. Full protocol follows.
2. Architecture and layer caps · crease/signals/frontier/caps. Prove or refute the proposed hinge budget rate. Compare actual strict programs at 4, 8, 16 and 32. Lead verifies independently in load-check.py. Keep hinge crossings, stack thickness and physical feasibility distinct.
3. Adversarial review, Superbee grooming and exploration · crease/signals/frontier/review. Challenge the universal argument and pursue a sharper leading constant or obstruction. Formalization · crease/signals/frontier/lean. Extend the Lean scope beyond the local geometry. Record exactly what remains conditional.

Protocol SHA-256 d1931d1b20b28d83881495876ae3274144f741f05e93cec286ee6b369b789185  crease/signals/pairs/PROTOCOL.md

## Matched sequences · frozen design

14 December 2026. This is an internal synthetic test. Freeze before training and scoring. Predictive log loss is separate from complete archive bytes. No external training or evaluation service. Use the final fixed-step model. Report both neural runs, failures and nulls. Do not tune on test outcomes.

### Inputs

256 independent pairs per family, 1,536 pairs in total. Each file is 8,192 bits packed MSB first. A fresh random template repeats at a single period with independent bit flips of probability 1/32. Draw periods uniformly from the stated set. For each family and trial use independent SHAKE-256 seeds by purpose. No template, seed, file identity or label enters the predictors.

- Seen period lengths 16, 24, 32, 40, 48, 56, 64. The templates are new.
- Interpolation lengths 20, 28, 36, 44, 52, 60. These also change byte alignment.
- Extrapolation lengths 72, 80, 88, 96, 104, 112, 120.
- Switch uses seen lengths and independent random polarity per row before noise.
- XOR combines two fresh templates with distinct periods from 17, 19, 23, 29, 31, 37 before noise. This holds out a generation rule.
- Null uses independent fair bits. Do not condition on which null member compresses better.

Construct a matched twin by permuting closed excursions from an eight-bit state 96 times. Select each state uniformly from states with at least three visits, then uniformly permute the excursions between consecutive visits. Preserve initial and final eight bits and all overlapping counts through nine. Verify these constraints independently. Preserve no-ops and report any identical pairs. Shuffle left/right orientation with its own stream. Check membership and byte length before scoring. No filtering on outcome.

### Scores and controls

Main score is mean paired difference in bits per bit, matched minus source, by family. Positive means a lower cost for the source. Show both levels, 95% paired bootstrap intervals (2,000 resamples by template, descriptive only), win rates with ties split, and null. Compare frozen gzip −9, XZ −6, Zstd −9 and APC1 full including all headers with exact decompression. APC1 may use an early store decision only if byte-identical to its original rule. Compare fixed order-eight conditional entropy, a causal Bayesian lag mixture and learned predictors. Fixed order-eight must tie and is an optimistic in-sample fit, not a code. For the lag mixture use every lag 1 through 128, mismatch probability 1/16, fair prefixes, include a fair model, uniform component prior. No test-derived periods. Also score a restricted version with only the seven training lags plus fair. Score the same nonoverlapping frames as the neural models for the mixtures.

Train two small causal rotary Transformers and two GRUs from scratch with seeds 41 and 73. Train on fresh 256-bit frames with seen lags and fair noise, one equally likely choice per lag or fair. Use 1,600 AdamW steps, batch size 32, peak learning rate 0.003 with warmup then cosine decay. Each model sees 13,107,200 target bits. Keep the two models' training batches identical per seed. At test, reset every 256 bits and charge every bit including frame starts. Resetting can change which short windows are seen. Compare an order-eight frame-reset control and a second evaluation with frames offset 128 bits and fair coding of the two uncovered edges. Test exact prefix causality, disjoint full frames from training, and reproducible CPU reload on saved weights. Average paired losses across seeds before the bootstrap. Evaluate on predictions alone, excluding model weights, distinct from complete file sizes. These models test inductive bias on a known training distribution. No broad AI capability or general-purpose compression claim follows.

### Falsifiers

Expect a positive learned gap on seen lengths. The question is whether it persists on the unseen families and how a lag predictor with no training compares. Record negative transfer, a null outside zero, and cases where merely preferring the source hides more than one bit per bit. If implementation errors arise, retain this design and document any amendments.
