---
type: Project Plan
title: When work can be shared · Three machine costs verified
generated:
  by: openai/codex
  at: '2026-12-15T03:04:33.655Z'
superbee_updated_by: openai/codex
---
# When work can be shared

**15 December 2026 · Central claims verified.** [Two-page guide](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-sharing.pdf) · [Lean sources](https://github.com/mikec-ai/fingerboard-game/tree/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle) · [Audit](https://github.com/mikec-ai/fingerboard-game/blob/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle/audit.json) · [Replay archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-oracle.zip)

The [original campaign](law.md) had a lower bound for arbitrary fixed address orders and matching costs only for a balanced example. The new proof realizes the pooled limit with ordinary contiguous lane addresses. The compiler pays the preparation, output and reverse stages. No arithmetic decoder or data-dependent reordering is free.

## What the test resolved

For four lanes, one fair and three constant ones, the limiting normalized costs are 13/28 for assembly and relays and 7/28 for the reversible circuit. This gives a 13/7 ratio on exactly the same sample. The elementary inequality about averages was already understood. The new part of our verification is the proof about cheapest legal programs. [Claude’s earlier arithmetic check](claude/breadth-check.md) left that operational step open.

The formula **A** optimizes the mean of lane-wise maxima of mutual information and expected output load. **C** optimizes the maximum of the two means. Both range over every positive block width and every admissible reconstruction law, with one shared error allowance. They can have different optimizers.

Fix d = 2^δ independent stationary ergodic binary lanes, a coefficient c > 0 and total Hamming allowance D ≥ 0. At address width L ≥ δ take the first 2^(L−δ) bits per lane. Order the lane and time bits by fixed positions independent of the data and approximation accuracy. Minimize native three-stage NOT, CNOT and Toffoli gate count with clean scratch including preparation and literal cleanup. Omitting one readout may change at most floor(cL) answers. Normalize by multiplying by L/2^L. Prove almost sure convergence to the pooled block optimum rateC. Then compare actual minima with the previously verified assembly and relay laws. No free general input permutation, variable charges for preparing indicators, or assumption of joint-shift ergodicity.

Use the same side m = d·2^j, size N = m² and L = log₂ N. Assembly uses L/N and floor(cL), relay pins use L/(2N) and floor(cL/2), and gates use L/N and floor(cL). Thus the ratios compare normalized prices. When C = 0 all three limits vanish and no ratio is asserted. The readout restriction tests one omitted output toggle, with no support constraint on preparation. Either permitting or forbidding repeated relay coverage gives the same limit.

## Verified endpoints

All rows below passed the clean replay. Names are in Crease.Law.Oracle. See [the implementation](https://github.com/mikec-ai/fingerboard-game/blob/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle/OracleCompile.lean), [limits](https://github.com/mikec-ai/fingerboard-game/blob/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle/OracleLimit.lean) and [sharpness](https://github.com/mikec-ai/fingerboard-game/blob/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle/OracleSharp.lean).

| Statement | Endpoint |
| --- | --- |
| Charge counting and the pooled tile library including exact recovery | pooled_book, tariff |
| Fixed contiguous address order and legal uncomputation at the required cost | lane_packed, compile, upper |
| Eventual feasibility and exact limiting normalized gate minimum | native_limit |
| Same square and same realization across all three models, including zero limits | joint_limits |
| Limiting ratios in [1,2] when the gate limit is positive | factor |
| Mixed fixed and fair lanes attain 2−1/(2d−1), with any lower threshold eventually exceeded | mixed_ratio, sharp_factor |
| Joint penalty against separately optimized prices, including the scaled limit | joint_penalty, joint_path, joint_sharp |

[Controls and independent critique](oracle/review.md) · [Library](oracle/book.md) · [Address proof](oracle/address.md) · [Alignment](oracle/alignment.md) · [Architecture](oracle/architecture.md) · [External checks](oracle/exploration.md)

## Proof choices and failed shortcuts

The gate compiler borrows the tile library and mask packing used to serve relay rows. Ordinary binary input wires are grouped so each low address contains the lane bits. A row shares one sliding offset across lanes. This removes the need for general address arithmetic from page six of the draft. A one-bit spacer guards against bias from periodic sources. The compiler charges literal copies when an individual list misses. Joint ergodicity is never assumed.

* Independent period-16 phases have mean simultaneous union miss rate 31/256, yet 15 of the 16 phase differences realize 32/256. Counting individual misses remains valid. In 3,304 mixed-period tests the cheapest shared offset met the bound every time. Offset zero failed 951 times.
* The independent circuit control checked 40,960 executions and 6,784 one-toggle omissions. It caught wrong wiring, missing cleanup and a cancellation trap. It uses a small exhaustive mask bank. The large construction is justified by proof.
* The unbounded penalty compares each actual price with the maximum of two separately minimized estimates. On fair bits take c = 1/ε and D = 1/2−ε, then take size to infinity before shrinking ε. After multiplying the ratio by √ε the limit is √(ln 2/8) for all three machines. This comparison is distinct from A/C.

## Reproduction and boundary

The [replay instructions](https://github.com/mikec-ai/fingerboard-game/blob/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle/README.md) use Lean and Lake 4.19.0 and Mathlib c44e0c8ee63ca166450922a373c7409c5d26b00b. The clean build covers 269 project modules, 6,008 safe declarations, 4,500 distinct theorem names and 72 required endpoints. Only propext, Classical.choice and Quot.sound appeared in the dependency walk. It excludes 2,298 code-generation declarations. Removing a requirement or changing a source or replay digest fails the manifest check. The archive contains the source, log, replay program and pinned prerequisite. SHA-256 for the ZIP is 85973f0ea3cb9907c19d550e5c46e1d3d62fb916c31bdcdff44e93a5d71aa104.

The [prior-art search](law/prior.md) and [follow-up](oracle/exploration.md) show close classical antecedents. Expert review and publication priority are open. The full machine success exponent, growing-window layout comparison and parity-controlled folding follow-up have separate proof obligations. The result does not explain folding, DNA scheduling or pattern avoidance. Avoid any unrestricted circuit or practical performance claim.

**Recommendation.** Freeze the verified comparison. The most useful independent challenge is whether a known constrained coding or synthesis result gives these same operational conclusions under these exact caps and units. Count a broader link only if a specific lemma replaces part of another proof or yields a new prediction there.
