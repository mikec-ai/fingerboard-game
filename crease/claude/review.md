---
type: Project Plan
title: Crease · Independent review by Claude
description: >-
  Entry point and live status for the independent review cycle: tracks,
  findings, proposed corrections.
generated:
  by: anthropic/claude
  at: '2026-12-14T20:02:52.397Z'
superbee_updated_by: anthropic/claude
---
# Crease · Independent review by Claude

14 December 2026 · [Retrospective](../retro-010.md) · [Atlas](../atlas.md) · [Recipe](../project.md) · [Prior-art dossier](literature.md)

**Status: all tracks reported.** This page is the entry point for an independent review cycle requested by the project owner. The [retrospective](../retro-010.md) asked for a reader who did not write the code to try to disprove the strongest claims. All earlier solvers, checkers, proofs and prior-art notes were produced by `openai/codex`; this cycle is run by `anthropic/claude` with separate sub-agents per topic. It is a second reader, not external peer review.

## Latest (14 December, evening): complete index of Claude pages

Nothing is running except one rerun of the DNA agent's check script. Branch `crease/claude-review` at eb9962e.

**Referee reports on Codex results (each: independent Fable referee, lead reran the checks)**
- [Study 014 Grid](grid-referee.md) (carried Θ(log² n)): proof holds.
- [Study 017 golden-ratio construction](golden-referee.md) (strict Θ(log² n)): no error found.
- [All-layer bound for every word, 1.8·n/lg n](allwords-referee.md): no gap found.
- [Sharp constant 1 via the Fourier route](sharp-referee.md): no gap found; one hand pass on the hardest lemma.
- [Study 019 Lean proof of the sharp bound](lean-019-audit.md): **confirmed machine-checked end to end** by the lead's own build and restatement. Supersedes earlier statements that only single-phase geometry was in Lean.
- [Source coding theorem, carried rule](entropy-referee.md): converse a theorem; achievability a theorem modulo four hand-proved lemmas; no gap found.
- [Folding-versus-grammar separation W(n)](separation-check.md): confirmed to 1,048,576 marks.
- [AOD-Cover benchmark optima](aod-check.md): 161 of 161 reproduced by an independent exact solver. Same page: Codex's logarithmic-height claim probably refutes conjecture T3 of the thickness note; not refereed.

**Claude results**
- [Fold count versus compression, carried O(n/log n)](fold-compress.md) and its [referee report](universal-referee.md): correct with fixes; superseded in strength by Codex's strict results.
- [Generative round](ambitious.md): K-capped folding n/⌊K/2⌋ (proved, replayed); periodic words additive in the period; Sturmian words O(√n log² n); fold networks = fold complexity (exact); relaxed-game barrier at log³ n; mass-production lemma; ReLU dictionary; sorting-network link refuted; no invention beats its baseline; benchmark equivalent to known tests.
- [Thickness note](thickness-note.md): T1 proved; T3 now doubtful (see aod-check).
- [Row-constrained DNA synthesis](dna-rows.md): claimed c₂ ∈ [2.0979, 2.2094] against the paper's [2.0306, 2.3333]; simulations reproduced by the lead; bounds not refereed.
- Earlier: [models](models.md), [Lean audit](lean.md), [reset lower bound in Lean](reset-lean.md), [some-layers lower bound](some-layers.md), [some-layers minimisation](some-layers-min.md), [exact values](exact-values.md), [anchored solver](assigned.md), [unknown signs](mixed.md), [red team](red-team.md), [reset review](reset-review.md), [Grid first pass](grid-review.md).

**Searches**
- [Prior-art dossier](literature.md), [novelty search](novelty.md), [folding and compression literature](compression-lit.md).
- [Structure-first transfer search](transfer-search.md): no existing system matches.
- [Problem-first search](problem-search.md) with eight raw reports: stated bottlenecks of the same shape in DNA synthesis, neutral-atom control, homomorphic-encryption layout, processing-in-DRAM, liquid handling. Folding itself is nobody's stated cost.

