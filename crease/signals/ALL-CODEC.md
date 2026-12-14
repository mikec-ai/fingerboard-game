# Does arithmetic structure save bytes on unseen files?

**Blind test · 14 December 2026.** The encoder could infer record width in a spreadsheet and in interleaved motion data. It helped on seven of 16 real files against all four preselected baselines. The nine losses include all of the ordinary text files in Canterbury. The original hypothesis about removing common sign flips remains unconfirmed on the real inputs.

## What was frozen

The [input manifest](all-freeze.txt) and [codec](codec.py) were frozen separately. The encoder developer used constructed data. The evaluation lead chose the unseen public files. The two participants shared a workspace, with separation by assignment. The test was internal. SHA-256 digests were 26502f2428fb4b345048a0348f109e104baf98cc8d9efb11f7722f9af44648d7 for the manifest and cf954f7e7062d27bf4698c33dbc7213cc908529c100a52af806c12a0e13ed5ec for the encoder. The published manifest omits a single trailing space on the first line. Adding it before the LF restores the frozen digest.

Each input was compressed independently. The codec has no access to the input's name, provenance or generator. Count every byte, including the 19-byte base header, masks and XZ framing. All four codec modes, the same-layout diagnostic and each external archive were decoded and compared byte for byte. Common deployment cost of the source and libraries is excluded for every method. This compares sizes only. APC1 runs several trials, uses NumPy, is limited to 32 MiB per input and can cost more memory and CPU than a single compressor call. Use it only as a research prototype for trusted data.

## Observed file sizes in bytes

| Inputs | Original | gzip −9 | XZ −6 | XZ −9e | Zstd −19 | APC1 |
|---|---:|---:|---:|---:|---:|---:|
| Canterbury, 11 files | 2,810,784 | 727,952 | 492,276 | 493,080 | 516,247 | 472,428 |
| MIT-BIH, three packed records | 5,850,000 | 3,773,696 | 2,696,136 | 2,696,672 | 3,200,371 | 1,907,153 |
| UCI HAR, two representations | 4,657,664 | 1,890,530 | 1,667,804 | 1,663,752 | 1,758,709 | 1,538,882 |
| Total | 13,318,448 | 6,392,178 | 4,856,216 | 4,853,504 | 5,475,327 | 3,918,463 |

The 19.27% total saving against XZ −9e is dominated by three packed signal files. It is a byte-weighted total over these files. We do not estimate a general compression rate from it. The Canterbury total alone improved 4.03% over XZ −6. That result depends on two files, especially kennedy.xls. [Full results, selected transforms and input hashes](all-bench.csv).

**Attribution matters.** The [method](codec.md) uses standard XZ after a reversible transformation. A basic selection of conventional shuffles and differences already reached 3,954,664 bytes. Adding inferred strides reduced that to 3,921,072. The full version saved 0.92% against basic across this set. The most useful contribution here is automatic selection of layouts.

- For the nine-channel motion data, APC1 found the 36-byte row width and took 1,029,571 bytes compared with 1,045,715 for basic and 1,144,664 for XZ −9e. The input was explicitly interleaved by the evaluator before testing.
- The real-input gain from enabling polarity in the search occurred entirely on ptt5. At its selected width, the best unmasked alternative took 38,295 bytes, **less** than the signed archive's 39,402. Thus the larger search found a better width but failed to demonstrate a benefit from sign cancellation.
- The constructed earlier [CRT word](HARD.md) took 1,392 bytes with signs, 3,747 in the same layout without a mask and 43,940 with XZ −9e. Its matched local-count twin took 94,911 bytes in APC1, worse than Zstd's 93,687. This is an intentionally related control from the development family. No result here certifies that particular twin's minimum folding cost.
- A **post hoc** [stronger control](all-delta.csv) gave XZ an informed delta distance at both levels. On kennedy.xls it reached 24,312 bytes, beating APC1's 31,687. Picking the smallest per file among all six external settings after seeing the answers gives 4,249,912 bytes versus 3,918,463 for APC1, a 7.80% difference on this set. The counterfactual picker pays no selection overhead. Data-specific codecs and tuned pipelines may do better.

## Reproduce

Use Python 3.12 with NumPy 2.3.5 or similar. The recorded tools were Apple gzip 487.40.2, xz 5.8.4 and zstd 1.5.7. Baselines used stdin, gzip −9n, XZ −6 and −9e, zstd −19, and single-thread settings on XZ and Zstd. Library or binary differences may change byte counts. Running all-bench.py without an argument exercises just the five diagnostic cases.

```sh
python3 -B codec-test.py
python3 -B all-bench.py /path/to/archives > reproduced.csv
python3 -B all-controls.py /path/to/archives > delta.csv
python3 -B codec.py c input.bin example.apc
python3 -B codec.py d example.apc restored.bin
cmp input.bin restored.bin
```

The script verifies each source archive's SHA-256. No original data are redistributed. Place the following in the archive directory if rerunning the complete benchmark, subject to each source's terms.

- [Canterbury Corpus](https://corpus.canterbury.ac.nz/descriptions/), [cantrbry.zip](https://corpus.canterbury.ac.nz/resources/cantrbry.zip), all 11 files unchanged.
- G. Moody and R. Mark, [MIT-BIH Arrhythmia Database v1.0.0](https://doi.org/10.13026/C2F305), PhysioNet, 2005. Use [100.dat](https://physionet.org/files/mitdb/1.0.0/100.dat), [101.dat](https://physionet.org/files/mitdb/1.0.0/101.dat) and [102.dat](https://physionet.org/files/mitdb/1.0.0/102.dat) unchanged. See T. Pollard et al., [PhysioNet as a global platform for biomedical research](https://doi.org/10.1038/s44360-026-00096-z), 2026. Only byte compression was evaluated.
- J. Reyes-Ortiz, D. Anguita, D. Ghio, L. Oneto and X. Parra, [Human Activity Recognition Using Smartphones](https://doi.org/10.24432/C54S4K), UCI, 2013, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Save the [archive](https://archive.ics.uci.edu/static/public/240/human+activity+recognition+using+smartphones.zip) as HAR.zip. The script takes 256 unmodified text rows and separately converts 512 test windows to time-major interleaved little-endian float32. Lossless recovery refers to those serialized bytes. Float conversion itself changes the original decimal representation.
