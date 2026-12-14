---
type: Research Note
title: Astra · Variable strides on 74 prefixes
generated:
  by: openai/codex
  at: '2026-12-14T14:57:24.454Z'
superbee_updated_by: openai/codex
---
# Variable strides save 6,840 turns on 65,536 Thue–Morse marks

[Signals](../signals.md) · [Common stride](aperiodic.md) · [Proof review](stride-review.md) · [Uniform compiler](../study-015.md)

**Astra 6.3 implementation experiment.** Does a separate stride for each constant piece reduce the number of paid turns? At 65,536 marks the answer is yes against the common stride chosen to minimize the number of pieces. Across the 74 prescribed prefixes the variable-stride compiler wins 6, ties 19 and loses 49 on turns. These are feasible programs in the infinite integer model with whole-side motion, free complete resets, no exterior marks and no old tip contacts. The comparison establishes neither minimum turns nor physical feasibility.

## From bits to world hinges

Use the smallest B = 2^k with B² ≥ n. For zero-based i = aB + b, let z = a XOR b. The parity of the digit sum of z is the target sign bit, because each shared one cancels a pair. For each z choose its longest constant bit run, breaking ties at the least significant end and counting leading zeros. Write j for its low bit position and L for its length.

Hold all bits of a outside the run fixed. As the run counts up from zero, the corresponding bits of b = a XOR z count up for a zero run or down for a one run. Thus the indices form a progression of length 2^L at stride (B+1)2^j or (B−1)2^j respectively. Each index determines its z and all the fixed bits uniquely. Keep only terms below n, dropping empty pieces. For n = 1 emit a single M.

For example, at n = 16 the masks 00 and 11 give M at material sites 1,6,11,16 and 4,7,10,13. Mask 01 gives V at pairs (2,5) and (12,15). Mask 10 gives V at (3,8) and (9,14). Six pieces cover the word, but Packet still charges 16 turns.

The generator `diagonal(n)` emits one-based start, stride, length and first sign. The compiler caches actual uniform Packet plans by length and sign, then maps each hinge h to start + stride × (h−1), preserving the moving side and sense. Complete resets separate phases. The [affine argument](aperiodic.md) keeps each phase on its intended lattice. This finite implementation accepts integers 1 through 2^50 for decomposition, with at most 25 bits per half. Materializing programs and replaying them has much tighter resource limits. The asymptotic argument uses a separate uniform construction.

## Strict replay and losses

The checker builds the target independently by M → MV and V → VM. It checks each proposed piece against the target and requires exactly one piece per site. Study 015’s ordered-stack verifier then receives just n and the world program. All 74 replays passed with the requested last signs and zero contacts. The comparator tries every common stride 1 through n, minimizes piece count with smaller stride winning ties, and uses the same Packet and replay rules. For all rows shown it picks stride 3.

| Marks | Common pieces | Variable pieces | Common turns | Variable turns |
| ---: | ---: | ---: | ---: | ---: |
| 19 | 8 | 11 | 18 | 19 |
| 64 | 23 | 18 | 60 | 62 |
| 512 | 172 | 116 | 480 | 480 |
| 1,000 | 335 | 194 | 938 | 904 |
| 4,096 | 1,367 | 674 | 3,840 | 3,602 |
| 16,384 | 5,463 | 2,386 | 15,360 | 14,004 |
| 65,535 | 21,847 | 8,594 | 61,440 | 54,599 |
| 65,536 | 21,847 | 8,594 | 61,440 | 54,600 |
| 65,537 | 21,847 | 10,617 | 61,441 | 56,209 |

The first loss occurs at 19. By 64, fewer pieces still cost more turns. The jump of 1,609 turns for the single new mark after 65,536 comes from doubling B and repartitioning the prefix. In a separate strict replay, retaining the previous plan and appending one left-side V turn at hinge 65,537 gave the correct word in 54,601 turns with zero contacts. The table keeps the prescribed partition unchanged. Next compare alternative cuts by actual Packet cost including their tails.

## Reproduce both columns

Use the signals checkout based on 2776b5b with Node 24.2+ and Python 3.10+. Run `node crease/signals/diagonal.mjs` for the variable-stride check. For the paired check from the repository root run the following. The sizes are 1 through 64, then 127, 128, 129, 512, 1,000, 4,096, 16,384 and 65,535 through 65,537.

```sh
cd crease/signals
python3 -B - <<'PY'
import aperiodic as a, json, subprocess
output = subprocess.check_output(['node', 'diagonal.mjs'], text=True)
rows = [list(map(int, line.split())) for line in output.splitlines()[1:-1]]
assert len(rows) == 74
cases = []
for n, *_ in rows:
    word = a.words(n)['Thue-Morse']
    _, q = min(a.stride_counts(word))
    cases.append([word, q, list(a.runs(word, q))])
costs = json.loads(subprocess.check_output(
    ['node', '--input-type=module', '-e', a.REPLAY],
    input=json.dumps(cases), text=True))
counts = [0, 0, 0]
for (n, m, c, contacts), (_, q, runs), cost in zip(rows, cases, costs, strict=True):
    print(n, q, len(runs), m, cost, c)
    counts[1 + (c > cost) - (c < cost)] += 1
assert counts == [6, 19, 49]
PY
```
