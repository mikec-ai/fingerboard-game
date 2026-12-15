---
type: Research Note
title: Ordinary binary addresses in the charged reversible compiler
generated:
  by: openai/codex
  at: '2026-12-15T02:59:39.989Z'
superbee_updated_by: openai/codex
---
# Ordinary binary addresses in the charged reversible compiler

15 December 2026 · [Goal](../oracle.md) · [Gate model](../law/gates.md) · [Lean files](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/oracle)

**Local Lean checks passed.** The finite construction is `Crease.Law.Oracle.lane_packed` in `AddressCompiler.lean`. See the goal for replay status. The theorem consumes a `Packed` certificate. Existence and asymptotic pricing of those certificates are separate steps.

## Fixed external order

For d = 2^δ lanes and t time positions per lane, input bit zero is least significant. Lane j, time s is address j·t+s. `order (2^δ)` in `AddressOrder.lean` knows only the address width, lane count and lane length. In particular the address order is independent of data, error budget, source distribution, row width and charge code. `lane_number` and `binary_bit` check this against the natural-number binary digits.

Take n row bits, u offset bits and δ lane bits. Then L = n+u+δ, t = 2ⁿ·2ᵘ. A row is a run of 2ᵘ time steps across all d lanes. Row r and column i·d+j correspond to lane j, time r·2ᵘ+i. The compiler reads three consecutive groups of physical bit positions.

| Virtual input pins | Physical bit positions |
| --- | --- |
| n row pins | u through u+n−1 |
| first δ column pins | u+n through L−1 |
| remaining u column pins | 0 through u−1 |

`Address.route_inj`, `Address.wire` and `Address.join_bijective` prove this uses each original input wire once. Changing row width changes which wires individual gates name. It does not require a permutation gate or table lookup. Each width may be zero. This argument applies to the specified power-of-two geometry. Arbitrary address permutations would require their own upper bound.

## Charged gate semantics

The packed rows provide at most M low masks, each of weight ≤ B, and at most q row-mask occurrences. At every address exactly one occurrence fires on a desired one and zero fire on a desired zero. `Address.eval_row` verifies the actual toggles by parity. `Address.reshape` relates the output to the fixed lane order. `Address.relocate` in `AddressMove.lean` preserves the action of each readout under renaming. Preserving only the truth table would be insufficient for the omission guarantee because canceling readouts can hide large individual supports.

For k = u+δ, the circuit costs at most

    2 · (2ⁿ(2n+1) + 2ᵏ(2k+1) + M·2ᵏ) + q.

This includes both detector banks, every mask and the literal inverse. `lane_packed` returns a native `Circuit (Fin L ⊕ S)` with `Version.start id`, the required table and a `Capped` certificate. The earlier `Gate.native` restores all work bits and XORs the answer into either initial target. Scratch is explicitly a finite sum of detector pins and mask names in `lane_compiler`. The theorem conclusion existentially hides its type. Width, routing distance and compilation time are uncharged in this gate model. The cap tests one readout omission. A preparation omission may still be catastrophic.

## Address countercheck

For n = 0 and u = δ = 1, lanes 00 and 11 give external table 0011 and internal row 0101. Directly reading that row in external order swaps two answers. Swapping the two input pin names restores the promised table. Removing its sole row-mask readout then changes exactly the two lane-one answers, independently of the initial target.

A separate integer check enumerated n,u,δ from 0 through 3 and checked all 3,375 addresses. For each shape with up to eight addresses it enumerated all 2,670 shape-table pairs. Reading the internal rows directly produced 1,216 mismatches. Using the pin permutation reproduced every table for both target inputs. With one mask per row, all 13,700 single-readout deletion trials across the two target values changed exactly the mask weight. These are enumeration results at the readout level. The gate preparation and cleanup claims rely on Lean.

To reproduce the check, compute r,i from divmod(time,2ᵘ). Pack input bits from physical positions [u,u+n), [u+n,L), [0,u) into increasing virtual bit indices. Dividing the packed integer by 2ⁿ must give quotient i·d+j and remainder r. For each table, construct the row mask at offset i·d+j by reading position j·t+r·2ᵘ+i. XOR every selected row mask at the quotient into the initial target and repeat with each row omitted.
