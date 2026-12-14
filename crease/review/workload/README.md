# Which cuts repay indexing?

One query asks whether all mandatory marks inside a consecutive piece can bend in the ideal all-layer model. Another asks how many sign completions work, their least additive price and how many achieve it. Both counts are returned as base-two exponents. A failure has no summary. Both endpoint marks drop out on a cut. The parent and prices stay fixed within a batch.

[All measurements](results.md) · [Frozen protocol in Superbee](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/011/workload.md) · [Study 010 method](../../frontier/README.md)

## Reproduce

Use Node 24.22.3 on Linux, from the repository root. The first command rechecks answers, input and archive digests, raw sample counts, the summary table, and selected independent oracles. It performs no timing. The remaining commands produce a separate fresh timing archive and table.

```sh
node crease/review/workload/check.mjs
node crease/review/workload/run.mjs > /tmp/new-workload.json
node crease/review/workload/table.mjs /tmp/new-workload.json > /tmp/new-workload.md
```

## Controls

- [corpus.mjs](corpus.mjs) freezes the xorshift32 streams and sample plan. Each 1,024-panel parent receives identical cut and price streams. Local widths run from 2 to 16 panels. Wide widths run from 256 to 768. Choose a width and then a valid left endpoint, resampling duplicate pairs. Prefixes of 1, 4, 16, 64, 256 and 1,024 are related workloads. Hard pins remain fixed and pay their price. Each price is an integer from 0 through 10.
- Nested uses symmetric dyadic widths with sparse paperfold pins. Punctured adds two conflicting pin pairs. Scatter draws each width independently from 1 through 8 with half of its signs free in expectation. These are fixed positive, mixed and failure-heavy workloads. Some geometries resemble earlier development families. There is no population estimate.
- Fresh decisions slice widths and signs, call [ordinal](../../mixed/ordinal.ts) and keep its verdict. This implementation also builds a move list. Guard first sums the requested lengths until reaching the parent width in panels. On reaching that threshold, a successful whole-strip probe makes every query true by restriction. If the probe fails or is skipped, it uses fresh decisions. Guard has no general shortcut for counting compatible words inside cuts.
- Fresh summaries take [one partition](../../mixed/partition.ts) per slice. At each root, reject conflicting pins and sum both orientation costs after correcting for parity. Count unpinned roots and unpinned ties, using exact integer prices. This avoids allocating a mutable price editor in each timed query. The untimed audit compares against that [editor](../../mixed/repair.ts) and separately checks every selected piece through eight panels by [vertex search](../../lab/vertex-masks.mjs).
- Index constructs [mixedIndex](../../frontier/mixed.mjs) for the entire strip on every batch request. Decisions use its default settings. Summaries pay for all price and count support and query both methods. Fresh and indexed answers agree item by item outside the timer. A rolling checksum forces the answers to be consumed in each timed run. The archive also stores full-stream answer digests.

## Measurement limits

A fresh warmed Node process handles each combination of strip, cut distribution and task. Its peak RSS includes all methods, input and untimed checks together. Each sample averages 32, 16, 8, 4, 2 or 1 complete batches for the respective prefix sizes. A build-only sample averages 16 independent preparations. The runner warms each method with eight 64-cut batches and requests garbage collection before each sample. It rotates workload and method order and retains seven raw samples. The middle half uses the second and sixth sorted observations.

A win compares **total** median batch times, including index preparation. For decisions the reference is the faster of fresh and guard medians **at that prefix**. A sustained crossover is the smallest measured prefix beating every applicable reference there and at every larger measured prefix. This coarse grid cannot identify an exact break-even count. Build-only measurements are independent, so they can exceed measurements of the combined path. Short batches are sensitive to overhead and runtime scheduling. Input generation, script startup, audit, reporting and disk I/O stay outside timing. Warmup takes place outside the timed batches. Slices, allocation, route construction and any collections during a batch affect the reported times.

## Implications and a failed interpretation

The index lost on every one-query comparison. On the three wide streams the first sustained win for summaries was 64 queries. For 1,024 wide queries on the punctured parent, 97 succeeded and 927 failed. The full summary took a median 1.412 ms with indexing and 26.599 ms with fresh per-piece partitions. In the same workload restricted to decisions, the fastest reference took 11.121 ms and indexing took 0.534 ms.

The guard settled all 1,024 wide decisions on the feasible nested strip with a single parent probe. It took 0.086 ms against 0.462 ms indexed. Short cuts weakened the advantage of indexing summaries. At 1,024 local queries, median ratios were 1.02, 1.18 and 0.72 for nested, punctured and scatter, with overlapping middle halves. Treat these differences cautiously.

**Post hoc challenge.** Every wide scatter query failed. The measured 39.79× ratio for those decisions does not imply a difficult workload. A strict valley of three consecutive widths is an obstruction, since a turn from either outer end overhangs the central panel. Trimming a successful history would solve that section. An untimed [scan](valleys.mjs) from the left already settles all 1,024 wide scatter queries after 3,230 tested triples in total, with at most 15 per query. It settles 823 of the 1,024 local scatter queries. On either nested or punctured widths, the scan finds no such valley and examines every triple. The checks independently enumerate all 512 three-panel geometries over widths 1–8 and their sign words. This extra certificate was designed **after** reviewing the results. No timed method used it. Retain these inputs as regressions and test the certificate in a separate comparison before drawing a speed conclusion for random widths.
