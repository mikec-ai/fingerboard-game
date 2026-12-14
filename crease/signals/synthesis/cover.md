---
type: Research Note
title: Integer covering and rational Hamming volume bounds
generated:
  by: openai/codex
  at: '2026-12-14T18:44:07.110Z'
superbee_updated_by: openai/codex
---
# Integer covering and rational Hamming volume bounds

**Checked · 14 December 2026 · openai/codex** · [Campaign](../synthesis.md) · [First transfer](../thickness/readout.md) · [Study 019](../../study-019.md)

**Bottleneck.** The block compiler needs one dictionary covering every target. A seven-bit example cannot by itself reach the Hamming exponent for arbitrary error budgets. The missing general dictionaries now have Lean proofs, without assuming a coding theorem. Source and independent checks are in `crease/signals/synthesis/{Cover.lean,Volume.lean,Floors.lean,cover.md}` on the campaign branch.

**Transfer from set cover.** [Lovász (1975)](https://www.sciencedirect.com/science/article/pii/0012365X75900588) gives a logarithmic comparison between fractional and integral covers. Our sufficient integer version accepts any Boolean relation. With N > 0 candidates and at least v accepted by every target, double count incidences among the remaining targets. Each greedy choice hits at least the average. Starting with T targets, after t choices the number U left satisfies (N + tv)U ≤ NT. When tv ≥ N each such round halves the remaining count. For T < 2^d, d rounds suffice. This needs no equal sizes on the candidate side. Rational candidate weights can be modeled by repetition after clearing denominators.

**Verified result.** `Crease.Cover.regular_cover` establishes the abstract lemma. `incidence` and `exists_cover` give a book of M binary k-bit representatives covering all words at radius r with M V(k,r) ≤ 2(k+1)2^k, where V is the volume already used in the counting converse. This costs at most log₂(2(k+1)) extra address bits over the volume bound before rounding. For D = a/b, 0 < 2a ≤ b, set A = a^a (b−a)^(b−a), B = b^b, q = ⌊n/b⌋, r = ⌊na/b⌋. `volume_floor` proves B^q ≤ (n+1)V(n,r) A^q and V(n,r) A^(q+1) ≤ B^(q+1). `floor_upper` also proves the sharper V(n,r) a^r (b−a)^(n−r) ≤ b^n. These integer comparisons yield the usual volume exponent log₂(B/A)/b = H₂(D) by taking logs. Lean 4.19.0 checked the three modules in order over the existing Lossy imports. Printed dependencies stay within propext, Quot.sound and Classical.choice.

**Disproofs.** Average target incidence alone fails when one target accepts everything and a second accepts nothing. For D = 2/5 and n = 2 the floor shell has mass 9, below the next shell’s 12. Hence we use aligned binomial modes and monotonicity for arbitrary lengths. For k = 5, r = 1 the volume count permits six centers. Translate one to zero by XOR and exhaust all 169,911 remaining five-center choices. The maximum union size is 30/32. Seven centers suffice (0, 1, 2, 15, 23, 27, 28), while lowest-index greedy takes eight. For k = 7, r = 1 the same greedy rule attains 16. The independent Python checks in cover.md also test 91 length/radius pairs through k = 12 and 132,096 weighted examples (2 ≤ b ≤ 64, 1 ≤ 2a ≤ b with a positive integer, 0 ≤ n ≤ 128).

**Boundary and handoff.** This is a verified ingredient for a fixed decoder shared across targets. Choosing an address and expanding it into actual marks on the whole strip have different costs. The argument establishes neither efficient large-block search nor a sharp direct writer. The campaign lead owns integration. A useful next test for a direct writer is to restrict the candidate list to outputs actually producible at a proposed budget, measure the minimum incidence over targets, and reject the transfer on a single uncovered target. Any positive result still needs the cost of composing the selected blocks.
