# Reusing height and tiling a periodic target

For the strict all-layer infinite strip with complete resets, let R ≥ 2 be the integer global stack cap and K ≥ 1 an optional hinge cap. Put Q = min(R,K), using Q = R when K is omitted. For the length-n prefix of a word of period p, the least paid turn count T obeys

    n / min(⌊R/2⌋, K) ≤ T ≤ O(n/Q + p^(1/7) n^(6/7)).

In particular T = Θ(n/Q) whenever p Q⁷ ≤ n. A fixed period therefore admits O(n/log₂ n) turns with global stack O(log n). The exponent 1/7 is a convenient sufficient range. No sharpness claim about it is needed. The lower bound holds for every target since a strict hinge with k crossings immediately puts 2k layers above its adjacent stationary interval. Every target site needs at least one write.

The upper bound below is constructive. It rules out losing an unbounded factor in throughput purely because the global cap is enforced throughout the phase. It leaves the difficulty of selecting compatible sites in an arbitrary target.

## Two successive uses of the same band

The analogy is scheduling expression trees on a machine with few registers. One computes the first child and preserves its result while evaluating the second. See the [Wisconsin notes on Sethi–Ullman scheduling](https://pages.cs.wisc.edu/~horwitz/CS701-NOTES/5.REGISTER-ALLOCATION.html). Here old layers can never be discarded within a phase. The test is whether their whole profile, including every old tip, can be moved clear of the next computation while bounding the sum of overlapping heights.

[reuse.py](reuse.py) represents a leaf by a signed nonzero integer t (or None for +1), and a node by two pairs (g₁, child₁), (g₂, child₂) whose children have the same depth. Define the extent of a leaf by S = |t|. For the node with child extents s₁,s₂ require positive integer radii with

    8s₁ ≤ g₁,   8s₂ ≤ g₂,   4g₁ ≤ g₂,   S = g₂+s₂.

Begin with a whole-right fold at c. All further turns are whole-right folds as well. At a node with top world coordinate a, open at a−g₁ and execute child₁ there, then open at a−g₂ and execute child₂ there. Both radii refer to a. In particular, the second jump from the current top is **g₂−g₁−s₁**. At a leaf turn at a−|t|. The last world hinge of the call is a−S.

Use depth z measured downwards from the call's initial top a. Turning at depth h sends z to h+|z−h|. A call with last depth S uses increasing hinge depths, affects only material at depths up to 2S and leaves everything deeper fixed. Indeed after any prefix ending at u the material initially in [0,2u] remains in that interval, and all deeper material is stationary.

Assume the incoming band [0,2S] is clean. Its only tips are at zero, with material centers C there. For 0 < z ≤ 2S the preimages are precisely the distinct sites x±z for x in C, with straight slopes +1 on the left and −1 on the right. Its flat height is H = 2|C|. This holds after the initial fold with C = {c}.

* Opening the first child uses a straight band about g₁ of half-width 2s₁. The new top has centers x±g₁. Reflection makes both sides of each new center point downwards, so the required clean band holds there with height 2H.
* The first child finishes at u = g₁+s₁. All its changed profile and tips now lie in [u,2u]. We have 2u+2s₂ ≤ (9/16+1/4)g₂ < g₂. Thus the second opening again has an untouched straight band, creating centers x±g₂ and a fresh height 2H. Neither opening can touch an old tip.
* At the second opening, the first profile moves to [2g₂−2u,2g₂−u]. This lies strictly deeper than g₂+2s₂, beyond the reach of the second child. Every interval of that moved profile gains exactly H from the untouched stationary side. Elsewhere outside the second child's working band the new height is at most 2H in the parent band.

Consequently the **exact** maximum height within the band relative to H satisfies M₀ = 2 for a leaf and M_d = 2M_(d−1)+1. The first child attains its maximum inside [u,2u] at its finish since folding never decreases the maximum and the remaining band is flat or empty. The stored profile then attains the extra unit. This proves the recurrence for all turns, including the openings. Material outside each parent band is unaffected. The companion [Lean file](Review.lean) checks bounds and tip avoidance for a ray profile recurrence. Signs, tiling and the translation from infinite-strip geometry here are separate mathematical arguments.

At the leaf the desired write is x+t for each current center x. Choose the turn sense opposite the desired face when t > 0 and equal to it when t < 0. This follows from the two incoming slopes. The other side x−t receives the opposite sign. All bends lie in [c−S,c+S] by the nested radius bounds. No material site can bend twice in a phase because every old tip persists and the procedure avoids all of them.

Counting the opening at c as level zero, level j has 2ʲ openings of 2ʲ straight crossings each, through j = d. Then 2ᵈ leaf turns each have 2^(d+1) crossings. Thus

| Quantity | One depth-d phase |
|---|---|
| Paid turns | 3·2ᵈ−1 |
| All writes | (10·4ᵈ−1)/3 |
| Selected writes of the desired face | 4ᵈ |
| Largest hinge | 2·2ᵈ |
| Largest stack | 6·2ᵈ−2 |

Taking d maximal under the stack cap alone gives Θ(R) selected writes per turn. This already falsifies an O(R/log R) upper bound on the average writes of every strict phase. The next step makes those writes useful in a complete program.

## Disjoint tiles in one residue class

Start at t = 1. For i = 0 through d−1, put two copies of the previous tree under radii vᵢ = 12·64ⁱ and 5vᵢ. The extent S₀ = 1 satisfies S_(i+1) = 60·64ⁱ + Sᵢ ≤ 64^(i+1), so both scale guards hold. For c ≡ 1 mod 3, all openings write residue 1. The unwanted leaf writes occupy residue 0. The selected residue-2 sites are exactly

    c + 1 + 12 Σᵢ aᵢ 64ⁱ,   aᵢ ∈ A = {−5,−1,1,5}.

A and B = {8j,8j+1 | 0 ≤ j < 8} add uniquely modulo 64. Indeed A has the four odd residues modulo 8, addition of 0 or 1 supplies all eight residues once, and 8j supplies the remaining choice. Thus every integer q decomposes uniquely as

    q = Σᵢ (aᵢ + bᵢ)64ⁱ + k 64ᵈ,   bᵢ ∈ B, k ∈ ℤ.

Read the residue of q modulo 64, subtract a₀+b₀, divide by 64 and repeat. This handles negative digits and carries. The code uses floor((q−a₀)/64) since 0 ≤ b₀ < 64.

Write an arbitrary residue-2 site as x = 2+r+12q, r ∈ {0,3,6,9}. Then its tile has center c = 1+r+12(Σᵢ bᵢ64ⁱ+k64ᵈ). Holding r, the bᵢ and k fixed gives the complete tile as the aᵢ vary. Uniqueness proves that these tiles partition all residue-2 sites.

On a finite interval [1,m], emit one phase per tile with [c−S,c+S] inside the interval. Every remaining residue-2 site lies within 2S of a boundary since its own center fails this test. Write those individually, with one reset phase per site. The finished class can never be spoiled by this pass, since the only writes it receives are the specified signs. The other two classes may still need correction.

## Complete program and cost

Recurse on the progressions 3i and 3i−2, of lengths floor(m/3) and ceil(m/3). All phases start from a complete reset. Translation and positive integer dilation of every hinge by the progression's affine map conjugate the real-line reflections. Every preimage of a bend is scaled by that same map. Thus signs, straight crossings, tips and global maxima are preserved, and the two recursive calls cannot touch the finished class or each other. Interleaving unmarked integer sites at a larger scale creates no additional crossings.

Take d maximal satisfying 128ᵈ ≤ m, 6·2ᵈ−2 ≤ R and 2·2ᵈ ≤ K. If no positive d fits, use m singletons. This case has m < 128 or Q < 10. Otherwise 2ᵈ is within a constant factor of min(m^(1/7),Q), by testing d+1. At most m/4ᵈ complete tiles cost O(m/2ᵈ) turns in all, and boundary singles cost O(S) = O(m^(6/7)). The local cost in both cases is O(m/Q + m^(6/7)). At each split m ≥ 128, each child has length at most 0.34m. Both 2·0.34 and 2·0.34^(6/7) are below one, so summing over levels gives O(n/Q+n^(6/7)).

Finally split a period-p target into at most p uniform progressions, again by integer dilation. The sum of their lengths is n. Concavity bounds the sum of their 6/7 powers by p^(1/7)n^(6/7), proving the stated bound.

## Reproduction and limits

Run `python3 -B crease/signals/stack/reuse_check.py` from the repository root. The code emits ordinary triples. The independent [inverse checker](../inverse.py), [height profile](../load-check.py) and [vertex replay](../all-audit.py) do not import the constructor. Checks include seven regular trees through depth six, 128 asymmetric trees with positive and negative tails, literal small phases, signed tile decomposition across zero, nine uniform programs and two periodic programs. Controls catch a wrong second jump, a collision at a prior tip, a misplaced residue, a wrong final sense and reversed order of finishing the classes. The latter two retain valid height profiles.

| Replayed case | Turns | Writes | Peak hinge | Peak height |
|---|---:|---:|---:|---:|
| One compact phase, d = 6 | 191 | 13,653 | 128 | 382 |
| Uniform M, n = 100,000, K = 32, R = 256 | 93,608 | 283,880 | 8 | 22 |
| Alternating MV, same limits | 95,424 | 260,864 | 8 | 22 |
| Uniform V, n = 100,000, K = 4, R = 10 | 122,185 | 299,665 | 4 | 10 |

The uniform M result loses to the earlier 11,450-turn program. The conservative radius growth and stopping rule cost a great deal at these sizes. This is an asymptotic construction. It gives neither a competitive finite planner nor a guarantee of finding suitable monochromatic tiles in a general word. No claim of physical realizability follows from the strict strip model.
