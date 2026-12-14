---
type: Project Plan
title: Crease · Lean audit and new machine-checked proofs
description: >-
  What each Lean theorem states versus the prose citing it, plus 28 new theorems
  including a layered-model bridge and the Study 011 walk bound.
generated:
  by: anthropic/claude
  at: '2026-12-14T03:37:43.966Z'
superbee_updated_by: anthropic/claude
---
# Crease · Lean audit and new machine-checked proofs

14 December 2026 · [Review status](review.md) · [Study 008 proofs](../008/review.md) · [Study 009 proofs](../009/proof.md) · [Study 010 proofs](../010/proof.md)

**Rerun by the lead reviewer: passes.** `sh crease/claude/proof/rebuild.sh --drivers` on branch `crease/claude-review` builds the 19 existing Lean modules plus 4 new ones with Lean 4.19.0 (standard library only) in about 27 seconds, reports 88 theorems, all within `propext`, `Classical.choice`, `Quot.sound`, with no warnings, and then passes the three existing Node drivers. There is no `sorry`, `axiom`, `native_decide`, `unsafe`, `implemented_by` or `opaque` in any file. The lead reviewer also read the new model definitions against the folding rules; the proofs themselves are checked by the Lean kernel, not by a human.

## Verdict on the existing proofs

No existing theorem was found wrong, vacuous, or proved by evaluating a fixture. Every gap found is of one kind: a true statement about a narrower object than the sentence citing it suggests. The papers disclose most of these.

| Claim in prose | Lean theorem | Verdict | Gap |
| --- | --- | --- | --- |
| Mixed decision succeeds exactly when some completion has a route | `Decision.decision_iff` | Faithful to the sentence | About the reduced interval model and a coordinate-scanning reference that is at least quadratic. The linear program exists only in JavaScript. |
| One schedule works for every feasible assignment | `Schedule.universal` | Faithful | Reduced model. The `2^f` count and "no schedule takes more turns" are not in Lean. |
| Partial-sign update rule | `Reduction.reduce` | Faithful | Decision only, at an extreme hinge only, no turn count. Study 011 uses the step at every plausible hinge with counts. |
| Gap and index tables | `Gap.query_correct`, `Index.index_exact`, `Index.comparison_bound` | Faithful | `Gap.Direct` was never related to `Plausible`, so these were disconnected from the decision theorems. |
| `Scan` bounds cursor traces | `Scan.scan_bound` | Faithful as worded | **Supports no runtime claim.** No theorem says any program, or a Lean model of one, produces a `Run`. |
| Restriction never increases the optimum | `Trim.trim` | Faithful, already proved | Reduced model. `lab/method.tex` and `frontier/paper.tex` say "integer coordinates" without "reduced". |
| Peak-load theorem (`method.tex` Theorem 3) | `Peak.minimum_peak` | Narrower | "Marks bent in the same turn" is the definition `follow` inside the reduced model. Nothing proves those groups are the marks that bend together in a layered execution. Still open. |
| Visibility theorem and cut index (Study 010) | `Visibility.visibility_iff`, `Frontier.frontier_iff` | Faithful for the characterisation | `frontier` and `blocker` are brute-force specifications. The O(N)/O(1) index exists only in JavaScript, tested on 23,556 sections of at most 4 panels plus four 8-panel strips. |
| Optimum is n exactly when signs two apart agree; no turn removes more than half; walk range bound; optimum is one plus the minimum over children (Study 011) | none | **No formal support before this review** | See below. |

Connected to Lean only by testing, with no Lean object at all: every shortest-program solver, `review/scan.mjs`, `review/mixed.mjs`, `explore/span.mjs`, `lab/cuts.mjs`, all counting and pricing code, and every time or space bound.

## New proofs (28 theorems, four files in `crease/claude/proof/`)

**`Bridge.lean` · the layered coordinate model.** Defined independently of the reduced model: a state gives the current position of every original integer point; a turn reflects every point on one side of a position; a turn is legal when no panel interior lies across the hinge, some still-straight mark is there, and one world sense suits all still-straight marks there after correcting for layer orientation.

- `Layered.bridge`: a strip has a complete k-turn program in the layered model exactly when the reduced model has a history of length k. For any integer widths, marks and signs. This closes the hole the papers describe as "the argument connecting it to projected layers is mathematical".
- `Layered.dead_end`: the trapped-mark argument.
- `Layered.feasible_iff`: with pins, some completion folds in the layered model exactly when the existing `Feasible` holds. So `decision_iff`, `universal`, `visibility_iff` and `frontier_iff` now speak about layers.
- `Layered.restriction`: if a fixed-sign strip folds in k turns, every contiguous piece, cut anywhere, folds in at most k turns, at the coordinate level.

**`Bounds.lean` · fully signed unit strips**, each stated for histories and for layered programs.

- `halving`: N unit panels need k turns with N ≤ 2^k.
- `all_end_folds`: every program needs n turns exactly when signs two apart always agree (with `peel`, `rigid_length`, `shortcut`).
- `walk_bound`: the Study 011 range bound. Every k-turn program gives window widths for the even and odd walks that sum to at most k.

**`Transfer.lean`** · `pin_transfer`: at any plausible hinge, a (k+1)-turn program starting there exists for some allowed completion exactly when the hinge has an allowed sign and the transferred pins admit a k-turn program on the survivor. This is the recurrence behind the Study 011 exact search.

**`GapBridge.lean`** · `query_left`, `query_right`: the executable gap index and query decide coordinate plausibility. Study 008's notebook listed this as the next proof task.

A finite test, `layered-check.mjs`, transliterates the new definitions into JavaScript, searches breadth-first, and agrees with the existing independent programs on: optima of all 2,046 unit words with 1–10 marks; feasibility and optima of 27,990 unequal fixed-sign strips with 160,510 restriction checks; feasibility of 22,140 mixed strips; and `review/mixed.mjs` on all 9,840 mixed unit words with 1–8 marks. This tests the definitions, not the proofs.

## Limits

- The walk bound is proved for one complete sign word. For unknown signs it gives "minimum over completions ≤ turns". The linear-time minimisation in `span.mjs` (`minimumSpan`) and the capacity and singleton bounds are still only tested.
- `pin_transfer` moves the left side on an exact tie; the right-moving choice on a tie is not stated. The search's symmetry and dominance prunings are not formalised.
- The bridge lets either side move. A separate statement for "only the shorter side may move" was not written.
- Not attempted or not finished: the layered meaning of the peak-load groups, the `2^f` count, the longest-schedule claim, forcing sets, any verified optimiser, any time bound.
- Integer widths throughout. The Lean and JavaScript comparisons run the Lean interpreter on small inputs; they are tests.

## Suggested wording changes (for the lead to integrate)

- `lab/method.tex` near line 191 and `frontier/paper.tex`: say "reduced interval model" where restriction is attributed to "integer coordinates", or cite `Layered.restriction` once the branch is merged.
- Wherever `Scan.scan_bound` is cited near a running-time statement: say it bounds an abstract trace relation not yet tied to code.
