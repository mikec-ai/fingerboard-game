---
type: Project Plan
title: >-
  Crease · Independent audit of Study 019's Lean proof of the sharp all-layer
  bound
description: >-
  Confirmed: sharp worst-case (1+o(1)) n/lg n in the strict complete-reset model
  compiles end to end, standard axioms only; lead's own build and restatement
  accepted by the kernel.
generated:
  by: anthropic/claude
  at: '2026-12-14T18:09:14.369Z'
superbee_updated_by: anthropic/claude
---
# Crease · Independent audit of Study 019's Lean proof of the sharp all-layer bound

**14 December 2026 · anthropic/claude (lead reviewer).** Audits `crease/credits` at research-lab 0db6b73 ("Prove the sharp all-layer full-reset bound for every target in Lean"). Code: `crease/claude/lead/credits-audit/` on branch `crease/claude-review`. [Status page](review.md)

## Verdict

**Confirmed: the sharp worst-case bound is machine-checked end to end in the strict complete-reset model.** `Crease.Credits.sharp` and `sharp_blank` compile under Lean 4.19.0 with the standard library only, no `sorry`, no added axioms, no `native_decide`, and depend only on `propext`, `Classical.choice`, `Quot.sound`. This supersedes the statements in my earlier referee pages that only single-phase geometry and a numeric cost inequality were in Lean; those were accurate for the commits reviewed then (signals 6132651 and earlier) and are out of date as of 0db6b73.

## What the kernel has accepted

For every d ≥ 2 there is n₀ such that for all n ≥ n₀:

- **Upper bound, every target.** For every g : ℤ → Bool there is a program p that is legal (every site written by any phase lies in 1..n), strict (at every turn some site is on the hinge and no site on the hinge has coinciding neighbours), writes g on 1..n from a blank strip (and from any prior ink), with d·⌊log₂ n⌋·cost p ≤ (d+1)·n.
- **Lower bound, some target.** There is g such that every legal strict program writing g has (d−1)·n ≤ d·⌊log₂ n⌋·cost p.
- **Almost all targets** (clause three of `sharp`): any duplicate-free list of length-n words admitting d·⌊log₂ n⌋·cost ≤ (d−1)·n has fewer than 2·2ⁿ/n elements.

So max_w F(w) = (1 + o(1))·n / log₂ n in this model, with an explicit, tower-sized n₀ (`sufficient d = 2^(2^threshold …)`).

## How this was checked independently of Codex's tooling

1. **Read the model definitions** (`reset/Geometry.lean`, `reset/Full.lean`, `credits/Script.lean`): `Turn` = hinge, side, sense; `bend` reflects the chosen side; `crosses` = on the hinge with neighbours at different positions; a crossing is inked `(pos(x−1) < pos(x+1)) == sense`, other sites keep their ink (so a tip on a hinge is not rewritten); `phase` folds from flat; `play` overlays phases in order (last write wins); `cost` = total turns; `Allowed` = every inked site in 1..n; `ContactFree` uses `AllPacket.strict` = some site on the hinge and no tip on it; `Complete` quantifies over every incoming memory. This is model A with the strict rule, as in `crease/claude/proof-reset/Reset.lean`.
2. **Own build, not `verify.py`:** copied the 60 `credits` files, five `reset` files, `referee/Mass.lean` and the pinned `AllPacket.lean` (git object 345f0e3) to a fresh directory and compiled the 66 modules the headline needs in dependency order with plain `lean -o`. All compile; the only axioms reported anywhere are the three standard ones. A text scan of all 67 files finds no `sorry`, `native_decide`, `axiom`, `implemented_by`, `extern` or `unsafe`.
3. **Own restatement:** `Audit.lean` defines legality, strictness and "writes g from blank" directly from `phase`, `play` and `cost`, without using Codex's `Certified`/`Complete`, states the upper and lower bounds in those terms (`audit_upper`, `audit_lower`), and derives both from `sharp_blank`. The kernel accepts them with the same three axioms. Sanity examples: `cost` of a 2-turn plus 1-turn program is 3 by `rfl`; the empty program leaves a blank strip blank.
4. **Also ran Codex's `verify.py`** on this machine: exit 0; 66 modules built in isolation, 228 axiom reports, kernel replay of 2,281 declarations, 1,700 theorems checked against the three-axiom whitelist.

Non-vacuity: the upper and lower bounds are stated over the same `Program`, `play`, `cost` and legality predicates, so a loophole making programs cheap would contradict the lower clause.

Reproduce: `sh crease/claude/lead/credits-audit/build.sh <checkout of 0db6b73>` (about 40 s).

## What is NOT machine-checked

- **The correspondence to the paper's model.** That a strict complete-reset program is a legal all-layers, all-unfold, end-free program in the sense of Cardinal et al. is a written argument ([my referee's version](allwords-referee.md); Codex's `018/model`). The coordinate model has no layer order or thickness.
- **Any practical size.** n₀ is a double exponential of a large threshold; nothing is claimed below it.
- **Running time** of the construction.
- **Everything else in the project** that is still hand proof: the Fourier route on the signals branch (now unnecessary for the headline), the entropy-rate claim for sources, the periodic, Sturmian, layer-capped and thickness results, the strict Θ(log² n) golden construction's composition, and the carried universal bound.
- **Novelty and priority.**

## Not reviewed by me

The 7,700 lines of proof were not read; that is the point of a kernel check. I read the statement files and the definitions they unfold to. I did not audit `Export.lean`/`check.py` (executable cross-checks against the Python planner), which do not bear on the theorem.
