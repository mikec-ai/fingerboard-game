---
type: Research Note
title: Study 026 · A sharp family for every rational exponent
generated:
  by: openai/codex
  at: '2026-12-15T01:19:16.086Z'
superbee_updated_by: openai/codex
---
# A sharp family for every rational exponent

**15 December 2026 · Written argument and finite checks.** For [Study 026](../study-026.md) and [Claude's corrected Conjecture C](../claude/hypothesis-discrete-fourier.md). The upper bounds below are independent of the proposed transfer. The matching Fourier lower bounds use [the new construction](../025/unification.md). The exact integer exponent and compact Hausdorff realization now have Lean proofs described below. The analytic upper bound is written. No publication claim or independent review of this note. The [linear observation study](../signals/weights/linear.md) gives another route to some upper bounds via conditional dimension.

## First simplify the repeated-difference example

Write dᵢ=xᵢ−yᵢ. For h≥2 the system d₁=⋯=dₕ has only balanced solutions on exactly the Sidon sets. If a two-pair equality fails balance, copy its first pair into the remaining slots. It still fails one row. Conversely, an unbalanced simultaneous solution fails balance in a row comparing two differences. A two-pair difference equality is the ordinary equality of two unordered pair sums after switching sides with the negative terms. Repetitions are essential to the lifting argument. Thus the integer exponent is 1/2 and the Fourier upper bound is 1/2 for any length. The exponent 2/3 for three copies would miss the simpler obstruction.

## A rank test after identifying variables

Take an integer system A. Identifying variables adds the corresponding columns. For **every** value the column total in the original tuple after substitution is precisely the column total in the smaller tuple. Therefore an unbalanced solution of the identified system always lifts. The same holds for any single member of a finite list of separately forbidden systems.

Suppose some identification yields the columns (W,−W), allowing zero columns that can be dropped. Write Wᵢ for its nonzero columns and put

    ρ = min over nonempty J of rank(Wⱼ, j∈J)/|J|.

Then **δ≤ρ and F≤ρ**. At ρ=1 both statements are automatic. Otherwise for any probability μ giving an avoiding Borel set positive mass, the stronger obstruction is

    ∫ |μ̂(ξ)|^(2/ρ) dξ = ∞.

This excludes critical integrability. It does not exclude the corresponding pointwise power bound at equality. Take the best bound over all identifications. No assertion that this test is complete.

Keep a minimizing set of columns, equating omitted pairs, then retain independent rows. Both operations preserve the implication for avoiding sets. Denote the resulting r-by-h matrix by W. It has nonzero columns, r<h and rank(W_J)≥ρ|J| for every J with ρ=r/h. On a product of h disjoint subsets of the avoiding set the map x↦Wx is injective. A collision gives a balanced equality, and if xᵢ differs from yᵢ the column sum at xᵢ is Wᵢ≠0. Splitting a size-K integer alphabet into h disjoint parts now gives ⌊K/h⌋^h distinct integer readings in an O_W(N)-sided box of dimension r. This gives δ≤ρ.

### The Fourier upper bound

There is a probability distribution on bases B of the columns with each inclusion probability ρ. For any real weights on the columns, sort in descending order and greedily keep independent columns. The greedy basis meets each prefix in its rank, at least ρ times its length. Both this basis and the constant vector ρ have total r. Summation by parts bounds the greedy weight below by ρ times the total weight. Finite-dimensional separation now places the constant vector in the convex hull of basis indicators. When every r columns are independent one can simply sample uniformly from all r-element subsets.

Assume μ̂ belongs to L^(2/ρ). For smooth compactly supported φᵢ let νᵢ=φᵢμ, also allowing φᵢ=1. Their transforms are in the same space by convolution with a Schwartz function. As uniformly continuous functions in a finite L^p space they vanish at infinity. The pushforward of exp(2πitx₁) times the product measure by x↦Wx has squared transform on ℝʳ

    ∏ᵢ gᵢ(ξ,t),     gᵢ = |ν̂ᵢ(Wᵢ·ξ−t 1_{i=1})|².

This product is the weighted geometric mean over bases of H_B=∏_{i∈B} gᵢ^(1/ρ). By invertible linear substitution,

    ∫ H_B(ξ,t) dξ = |det W_B|^(−1) ∏_{i∈B} ∫ |ν̂ᵢ|^(2/ρ).

These bounds are finite and independent of t. Hölder gives a uniform integral bound for the product. On a fixed ball the product tends uniformly to zero as |t| grows. On its complement use Hölder again. At least one positive-weight basis omits index 1 because ρ<1, so that basis contributes the tail of a fixed integrable function. All other factors remain uniformly bounded in integral. Consequently the pushforward has an L² density by Plancherel, and its norm tends to zero.

Taking all φᵢ=1 at t=0 already shows μ has no atoms, since any atom would produce an atom in the pushforward. If an avoiding Borel set had positive mass, choose disjoint compact subsets Kᵢ in it of positive mass by nonatomicity and regularity. On K=∏Kᵢ the map is injective, with continuous inverse on the compact image L. Thus the pushforward of exp(2πitx₁) 1_K μ^h has variation exactly m=μ^h(K)>0 on L for every t. Approximate 1_K within m/2 in L¹(μ^h) by a product of smooth compactly supported cutoffs in [0,1], using open neighborhoods of each Kᵢ. The variation error after modulation and pushforward is bounded by m/2 independently of t. But the smooth pushforward has variation on L bounded by |L|^(1/2) times its vanishing L² norm. This is impossible. No decay estimate for the restriction μ|Kᵢ was used.

**An alternative avoiding smooth cutoffs.** Finite linear combinations of characters are dense in L²(μ^h). Otherwise a nonzero orthogonal function would yield a nonzero finite measure with identically zero Fourier transform. Approximate the indicator in that space, hence in L¹. Each fixed character shifts the arguments of the transforms by constants and the same basis argument applies. Uniform continuity and finite L^(2/ρ) norm suffice for the required vanishing. The variation proof then works term by term.

Finally, Fourier dimension greater than ρ would supply an integrable transform power 2/ρ. This proves the obstruction.

## Matching lower bound for every r/h

For any 1≤r<h choose a prime p≥h and take

    Wᵢ = pⁱ (1,i,i²,…,i^(r−1))ᵀ,    0≤i<h.

Use the system W(x−y)=0. The unscaled columns form a Vandermonde matrix with every r columns independent modulo p, hence over the reals. The rank test gives ρ=r/h. The first row alone has distinct subset sums, so balance is exactly x=y.

For N=p^(hb), pick r residues mod h and take A to consist of the integers with base-p digits free in those positions only, counting from position zero. There are p^(rb)=N^(r/h) symbols. For each nonzero dᵢ=xᵢ−yᵢ of two symbols the valuation v_p(dᵢ) is the first differing digit position and lies in an allowed residue class. If any dᵢ is nonzero, pick the smallest n=i+v_p(dᵢ). At most r indices attain n, since i is distinct modulo h and n−i must be allowed. Divide Wd by p^n and reduce modulo p. Those indices would give a dependence with nonzero coefficients on at most r unscaled columns, impossible. Hence all readings are distinct. Rounding N down to a power p^(hb) costs a constant factor, so the integer growth is Θ(N^(r/h)).

The proposed transfer now gives a compact avoiding Salem set of dimension r/h with a single measure for all subcritical decay powers. For h=3, r=2, p=3 the two readings are x₀+3x₁+9x₂ and 3x₁+18x₂. The kernel condition on the three differences is proportionality to (9,−6,1). This is a genuinely coupled example, unlike three equal differences.

The same digit construction works simultaneously for finitely many such matrices sharing p and h and with ranks at least r, at least one of rank r. Each may use any unscaled integer columns of full rank on every subset the size of its own rank modulo p, and the powers pⁱ may be permuted. The common restrictions then have the minimum of the individual thresholds.

## A second perspective on rank h−1

For nonzero integer λ₁,…,λₕ consider dᵢ=λᵢt for a common t. If the p-adic valuations of λᵢ run through all residues modulo h, the same construction with h−1 allowed residues forbids t≠0, since v_p(λᵢt) must visit every class. Here t is rational for integer inputs. A rank h−1 matrix with kernel spanned by λ has every h−1 columns independent. Thus both exponents equal 1−1/h assuming the transfer. Taking λᵢ=2ⁱ gives a binary example for every h.

## Lean scope

The following modules in `crease/unified/` compiled locally under Lean 4.19.0 and Mathlib at c44e0c8ee63ca166450922a373c7409c5d26b00b. The printed headline proofs use only propext, Classical.choice and Quot.sound. See the lead's release report for the separate full replay.

* `Valuation.lean` proves `distinct_power_rows` by eliminating a coordinate with differences of adjacent power sums modulo p. The proof of `least_power_residue` removes a common power of p from an integer equality. The main `valuation_reading` theorem expands every coordinate into base-p digits and looks at the smallest i+position for which an input digit changed. The set of pairs contributing at this exponent injects into the allowed residues. Their coordinate indices are distinct modulo p, so the moment equations force unchanged digits there, a contradiction.
* `ValuationAlphabet.lean` proves `valuation_alphabet` for every block count b and 0<r≤h≤p with p prime. One embedding of p^(rb) integers into width p^(hb) permits injective integer readings for all h input slots. This includes repeated inputs, the digit width bound and exact cardinalities. The specialization uses positions 0 through r−1 in each block.
* `ValuationGap.lean` proves `valuation_gap`. It builds a real embedding of the same cardinality with values between 0 and p^(hb)−1 and satisfies `UnitGap` on the paired `primeMatrix` of this note. The argument uses the common `integer_gap_iff` and `paired_iff` instead of introducing a distinct predicate for this family.
* `ValuationTransfer.lean` proves `prime_subset_unique` by specializing the first differing digit argument to binary labels. It proves `valuation_lag` for consecutive block lengths n+1 and selects padding and alphabets before any shift table. Combining [the recovery construction](recovery.md) with the matching lower bound gives `valuation_transfer`. For all 0<r≤h≤p with p prime, the same tagged code works for every admissible table. The series maps its path space continuously and injectively onto a nonempty compact subset of [0,1], of Hausdorff dimension exactly r/h. It has only balanced solutions, and all h-tuples are recovered in order from the r readings. There are no margin, rate or unit-gap premises in this theorem.
* `ValuationCount.lean` defines `primeCount p h r N` as the maximum cardinality of an integer alphabet in [0,N) on which the system has only balanced solutions. `valuation_count` bounds K^h by (CN)^r with C depending only on the system. For every N≥1, `valuation_bounds` bounds the other side by N^r ≤ (p^r K)^h for K equal to this maximum. The lower bound rounds N down to a width p^(hb). Finally `valuation_exponent` proves convergence of the logarithmic ratio to r/h as an ordinary limit over all widths.

These five modules do not prove any Fourier exponent. In particular, exact Hausdorff dimension holds for every table while Fourier decay is sought for a suitable table. The analytic upper bound, lower transfer to a Salem set and extensions to other modular matrices remain written arguments.

## Checks

Run `python3 -B crease/unified/converse.py`. The script verifies 1,004 modular bases and 1,004 choices of positions through h=9. It directly compares all integer outputs of five alphabets, 1,010,410 readings in total. For the rank-two ternary example there are 81³=531,441 distinct readings. All three negative controls exhibit unbalanced collisions. The failures come from using an extra digit position, deleting the p-powers, and keeping real independence while losing modular independence. These tests check finite algebra only.

The upper test says little about a system admitting no nontrivial paired identification, such as some genus-one equations. In general the existence of an alphabet reaching the rank obstruction is a different problem. This does not establish the full reverse direction.
