# When work can be shared

[Two-page guide](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-sharing.pdf) · [Final Lean statements](OracleSharp.lean) · [Replay manifest](audit.json) · [Superbee review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/oracle.md)

Take four contiguous strings of equal length. The first is a stream of fair coin flips and the rest are all ones. Require exact recovery. At cap coefficient 7/2 the limiting normalized prices are **13/28 for joins and relay pins, 7/28 for reversible gates**. The coin flips take the most information to describe. The other strings place the heaviest demand on output capacity. A readout gate can use both resources across several strings at once.

The arithmetic of maxima is elementary. The proof identifies what the cheapest legal programs in each model can actually achieve. The reversible construction uses the same tile covering and phrase packing arguments as the other machines. Its advantage comes from how it can combine tiles before pricing them.

## Statement and units

Fix d = 2^δ independent stationary ergodic binary streams, a coefficient c > 0 and an error fraction D ≥ 0. Use the first N/d symbols of each stream, in order, and allow up to DN Hamming errors in total. For the common comparison let m = d·2^j, N = m² and L = log₂ N. All prices are minima on these same samples. Hold d, c and D fixed as j increases.

| What is charged | What is capped | Cost multiplier |
| --- | --- | --- |
| [Binary joins](../law/JoinMachine.lean) | Parts with more than ⌊cL⌋ ones are consumed on use. The two input letters are free. | L/N |
| [Relay input and output pins](../law/SourceRelayAggregate.lean) | At most ⌊cL/2⌋ records feed a relay. Both covers and disjoint partitions are allowed as separate models. | L/(2N) |
| [Reversible gates](OraclePrice.lean) | Omitting any one readout toggle changes at most ⌊cL⌋ answers. All preparation, toggles and reverse preparation count. | L/N |

The relay normalization uses log₂ m. A twofold comparison of normalized prices does not mean a twofold difference in raw pin counts or running time. The [reversible model](../law/Gate.lean) uses NOT, controlled NOT and Toffoli gates, clean initially zero scratch, and a separate target bit. The cap only tests omissions during readout. Preparation never touches that target. The output is XORed into either initial value and all other wires are restored.

For a common block length k ≥ 1 choose a joint source and reproduction law in each lane, with the prescribed k-bit input marginal and at most D mean error per symbol across lanes. Write hᵢ for mutual information in bits divided by k, and bᵢ for expected output ones divided by ck. Each infimum ranges over all such lengths and choices.

* **A** is the infimum of the lane average of max(hᵢ, bᵢ).
* **C** is the infimum of max(average hᵢ, average bᵢ).

[PoolRates](../law/PoolRates.lean) defines the optimization. [OracleLimit](OracleLimit.lean) identifies the almost sure limits of the three machine prices as A, A and C. The bounds 0 ≤ C ≤ A ≤ 2C include zero prices. When C is positive both ratios converge to A/C.

## What makes the comparison sharp

All endpoint names in this table are in `Crease.Law.Oracle`. The last five statements have no remaining compiler or source-law premise.

| Endpoint | Result |
| --- | --- |
| [native_limit](OracleLimit.lean) | Legal circuits exist eventually and their normalized minimum converges to C at every sufficiently large address width L. |
| [joint_limits and factor](OracleLimit.lean) | All three limits on the same sequence of squares, with the ratio result when C > 0. |
| [mixed_ratio and sharp_factor](OracleSharp.lean) | For one fair stream and d−1 all-one streams, c = d−1/2 and D = 0, both ratios tend to 2−1/(2d−1). Every threshold below two is eventually exceeded for every sufficiently large dyadic d. Take size to infinity first. |
| [joint_penalty and joint_path](OracleSharp.lean) | For one fair stream, c = 1/ε and D = 1/2−ε, all three actual prices exceed any fixed multiple of the larger of the separately minimized information and load charges for small enough ε and then large enough sizes. The path version works on one full-measure set for any prescribed positive sequence tending to zero. |
| [joint_sharp](OracleSharp.lean) | Multiply each price divided by the separate estimate by √ε. All three approach √(ln 2/8) in the nested limit, with size taken first. There is no assertion for an arbitrary diagonal sequence of sizes. |

