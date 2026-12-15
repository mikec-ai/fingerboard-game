# A triple that passes every pair test

15 December 2026 · Internal falsification check · [Starting construction, §3](https://github.com/mikec-ai/fingerboard-game/blob/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/weights/Sidon.tex#L140-L214)

Write three bits for the choices at levels 2, 3 and 4. Through level 26 the five truncated paths 000, 001, 010, 100 and 111 have 15 distinct unordered pair sums. Yet two triples agree.

```text
000 + 000 + 111 = 001 + 010 + 100
```

The labels denote paths. Each column has one 1 on either side. Checking only triples with distinct entries would miss the sole collision among 35 unordered triples. We tried to keep it alive as later digits record more history.

## When does the original construction detect the swap?

We used dimension one, the cubic finite-field curve, spacing 13 and the draft’s actual cube-root schedule. The first primes are 7, 17, 29 and 53. The script checks the interval at every level, using trial division for small candidates and Proth’s test from level 28. It ranks the full prefix product in mixed radix and takes consecutive classes in field parameter order. Choose index 1 within the first class, the three bits at the next levels, then index 0 thereafter. Translations average deterministic rational entries indexed by level, earlier position and earlier encoded symbol.

| Levels | All eight, pairs | All eight, triples | Five, pairs | Five, triples |
| --- | ---: | ---: | ---: | ---: |
| 4–26 | 27 | 64 | 15 | 34 |
| 27–63 | 30 | 80 | 15 | 35 |
| 64 | 36 | 120 | 15 | 35 |

These are counts of distinct truncated sums. At every level tested, grouping by exact sum and grouping by the multiset in each encoded column produced identical classes. Distinct totals scaled by Qⱼ differed by more than the number of summands, so independent closed tails cannot merge them. At level 27 the prefix first includes the first two varying choices together. Only the left side contains 11 there. Level 64 includes all three.

Two changes break deterministic recovery.

* **Cap the prefix length at two.** Level 64 now gives the first row. This collision extends forever in the modified model. Keep choosing index 0. Every later symbol depends only on the fixed first choice and the first bit. Matching column multiplicities cancel every additive translation for any tables.
* **Allow a single joint read.** Keep the original tags. Let D be the left total minus the right total through level 64, in unscaled coordinates. Add −4Q₅D to the second entry of the level-five average whenever symbols 2 and 3 have the values seen on path 111. This happens once on the left and never on the right. Dividing by 4Q₅ restores equality exactly. All entries stay in (0,1) and the five paths still have 15 pair sums. The same calculation works by hand after fixing an infinite extension and recomputing D. Agreement through 26 gives |D| ≤ 3/Q₂₆, so the correction has magnitude below 1/4. The entry is chosen after the rest of the construction. This attacks a universal assertion about joint reads only.

## A separate one-bit experiment

Take raw choices 0abc followed by eight zeros. At levels 5 through 12 give each possible prefix 0abc one slot in lexicographic order. Enable any subset of these questions. A disabled answer is zero. Encode fresh choice r and answer e using curve parameter 2r+e. Use displacement (j+r) mod 2, which reads only the current choice. We reuse the first twelve radices as a finite test of rigidity. This experiment makes no rate or randomness assumption.

| Enabled questions | 0–2 | 3 | 4 | 5 | 6 | 7 | 8 | Total passing |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Recover all pairs | 0 | 8 | 58 | 56 | 28 | 8 | 1 | 159 |
| Recover all triples | 0 | 0 | 58 | 56 | 28 | 8 | 1 | 151 |

All 256 subsets were checked against an independent observation rule using only the three raw bit totals and the multiplicities of enabled prefixes. Asking about 011, 101 and 110 gives 36 pair sums and 119 triple sums. The displayed equality is the sole failure. Adding 111 fixes it. Cycling through the individual bits gives only 27 and 64 distinct sums. Continuing the cycle on a constant fresh tail preserves the equality forever. The four-question minimum applies only to this menu of complete prefix tests. Other Boolean questions can have a different cost.

## Replay and architecture

From the repository root with Python 3.10 or newer, run

```sh
python3 -B crease/signals/unique/tests/adversary.py
```

The script uses only the standard library. It computes eight paths directly without materializing the growing alphabets. The two models share integer packing and a census taking scaled values, labels, arity and a predicted signature. The largest single census visits 120 multisets. Keep the original column oracle and the fresh-letter observer separate. A common translation routine would conceal which entries can read history. Another model can supply exact values and its own observation rule if its tails have the same unit bound. These are finite tests and explicit controls. Fourier decay and the infinite theorem require separate proofs.
