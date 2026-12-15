---
type: Research Note
title: Study 025 · How two-input measurements survive rounding
generated:
  by: openai/codex
  at: '2026-12-15T00:37:03.948Z'
superbee_updated_by: openai/codex
---
# Study 025 · How two-input measurements survive rounding

[Goal and evidence](../study-025.md) · [Initial counting test](precision.md) · [Proposed radix construction](exploration.md) · [Written extensions and literature](referee.md)

**15 December 2026 · Local Lean checks.** For the reading x+t y, require every distinct pair of ordered inputs from the same alphabet to have different readings. Repeating an input is allowed. The unit-separation variant requires the absolute difference between readings to be at least one. The three excluded slopes 0, 1, −1 admit at most one symbol in this ordered model. At 0 the second input is invisible, at 1 a swap is invisible, and at −1 all diagonal inputs give zero.

## The finite arithmetic

* **√2.** `QuadraticAlphabet.lean` proves exact injectivity on integer pairs and a separated alphabet of size q in [0,4q²) for every integer q≥2. For a nonzero integer pair (a,b), the product of a+√2 b and a−√2 b is a nonzero integer. Indeed a²=2b² implies a is even. Replacing (|a|,|b|) by (|b|,|a|/2) gives a strictly smaller solution unless both are zero. For |a|,|b|<q the conjugate has size below 4q. Dilate the alphabet {0,…,q−1} by 4q. The proof also absorbs an arbitrary fixed enlargement of the width below exponent 1/2.
* **All irrationals.** `IrrationalAlphabet.lean` proves exact integer injectivity and arbitrarily large q at which the same 4q dilation works. The proof avoids any upper bound on the jump between good scales. Suppose each q≥Q admits integers a,b with 0<|b|<q and |a+tb|<1/(2q). Write c,e for witnesses at q+1. Then |ae−cb|≤|e||a+tb|+|b||c+te|<1 since |e|≤q and |b|<q. This integer vanishes. Thus |a+tb|/|b| has the same value at every consecutive scale. It is strictly positive by irrationality and bounded by 1/(2q) for all q, a contradiction. When b=0 the other nonzero integer already gives the gap. This elementary argument proves the needed weak form of the [record-scale lemma](architecture.md).
* **Rationals.** For reduced p/q with positive q and p≠0, |p|≠q, `RationalAlphabet.lean` sets B=|p| when |p|≥2, otherwise B=q. Insert a zero between successive digits of a base-B word of length n and multiply the resulting integer by q. The alphabet has K=Bⁿ symbols in [0,4qK²). In the integer readout one coefficient is ±B and the other is coprime to B. Reduce an alleged equality modulo B to match the two low digits belonging to the coprime coefficient. Cancel these and divide by ±B to match the other two. Then pass to the remaining words. Composite B and either sign work. The outputs are integers, hence distinct outputs have gap at least one.
* **Exact rational obstruction.** `rational_count` in the same file verifies K²≤1+(q+|p|)(N−1) for an injective ordered alphabet of K symbols in [0,N). Multiplying the readings by q gives integers. Translate their interval by −min(p,0)(N−1) and apply finite cardinality. This upper count needs no reduced-fraction assumption. Together with the construction and interpolation between consecutive geometric widths it gives exact integer exponent 1/2 for a fixed nondegenerate rational t. For an irrational t the exact exponent is 1.

## What Lean connects

In `ReceiverSlopes.lean`, `slope_codes` proves that for each real t outside {0,1,−1}, 0<d<1/2 and positive integer R, there is a unit-separated alphabet of size K and width N with (RN)^d<K≤(RN)^(1/2). A large R forces large N as K≤N. The general count limit then gives `slope_code_lower`, the lower bound 1/2 on the unit-separation exponent. Use the separate general packing upper bound to close that comparison.

The theorem `slope_receiver` uses the common mask and measure construction. It supplies one compact E⊂[0,1] of Hausdorff dimension 1/2, unique ordered readings on E² and a full-support probability measure with every Fourier power below 1/4. The measure is chosen before the power. There is no endpoint assertion here. The analytic converse is a separate proof obligation. In `ReceiverSeries.lean`, `sampled_power_summable` compares the transform sampled on a fixed nonzero lattice to a p-series away from the zero frequency. Decay of order t≥0 and tp>1 imply summability of the p-th power of the sampled norm for natural p. `receiver_summable` specializes to p=4 and t>1/4. This summability alone does not prove a collision.

The source files in `crease/balance` compiled locally with Lean 4.19.0 and displayed only propext, Classical.choice and Quot.sound for the printed theorems. Rebuild and replay with `python3 -B crease/balance/verify.py --mathlib /path/to/mathlib4 --require Crease.Balance.sqrt_alphabet --require Crease.Balance.irrational_record --require Crease.Balance.rational_count --require Crease.Balance.rat_alphabet --require Crease.Balance.slope_receiver --require Crease.Balance.slope_code_lower --require Crease.Balance.receiver_summable` at the integrated revision. Refer to the study for the clean replay status. The finite controls below are separate from formal proof and do not imply priority.

