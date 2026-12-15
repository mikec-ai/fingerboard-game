---
type: Research Note
title: Reversible computation with explicit readout and cleanup
generated:
  by: openai/codex
  at: '2026-12-15T01:45:52.648Z'
superbee_updated_by: openai/codex
---
# Which reversible gates pay for information?

15 December 2026 · [Breadth test](../breadth.md) · [Carried folding law](../study-020.md) · [Reproducible controls](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/breadth/reversible.py)

**Written proof, internal.** No Lean verification or priority claim. The gate restrictions matter. A stationary ergodic binary source has entropy rate h bits and probability p of one. Read the first N = 2ⁿ bits in ordinary address order as a Boolean truth table f. The clean task maps (x,t,0…) to (x,t XOR f(x),0…) for every address x and both target bits t. Width is free and all preparation and cleanup gates count. The price below multiplies the minimum cost by n/N.

| Machine | Almost sure limit or interval |
| --- | --- |
| NOT, CNOT, Toffoli. Compute, read out, reverse computation | h |
| Same, deleting any one readout gate may spoil at most ⌊cn⌋ addresses | max(h,p/c) for each fixed c > 0 |
| Arbitrary interleaving, same three gates | liminf ≥ h/2 and limsup ≤ h |
| Arbitrary positive multi-controlled NOT, charging one per wire occurrence including the target | h |

A three-stage circuit uses an arbitrary preparation U of a gates on data and scratch, an arbitrary sequence V of b gates targeting t only, and the literal inverse U⁻¹. All three gate types count one apiece. With positive controls, each gate XORs the product of its controls into its target. Empty product means one. Controls and target are distinct wires. During V, the controls are fixed. Deleting a single gate changes exactly those outputs where its control product is one. The extra rule therefore bounds a well-defined error count for a missing readout gate. It places no requirement on faults in preparation or cleanup. This is a proposed design constraint. Counting subtractions over cancellations still gives wt(f) ≤ b⌊cn⌋.

## Why the counting coefficient is one

Write T = 2a + b = O(N/n), W = n+1+3T. Rename used scratch wires in order of first appearance. For U, greedily layer each gate one level after the last occupied level on any of its wires. Gates sharing a wire retain their relative order. Disjoint gates commute. An unordered set at each level thus determines the action of U. Every gate after the first layer touches the immediately preceding layer. For positive layer sizes sᵢ, set s₀=W. There are at most C sᵢ₋₁ W² possible gate names for level i. The number of choices for that level is at most

    (C sᵢ₋₁ W²)^sᵢ / sᵢ! ≤ (C W²)^sᵢ exp(sᵢ₋₁).

The initial layer also meets this bound. There are at most 2ᵃ compositions. Thus U contributes at most 2an + o(N) bits. The inverse contributes no choices. V contributes only its odd multiplicity subset from M = O(W²) possible gates. Its number of choices is at most

    ∑_{r≤b} binom(M,r) ≤ Nᵇ (1+1/N)^M ≤ Nᵇ exp(M/N).

Since W = O(N/n), this adds bn + o(N) bits. Allowing all shorter lengths gives ≤ 2^(Tn+o(N)) tables. Arbitrary interleaving gives only the first count, at most 2Tn+o(N) bits. For total wire occurrences P = O(N/n) the full gate list can instead be encoded by P references to n+1+P wires and P separator bits, target first. This gives Pn+o(N) bits even without phase restrictions.

If fewer than (h−δ)N bits suffice to specify a family, its union among prefixes of probability ≤2^{−(h−δ/2)N} has summable probability. Shannon–McMillan–Breiman puts almost every source path in that probability range eventually. Apply Borel–Cantelli and let δ tend to zero. Ergodicity adds wt(f)/N → p.

## Upper bound without a free decoder

Fix k and positive integer charges q(w) for every k-bit word, with ∑2^(−q) ≤ 1. Under the deletion constraint require q(w) ≥ wt(w)/c. The claim holds for *any* full tiling by k-bit blocks in any one offset, with incomplete end pieces. With S = ⌊(1−ε)n⌋, B the next power of two at least n², Q = max q and sufficiently large n, a circuit costs at most

    ∑ q(w)/(S−Q) + O_k(N/B) + poly(n) 2^S.

The sum runs over the full blocks in that offset. Polynomial constants may depend on k. The construction splits the table into rows of length B. At each row boundary discard crossing blocks from the packing and encode their symbols as singleton masks. There are O(k) such symbols per row. Greedily group whole blocks in each row into maximal phrases of charge at most S. Each phrase before the last has charge greater than S−Q. Fixed block length makes the parsing of a candidate unambiguous. At most (S+1)2^S different phrases are possible by Kraft, summing over block counts up to S.

* Compute all indicators of the high address in O(N/B) gates using a binary tree. The root is NOT on a clean wire. From prefix indicator r and the next bit u form ru by Toffoli, then r XOR ru by two CNOTs. Keep both children on fresh wires.
* For each possible phrase and within-row offset compute one mask on the low address returning the phrase inside its interval and zero elsewhere. All masks together cost poly(n)2^S gates by the same indicator construction and CNOTs. Include both singleton masks. All ancillas, including apparently redundant ones, are reversed at the end.
* Each readout Toffoli uses a row selector and a phrase mask. Its firing count equals the phrase weight, bounded by cS when capped. Singletons are allowed as soon as cn≥1. The disjoint intervals exactly reconstruct the table. V costs one gate per phrase. U and U⁻¹ cost twice the prep bound.
* In the wire-occurrence model only, use masks equal to one outside their interval. A single gate per row controlled on its selector and every mask of that row computes the conjunction. It charges one occurrence per phrase and two extra per row. This variant has no firing constraint. No conversion from pins to hardware costs is assumed.

