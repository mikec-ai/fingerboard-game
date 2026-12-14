# Folding Thue–Morse in polylogarithmically many turns

**Claim.** From a blank infinite line, every length-n prefix of the Thue–Morse word has a strict folding program with O(log⁴(n+1)) paid turns. At n = 4ᵐ the construction uses O(log³ n). This written upper bound is stronger than the O(√n) challenge. The tests establish finite instances. No unrestricted minimum, Lean certification, physical feasibility or priority claim is made.

A turn reflects an entire half-line of layers about an integer world hinge. A straight crossing gets the chosen sign if oriented forward and its opposite otherwise. A tip may never meet a later hinge in its phase. No positions outside 1 through n may bend. Reopening completely is free and retains each last sign. The new program always moves the right side left. T(i) is the binary digit sum modulo two. Mark x requires T(x−1), with 0 for M and 1 for V.

## Why start with odd positions?

All odd positions in an aligned interval of width 65,536 can be finished in **one phase of 43 turns**. Earlier folds of that phase can leave wrong signs at even positions. After reopening, doubling the scale of every hinge makes all previously finished odd sites unreachable. Repeating this argument repairs the entire word.

| Marks | Earlier endpoint-aware program | 16-block cover | New program | New phases |
| ---: | ---: | ---: | ---: | ---: |
| 1,000 | 504 | 268 | 240 | 59 |
| 10,000 | 2,058 | 768 | 472 | 67 |
| 65,535 | 3,841 | 1,135 | 362 | 23 |
| 65,536 | 3,842 | 1,136 | 363 | 24 |
| 65,537 | 3,843 | 1,137 | 364 | 25 |

## Lemma · one odd phase

Work on the open interval (0,W), W = 4ᵐ. Let f(x) = T((x−1)/2) on odd x, equal to T(x−1). All coordinates move by x ↦ h−|x−h|. Use f(h) at odd hinges. Even hinge senses are arbitrary.

For m = 1 use 2,1. For m = 2 use 8,6,3,1. For m ≥ 3 begin at W/2. For each H = W/4, W/16, …, 16, run the hinges H+a for a = H/2, H/8, …, 2, then H−2 and H/2. Finish at 7,3,1. The width-64 phase is 32,24,18,14,8,7,3,1.

**Guards and contact.** The axes decrease strictly. Each has a fresh crossing from its own stationary original. The first fold sends both exterior rays to positions at most zero, where they stay. At the start of stage H the maximum 2H is a tip. All other tips are in {2,4,6} or are powers of four from 16 through H. This is true initially.

The first H+a sends 2H to H. Each subsequent H+a sends the preceding maximum H+4a to H−2a. All other tips are at most H. Just before H−2 the maximum is H+2, and all remaining tips are H or at most H−4. The turn sends H+2 and H to H−6 and H−4. Above H/2 the tips now have offsets below H in {2,4,6} or powers of four from 16 through H/4. Inherited tips below H are at most max(6,H/4). So H/2 is clear. It sends the upper tips to their offsets and adds its own tip. This proves the invariant for H/4. Merging tips away from a hinge is permitted.

Before the tail only tips 2,4,6,8 are possible. At 7 the tip 8 moves to 6. At 3 the tips 7,6,4 move to −1,0,2. Thus 1 is clear. For width 16 the first two folds leave tips 4,6 before 3,1. Width four leaves only tip 2 before 1.

**Signs and coverage.** Each unwritten odd material site is still straight. Its required sign equals f(x) at its current position x, complemented for reversed orientation. This holds initially. An odd crossing at a hinge is therefore written correctly. It suffices to check that each moving, unwritten odd position lands at a positive position with opposite f.

- At the initial midpoint and each H/2 ending, reflection in a width D = 4ʲ replaces the odd site's index i = (x−1)/2 by D/2−1−i. This complements 2j−1 bits.
- For positive odd q < H, f(H+q) = f(H−q) = 1−f(q) by adding a high bit or complementing an odd number of bits. At H+a a moving odd site H+q has a < q < 4a and q < H. If q < 2a, the new offset 2a−q complements log₂ a bits in the index, an odd number. If q > 2a, the new offset is negative of magnitude q−2a. This clears exactly the bit of value a from (q−1)/2. In each case f changes.
- At H−2 only offsets −1 and +1 can move among odd sites. They land at −3 and −5 relative to H. The two new offsets have opposite f to their originals.
- At 7 all sites there are written. At 3, position 5 moves to 1 with opposite f. The last hinge at 1 finishes the remaining sites. At width 16, hinge 6 first reflects 7 to 5 with opposite f. Width four leaves only 1 after halving.

