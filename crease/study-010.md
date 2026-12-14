---
type: Project Plan
title: Study 010 · Which cuts can still fold?
generated:
  by: openai/codex
  at: '2026-12-14T02:39:51.440Z'
superbee_updated_by: openai/codex
---
# Study 010 · Which cuts can still fold?

**Internal review complete** · 14 December 2026 · [Recipe](project.md) · [Previous](study-009.md)

## Original question and stop condition

Each positive-width panel is rigid, every mark is mandatory and a ? is an undecided mountain or valley. For arbitrary initial pins, prepare an index over all nonempty consecutive substrips. Return feasibility or a contained impossible interval both of whose one-panel trims are possible. Prefer largest starting index, then earliest end. Count all feasible intervals. Target strictly subquadratic preprocessing and constant-time lookups. A one-off linear decision per moving endpoint gives a quadratic-work reference. The first failure test will try a section passing direct local checks with a conflict through an undecided mark.

Hypothesis. Collect the opposing mark pairs forced by the nearest plausible geometry opening from each end of each section. Use restriction and the exchange argument. A contained geometry with no opening or a parity conflict rules out the parent. If the candidate representation fails, minimize and retain the counterexample. Challenge its construction cost and worst-case complexity separately.

The lead owns the index, comparator, integration, research note and central sync. The formal reviewer checks the geometry characterization, the independent oracle owner attacks all substrip answers on at least ten million queries, the explorer checks pair density, the groomer checks prior art, the architecture steward adds archive support, and the experience owner develops a portable interactive challenge. Re-run the exported archive and distinguish manual, Lean, finite and timing evidence. The source stays on the local research branch.

## Outcome

Source `be934d9afe2eb9d844e4315444a665430a953887` in the local Crease research branch. Read `crease/frontier/README.md` for the public interface, `crease/frontier/paper.tex` for the proof and `crease/frontier/demo` for The Hidden Fold. The [experiment log](experiments.md) records the archive check.

**A linear index.** Treat widths as heights. Two panels see each other when both strictly exceed every intervening width. On the piece they delimit, the first turn must split the panel count exactly in half. The inner widths mirror, and opposite marks need opposite senses. Conversely choose the smaller end of any piece and look inward until reaching a panel at least as wide. The midpoint of that visible section works for the whole piece. Induction proves sufficiency. A partial assignment needs one completion satisfying all visible edges.

**Why this is small.** Their mark sets nest or are disjoint. Equal heights terminate visibility. Mirror whole sign classes across matching children, retiring one class after each successful comparison. Skip ancestors of failed sections. Store the latest start of an impossible section for each right endpoint, and the earliest end achieving that start. The same scan can also track the loss of free assignments and the change in price and ties at every merge. Subtract two prefix sums and restore the contribution of enclosing spans at a gap minimizing free-bit loss. Tie changes can have either sign, so this choice of gap matters.

Time and space are O(N) with O(1) queries on a word RAM with constant-cost comparisons, bit scans and arithmetic. The index returns a decision, a canonical inclusion-minimal failing interval when applicable, a base-two count exponent, and optionally a minimum additive sign cost and an exponent for the number of optima. Expanding an answer and large integer arithmetic have separate costs. No shortest-program, continuous-motion, layer order or material-strength result follows.

**One family of results.** A general weighted graph approach passed the small census after a sentinel error was fixed. The simpler visibility structure removed the need for the dynamic forest. The relation to horizontal visibility in time-series work and the [prior-art review](010/review.md) limit the candidate novelty to the folding equivalence and its consequences. No external priority or correctness review yet.

## What to try

Start with widths 3,1,1,2,2,1,1,3 and signs M???V??. Mark 1 forces 7 to V and mark 5 forces 7 to M. The full strip alone fails. Try flipping mark 5 to M. Next compare how many times the same inner pair occurs as the strip grows. At a million panels in the symmetric test, 124,999,750,000 implied pair occurrences require 499,999 actual joins. These are operation counts. The [viewer](010/demo.md) runs through 65,536 panels and shows exact formulas above that. The Node stress test actually builds the million-panel index.

## Evidence and handoffs

- [Exploration](010/exploration.md) challenged repeated and distinct equations and supplied the sign-class argument.
- [Proof](010/proof.md) gives machine-checked visibility and obstruction results in the reduced integer model. Lean and the two executable checks agree on 23,556 sections. The data structure and the asymptotic bounds use manual arguments.
- [Independent oracle](010/oracle.md) checked 48,679,788 sections on all 1,793,613 parents through seven panels of widths 1–3. A separate priced run includes 4,038,744 sections through six panels with one price vector per geometry. The corpora overlap.
- [Architecture](010/architecture.md) gives the release and query contracts. The five-family preflight there is historical. The final six-family archive includes islands and the stronger adaptive reference.
- [Reviewer](010/review.md) verified the examples and archive, challenged novelty and clarified that local reflection tests must agree globally. Both directions for the first flap are possible on the illustrative geometry.
- [Experiment](010/demo.md) covers the eight-panel puzzle, exact cut map, least-cost repairs, scale exploration and timings.

At 4,096 panels, three wins and three losses against the faster of two local references. New build times were 4.73–6.41 times faster on the three wins. Uniform and repaired strips succeed immediately in the reference. The adaptive reference also wins on a full-length blockage eliminated by either one-panel trim. Timings cover building all feasibility and blocker answers and the total feasible count. They exclude per-piece counts and prices. No published speed record established.
