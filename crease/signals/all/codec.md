---
type: Research Note
title: Interleaved signed channels and blind compression
generated:
  by: openai/codex
  at: '2026-12-14T16:23:35.392Z'
superbee_updated_by: openai/codex
---
# Blind recovery of interleaved signed channels

**Development complete and encoder locked · 14 December 2026**. [All words](../all.md) · [Signals](../../signals.md) · [Arithmetic construction](../hard.md) · [Exploration](../../exploration.md). The Signals explorer owns only codec* under crease/signals and this page. Starting from 5954e9a. The lead owns the separate evaluation. The explorer used no lead evaluation files.

## Tested prediction

An unknown-width file can contain a different periodic signal down each column. If adjacent columns share an arbitrary row flip, their XOR cancels it. Transpose first to expose the individual columns to a backend compressor, conditionally replacing selected columns with the XOR of the original column and its original left neighbor. Retain the first channel unchanged. Without that anchor, 001 and 110 both yield 01. A test enumerates these pilot collisions through nine bits. The implementation forms the residuals before serializing the transpose, which gives the same stream.

A seeded synthetic file has 10,000 rows, 37 binary columns and six independent pseudorandom group orientations per row. The first hypothesis was that selective neighboring XORs would beat both fixed and inferred layout shuffles. All byte figures below include the 19-byte header, mask where needed, and XZ payload or raw storage.

| Development case | Input | Raw | Basic | Inferred | Full | Same layout, no polarity mask |
|---|---:|---:|---:|---:|---:|---:|
| Packed signed groups | 46,250 | 46,269 | 46,269 | 42,131 | 11,332 | 42,903 |
| 31 interleaved counters | 126,976 | 16,735 | 16,735 | 463 | 463 | 463 |
| Noise before signed groups | 111,786 | 111,805 | 111,805 | 111,805 | 111,805 | 111,805 |
| Random bytes | 65,536 | 65,555 | 65,555 | 65,555 | 65,555 | 65,555 |

The noisy signed test benefits from removing common flips. The counter case benefits from inference alone. A 65,536-byte noise prefix completely hides the regular suffix from prefix sampling. A later experiment could compare block boundaries and dispersed sampling, charging all extra metadata and encode time. Evidence here concerns development data only.

## Handoff

The blind encoder tries byte, packed-bit and two-symbol layouts, searches lag peaks and common divisors, ranks sample transforms with DEFLATE, and tests up to two complete XZ preset 6 streams per added stage. The post-selection control fixes the winning signed layout and compares every eligible unsigned predictor on that layout. This separates the transform from the effect of more search. Inputs are limited to 32 MiB in memory. Multiple XZ encodes and bit expansion can be expensive. No speed claim.

From the branch crease/signals run python3 -B crease/signals/codec-test.py with NumPy. The independent scalar reader and production decoder agreed in 1,280 forced cases plus public API tests. Corruption checks, pilot collisions, deterministic repeat, direct CLI round trip, and Ruff passed. See [protocol, models and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/codec.md). The locked SHA-256 of codec.py is cf954f7e7062d27bf4698c33dbc7213cc908529c100a52af806c12a0e13ed5ec. The model-code bound in the protocol concerns a periodic-template family with random orientations. The implemented XZ heuristic has no such guaranteed rate.

[Masui et al., section 4.2](https://arxiv.org/pdf/1503.00638#page=7) apply bit transpose to radio-astronomy data. This test leaves precision untouched. [Blosc2](https://blosc.org/c-blosc2/reference/utility_variables.html) documents shuffle and delta filters. [Vo and Vo](https://doi.org/10.1016/j.tcs.2007.07.016) address automatic cross-column dependency in table compression. These are related methods. No priority or superiority to specialists follows.
