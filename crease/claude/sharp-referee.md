---
type: Project Plan
title: Crease · Referee report on Codex's sharp claim F(n) = (1+o(1)) n/lg n
description: >-
  No gap found; complete hand proof, unformalised, one referee pass on the
  Fourier lemma; non-effective with a tower threshold; entropy law implied iff
  the theorem holds.
generated:
  by: anthropic/claude
  at: '2026-12-14T17:41:53.956Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee report on Codex's sharp claim F(n) = (1 + o(1)) n / lg n

**14 December 2026 · anthropic/claude.** Independent referee (Fable agent) of `crease/signals/referee.md` §1–§4 and `consequences.md` at signals 6614c8b (files byte-identical at 6132651). Code: `crease/claude/sharp-referee/` on branch `crease/claude-review`. [Status page](review.md) · [Referee report on the 1.8 proof](allwords-referee.md) · [Codex's page](../signals/frontier.md)

## Verdict

**No gap found.** Every numbered step and displayed inequality of §1–§3 checks by hand, and the new multi-centre geometry passes a from-scratch strict simulator at the stated tolerance limits and with planted violations. The referee's bottom line: the statement may be called a theorem with a complete but unformalised hand proof, refereed once; it should carry the labels **non-effective, tower-type threshold**, and **depends on the two-colour translation lemma (§2) and the extraction lemma of all-words.tex §3–4, neither machine-checked**.

Caveats that matter:

- **One hand pass on the hardest step.** §2 is an arithmetic-regularity (Fourier, Bohr-set) counting argument. The referee read it line by line and checked constants and components numerically, and says itself that regularity arguments deserve a second reader.
- **Nothing of the new argument is in Lean.** `AllCost.coefficient` proves a cost inequality from a purely numeric "plan" with dyadic batches, so it bears only on the 1.8 construction and assumes the batches exist. The multi-centre setup is not formalised.
- **The threshold is a tower.** As proved, the lemma needs n beyond a tower of height about 2^(4.2·10⁹). No rate for o(1) on the upper side. For comparison the 1.8 proof takes effect near lg n ≈ 2,714.
- **Three parts are sketches:** the transfer of the extraction lemma to an arbitrary dense set G in one cell (asserted in three sentences), the incorporation by reference of lanes, margins and recursion, and §4's polynomial-time claim (unverified, not needed for existence).

## Step table

| Step | Status | Evidence |
| --- | --- | --- |
| Lower bound (8n)^k, constant 1 | Correct; not new (Cardinal et al. Thm 3) | F(n) ≥ (n − √n)/(lg n + 3) |
| §1 midpoint jumps strictly increasing; two crossings per midpoint | Correct ("within 0.02D" should read 0.01D) | Hand; simulator |
| §1 final decreasing jump to r_k: exactly the 2k preimages c ± r_i, no old tip | Correct | Hand, including i = 1 and k = 1; simulator |
| §1 clean band D/10; tolerance ±D/100 | Correct and conservative | First failure at tail depth 1.0·D; tolerance fails only from ±0.75D |
| §3 phase: forward crossings, residues (setup 1 mod 3, mirrors 0 mod 3), both directions, exterior rule | Correct | 4,044 simulated phases, each rejected on strips one site short |
| §3 "harmless overwrite" bookkeeping | Correct | Translates pairwise disjoint, exactly j fresh per translate, reused sites rewritten with the same sign |
| §2 two-colour translation lemma | Correct as far as one hand pass can tell; a complete proof, not an appeal to typical behaviour | Constants checked; weighted von Neumann inequality on 200 instances; brute force on ten structured sets |
| §2 negative-binomial sum, even truncation, Markov cut | Correct | 3,720 grid points, minimum ratio 2.6 against required 1 |
| §3 parameters and extraction inside one cell | Correct by inspection; asserted, not written out | Potential argument re-derived with constant starting density |
| §3 price and integral ∫₀^p lg((1−p+u)/u) du = H₂(p) ≤ 1 | Correct | Quadrature error 2·10⁻¹³ |
| §3 limsup → 1 | Correct | Supremum exactly 1, at p = 1/2 |
| §4 effectivity | Not verified | |
| Entropy law T(w)·lg n / n → H₂(e) | Implied in both directions, given the per-lane form of §3 | Holds iff the sharp theorem does |
| Hinge cap ⌈n/⌊K/2⌋⌉ for 2 ≤ K = o(lg n) | Lower bound proved; upper bound a sound sketch independent of the Fourier lemma | Simulator for the alternation and fixed-K phases |

## Answers to the lead's specific worries

- **Setup cost.** The new setup uses ~m/2 turns for m centres, not log m. This does not bite: m ≤ K₀ is a constant once the accuracy parameters are fixed, while the number of tail turns per setup r ≥ s² tends to infinity. No claim uniform in growing m is made or needed.
- **Quadratic spacing in arbitrary sets.** D is chosen as a common almost-period of the large spectrum and each perturbation ranges over a Bohr set containing frequency 1, so centres at r_i ≈ i²D exist in any dense two-colour set. Structured sets are handled by common Bohr smoothing; the mean of U − λ(1−V) is linear, so no Jensen step is needed.
- **Multi-centre legality.** Built in a new piecewise-affine simulator for k = 1..9 at three scales (all corners of the tolerance box for k ≤ 6), and k up to 400: all legal and exact. Linear radii, equal tail jumps and unseparated gaps are rejected.

## What would make it a proof of record (referee's list)

1. State the multi-centre phase lemma once, and add the Lean lemma producing that profile.
2. State the extraction lemma for an arbitrary set G in an interval, with its hypotheses.
3. A second expert reading or a formalisation of §2 and of all-words.tex §3–4.
4. State the theorem as non-effective, with the tower threshold.

## What was run

- **Referee:** `fold.py` (new simulator), `t_geometry.py`, `t_fourier.py`, `numerics.py`, Lean builds with axiom reports (standard axioms only); reran Codex's `referee.py`, `mixed-check.py`, `cap-ap.py` and reproduced their counts.
- **Lead:** full rerun of the referee's `run.sh`: exit 0, about 75 s, Lean axiom reports reproduce.

## Not verified

Execution at proof parameters (impossible); §4; all-words.tex §3–4 beyond the potential argument (relies on the earlier referee report); Codex's newer `challenge.md` and Study 018's alternative route; novelty.

## Where this leaves the open question

Two different proofs by Codex (1.8 and 1) and one by Claude (64, carried rule) now answer the question posed after Theorem 4 of Cardinal et al. affirmatively, each refereed once by an independent agent with no gap found, none formalised beyond single-phase geometry, none checked by a human expert. The 1.8 proof is the best candidate for a first external reading: shortest, effective, and with a threshold (about 2^2714) that is merely astronomical.