## Direct controls

For q=2,…,64 there were 349,440 signed nonzero difference pairs for √2. All passed at dilation 4q, while dilation q failed 98 times, first at q=2 and differences (−1,1). For 84 reduced rational slopes the two-digit alphabets produced 103,598 ordered readings in total and every fixed-slope map was injective. With the deliberately wrong binary alternation at slope 4, only 12 of 16 outputs were distinct. The exceptional slopes gave 4, 9 and 9.

```python
from itertools import product
from math import gcd

# A + B√2 > 0 using exact arithmetic.
def pos(A,B):
    if A*B>=0:
        return A+B>0
    return (A>0)==(A*A>2*B*B)

failed=[]
checked=0
for q in range(2,65):
    for a,b in product(range(1-q,q),repeat=2):
        if not (a or b): continue
        checked+=1
        def strict_violation(scale):
            return pos(1+scale*a,scale*b) and pos(1-scale*a,-scale*b)
        assert not strict_violation(4*q)
        if strict_violation(q): failed.append((q,a,b))
print("sqrt2",checked,len(failed),failed[:4])

# Unit-separated outputs after scaling for reduced rational slopes.
cases=tot=0
for p in range(-8,9):
    for q in range(1,9):
        if p==0 or abs(p)==q or gcd(p,q)>1: continue
        B=abs(p) if abs(p)>1 else q
        D=[i+j*B**2 for i,j in product(range(B),repeat=2)]
        assert max(D)<B**4
        outputs=[q*x+p*y for x,y in product(D,repeat=2)]
        assert len(set(outputs))==B**4
        assert max(outputs)-min(outputs)<= (abs(p)+q)*(B**4-1)
        cases+=1
        tot+=len(outputs)
print("rational",cases,tot)
for p,q in [(0,1),(1,1),(-1,1),(4,1)]:
    D=[0,1,4,5]
    r=[q*x+p*y for x,y in product(D,repeat=2)]
    print((p,q),len(set(r)),len(r))
```

## Compact selection and the boundary of the proof

`ReceiverSubmeasure.lean` contains `compact_powers`. For a Borel E of positive probability choose a compact K⊆E with μ(K)>0 by inner regularity. Normalize μ restricted to K by its mass. Multiplying by this finite scalar preserves the summability of the 2h-th powers on any sampled lattice. The theorem assumes the restrictions have the stated summability. That input requires its own argument. Inferring pointwise power decay for the restriction would be invalid. The local Lean check printed only the same three standard axioms.

**Additional written route to the distinct-point obstruction.** Suppose all positive restrictions of the input law retain lattice summability of order 2h on every nonzero lattice. A singleton atom is impossible, since after restriction its transform has constant nonzero norm. Select h pairwise disjoint positive compact pieces inside E, with normalized laws μᵢ. One can take disjoint small intervals about h distinct support points of the law restricted to E and apply inner regularity within each interval. Suppose there are no equal readings whose 2h entries are pairwise distinct. On the product of these h pieces any equal reading of x and u must have xᵢ=uᵢ for some i. Take a nonzero scale c so small that |cL(x−u)|<1 on the compact product. For positive integers Tᵢ let

    W(x,u) = ∏ᵢ (1−cos(2π c aᵢ Tᵢ (xᵢ−uᵢ))).

Here aᵢ are the nonzero coefficients of the reading L. This continuous function vanishes wherever L(x−u)=0. Multiply W by the squared norm of the length-N geometric sum in exp(2πicL(x−u)). Integrate under independent samples x,u from the product of the μᵢ. The integral of the square alone is at most C N, by expanding the square and applying Hölder to each of N rows of the product of squared transform norms. The constant C is finite by lattice summability. For fixed shifts the weighted integral is o(N). Indeed on the part W≤ε it is at most ε C N, and on W≥ε compactness bounds the geometric sum uniformly.

In the expansion of W each coordinate shifts by 0 or ±Tᵢ. Take Tᵢ=iT for i=1,…,h. The constant term contributes at least N from the diagonal, because the remaining squared norms are nonnegative. Each nonconstant term has at least two coordinates with shifts differing by at least T, since h≥2. Their row sum tends to zero uniformly in the row offset and window length as T→∞. Hölder and summability prove this by splitting according to which one of the two translated indices lies outside a fixed finite interval. With only 3^h terms, first choose T so their total absolute contribution off the constant term is less than N/2, then choose N large. This contradicts o(N). This paragraph is a separate written extension and its use of different laws, simultaneous shifts and a product of cosines needs independent review.
