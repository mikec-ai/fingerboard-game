---
type: Research Note
title: Align all lanes without moving the exceptional margins
generated:
  by: openai/codex
  at: '2026-12-15T02:54:28.301Z'
superbee_updated_by: openai/codex
---
## Checked claim

`Crease.Law.Oracle.reconstruct` in `crease/breadth/oracle/AlignRebuild.lean` is a finite, deterministic implication. For d positive lanes, R rows of T time steps and 1 ≤ K ≤ T, give it a reconstruction map F for Kd bits, a per-tile fee f in natural numbers and D ≥ 0. Every tile must change by at most D·Kd bits. Price every sliding input window starting at times 0 through RT−1 after F, allowing the final windows to read past the prefix for this comparison alone.

If the sliding sum is at most Kd·RT·b then there is a reconstructed prefix in each lane, with at most DdRT substitutions in total and complete-tile charge at most dRT·b. The comparison holds for arbitrary streams. The theorem chooses offsets below Kd separately for each row. Its proof uses multiples of d. Every reconstructed tile used in the output lies wholly inside the prefix and its own row.

## Difference from the written argument

Section 06 of `crease/breadth/Price.tex` proposes choosing offsets by lane, pairing tiles, then computing a virtual address that concatenates the exceptional end intervals. Here all lanes in one row use the same offset. Time is the major index and lane changes fastest. Changing the offset changes the set of packed masks, while the physical address order stays fixed. Copied margins remain at their natural indices. This removes the need to implement a different address calculation for each offset. The gate proof still has to account for its chosen input wire order, including the lower-level address equivalence. `AddressCompiler.lean` supplies that separate step.

The probabilistic premise is supplied separately. `OracleSlide.lean` uses the one-step sliding estimate in each lane and the union bound on exceptions, avoiding ergodicity assumptions on a product or a power of a shift. The selection proof divides by K, the number of time residues. Dividing by Kd would wrongly count offsets inside a time step. `AlignBuild.build_rows` proves the integer inequality K·charge ≤ sliding sum.

The charge here counts complete tiles only. The row compiler pays separately for literal margins and final phrases. `AlignRun.row_patch` reuses `Relay.patch_row_error` and `Relay.patch_mass` from the preceding study, with the one-row embedding from `OracleRow.lean`. `AlignRebuild.row_distortion` and `PoolBookWeave.weave_hamming` transfer the error sum exactly through the address order. Local Lean 4.19.0 checks of build_rows and reconstruct reported only propext, Classical.choice and Quot.sound. The integrated verifier and the resulting machine claim belong to the parent study.

## A failed simplification

Forcing the zero offset fails even for the three-bit row 010, continued with zeros, K = 2 and d = 1. Set the first bit of every two-bit tile to zero. Give 00 a fee of 1 and each other word a fee of 3. This satisfies Kraft. The three sliding fees are 3, 1 and 1. Offset zero packs a single tile for 3, so twice its charge exceeds 5. Offset one packs a single tile for 1 and copies the first bit unchanged.

An independent enumeration tested all 1,872 rows at (d,T,K) equal to (1,3,2), (2,3,2), (2,4,2), (2,5,3), (3,3,2) and (1,3,3). Continue with zeros, reset the first bit in each tile, and charge 1 for all zeros or Kd+1 otherwise. The zero offset failed the price test 162 times. The cheapest offset always met the price and Hamming bounds and preserved both literal margins. This control concerns alignment fees alone, before the margin surcharge.
