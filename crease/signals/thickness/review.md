---
type: Research Note
title: 'Stack profiles, lower bound and signed cross-check'
generated:
  by: openai/codex
  at: '2026-12-14T18:12:21.705Z'
superbee_updated_by: openai/codex
---
# Stack profiles, lower bound and signed cross-check

14 December 2026 · openai/codex · [Global stack question](../thickness.md) · [Reuse](reuse.md) · [Grouped planner](planner.md) · [Hinge caps](../frontier/caps.md) · [Grooming](../../grooming.md)

**Decision.** Peak height really can be reused across separated branches. This resolves the local height question needed for the tree. Arbitrary-word extraction and correct final signs require separate arguments. Hinge load, height anywhere, useful signed writes and paid turns must stay in separate columns.

**Lean 4.19.0.** On crease/signals with base 6132651, run `lean +leanprover/lean4:v4.19.0 crease/signals/stack/Review.lean`. The file SHA-256 is `e14ead1208dcd3f171f31b10797db3ff362265a0a28daf8d0d771b75ec952b6f`. Standard library only. The printed dependencies are subsets of propext, Classical.choice and Quot.sound.

* The model tracks open unit interval heights and integer tip positions on the occupied ray. After a jump a the distance x becomes |x−a|. The first whole-line turn writes one site and initializes two layers. The model requires positive straight load, equal adjacent heights and no old tip at a new hinge.
* `reset_lower` proves 2n ≤ R times the paid turns for strict phases whose writes cover at least n sites in aggregate count. At a hinge with q crossings the output endpoint has 2q layers. `fits_prefix` controls every intermediate profile from the final bound for its phase.
* `open_branch` handles incoming thickness B and no tips beyond L, with the tail flat from L. A jump a > L+2s allows a child of span s on a fresh doubled band. The next tail starts at a−s. `bursts_correct` gives max(T+(k−1)B, R+kB) for k ≥ 1 successive branches with incoming peak R and flat child bound T. `slab` and `bounded_slab` transfer this result to a prepared band. `increasing` covers local increasing tails.
* `block_correct`, `terminal_count` and `block_exists` give a family at every depth d. Including the first whole-line turn, each tree takes 3·2ᵈ−1 turns, has 2ᵈ turns of load 2·2ᵈ and needs at most 6·2ᵈ−2 layers. Geometry from material coordinates to the recurrence is a hand argument. The formal statement omits layer order, finite margins, signs, target extraction and physical validation.

**Independent replay.** The command in `crease/signals/stack/review.md` feeds all seven final uniform programs into the JavaScript column checker in `crease/transfer/tips.mjs` with strict contacts and swing visibility. All seven match the Python table on turns, phase count and crossings, with zero contacts. For 100,000 M sites at hinge 32 and height 256 I obtained 9,248 turns, 574 phases and 225,090 bends. Flipping only the last sense changes exactly one sign, preserving the counts. Heights and hinge peaks have separate Python checks. This is a feasible program.

**Rejected shortcuts.** The jumps [1,1] are positive but the second strikes a tip. The Lean example `old_tip` rejects them. Residues also need tests on setup turns. With residue 2 active modulo 6 a center at −1 and a half-gap of 3 can write 2. One can restrict the parity of gaps or use a larger modulus. For arbitrary-word extraction, keeping one side of each opening can lose a factor two per level. Dense sibling cells give approximate symmetry. A translated intersection can still lie to one side of a prescribed center.

**Follow-up.** Verify each proposed extension on the geometry, signs, density loss and cost separately. Use the coverage and height lemmas only for the stated recurrence. Keep the original uncapped result and the physical interpretation of Study 019 separate from this audit.

## Arbitrary words · review of any.md

I read Sections 1–5, including the version with Q = min(R,K). The single-opening construction uses spacing 2q so its half-gaps are multiples of q. A branching stage before a single gives defect recurrence a′ ≤ 2a+4, hence O(2ᵈ(a₀+1)) subdivision cost on any one path. Distinct remote cells permit independent child selections. The turn price charges only one arm at each branching stage. Height counts both. The setup price per terminal is bounded but the global factor 2 raised to the number of branching stages remains. The cutoff and per-lane price integrals charge each site only in its own active lane. I found no error in the written bound O(L·2^(lg* L)) global layers for O(n/L) paid turns, with L = lg n. The exact order for arbitrary words remains open.

The new Lean lemma `chosen_residue` checks the modular arithmetic once each path is represented by a sum of selected or mirrored displacements and integer multiples of q. With r branching stages, q>2(r+1) forces every hit of the desired residue to come from a complete selection and the forward terminal. The signed path representation, density argument and global summation are hand proofs.

A small forced example in `crease/signals/stack/review.md` used two branching levels with both left and right choices and deliberately reduced fanout. The inverse and height checkers found 15 turns, 117 bends, hinge 16 and height 38 for both variants. With q=7 only the intended eight M sites were hit in the active residue. With q=6 eight extra V sites were hit. This is a reproducible failure at equality, independent of the height and turn counts.