The last comparison has no factor-two ceiling. It uses two independently optimized output laws in the denominator. The machines each have to produce one output satisfying the error budget.

## What the compiler pays for

1. [PoolBook](PoolBook.lean) takes one common width K for all lanes. [BookZero](BookZero.lean) handles exact reconstruction separately. [OracleTariff](OracleTariff.lean) charges a flag and enough bits and weight for a literal escape.
2. [OracleSlide](OracleSlide.lean) bounds missed sliding windows lane by lane. Independent streams with a fixed relative phase can fail to be jointly ergodic. [AlignRebuild](AlignRebuild.lean) selects a common offset within each row and charges unmatched ends.
3. [AddressOrder](AddressOrder.lean) fixes external address i·(N/d)+t for lane i and time t. A fixed choice of input wires moves the lane bits into the column index. This avoids the more general virtual address arithmetic sketched in the [draft](../Price.tex). No input permutation depends on the realized table.
4. [RowPack](RowPack.lean) and [AddressCompiler](AddressCompiler.lean) turn the selected words into bounded masks. [Scale](Scale.lean) pays for both indicator banks, both directions of preparation, row edges and every readout. [OracleCompile](OracleCompile.lean) constructs an actual legal circuit. The [earlier converse](../law/SourceGate.lean) permits any address order fixed in advance.

## Replay

Use Python 3.10+ with assertions enabled. Run from the repository or extracted archive root. The first three checks use only the standard library. The manifest check compares hashes and runs rejection tests. The shell command performs the clean build and kernel replay. Use a new output directory.

```sh
python3 -B crease/breadth/oracle/check_review.py
python3 -B crease/breadth/oracle/check_offsets.py
python3 -B crease/breadth/oracle/check_audit.py
# Lean and Lake 4.19.0 on PATH. MATHLIB points to a clean cached checkout at
# c44e0c8ee63ca166450922a373c7409c5d26b00b with its package dependencies.
crease/breadth/oracle/verify.sh --mathlib "$MATHLIB" --jobs 4 --output /tmp/crease-oracle
python3 -B crease/breadth/oracle/check_audit.py /tmp/crease-oracle/audit.json
```

The 15 December 2026 replay covered 269 project modules, 6,008 safe declarations and 4,500 distinct theorem names. It skipped 2,298 code-generation declarations. The dependency walk found only `propext`, `Classical.choice` and `Quot.sound`. The [proof archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-oracle.zip) includes the log, replay program and guide. In the extracted archive use `python3 -B crease/breadth/oracle/check_audit.py audit.json` to check the log and counts too.

The verifier stages the pinned [earlier driver](../law/verify.sh), keeps its 44 required endpoints and adds 28. It obtains AllPacket.lean from the pinned Git object or its archived copy. All project modules are rebuilt. The Lean toolchain, Mathlib and their upstream dependencies remain trusted. See [NOTICE](../law/NOTICE) and the [Mathlib license](../law/LICENSE-Mathlib).

[check_review.py](check_review.py) independently exercises all 256 truth tables on three input bits, both target values and all ten splits of the address width. It tests 40,960 executions and 6,784 readout omissions, including controls for cancellation, swapped wires and missing cleanup. It uses a small exhaustive mask bank. [check_offsets.py](check_offsets.py) checks 39,012 periodic samples. Choosing offset zero fails in 951 of 3,304 mixed-period tests. Selecting the cheapest shared offset passes all of them.

## Limits of the result

These are asymptotic existence and minimum-cost theorems. The construction may need enormous tables. They give no practical speedup, no unrestricted circuit lower bound and no new theorem for folding, DNA or pattern avoidance. The packed-versus-spaced growing-window claim and the full machine success exponent in the draft remain outside this verification. The [prior-work review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/law/prior.md) describes classical antecedents in coding, covering and circuit synthesis. Priority remains open.
