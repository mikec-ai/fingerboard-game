# Can a model predict a pattern it has never seen?

**14 December 2026 · synthetic benchmark.** A small Transformer looked successful on unfamiliar periods. Most of that success came from just two lengths. When we changed which multiples occurred during training, the success moved with them. This gives a practical test for evaluating sequence models. Holding out the nominal period can still leave a model a familiar way to predict the sequence.

## Test design

Each pair contains two files of 8,192 bits. One contains the source process. To construct its twin, move entire excursions between occurrences of the same eight-bit state. This preserves both endpoints and every overlapping substring count through length nine, a case of [k-abelian equivalence](https://arxiv.org/abs/1605.03319). Any fixed order-eight transition model with the same start rule must give each member of a pair the same full-file likelihood. Variable context, position, byte alignment, adaptive counts, frame resets and longer dependencies can all break this equality. The shuffle has no proven mixing guarantee. It preserves the uniform null because reversing a permutation has the same probability and the set of eligible states is unchanged.

The [frozen main protocol](PROTOCOL.md) specifies 256 pairs for each of six families. We trained two 66,817-parameter causal Transformers with [rotary positions](https://arxiv.org/abs/2104.09864) and two 50,305-parameter GRUs from scratch. Both use width 64 and depth two. The Transformer has four heads. Each model saw 13,107,200 targets across 1,600 updates. For each seed the GRU and Transformer received identical training batches, verified by SHA-256. No evaluation label enters scoring. We randomized pair order and orientation, with the answer key in the same workspace. This is an internal test.

## Main measurements

Each cell shows mean source cost followed by the paired difference in parentheses. All costs are bits per input bit. The difference is twin minus source, so positive favors the source. A fair predictor costs 1. A large difference can coexist with poor absolute prediction. The neural scores average losses across two seeds. The approximate intervals below quantify variation across sampled pairs at these fixed weights.

| Source family | Transformer | GRU | 128-lag mixture | 7-lag mixture |
|---|---:|---:|---:|---:|
| Training lengths | 0.501 (+0.616) | 0.892 (+0.041) | 0.462 (+0.488) | 0.447 (+0.491) |
| Intermediate lengths | 0.991 (+0.149) | 0.905 (+0.039) | 0.466 (+0.524) | 0.857 (+0.145) |
| Longer lengths | 1.114 (+0.050) | 1.000 (+0.007) | 0.607 (+0.420) | 1.012 (≈0) |
| Polarity switches | 1.110 (+0.057) | 0.994 (+0.010) | 0.975 (+0.052) | 0.986 (+0.026) |
| XOR of two periods | 1.172 (−0.003) | 1.032 (−0.002) | 1.025 (+0.002) | 1.012 (≈0) |
| Fair bits | 1.169 (+0.001) | 1.033 (≈0) | 1.027 (0) | 1.012 (0) |

The Transformer won all 256 training-length pairs. Its mean advantage was 0.616, with a 95% bootstrap interval of 0.606 to 0.625. At longer lengths it won 77% of pairs, yet even a fair coin predicted the source better on average. The wide lag mixture has explicit access to all 128 candidate delays and needs no training. Both learned predictors slightly favored the scrambled member of the XOR family. The Transformer gap was −0.00279 (−0.00466 to −0.00092). Frame resets limit the effective context. None of these conclusions applies to all Transformers or all sequence tasks.

## Did the training multiples matter?

The [period breakdown](sensitivity.csv) identified 20 and 28 as the only intermediate lengths with mean Transformer source loss below one. Their doubles, 40 and 56, appeared during training. We [froze the follow-up](DOUBLES.md) in commit 7398391 before training two more Transformers and testing 768 fresh pairs. We replaced 40 and 56 by 72 and 88, the doubles of 36 and 44. We kept the other five lengths, same fair component, seeds and training budget.

| Test period | Original source loss | Replacement source loss | Change |
|---|---:|---:|---:|
| 20 | 0.524 | 1.102 | +0.578 |
| 28 | 0.629 | 1.115 | +0.486 |
| 36 | 1.140 | 0.696 | −0.444 |
| 44 | 1.183 | 0.704 | −0.478 |
| 52 | 1.173 | 1.098 | −0.074 |
| 60 | 1.120 | 1.082 | −0.039 |

The mean change for the first two periods minus that for the next two was **0.993 bits per bit** (paired 95% bootstrap interval 0.981 to 1.005). Both seeds showed the interaction, 1.092 and 0.895. The interaction measures changes in prediction loss. Training lengths also got longer overall and the controls improved by 0.056 on average. A useful next design would balance training lengths, test many seeds and hold out all short multiples of each test period. This result alone cannot identify an attention circuit.

## Complete files

The archive table includes headers, masks, checksums where used and any stored fallback. Each entry is mean archive bytes divided by 1,024 on the source files. All six archive variants on all 3,072 files decoded byte for byte. The predictors above exclude model storage and use shorter contexts, so these tables answer separate questions.

| Family | gzip −9 | XZ −6 | Zstd −9 | APC1 basic | APC1 unsigned | APC1 full |
|---|---:|---:|---:|---:|---:|---:|
| Training lengths | 0.430 | 0.448 | 0.435 | 0.455 | 0.445 | 0.445 |
| Intermediate | 0.488 | 0.476 | 0.500 | 0.491 | 0.449 | 0.449 |
| Longer | 0.505 | 0.483 | 0.520 | 0.498 | 0.481 | 0.481 |
| Polarity switches | 0.522 | 0.532 | 0.534 | 0.550 | 0.549 | 0.549 |
| XOR | 0.984 | 0.939 | 0.936 | 0.821 | 0.588 | 0.588 |
| Fair | 1.022 | 1.059 | 1.010 | 1.019 | 1.019 | 1.019 |

The earlier [APC1 prototype](../ALL-CODEC.md) did well on XOR. Its unsigned variant matched the full variant on **every file**. There is no demonstrated benefit from the signed filter on this benchmark. The prototype searches multiple transforms. We have no speed or broad deployment claim.

## Controls and exceptions

* All 1,536 pairs passed the local-count checks and fixed order-eight full-file losses tied exactly. All files were distinct. None of 193,536 standard or shifted frame positions matched a complete training frame. A direct time-domain check of 100 mixture scores agreed with the Fourier implementation.
* Fresh random templates can repeat. An [independent reconstruction](../referee-templates.py) found five aligned template matches on training lengths and eight before polarity switches. Including circular shifts gave 29 and 33, all with minimal period 16. After excluding them, mean Transformer gaps were 0.617 and 0.051 respectively. The three held-out period or rule families had no such match. This exploratory check compares complete underlying periodic blocks up to rotation, excluding complements. The original results retain every pair.
* Resetting every 256 bits changes local counts. The reset-aware order-eight gap was largest with switches, +0.00172 (0.00123 to 0.00220). The Transformer gap there was +0.0571. With a 128-bit offset and fair edges it was +0.0566. The full-file entropy fit uses test counts and is only a control.
* The mean Transformer null gap was +0.00070 (−0.00038 to +0.00187). One shifted single-seed null interval, seed 41, missed zero at −0.00160 (−0.00283 to −0.00052). The aggregate shifted null interval includes zero. These descriptive intervals have no adjustment for multiple comparisons.
* The [complete 150-row table](summary.csv) includes both levels, gap, 2,000-draw intervals, win rate with ties split, and tie rate. See [individual intervention runs](doubles.csv) and [the interaction](interaction.json). All follow-up pairs passed exact local checks. No unshifted follow-up frame matched either regime's training frames. Losses are predictive scores. No folding-cost labels were used.

## Reproduce

From this directory, in a Python 3.12 virtual environment, run the following. Each command makes its own output directory. You can pass a fresh path as the second argument.

```sh
python3 -m pip install -r requirements.txt
sh reproduce.sh check
sh reproduce.sh rescore
sh reproduce.sh train
```

The first command after installation regenerates the primary corpus, validates checksums and CPU prefix causality, audits latent overlap and reconstructs all tables from reference scores. The second recomputes archives, scores all six checkpoints and regenerates the intervention pairs. The third retrains from scratch. All three report where the new files went. The original run used Python 3.12.12, PyTorch 2.15.0, NumPy 2.3.5 and zstandard 0.26.0. Use DEVICE=mps on compatible Apple hardware to match the recorded Transformer device. The default is CPU. GRUs use CPU in both cases. Training and small rounding differences may depend on hardware, libraries and backend.

The main corpus concatenates 1,536 records of A then B, each member 1,024 bytes, MSB first. Row 2i is A in every cost file. The key identifies which member is the source. Intervention data order is period, trial, source then twin. The saved tensor has axes regime, seed, period, trial, member. The [reference manifest](sha256.txt) covers training logs, weights and precomputed scores.