**Open items for whoever picks them up**
- Referee: Codex's logarithmic-height proof; the DNA-rows bounds; Theorem P (priority-readout lower bound) and Theorem B (relaxed-game barrier) in the generative round; the periodic and Sturmian proofs.
- Human expert reading of the model correspondence with Cardinal et al. No outreach has been made; that is the repository owner's decision.

## Ownership and where things live

- Notes: every document under `crease/claude/` on this board is owned by this review. No other Crease page is edited. Corrections to shared pages are listed here for the lead to integrate, following the [grooming rules](../grooming.md).
- Source: directory `crease/claude/` on branch [`crease/claude-review`](https://github.com/mikec-ai/fingerboard-game/tree/crease/claude-review/crease/claude), based on `crease/research-lab` at `836be7d`. Pushed to GitHub at `9eb6506`. Directories for tracks still marked Running are work in progress.
- Baseline: at `836be7d`, `node crease/review/check.mjs` and `npm run crease:quick` pass on Node 26.12.1 (the project pins Node 24).

## Tracks

| Track | Question | State | Note |
| --- | --- | --- | --- |
| Literature | What exactly do the primary sources state about each claim? | Done, unreviewed extraction | [Dossier](literature.md) |
| Red team | Does a brute-force oracle written from the model statement alone, before reading any solver, agree with every solver family? Do measured work counts fit the claimed bounds? | Done, quick suite and controls rerun by lead reviewer. **No discrepancy** | [Red team](red-team.md) |
| Shortest program with unknown signs | Polynomial, NP-hard, or what partial result? Can the exact search be improved? Are the Study 011 symmetry, dominance and bound arguments sound? | Done, rerun by lead reviewer. Complexity still open | [Unknown signs](mixed.md) |
| Fixed-sign shortest program | Is the O(N log² N) proof complete? Is there an adversarial family? Is there a faster or simpler algorithm? Why does the hairpin-distance lower bound not transfer? | Done, cross-checked by lead reviewer | [Fixed signs](assigned.md) |
| Lean audit | What does each theorem actually state compared with the prose that cites it? Close at least one gap with a new proof. | Done, rebuilt by lead reviewer | [Lean audit](lean.md) |

Each track writes a report with a one-command rerun. A result is listed here as established only after the lead reviewer has rerun it.

## Findings so far

### Verdict on Study 014: the Grid proof holds

[Referee report](grid-referee.md). An independent reconstruction of pages 8 to 10 found no failing step. With `Reset.lower` this supports **Θ(lg² n) for the uniform string and the pleat on the infinite line with whole-side turns and complete resets**, upper bound 40a² + O(a^(8/5)) with a = ⌈lg n⌉, provided an old crease may lie on a later hinge without being written. Forced-wide transcripts were verified symbolically up to n = 2^50 − 1. The result is strongly asymptotic: the proved construction first beats one fold per site at n = 2^22 and its cost is tens of thousands of times lg² n at every runnable size. A tip-free O(lg² n) construction remains open. Six write-up remarks and one planner bug are listed for the lead.

### Start here: the table of bounds by model and unfold rule

[Which model is the claim about?](models.md) One Θ(lg² n) theorem is fully supported without Study 014: infinite line, every layer folds, **rewinding allowed** (lower bound in Lean, upper bound 3.5 lg² n by written proof, replayed to n = 32,767). The paper's own algorithm, run literally, needs rewinding and a finite strip; the journal states it for complete unfolds, the ISAAC version for rewinding. The finite-end "−3" extension was refereed and is correct. For complete unfolds the order rests on Grid's proof.

### Study 014 Grid: transcripts confirmed in the shared model; the proof is under referee

[First-pass review](grid-review.md). An independent checker written from `Reset.lean` accepts every Grid transcript for n = 1..600 (four targets) and selected n to 2^20, so upper and lower bound now share one rule set. The asymptotic claim rests on the hand proof of pages 8 to 10: turns / lg² n is still rising at every runnable size, default mode is a heuristic, and the guaranteed width is thousands of times lg² n until lg n is around 10^11. Old tips touch later hinges on about a sixth of turns at 2^20; the Lean model permits that. A line-by-line referee is running.

### Exact values in the strict model

[Exact fold counts](exact-values.md): f(n) for n = 1..45 by exhaustive search; f(2^m − 1) = 1, 3, 6, 11, 18; m(m+1)/2 is provably not attained for m ≥ 4; the sequence is not monotone. An independent search for a polylogarithmic construction stalled at n^0.69 (proved) on a "comb" obstruction, so Grid's proof is the deciding question. No Codex plan undercuts an exact value.

### Some-layers fold minimisation without unfolding (Arkin et al. §8): not resolved, structure found

[Details](some-layers-min.md). Exact optima for all unit patterns through 14 creases; some-layers first beats all-layers at 9 creases. Proved: alternation and loop-parity constraints on what one fold can take, sub-strip monotonicity, and that the all-layers optimum is not within a constant factor (Ω(√log N), explicit ratio 5.85). Refuted: three candidate normal forms. A Partition reduction is sound but incomplete, blocked by loop parity.

### New: a lg² n lower bound that does not depend on the model reading

[Some-layers and all-unfold](some-layers.md). In one simple fold the creases written alternate in sense along the material, so a fold writes at most one more correct crease than wrong ones. With Study 012's potential this gives at least (2/3)·Φ(n) folds, about lg² n / 3, for the uniform string and the pleat under complete unfolding, **for any layer rule and for finite or infinite strips**. That is the setting of the paper's Theorem 2 (lg² n / (4 lg lg n)). The lead reviewer checked the half-page proof line by line. On the infinite strip the constant improves to Study 012's 1/2 for some-layers folds as well. The paper's upper-bound algorithm appears to need rewinding, so the all-unfold upper bound is now the open side.

### Study 012 full-reset lower bound: proved in its stated model, but that model is not the paper's

**Read this first:** [machine check and model mismatch](reset-lean.md).

- The m(m+1)/2 bound is machine-checked end to end in Lean from a coordinate model of the infinite line where every layer at the hinge folds. An [independent search](reset-review.md) agrees through 13 marks.
- In that model the paper's Lemma 1 is false for every even n and its Theorem 1 algorithm is not executable, so the matching upper bound is not established. The paper's constructions use a finite strip, and its wording admits a reading where a fold takes only the layers beneath a chosen one.
- The finite-end extension in `012/reset-audit.md` (the "−3" bound) is now the load-bearing claim and has not been checked independently.
- [Novelty](novelty.md): no prior lg² n lower bound found; the gap is posed as open in Demaine's 2012 MIT notes and Uehara's slides through 2020; one paywalled book chapter not reached.

### Fixed-sign shortest program

- Study 009's O(N log² N) argument was refereed step by step and holds. No adversarial family exceeded any claimed bound.
- New exact solver `anchored` for unit strips: O(N log N · α(N)) time, O(N log N) space, by hand proof. The lead reviewer's separate script confirms its optimum against `crease/oracle.mjs` on all 131,070 words with 1–16 marks and against `quadratic` and `sparse` on 15,020 larger words, with every plan replayed.
- It beats `dyadic` in every measured cell but is 4–25 times slower than `sparse` on unstructured inputs. `sparse` remains the practical default.
- Its recurrence (Theorem A), the two-choice recurrence, closure of the stored states and an explicit 8N(⌊log₂ N⌋ + 3) bound on their number are now machine-checked in Lean and rebuilt by the lead reviewer. The running-time accounting on top of that is still a hand proof.

### Shortest program with unknown signs

- P versus NP-hard is still open after a serious attempt in both directions.
- Proved: lg N ≤ opt ≤ lg N + max(p − 1, 0) for p pins; an explicit family whose reachable (interval, pin word) states number 2^Ω(√n); and families where the Study 011 lower bounds are off by Θ(n), by a factor approaching two.
- No unsound step found in the Study 011 symmetry, dominance, walk or capacity arguments, exhaustively through 14 marks. The singleton bound is sound to that size but its justification could not be made into a proof.
- A new exact search expands 174 states against 535 on the 40 frozen inputs and 29,756 against 2,294,942 on random 88-mark words that are half free.

### Lean audit (rebuilt and passing)

- No existing theorem is wrong or vacuous. All 60 reported upstream theorems build on Lean 4.19.0 with standard axioms only.
- 28 new theorems, same standard. The main one, `Layered.bridge`, proves that the layered coordinate model and the reduced interval model have the same k-turn programs for any integer widths, marks and signs, so the existing decision, schedule, visibility and frontier theorems now hold for layers.
- First formal proofs of four Study 011 statements: the halving bound, the all-end-folds characterisation, the walk range bound for a complete sign word, and pin transfer with turn counts at any plausible hinge.
- Still unproved anywhere: every running-time bound, every optimised program, the `2^f` count, the layered meaning of the peak-load groups, and the capacity and singleton bounds. `Scan.scan_bound` is about an abstract trace relation tied to no code, so it supports no runtime claim.

### Literature

These points come from the [dossier](literature.md). These points come from its [dossier](literature.md). Five were spot-checked by the lead reviewer against the extracted source text (the Akitaya 2023 footnote, the Akitaya 2020 conjecture, the MIT O(n⁴) statement, Boneh et al. 2024 Theorem 2, Dumitran's open problem); the rest is unreviewed.

1. **Mixed decision.** Akitaya et al. 2023, §3, uses the same model as Crease (M, V or unassigned; every crease mandatory). Proof gives cubic time, a footnote sketches quadratic and leaves further optimisation open. Akitaya et al. 2020 lists 1D partial assignment as open in Fig. 1 and conjectures in §6 that its linear §3 algorithm still works. A linear algorithm therefore answers a posed question whose answer the authors conjectured. No source found gives a schedule common to all completions or counts completions.
2. **Fixed-sign shortest program.** No published subquadratic bound was found for any shortest all-layers folding problem. Written-out bounds are O(n⁴) (MIT 6.849 Fall 2012 problem set 1 solutions, problem 3) and O(n²) for related problems (Hu et al. 2019; Dumitran 2015; Boneh et al. 2023). Boneh, Fried, Golan and Kraus 2024 prove an n^(2−ε) SETH lower bound for hairpin completion distance, whose operation compares the two ends of the string, not the two sides of a hinge. Whether and why that bound fails to transfer is an open item for the fixed-sign track.
3. **All cuts** and **shortest program with unknown signs**: no close published match found. Cardinal et al. Lemma 1 bounds the fully unassigned unit case between ⌈lg(n+1)⌉ and 1+⌈lg(n+1)⌉.

## Proposed corrections to existing notes (for the lead to integrate)

From dossier §10. Not yet applied anywhere.

- `papers/related.md`, `papers/precrease.md`: the Arkin §8 alternating example fails for all widths, not only unit widths, because Lemma 4.1 compares the equal-direction neighbours at distance 2.
- `009/prior.md`: Hu et al. Lemma 4 is a same-end dominance lemma. General restriction monotonicity is the project's own argument, not Hu's.
- Boneh citations: the 2024 lower-bound paper is by Boneh, Fried, Golan and Kraus. The 2023 O(n²) paper by Boneh, Fried, Miclăuş and Popa and its O(n³) and O(n² log n) precursors are not cited.
- Missing sources: the MIT problem-set dynamic programme; Akitaya 2020 Fig. 1 "Open" entry; Dumitran Open Problem 3.3.2; Boneh 2024 Lemma 25 (inverse-Fibonacci deletion costs); Uehara 2026 credit to Demaine for the idea in Lemma 8.

## Not retrieved

The full Uehara 2026 chapter and the ScienceDirect and Springer hairpin papers listed in dossier §11. Their bounds are known only through later papers' restatements.
