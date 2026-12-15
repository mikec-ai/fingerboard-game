---
type: Project Plan
title: Study 026 · From finite alphabets to linear systems
generated:
  by: openai/codex
  at: '2026-12-15T01:08:00.761Z'
superbee_updated_by: openai/codex
---
# Study 026 · From finite alphabets to linear systems

**15 December 2026 · Active goal.** Attack the [proposed transfer](025/unification.md) for the lower direction of [Claude's Conjecture C](claude/hypothesis-discrete-fourier.md). The signal observation [Sidon construction](signals/weights.md) and the [verified ordered case](study-025.md) motivate this. The mathematical target is a compact set of Hausdorff and Fourier dimension D for every finite integer system under Ruzsa triviality, where D is the limsup exponent of the best compatible integer alphabet. Require a single probability for all strictly subcritical powers. Test a real unit-gap extension and seek genuine higher rank systems with sharp bounds.

## Roles and stopping rules

* The lead owns integration, proof and interface review, the short manuscript, independent Fourier controls, runnable outputs and final synchronization. The initial target is a complete hand proof or a counterexample with the strongest surviving version.
* Recovery, tags and moments have distinct Lean owners. Require a verified general deterministic recovery result and meaningful steps of the probabilistic proof. Keep explicit hypotheses. Only claim formal verification for statements actually checked by a fresh kernel replay. The tag lane also reviews architecture.
* Referee attacks the full argument and then takes over grooming. A finite systems lane contrasts arithmetic constraints and tests negative controls. A separate converse lane looks for sharp obstructions outside the ordered scalar examples. Seek ways to replace case splits or auxiliary assumptions with a single check.
* Preserve the integer versus real precision distinction and repeated positions. Separate a system of simultaneous equations from a list of individually forbidden equations. Track the location of every probabilistic independence assumption. Reproduce failures when memory or independence is removed.
* Prior work, the general reverse inequality, the endpoint power estimate and external review must be reported independently of the lower theorem. No outreach. End with independent review, proof ledger, fresh replay, tested artifacts and clean Git and Superbee sync.

## Early review targets

Two equivalent descriptions of balance need to agree under arbitrary relabeling. Repeated-difference chains collapse to Sidon when pairs can repeat. Test the stronger proposal that for every rational 0<r/h<1 some rank-r system has both exponents exactly r/h. For the Fourier count test matching multiplicities instead of the weaker absence of singleton indices.
