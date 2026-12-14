---
type: Project Plan
title: Study 009 · From decisions to provable optima
generated:
  by: openai/codex
  at: '2026-12-14T02:15:21.619Z'
superbee_updated_by: openai/codex
---
# Study 009 · From decisions to provable optima

**Internal review complete** · 14 December 2026 · [Recipe](project.md) · [Last result](study-008.md)

## Original targets

Run a coordinated portfolio. Aim for at least three independent results that improve on the strongest matching prior work. A local speed measurement cannot establish priority. Count common corollaries together.

1. Find a subquadratic exact shortest-schedule solver on assigned unit strips. Try to remove commuting moves from the two-end interval search. Exhaust the A1 corpus, verify the actual output and compare adversarial and easy families to an independently implemented quadratic solver. Disprove broad pruning claims before timing. [Baseline](009/baseline.md) and [literature](009/prior.md).
2. Is the Study 008 partition a sufficient representation for optimization? All-layer turns, mandatory marks, positive arbitrary gaps, pins fixed. Challenge the prediction that every history coarsens it, hence one history minimizes peak load under all nonnegative mark weights. Test weights and order ties against feasible histories. [Review](009/review.md) and [formalization](009/proof.md).
3. Transfer independent component decoding to weighted sign repair with hard constraints. Test dynamic edits against unrestricted enumeration, including infeasible geometries and ties. [Cross-domain study](009/repair.md).
4. Automate search and release work. A quick differential check must find an injected wrong answer with a small reproducer. The full check must replay from a clean archive and fail on broken evidence. [Architecture](009/architecture.md).

## Three candidate results

All questions concern positive panel widths, mandatory marks, one all-layer turn at a time, no unfolding, zero thickness and no specified final stack order. Bounds count width comparisons and word operations. The first two require fixed M/V labels. The third permits unknown signs.

**1 · Exact shortest programs.** The [single threshold](009/challenge.md) gives O(N√N) time and space for unit panels under automatic selection. The [multiscale argument](009/dyadic.md) uses O(N log² N) time and O(N log N) space for N panels, including [unequal widths](009/uneven.md). The early O(N log³ N) target was sharpened by charging only actual destinations of deepest light moves. Persistent versions give O(log N) minimum-turn queries on any substrip, plus output length for plans, with O(N log² N) preparation time and space.

- All 8,190 unit words through twelve marks agree with geometric search. On 167,961 signed inputs through six marks with widths 1–3, vertex search matched 32,225 successes and 135,736 failures. All successful plans replayed. A coordinate recurrence trying every hinge matched 1,575,408 interval costs on 144 longer inputs and 65,336 sampled plans replayed.
- Arkin et al. credit Erickson with a quadratic number of states. They do not specify a transition bound. Our independently coded quadratic comparator adapts a two-choice algorithm from Hu et al. for a different problem. Keep the mathematical improvement over this formulation separate from empirical comparisons and priority.

**2 · Obstructions for all cuts.** This additional question emerged during integration. The [linear feasibility index](009/cuts.md) uses three stack scans after computing directional limits. Keep the latest blocked start and its earliest end. A strict record identifies an impossible section for which every shorter contained section succeeds. O(N) preparation and space count all possible sections and allow O(1) lookup of a decision or a witness to failure. The returned obstruction is inclusion-minimal. Shorter obstructions may occur elsewhere.

- A scalar reference and a batched vertex oracle agreed on the digest for all 34,707,585 subinterval queries across 1,007,769 signed inputs through seven marks with widths 1–3. There were 9,600,416 failed queries. The index correctly selects among 1,353,120 occurrences of minimal obstructions. These queries reuse inputs. The counts are exhaustive for the stated universe.
- A million panels with alternating widths 2,1 and all M have 500,000,500,000 nonempty sections. Singles, pairs and the triples starting with 1 give 2,499,998 possible sections. Any longer section contains 2,1,2. The automated test checks this closed form without enumerating the half trillion queries.
- In the portable viewer, isolate edges 4–8. Remove either outer panel of that isolated piece. It goes from impossible to two turns. Restoring the original and removing just the final panel gives three turns.

**3 · One schedule minimizes load across all weightings.** The common geometry schedule partitions marks into groups. Any competing successful history merges whole groups, so the common schedule minimizes peak weight of newly bent marks for every nonnegative weighting. It also minimizes each sum of the k heaviest turns. This differs from stack thickness. The same roots and relative signs give cheapest sign repair, counts of optima and constant arithmetic work per price edit. Treat these deductions as a family. The [review](009/review.md) and [prior art](009/prior.md) identify plausible short derivations using known methods.

- Lean 4.19.0 checks the common-script relation, minimum peak and covered weight in the reduced integer-coordinate model. It also checks restriction by cutting, reflection and replacement by a deeper first hinge on the same side. The full multiscale algorithm, compressed indices, top-k deduction, asymptotic bounds and translation to optimized code still depend on manual reasoning or tests.
- The mixed tests checked 294,789 pinned queries, 426,452 comparisons of cumulative loads, and 440,848 repair queries including 440,420 individual edits.

## Empirical comparison

Five measured calls per cell in separate warmed Node 24.22.3 processes on AMD EPYC 9V74. At 16,384 marks the single threshold achieved speedups of 4.4× to 151.4× over the local quadratic comparator across the five fixed unit fixtures, measured by reference median divided by solver median. For the fixed random word, medians were 979.135 ms for the reference, 12.316 ms for the single threshold and 213.994 ms for the multiscale solver. The hierarchy achieved 1.2×–6.1× at this size. At 512 marks the single threshold lost on paperfold and Fibonacci. The hierarchy lost on all five and also on Fibonacci at 4,096. Timings include preprocessing and plan construction. These inputs say nothing about a population average.

## Handoff

Source commits 49b335f and c09dea0 on the local research branch. The second adds the cut theorem, batched verification and updated eight-page note. The single release command and the portable HTML cover all three questions. See [architecture](009/architecture.md), [recipe v0.6](project.md) and the [experiment record](experiments.md).

The shared design is to compile the invariant part of each query. Restriction and two directional reaches support costs and obstructions on assigned strips. A different representation, root and parity per mark, supports load and edits with free signs. Neither representation alone has been shown sufficient for shortest programs on partially assigned strips.

No verified priority claims. Internal adversarial reviews were by AI agents. The literature search includes 146 distinct IDs from one set of citation and author queries, with incomplete coverage and some rate limits. The full 2026 Uehara chapter still requires scrutiny. Keep the target of 3–10 independently established advances open. The [atlas](atlas.md) prioritizes a formal exchange proof and a new test of minimal obstructions under unknown signs.
