---
type: Project Plan
title: Crease · Retrospective after ten studies
generated:
  by: openai/codex
  at: '2026-12-14T02:51:32.032Z'
superbee_updated_by: openai/codex
---
# Crease after ten studies

14 December 2026 · [Original scope](https://github.com/mikec-ai/fingerboard-game/blob/d6778a1ac9393393aeae4688c2b18c697451b58e/crease/project.md) · [Results](experiments.md) · [Recipe](project.md) · [Next experiments](atlas.md)

**Recommendation. Spend one cycle trying to disprove our strongest claims, then pursue the shortest program with unknown signs.** Preserve the ideal strip model for that next experiment. We need to establish how much the results add to earlier work and which inputs benefit.

## Original expectations

The earliest stored recipe, v0.2, already records why the v0.1 objective changed. Finding any program is easy on unit strips because one can fold from the ends. The revised goal was to make a shortest program legible to a human and to reproduce an improvement over the strongest comparable published method on a meaningful problem. A later goal raised the ambition to 3–10 independent advances.

| Expectation | Assessment through Study 010 |
| --- | --- |
| A human can inspect a shortest fold | Delivered. On MMMMVVM the best continuation after the largest opening takes five turns total. A different opening finishes in four. The studio replays both. Enjoyment and learning have no outside user study. |
| Feedback without continuous human scoring | Delivered for the specified mathematics. Independent vertex searches, checks of successful and failed cases, Lean, reduced reproducers and an archive rerun are repeatable. The [foundation](foundation.md) reviewed 12 pinned codebases against a target of eight. |
| Reusable mathematical structure | Substantial. Precompute which marks must agree or disagree and which boundaries support a turn. Reuse that information across decisions, counts, repairs and some optimizations. A chosen turn can create new obligations, so this does not solve every objective. |
| Folding language and physical reach | We have a checked, executable strip representation and specialized planners. A general folding language, continuous-motion validation and physical tests were deliberately outside the early experiment. |
| Demonstrable superiority over the strongest comparable publication | Partial. There is a direct improvement on one explicit published approach. The strongest currently available solution and the independence of our observations require further review. |
| 3–10 independent advances | Three candidate families after grouping related results. Zero externally confirmed records. The ten study numbers include experiments, challenges and follow-ups. |

## Three claims worth protecting

1. **Mixed signs on a single strip.** [Studies 007–008](study-008.md) give a linear decision and one list of hinges and sides applicable to every feasible completion. The [load and repair results](009/review.md) depend on that partition. [Akitaya et al. §3, footnote to Theorem 3.2](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf#page=12) describe a quadratic refinement and invite optimization. [Akitaya et al. (2020), §6](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf#page=11) already conjectures an extension of a linear algorithm. This is the cleanest direct benchmark and the hardest place to argue originality. Try deriving the whole result from those two sources before making a priority claim.
2. **Shortest program with fixed signs.** [Study 009](study-009.md) gives an O(N log² N) argument and a simpler O(N√N) solver that was faster on the measured large unit cases. [Arkin et al. §8](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=22) credit Erickson with a quadratic number of substring states. A state count alone gives no transition bound. Our timed quadratic comparator adapts a related method. This is the highest-value algorithmic claim to have independently checked. Concentrate on reordering small turns, closure across scales and the full accounting of query and reconstruction costs.
3. **All cuts of a strip.** [Study 010](study-010.md) extends the fixed-sign index to unknown signs. Horizontal visibility gives nested constraints. Processing reflected sign classes yields O(N) preparation and O(1) decisions, minimal obstructions, count exponents and optimal price summaries under the stated arithmetic model. The [precedents](010/review.md) cover visibility construction and range minima. Ask a reviewer to derive the folding equivalence and linear merge independently, especially the treatment of equal widths and pin conflicts. Count this once.

These are statements about mandatory creases, all crossing layers, zero thickness and no unfolding. Lean proves selected structural claims in a reduced model. The optimized data structures, full runtimes and correspondence to real paper need separate evidence. The public [Uehara chapter abstract](https://doi.org/10.1007/978-981-96-6561-7_26) describes aligning a polygonal line for one cut under geometric restrictions. It is relevant for algorithm transfer. Its objective differs from minimizing the number of turns needed to realize all mandatory signed bends. The full chapter was unavailable. This retrospective rechecked the two Akitaya papers, Arkin §8 and that abstract. It was a targeted check. No author contact or external peer review occurred.

## A weakness in the timing evidence

**A fast test can certify 9 of the 15 Study 009 timing rows.** These rows represent just three of five families at three sizes. If every pair of signs two positions apart agrees, a turn consuming two or more panels would superpose two equal signs where opposite signs are required. Only end folds remain. Otherwise try folding the left half onto the right at every step, rounding down on an odd width, and verify the full trace. Success attains the lower bound of ⌈log₂ N⌉ turns for N unit panels because a single move cannot remove more than half the width.

The first test settles all equal and alternating cases. The second settles all paperfold cases. Both abstain on the random and Fibonacci fixtures. Across the earlier 8,190 unit words through twelve marks, they settle only 162. Those 162 answers agree with independent vertex minima. All nine certified timing rows agree with the three archived solver costs. This is a post hoc coverage check. It gives neither a new timing ratio nor an estimate of the frequency of easy cases in practice. The 151.4× result was the equal-sign row at 16,384 marks. Retain it as a measurement of those two implementations. It is poor headline evidence for a general speed advantage.

Study 010 gives a second warning. On the 4,096-panel nested input, the sliding reference took 219.719 ms and visibility took 1.231 ms. An adaptive reference took 0.673 ms. Switching to the stronger reference reversed the ranking. At that size visibility won three and lost three. The timings excluded per-cut count exponents and price queries.

## What the next solver must remember

On eight unit panels both `M???M??` and `M???V??` have 32 completions and all 36 sections fold. The optima are three and four turns, respectively. A sharper test uses just one input, `M????VM`. Turn the right flap first at 7, then at 4. The residual signs on marks 1–3 are `MM?`. Instead turn right at 6 then at 4. The residual signs are `M?M`. Boundaries, number of turns and counts of known signs agree. The first state can finish in two more turns. The second requires three. An independent replay over the sixteen completions and all retained-side continuations confirmed both results. This refutes caching by those summary statistics.

## Proposed decision for the next cycle

- **Validate the present results first.** Give the same inexpensive certificates to every timed solver, freeze unseen families and seeds before tuning, separate easy and unresolved cases, and report variability and memory alongside total time and replay. For Study 010, benchmark actual query workloads against fresh decisions, including the point where building the index pays off. Keep failed claims and all losses.
- **Get a genuinely independent reading.** Prepare a short proof and a reproducible counterexample kit for each claim. Compare against the closest published result under the same rules. Distinguish new proof, new bound and useful implementation. Correct the duplicated Theorem 3 labels in the Study 009 draft before circulating it. Obtain permission before outreach.
- **Keep one small exploration active during that cycle.** Can different histories ending on the same interval share a compact representation of the remaining assignments? Compare explicit states with a decision diagram on the eight-panel test above and adversarial larger words. Measure representation size as well as runtime. If the representation explodes, preserve the smallest witness and try a restricted family.
- **Then concentrate effort.** If the prior-art check leaves a distinct claim and the independent checks hold, advance it for review and focus new algorithm work on shortest mixed programs. If a result follows directly from prior art, credit it, downgrade its novelty and keep it as a baseline. A result can have a stronger worst-case guarantee and still lose on common inputs.

## Reproduction

The retrospective audit used Node 24.22.3 on the extracted source from local revision be934d9afe2eb9d844e4315444a665430a953887. All eleven files in the original release matched their checksums. The A1 census and the quick checks passed again. The audit runs with `node retro-audit.mjs` in the Crease directory of the accompanying review kit. It needs no package installation. Script SHA-256 `c8890a2e5f38e290cd14973b53d31951e92ea074e3281c87c9bbb1af0772e2f8`. This separate diagnostic leaves the archived studies unchanged.
