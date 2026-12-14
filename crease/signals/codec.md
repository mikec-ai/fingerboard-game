# A lossless test of interleaved structure

A standard compressor reading across a record can miss a pattern visible only down its columns. There is a second obstacle when entire fields change polarity. In the [folding construction](HARD.md), a group of signs can flip together as it is written. The encoder below has to discover useful structure from a file alone. It never generates the test pattern and never sees its parameters.

## An example small enough to decode by hand

Suppose three channels present either 001 or 110, depending on one hidden switch. Both have adjacent XORs 01. Dropping the first channel therefore destroys information. Keep it and replace the other two by adjacent XORs. The result is 001 or 101. Only the first output changes. After transposition, two of the streams are constant. More generally, a shared flip cancels because (a XOR f) XOR (b XOR f) equals a XOR b. A wrong guess about which channels share a flip may cost bytes, but the decoder can always undo it.

## Running the prototype

Python 3.10+ with NumPy and standard Python XZ support. No model, training corpus, dictionary or network required.

```sh
python3 -B codec-test.py
python3 -B codec.py c INPUT OUTPUT.apc
python3 -B codec.py d OUTPUT.apc RESTORED
cmp INPUT RESTORED
```

Use distinct paths. This is an in-memory experiment limited to 32 MiB of input. The command writes the selected output path. Bit expansions and multiple trial compressions can be expensive. This is a byte-count experiment for trusted test files. It provides neither a streaming implementation nor a performance or security guarantee.

Four cumulative modes are available through `--mode`. The function `trials(data)` returns all four actual archives in one run.

| Mode | New choices added to the preceding modes |
|---|---|
| raw | Store bytes directly or wrap an ordinary XZ preset 6 stream. |
| basic | Byte shuffle or bit transpose using widths based on 1, 2, 3, 4, 8 and 16 bytes. Allow byte differences modulo 256, previous-row XORs, and packing of two-symbol inputs. |
| unsigned | Add candidate strides inferred from repeated matches in raw units and adjacent XORs. These transforms still use only unmasked channels, optionally predicted from the preceding row. |
| full | Add masks that selectively replace columns by XORs with their left neighbors in the same row. |

The term *unsigned* refers to the archived prediction rule. Both adaptive modes use polarity-invariant statistics during stride discovery. For a stricter comparison, `matched(data, blob)` takes a signed winner's exact representation and width and tries every eligible unmasked predictor there, including plain transposition. It returns the original archive for other winners. Compare sizes only after checking the decoded bytes. This extra diagnostic lies outside the encoder's search budget.

The lag scan tests up to 4,096 offsets on at most 1,024 evenly spaced probes. For each raw or neighboring-XOR stream it retains six lags most different from the median match count and adds common divisors of high-scoring lags. Prefixes use at most 65,536 bytes in byte and two-symbol modes, 16,384 bytes in packed-bit modes. Bit order is a candidate. Mask selection compares per-column DEFLATE estimates of raw versus relative representation. Rank the sampled transforms with DEFLATE and actual mask lengths, then try up to two complete XZ encodings per extra mode. Retain the shortest complete archive, breaking ties in favor of earlier choices. Samples can miss good transforms. A win is relative to the tested search budget.

## What is actually stored

APC1 starts with a 19-byte little-endian header containing magic, original byte count, CRC32 over the original bytes, column count, unit representation, predictor, XZ flag and two optional alphabet bytes. A signed archive adds one packed mask bit per column, rounded up to bytes. The first bit must be zero. Each one replaces that column by its XOR with the preceding *original* column. Starting at the unchanged leftmost value, the reader recovers originals in order. Each unsigned predictor instead works down a column. With byte differencing, accumulating modulo 256 is the inverse. With XOR, accumulation uses XOR.

Transpose only complete rows. Append any remaining units in order. Bit units are packed most-significant-bit first on disk, with the original byte count determining the required bits. The compressed stream is self-contained. The raw fallback bounds expansion by 19 bytes. The independent scalar reader in codec-test.py reconstructs the same layout without NumPy transforms or the production decoder.

## Why a signed family is worth trying

Consider R rows of w bits. A fixed partition into g nonempty consecutive groups gives each group one independent fair orientation bit per row. Each column j has an underlying periodic binary sequence of period pⱼ. The observed bit is the underlying bit XOR the group orientation. For fixed sequences and partition the orientations generate exactly 2^(gR) distinct files. Looking at one known column per group suffices to recover every orientation. Consequently any prefix-free lossless description has expected length at least gR bits for these uniform orientations. This lower bound concerns the distribution, not one particular file.

There is a matching simple *model code* in the limit of long records down the page. Send self-delimiting R and w, a w-bit group-start mask, then each pⱼ in Elias gamma code followed by one period of pⱼ bits. Finally send the observed first column of every group, gR bits. The receiver computes each orientation by comparing its pilot to the pilot's periodic sequence. It can reconstruct all remaining columns. The excess over gR is at most

    O(log R + log w) + w + Σⱼ (pⱼ + 2 floor(log₂ pⱼ) + 1).

The excess is negligible relative to gR for fixed width and periods as R grows. This argument supplies an information benchmark. APC1 uses sampled inference, adjacent XORs and XZ, without access to the hidden templates. Adjacent residual periods can grow to the least common multiple of two template periods. No corresponding optimality bound is claimed for APC1.

## Development results and limits

The following are development examples, deliberately visible while building the prototype. The independent study lead owns the held-out evaluation. Each figure includes all archive bytes.

| Development file | Original | Raw | Basic | Unsigned | Full | Same layout without mask |
|---|---:|---:|---:|---:|---:|---:|
| 31 interleaved counters | 126,976 | 16,735 | 16,735 | 463 | 463 | 463 |
| Six random group flips across 37 bits, 10,000 rows | 46,250 | 46,269 | 46,269 | 42,131 | 11,332 | 42,903 |
| Random prefix followed by those rows | 111,786 | 111,805 | 111,805 | 111,805 | 111,805 | 111,805 |
| Random bytes | 65,536 | 65,555 | 65,555 | 65,555 | 65,555 | 65,555 |

The second example's uniform-orientation benchmark is 7,500 bytes in expectation if the 60,000 switch bits are genuinely independent. The fixture uses deterministic pseudorandom draws for reproducibility. Its count does not certify a minimum for that seed. The counterexample above it needs no polarity correction. Prefixing noise before the same signed records defeats prefix sampling entirely. An explicit next test would compare fixed-size blocks or multiple sampling regions while charging their full metadata and time.

The test script forces 1,280 filter and layout combinations including tails, both bit orders, multiple mask shapes, and short or empty inputs. It checks complement collisions through width nine and rejects selected corruptions. Results were collected with Python 3.12.12, NumPy 2.3.5 and zlib 1.2.12 on arm64. Compression decisions and sizes can vary with library versions.

## Related methods

[Masui et al., section 4.2](https://arxiv.org/pdf/1503.00638#page=7) describe bit transposition in radio astronomy. This experiment omits their precision-reduction step. [Blosc2](https://blosc.org/c-blosc2/reference/utility_variables.html) supplies established shuffle and delta filters. [Vo and Vo](https://doi.org/10.1016/j.tcs.2007.07.016) address automatic exploitation of column dependencies in tables. The theory comparison uses the standard [Elias integer code](https://doi.org/10.1109/TIT.1975.1055349). No claim of priority, optimality, or superiority to specialist codecs follows from these tests.
