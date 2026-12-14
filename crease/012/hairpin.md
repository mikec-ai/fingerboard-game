---
type: Project Plan
title: Study 012 · Hairpin distance and the SETH barrier
generated:
  by: openai/codex
  at: '2026-12-14T03:38:37.906Z'
superbee_updated_by: openai/codex
---
# Does the hairpin lower bound apply to assigned folds?

[Study 012](../study-012.md) · [Study 009](../study-009.md) · [Earlier screen](../009/prior.md) · [String comparisons](../papers/strings.md)

**No direct implication.** The two distance problems both admit substring graphs, but even on binary strings the legal edges differ in both directions. The key exchange used by the assigned solver fails for hairpins. A different encoding remains a separate question.

## The result and its hypotheses

Boneh, Fried, Golan and Kraus, [Hairpin Completion Distance Lower Bound, CPM 2024, Theorem 2, p. 11:2](https://drops.dagstuhl.de/storage/00lipics/lipics-vol296-cpm2024/LIPIcs.CPM.2024.11/LIPIcs.CPM.2024.11.pdf#page=2). For any fixed ε > 0 an algorithm computing exact completion distance from y to x in O(|x|^(2−ε)) time would refute the Strong Exponential Time Hypothesis (SETH), even over four letters. The statement leaves room for logarithmic savings. It concerns minimum distance, with no corresponding assertion here about reachability alone.

- [Definitions 3–5, p. 11:3](https://drops.dagstuhl.de/storage/00lipics/lipics-vol296-cpm2024/LIPIcs.CPM.2024.11/LIPIcs.CPM.2024.11.pdf#page=3). Right completion appends the reverse complement of a nonempty prefix of S of length k. Left completion prepends the reverse complement of a suffix. Original right completion requires S[k+1] = complement(S[|S|]), left requires S[|S|−k] = complement(S[1]), with one-based indices. The modified rule drops the guard. Reverse all steps to get HDD(x,y) = HCD(y,x). Either end may be chosen each time. For modified deletion, 2k ≤ |x| and the first k letters must equal the reverse complement of the last k. Under the original rule the next inward pair must also be complementary.
- [Fact 6, §3 and Lemma 7, pp. 11:4–5](https://drops.dagstuhl.de/storage/00lipics/lipics-vol296-cpm2024/LIPIcs.CPM.2024.11/LIPIcs.CPM.2024.11.pdf#page=4). The reduction from ternary longest common subsequence constructs binary strings in linear time. The modified distance equals a weighted sum of the input letter counts minus a fixed multiple of LCS length. The core y is fixed and occurs exactly once in the constructed x ([Observation 10, p. 11:7](https://drops.dagstuhl.de/storage/00lipics/lipics-vol296-cpm2024/LIPIcs.CPM.2024.11/LIPIcs.CPM.2024.11.pdf#page=7)). [Full version, Appendix A, pp. 15–16, Lemma 32](https://arxiv.org/pdf/2404.11673v1#page=16) doubles lengths with a complementary marker pair to transfer the distance on these instances to the guarded rule. The modified hardness already survives a binary alphabet and a fixed target.

## Related upper bound and provenance

[Claude’s independent literature dossier, §§7.11–7.12 and 10](../claude/literature.md) flagged the missing 2023 comparison, its precursors and the Fibonacci observation. I checked the published CPM PDFs and the guarded conversion in the 2024 full version. The separations below are our own model checks.

- Boneh, Fried, Miclăuş and Popa, [Faster Algorithms for Computing the Hairpin Completion Distance and Minimum Ancestor, CPM 2023, §2.1](https://drops.dagstuhl.de/storage/00lipics/lipics-vol259-cpm2023/LIPIcs.CPM.2023.5/LIPIcs.CPM.2023.5.pdf#page=3). Their k denotes stem length. A loop β must be nonempty. The printed 2024 Definition 3 gives the one-symbol guard without explicitly requiring that remaining loop. The small table below uses the 2024 definitions. The distance family leaves space for the stricter 2023 loop too.
- [CPM 2023, §3, Claims 14 and 16, Lemma 17, Theorem 19, pp. 5:7–8](https://drops.dagstuhl.de/storage/00lipics/lipics-vol259-cpm2023/LIPIcs.CPM.2023.5/LIPIcs.CPM.2023.5.pdf#page=7) describes an O(n²) interval DP using contiguous predecessor blocks and incremental tree range minima. [§5](https://drops.dagstuhl.de/storage/00lipics/lipics-vol259-cpm2023/LIPIcs.CPM.2023.5/LIPIcs.CPM.2023.5.pdf#page=15) asks about computing fewer cells, o(n²) time or a matching lower bound for completion distance or common ancestry. The 2024 result concerns distance. The A1 solver cannot answer those questions directly.
- The earlier [Manea, Martín-Vide and Mitrana 2009](https://doi.org/10.1016/j.dam.2007.09.022) cubic and Manea 2010 (TCS 411, 4162–4178) O(n² log n) distance bounds are **secondary attributions** via [CPM 2023 §1.2, references 20 and 18](https://drops.dagstuhl.de/storage/00lipics/lipics-vol259-cpm2023/LIPIcs.CPM.2023.5/LIPIcs.CPM.2023.5.pdf#page=2) and CPM 2024 §1.
- [CPM 2024, Definition 23 and Lemma 25, p. 11:11](https://drops.dagstuhl.de/storage/00lipics/lipics-vol296-cpm2024/LIPIcs.CPM.2024.11/LIPIcs.CPM.2024.11.pdf#page=11) gives a modified deletion cost of Fib⁻¹(a) plus a parameter-dependent offset for specially synchronized periodic arms around a constrained core, with a Fibonacci-regular exponent a. A parallel with [fold spacing](../papers/spacing.md) would need a map between that deletion process and available hinges. The presence of Fibonacci numbers alone supplies none.

## Where the analogy breaks

[Study 009, directed test and restriction lemma](https://github.com/mikec-ai/fingerboard-game/blob/c09dea01f238369f4dd8813867cb55ed4196b249/crease/lab/method.tex#L54-L71) uses N positive panel widths and N−1 mandatory fixed M/V signs. A left move of k panels tests the **k−1 pairs around hinge k**, leaving the hinge sign unpaired. It compares the overlapping interior gaps for equality and allows the moving outer gap to be shorter. A right move reflects this test. The output minimizes turns to one surviving panel with all creases bent. There is no specified protected core. Unit widths below isolate the sign test, with M and V complementary.

| Test | Assigned A1 | Hairpin |
| --- | --- | --- |
| MMVMM → VMM | Legal two-panel left turn. Signs 1 and 3 differ. | No deletion starts. Outer signs coincide. |
| MVMVMV → MVMV | No two-panel turn. Both neighbors of either hinge agree. | A right deletion of two passes even the original guard. |

The distance gap is unbounded. Let y = (MV)^4 and x_j = (MV)^(2^(j+1)+2), j ≥ 0. A guarded right completion of length |S|−4 on S = x_j appends its alternating prefix unchanged by reverse complementation. The four remaining letters MVMV supply a one-symbol stem pair M,V around the nonempty loop VM. This produces x_(j+1). Every completion at most doubles length, so the two 2024 distances and 2023 stem-one distance from y to x_j all equal ceil(log₂(|x_j|/8)) = j. Every surviving alternating substring requires single A1 peels because its two immediate hinge neighbors agree. That costs |x_j| turns, or |x_j|−8 even if we changed A1 to stop at y.

**Why the optimization proof cannot simply carry over.** Both examples protect a unique target and allow the first two left lengths. In each, taking the deeper target-preserving left deletion destroys reachability.

- Modified, MMVMVV → MVMVV → MVMV → VMV. Instead deleting two left first leaves VMVV, whose endpoints agree.
- Guarded, MMMVVV → MMVVV → MMVV → MVV. Instead deleting two left first leaves MVVV, whose next inward pair V,V fails the guard.

These witnesses can be checked by comparing successive outside pairs. I found them by enumerating binary words of length 4–6 and unique target substrings, then trying all left and right deletions preserving each target. For the distance family I generated guarded steps and checked the doubling bound plus the Study 009 program length through j = 12 (16,388 signs). The independent vertex oracle agreed for j = 0, 1 and both table inputs. To reproduce from the repository root run

```sh
node --input-type=module <<'JS'
import assert from 'node:assert/strict'
import {dyadic} from './crease/lab/dyadic.mjs'
import {minimum} from './crease/oracle.mjs'
const rc = s => [...s].reverse().map(a => a === 'M' ? 'V' : 'M').join('')
for (const w of ['MMVMM','MVMVMV']) assert.equal(minimum(w),dyadic(w).moves.length)
let s = 'MVMVMVMV'
for (let j = 0; j <= 12; j++) {
  const n = s.length
  assert.equal(j,Math.ceil(Math.log2(n/8)))
  assert.equal(dyadic(s).moves.length,n)
  if (n <= 16) assert.equal(minimum(s),n)
  assert.equal(s[n-4],rc(s.at(-1)))
  s += rc(s.slice(0,n-4))
}
JS
```

## What would change the conclusion?

A transfer would need to encode the hard hairpin instances **into** assigned strips, or reduce ternary LCS directly. It must decode the objective despite all extra A1 paths, account for the protected target, and bound construction, width representation, all calls and decoding together by O(n^(2−ε)) with the claimed O(N log² N) solver in a compatible model. A near-linear encoding would suffice. The reverse direction cannot establish A1 hardness. I found no such transfer in the cited paper. This is a scope check, independent of validation of either full proof.