Only odd sites can meet odd hinges because all axes are integral. All unwritten odd positions remain positive, and after the last turn none can remain strictly below 1. This proves the lemma. The word symmetry is related to reversal with letter exchange, studied in [pseudopalindrome closure](https://www.sciencedirect.com/science/article/pii/S0304397506004245). The hinge and tip argument is required separately.

## Composition and accounting

Write n+1 as a descending sum of distinct powers of two. For each summand B = 2ᵖ, let b denote the sum of earlier ones. The block owns b+1 through b+B, omitting only the last endpoint of the last block. A final summand of one can therefore be empty.

For d = 1, 2, …, B/2 doubling each time, let L = B/d. Finish the odd multiples of d relative to b. Use one odd phase when L is a power of four, two phases on consecutive aligned half-width intervals when L is twice a power of four above two, and one singleton at b+d for L = 2. In the two-interval case both origins have even local coordinates, so the shared boundary is reserved for a later scale.

Map local hinges to c+dh, where c is the interval origin and a multiple of dW. The exterior and tip arguments scale by this affine map. A point off the lattice cannot land on a hinge, since a reflection only negates its nonzero residue relative to c. The address c+dx−1 = c + d(x−1) + (d−1) has disjoint bit fields for 1 ≤ x < W. The outer bits cause one common exchange of signs. Using T(c+dh−1) at the hinge implements it. Later doubled lattices preserve the completed odd multiples. The endpoint is untouched by all these open phases. Write it separately unless it is outside the target. This also proves that temporary errors are harmless and every target has a last writer.

At H = 4ʲ a stage has j+2 turns. The odd phase costs A(1)=2 and A(m)=m(m+3)/2−1 for m≥2. An aligned block B = 4ᵐ (m≥2) with endpoint costs

    A(m) + 3 Σ_{j=1}^{m−1} A(j) + 2 = (m³ + 4m² − 7m + 14)/2

in 3m phases. Each width 2ᵖ costs O((p+1)³). Summing over distinct exponents through floor(log₂(n+1)) proves the general bound. At n = 4ᵐ−2 every exponent below 2m occurs, so even the even exponents alone cost order m⁴. This worst case belongs to this tiling. It is not a lower bound on other algorithms.

## Evidence and use

From the root with Node 24.2+ and Python 3.10+, run the commands below. No third-party packages are required.

```sh
sh crease/signals/check-batches.sh
node crease/signals/trace.mjs Thue-Morse.html
```

Import batches(n) from batches.mjs for integer lengths 0 through 2⁵⁰. A returned array contains phases of {h,left,sense} turns. The array has no stored score. The theorem is mathematical and the executable has a finite range.

- **Direct checks.** The explicit inverse and ordered-stack replays agree on all 243 programs across three planners and 81 lengths. The new program wins 67 times and ties 14 against the previous endpoint-aware one. The direct material replay checks all prefixes through 1,024 separately. Omitting hinge 66 at width 256 leaves 16 wrong signs. Omitting 62 leaves 16 blanks. Moving hinge 14 to 16 at width 64 hits an old tip.
- **Large-instance check.** batches-wide.mjs parses block sizes from n+1 and checks the actual turns against sufficient conditions. It follows every tip, rejects nondecreasing axes and checks the final odd writes. For each reflection, odd coordinates 2i+1 and 2(C−i)+1 have C = h−1. A binary recurrence sums (−1) raised to T(i)+T(C−i) over the whole moving interval. The sum must be minus the number of terms. Splitting i by its low bit gives the same low-bit multiplier (−1)ᶜ in both branches. The checker uses the composition argument above, not an explicit stack of 2⁵⁰ marks. At 2⁵⁰−2, 2⁵⁰−1 and 2⁵⁰ it checks 113,588, 8,981 and 8,982 turns.
- **Earlier alternative.** columns16.mjs covers the odd sites by recursive writes to three stacks of aligned blocks. The finite enumeration in obstruction.py proves three calls necessary only for its 16-block, single-column model. See the [review and counterexamples](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/batches/review.md).

[Superbee coordination and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/batches.md)
