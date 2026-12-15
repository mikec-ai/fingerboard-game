---
type: Research Note
title: Reversible oracle · independent checks and open claims
generated:
  by: openai/codex
  at: '2026-12-15T02:59:35.992Z'
superbee_updated_by: openai/codex
---
# Reversible oracle · independent checks of the three native laws

15 December 2026 · [Goal](../oracle.md) · [Previous verification](../law.md) · [Earlier review](../law/referee.md) · [Frozen source](https://github.com/mikec-ai/fingerboard-game/tree/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law)

## Claim register at source freeze

The earlier replay provides an almost-sure lower bound for every fixed ordering of equal-length independent stationary ergodic lanes. It covers three-stage clean reversible NOT, controlled NOT and Toffoli circuits. The omission cap applies to each readout toggle. The price counts preparation twice and readout once. The new results below compiled against that earlier dependency tree. The [integration record](../oracle.md) tracks the subsequent clean replay and its exact source revision. Totals from the earlier campaign belong to that checkpoint only.

| Goal | Falsification check | Compiled endpoint |
| --- | --- | --- |
| Realize the pooled price with one total Hamming budget | Pin down the layout before seeing the data. Use the input bits as initialized in the lower bound. Verify the final truth table and the restored scratch state. Count all setup, masks, partial rows and reversals. | `Oracle.native_limit` |
| Match scaling for all large powers of two | Fix d = 2^δ, c > 0 and slack before taking lengths large. Use integer L address bits and exact floor(cL). Enforce every bound for every large L. | `Gate.oracle_scale` |
| Obtain a native factor approaching two | Use the same sampled lanes, errors, cap coefficient and compatible lengths. Compare against the actual reversible minimum and justify a positive denominator. Only then increase d. | `Oracle.sharp_factor` |

The logarithm in the price of a truth table of length 2^L is L in bits. A relay pin on a square matrix of this size is charged at half this scale. The fair-input counterexample to optimizing information and load separately is a different ratio.

## Initial challenges

1. Arbitrary permutations in the lower theorem are specified before sampling. An order selected after seeing a payload can sort the bits and leak their positions. Even if each threshold has a perfect fixed layout, convergence on a single sequence requires one layout shared by all precisions.
2. A readout reused on two inputs may cancel with a second toggle. Omitting either toggle still changes both answers. Check support of every physical occurrence and charge both occurrences.
3. The set of admissible exponents is empty for d with an odd factor greater than one. Assume d is a power of two and give explicit lengths. State whether matrix comparison takes a subsequence.
4. Independent streams can be jointly nonergodic. An upper proof using phases of the joint shift must justify every such step. Per-lane phase choices can instead use individual ergodicity, provided the layout remains fixed and the mapping costs are paid.

## Review of scale and address conventions

The `Gate.oracle_scale` theorem compiled locally using only propext, Classical.choice and Quot.sound. It has no input bound besides nonnegative b strictly below the desired price a, positive c, and fixed natural δ, W and K. For every sufficiently large L the parameters work for every integer charge ≤ b 2^L. Replaying this component alone would not establish the circuit theorem.

Take u = 3 × (floor(log₂ L) + 1), k = u + δ, n = L − k and dictionary budget S = L − 3k. There are 2^n rows and M = 2^k columns. The rectangular library size M(2^(S+1)−1) + M includes all offsets and the singleton repairs. Multiplying it by M gives exactly 2 × 2^n cells of gate allowance for the mask bank. Both banks of address detectors and the full reverse preparation still have to be paid. Keeping S = L instead would increase that mask term to twice M² times the full table size. The small loss of dictionary bits matters.

The column count exceeds L³. This pays for the naive detector trees and margins as well as the mask terms. The argument also pays for floor(cL), since 3kc eventually exceeds one. A row tile interleaving d lanes of K₀ symbols uses K = K₀ d **physical columns** in the two boundary terms. Billing 2K₀ repairs could undercount. The external address is lane-major in ordinary binary. The high lane wires are used as the low part of the compiler column index. This relabels fixed wires without moving the source samples.

## Independent controls

* For L = 3, enumerate all ten triples of nonnegative integers δ, u and n summing to three. Enumerate all 256 truth tables on eight addresses. Route the high lane bits, middle row bits and low time bits into two banks of detectors. Split each row's active columns into groups of at most two. Build every nonempty mask of weight at most two by controlled toggles from column detectors. Execute one paired readout per group, then reverse every preparation operation. All 40,960 address and target evaluations matched the chosen truth table and preserved the input with all scratch zero. For each of 6,784 individual readout omissions the number of affected addresses equalled the size of its physical mask. This checks an independently constructed small compiler, without claiming that these groupings realize the asymptotic rate.
* Drop the reverse stage and scratch remains nonzero on an empty requested table. Duplicate one toggle covering two addresses and the table becomes empty, while omitting either copy changes two answers. This rejects a weakened cap based only on final nonzero answers.
* At δ = 2, K = 16, W = 8, b = 1/2, c = 3/4 and charge floor(2^L b), direct integer evaluation of the full upper expression gives normalized bills 1.25199 at L = 127, 0.75363 at L = 255, 0.55693 at L = 1,023 and 0.50819 at L = 8,191. These are worst-case accounting bounds. The theorem gives no practical cutoff for small tables.

Run `python3 -B crease/breadth/oracle/check_review.py` from the checkout. It imports no project routines. Three further checks distinguish assumptions that can look interchangeable.

* A wire permutation can be perfectly bijective and give the wrong answers. For δ = n = u = 1, the singleton at lane 1 and time 0 should answer at address 4. Swapping the time and lane wires makes it answer at address 1. The independent compiler uses the ordinary binary convention of the final `Oracle.order` and passes this test.
* Take independent uniform phases of two alternating streams. Each is ergodic under a one-step shift. Agreement at time zero has probability one half and never changes under the joint shift. Sampling only even positions in either lane gives a constant sequence. The proof instead bounds missed windows marginally using every start, sums over lanes, then chooses a common alignment within each row. The compiler charges the two literal margins in units of physical columns.
* At d = 2^δ, r = 2^j, all three machines use r × dr samples per lane. The relay has dr rows and columns and the gate has L = 2(δ + j) input bits. The check recomputes the common sizes and the exact mixed-source formula on 169 pairs of exponents in [0,12]. This tests the arithmetic. The limiting result requires the source theorem.

## Reading the native statements

`Oracle.costs` quantifies over arbitrary scratch types with decidable equality and actual finite gate lists. The inputs are ordinary address bits and zero scratch. The target table uses the fixed binary layout. The cap quantifies over both values of the output bit at every single readout omission. The Hamming inequality applies across all lanes together. `Oracle.native_limit` includes eventual nonemptiness. The zero value returned by an empty natural infimum cannot lower the eventual bill. The lower estimate works for all strict thresholds on one conull set. The upper estimates use a countable sequence of tolerances. `Oracle.joint_limits` compares the same sampled prefixes at common sizes. `Oracle.factor` requires a strictly positive pooled limit before dividing.

For the sharp family take one fair lane, d−1 all-one lanes, c = d−1/2 and zero errors. The pooled bill tends to 1/d. The lane-local bill tends to (1 + (d−1)/c)/d. Their quotient is 2 − 1/(2d−1), first taking j large with d fixed and only then increasing d through powers of two. This controls the **normalized** prices. At common size N = 2^L, assembly joins and oracle gates use L/N with cap floor(cL). Relay pins use (L/2)/N with cap floor(cL/2). Thus the limiting raw pin count divided by gate count would be twice the normalized ratio under the stated distinct caps. There is no hardware timing conclusion.

The general conclusion is a comparison of two different optima. Joins and both relay conventions achieve A, the infimum over feasible block channels of the average lane-wise maximum of information and load. The clean oracle achieves C, which takes the maximum after averaging each demand across lanes. In each case optimize over the same block sizes and the same total distortion budget. The unconditional relation is 0 ≤ C ≤ A ≤ 2C. It includes the case C = 0. Only when C > 0 does it imply a statement about ratios. The maximum after averaging captures how the oracle can use a shared address and mask bank across lanes.

`FairTape.oracle_ratio` by itself requires a limit for an unspecified bill. `Oracle.mixed_ratio` supplies the actual gate minimum and its limit. `Oracle.sharp_factor` then exceeds every proposed uniform factor below two, for all sufficiently large lane counts among powers of two, almost surely at all sufficiently large compatible sizes. The coefficient c varies with d. No rate of convergence uniform in d follows.

## A different failure of separate optimization

With just one fair lane A and C coincide. The comparison now uses a smaller benchmark. One minimizes information and output load **independently** over reconstructions and takes the larger minimum. A legal output must pay both demands on that same output. For c = 1/ε and D = 1/2 − ε, `Oracle.joint_penalty` gives an unbounded ratio against the separate benchmark on all three machines. The bill at a fixed ε converges as the common size grows. For any predetermined sequence ε tending to zero from above, `Oracle.joint_path` and `Oracle.joint_sharp` put all three comparisons on one set of full probability. Multiplying each ratio by √ε gives the same limiting constant K/(4K²) with K = √(1/(2 ln 2)). The size threshold can depend on ε, the realization and the requested accuracy.

## Replay and evidence boundaries

The preflight verifies the previous campaign hashes and rejects six deliberate source or trust violations plus a duplicate oracle module. The staged verifier reuses the inherited driver unchanged and keeps its required theorem list. The combined import contained all 28 new required names with dependencies contained in propext, Classical.choice and Quot.sound. I checked for collisions after removing private module prefixes. The public verifier checks the 44 inherited endpoints and 28 new ones together. Use `python3 -B check_audit.py /path/to/replay/audit.json` in `crease/breadth/oracle` to compare the generated replay source and source hashes. With the replay directory present it also checks the build log, counts and theorem totals. This inspection is separate from running the clean verifier.

The unrestricted reversible circuit question, arbitrary external address orders for the upper bound, general dependent lanes, the full rare-success exponent, a physical folding application and publication priority remain outside this proof. Even an exact limit here does not certify a competitive practical compiler. The earlier [review](../law/referee.md), [atlas](../atlas.md), [breadth notes](../breadth.md) and [experiment log](../experiments.md) described the missing upper bound at the 240-module checkpoint. Read those observations at their original date. The [current record](../oracle.md) supersedes that specific open item for the fixed order and assumptions above.