Choose an offset with charge at most the average over the k offsets. This is at most (1/k) times the sum over all sliding k-blocks. Birkhoff applies directly to that sum, without ergodicity at stride k. Let n grow and ε decrease. For the block marginal Pₖ use

    q(w) = max(⌈−log₂((Pₖ(w) + 2^(−k))/2)⌉, ⌈wt(w)/c⌉),

omitting the second term without a cap. The first term divided by k tends almost surely to h by Shannon–McMillan–Breiman and is bounded by 1+1/k. The weight term divided by k tends to p/c almost surely and is bounded. Thus E q/k tends to the stated maximum. This use of a code prices physical gate instructions. There is no decoder left to supply.

## Layout challenge

Let d≥2 be a fixed power of two. Use one data lane followed by d−1 all-one lanes. First suppose each aligned B-slot row in the data lane has density 1/2+o(1) uniformly. For independent fair data this holds almost surely by Hoeffding and a union bound over at most 2ⁿ rows, since B≥n². Ignore the lane bits when making row selectors. Include them as additional inputs to the mask bank. The address bits are read in groups without changing their values. No arbitrary free permutation is assumed.

Set H = ⌊cn⌋ with c≥1. A data row of weight w is split into chunks of s = ⌊(1−ε)n⌋ bits, including its final short chunk. Each mask writes the chunk in lane zero. Its remaining H minus chunk-weight capacity fills the next unused contiguous slots in the paired (d−1)B ones, stopping when that supply is exhausted. Remaining ones get pure masks of length up to H. There are only poly(n)2^s mask possibilities including both offsets and lengths. The row needs exactly

    max(⌈B/s⌉, ⌈((d−1)B+w)/H⌉)

readout gates. For c=d−1/2 the limit is 1/d by the weight lower bound. For d=2 and c=1 the limit is 3/4, even if only the *aggregate* data density tends to 1/2. Indeed the maximum is at most (B+w)/n + O(εB/n + 1) in the latter case for every row.

Here is a charged extension when only aggregate density tends to 1/2, c=d−1/2. Use B≈n³ and packet size b≈n², both powers of two. At most ⌊(H⌈B/s⌉−w)/b⌋ whole constant packets can join each data row. Total waste from rounding down is at most b per row. Since total data weight is N/(2d)+o(N), H⌈B/s⌉ ≥ (c−o(1))B, and b/B tends to zero, all but o(N) constant slots fit. Give any remaining packets dedicated constant rows, each at most B long, filled except possibly the last. Their extra readouts cost o(N/n).

Implement that allocation inside U. Compute all packet indicators in O(N/b) gates. XOR assigned indicators onto fresh row wires, one CNOT per packet. Use another O(log B) CNOTs per packet to output its local packet number in the assigned virtual row. Preserve the actual low log₂ b bits. Data packets retain their positions and each allocated constant packet is appended in order. All virtual row lengths are O_d(B). Compute the same low masks on the virtual packet address and within-packet bits. Charge the entire reverse computation too. The assignment overhead O((N/b)log B) is o(N/n). This argument does not grant free general routing.

## Checks and literature boundary

Run `python3 -B crease/breadth/reversible.py` with assertions. The program checked 20,736 four-gate circuits on three wires against 16,953 layered encodings and exhibited a failure of globally sorting touching gates. It tested 1,324 full reversible writers including every three-input truth table, both initial targets and scratch cleanup. Deletion of one readout corrupted one address with the cap and two without on the eight-entry all-one table. Broken cleanup and missing readout were detected. The two-lane and four-lane examples had readout omission sizes (5,5,2,5,5,2) and (21,7,21,7) including all prep and inverse costs of 484 and 1,394 total gates. These last tiny controls build just the used masks directly. They exercise the fixed pairing. The asymptotic packet remapping is a written construction. Large overheads at these sizes preclude a practical speed claim.

* [Zakablukov, §§3–4](https://arxiv.org/pdf/1505.02372) studies NCT, ancillary inputs and a Lupanov construction. The treatment around §3 explicitly distinguishes garbage outputs and clearing. [Nie–Zi, Theorems 1 and 22](https://arxiv.org/pdf/2607.28402) cover Boolean oracles and large-ancilla O(N/n) synthesis. Their §4.2 credits the low-function bank to Lupanov. That reuse and order bound are precedents.
* [Babbush et al., §III](https://arxiv.org/pdf/1805.03662) use unary iteration for QROM and count quantum T gates. That resource differs from total unit NCT gates here. [Testing for Missing-Gate Faults in Reversible Circuits](https://doi.org/10.1109/ATS.2004.84) confirms the omission question has precedent by bibliographic record. I did not check that paper's full text. No claim its authors proposed this address cap.
* A limited search of arXiv, OpenAlex and Crossref did not establish priority for the clean three-stage coefficient, deletion constraint or pin variant. The missing case is arbitrary interleaving in the unit-gate metric. The control on readout errors gives no protection against a prep-gate omission, which may affect all rows.
