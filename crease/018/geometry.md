---
type: Research Note
title: 'Study 018 · Strict crossings, reflected shifts and sharp offset width'
generated:
  by: openai/codex
  at: '2026-12-14T17:10:27.362Z'
superbee_updated_by: openai/codex
---
# Strict crossings, reflected shifts and sharp offset width

[Universal draft](../signals/all.md) · [Manuscript at 345f0e3](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/all-words.tex)

**Verdict.** I found no obstruction to the geometric and residue arguments of §§1, 2, 4 (offsets) and 5 (assembly) under the stated strict rules. This review assumes §3 delivers the indicated separated pairs and enough distinct surviving bases. The quantitative mass bound, price integral and implementation correspondence require separate checks. The simplifications below are independent deductions about the proof. They do not change the frozen planner.

## What each setup actually writes

Let s=1 for right-side motion and s=−1 for left-side motion, and let a rising material orientation be +1. The first setup turn hits B+D/2 in orientation +1. At setup advance i, take U to be any subset sum of the first i−1 physical gaps and R the sum strictly after i. The two preimages from this choice are

- B+R/2+U in orientation s,
- B+R/2+U+Hᵢ in orientation −s.

The two arms arise by pulling the new axis back through every preceding reflection. Immediately before crossing it has distance Hᵢ/2 from the preceding extremum. At every earlier split the residual distance is strictly smaller than that split’s half-gap by separation. Thus the two inverse branches are straight, exhaustive and distinct. Reflection in B+D/2 interchanges subset sums with complements and exchanges the two original sites, preserving each material slope. In particular, for a mirrored left-moving construction the final setup axis is B+D in world coordinates. It still yields the same material centers. A mirrored phase with unreflected axes need not do this.

At tail offset t the forward sites are B+U−st and their reversed partners B+U+st with U now any subset sum. Each changed portion of the line lands no farther than the last jump beyond its axis. Every later axis lies strictly farther away. Jump equality creates tip contact. A decrease can pass legality yet alter the write set. On seven marks, right turns 4,2,1 leave the last axis with crossings at 1,3,5,7 instead of the intended 1,7. Right turns 3,2,1 on five marks violate contact instead.

## Signs and recursion

At any pairing with signed difference h, retain min(x,x+h). Then both this lower base and its translate by |h| were admissible before that step, even for h<0. Iterating preserves all subset translations. Pairing at width w keeps the lower endpoints in a translate of a single w-wide cell. Later shifts and all chosen bases stay within it. The first differing subset choice separates two translates since |h|≥8w. This is why starting from the unshifted cell when h<0 could invalidate coverage.

In a lane X(i)=f+6i, f=2 or 5, let c=2 for s=1 and c=1 for s=−1. Then B=X(b)+sc. Each forward tail site is X(i)+U for a selected i. Each reversed partner is 0 modulo 3. All setup sites above are 1 modulo 3. Consequently no selected site is disturbed by another lane, a disjoint request or a clipped singleton. Children act on the separate progressions 3i and 3i−2. An off-progression point cannot land on an axis because reflection about a progression point preserves membership and non-membership. A site in the lifted progression keeps the sign of its local slope because the motion is conjugate by positive scaling and translation. Complete resets make the induction independent of initial ink.

## A sharper offset argument

In §4, list one side’s discarded extreme distances from the final base b as 0 < y₁ < … < yₜ in lane units. When the farther point yⱼ₊₁ is discarded, b and the nearer point yⱼ remain inside one half of span ≤W/2. The discarded extreme is at least W/2 from every point in that half. Thus yⱼ₊₁−yⱼ≥yⱼ for every j. In physical coordinates the first jump is c, followed by 6y₁. The only candidate the strict rule can skip is y₂=2y₁. Every further candidate’s jump exceeds the previous accepted jump. Even losing one candidate, including b yields r≥⌈(log₂|A|)/2⌉ offsets on the more numerous side.

Conversely, for r≥3 accepted offsets including b, the second accepted positive distance exceeds twice the first one. It is at least three. All subsequent positive distances at least double. Hence an interval containing the bases must have at least **1+3·2^(r−3)** sites. This bound for the bisection procedure is sharp. The full interval starting at zero of exactly that length repeatedly keeps the left half and selects 0,1,3,6,… through its far endpoint. The bound does not apply to other offset-selection methods.

## A shorter guard

The manuscript excludes 2⌈N/C⌉+1 indices per end. In fact e=⌈N/C⌉ suffices when the first pairing has width w≤e. The two sites X(b) and X(b)+D are required forward sites at the pivot offset c. The only needed extra extension is T+c≤6(w−1)+4 at the far end on one side. Excluding e indices protects 6e units at either end. The opposite endpoint is itself a required forward site at offset T. If one instead excludes just w−1, taking f=2, w=4, b=3, four consecutive bases and left-side motion gives B=19 and T=19, crossing exterior site 0. A gap of 192 realizes the separated translated copy. This is a geometric negative control conditional on such a pairing.

## Reproduction

Run `python3 -B crease/referee/geometry.py` in the research checkout. It derives expected crossings algebraically, then sweeps an independent material-coordinate array with unbounded ray guards. It imports no planner or solver checker.

- 1,952 phases exhaust T≤10 and total physical gap sum ≤44 with tight end guards and both directions. Every setup and terminal orientation is checked.
- 32,768 nonempty base sets up to translation on 16 consecutive sites exercise both retained sides and the offset bounds. Dense equality cases run through r=14.
- 64 constructed two-pair cases cover both signs of each shift, both directions and both lanes under the shorter guard. These are forced geometry inputs. The density algorithm need not actually choose them.
- A recursive initialization and singleton-repair experiment with one deterministic word for every length 0 through 256 checked 6,628 clipped singleton fixes. It verifies the residue lifting separately from batched minority correction.

## Additional challenge · Paired radii before the binary packet

The exploration team proposed first folding several symmetric pairs around a common location. This would change the multiplicity of a tail from 2ᵈ to 2k·2ᵈ. The following proof establishes the geometry conditional on obtaining the specified symmetric requests, usable offsets and guards. Finding those requests at the required densities and paying for all setup turns are separate obligations.

Write H=B+D/2 and U=D/2+T for the ordinary binary packet. Let R₁<…<Rₖ be positive multiples of six with U<R₁ and Rⱼ₊₁−Rⱼ>2U. Define C₀=0 and Cⱼ=(Rⱼ+Rⱼ₊₁)/2 for 1≤j<k. Require the increments Cⱼ−Cⱼ₋₁ to increase strictly. Require H±(Rₖ+U) to lie inside the allowed strip. Radii increasing by a factor of at least three suffice. So do Rⱼ=6qj² for any integer 6q>U.

**World hinges.** For moves from the right use H, H−C₁, …, H−Cₖ₋₁, H−Rₖ. Then take the original d half-gap advances and r terminal turns from that last hinge. Total cost is k+1+d+r. For the opposite direction reflect both world and material in H. Starting at H leaves two branches, with distance coordinate z=H−world equal to |x−H|. A turn at H−C updates z to C+|z−C|. This explains the midpoint formula. Having merged radii through j−1, the two lowest active levels are Rⱼ and Rⱼ₊₁. Their midpoint merges them to Rⱼ₊₁.

**Only straight crossings.** At midpoint Cⱼ the changed portion lands in [Cⱼ, 2Cⱼ−Cⱼ₋₁]. Every later midpoint lies strictly above this range by the increasing increments. Each midpoint therefore bends exactly H±Cⱼ with no tip contact. For j=1 through k consider the material inverse of levels Rⱼ+v, |v|≤U, after j−1 midpoint turns. For j=1 there are two straight arms H±(R₁+v). Inductively Rⱼ₊₁+v after midpoint j pulls back to Rⱼ−v and Rⱼ₊₁+v. The former has exactly 2j straight arms by induction. The latter lies above Cⱼ and beyond the entire changed portion of every previous midpoint, so contributes two straight outer arms. At the end the inverse thus consists of exactly 2k straight arms, one about each H±Rᵢ. In particular folding at H−Rₖ is legal.

**Uniform terminal signs.** On each arm, just before that last setup turn the distance is Rₖ plus or minus the signed local displacement from the arm’s root. The updated distance is Rₖ plus the displacement’s absolute value. Therefore the k+1 turns restore the ordinary starting profile independently on each root’s U-neighborhood. All inverse paths during the ordinary packet stay within this band by separation. Hence every binary setup and terminal write is copied exactly at the 2k signed shifts ±Rᵢ of its material site, preserving orientations. All extra setup writes are H, H±Cⱼ and H±Rᵢ. These are 1 modulo 3. Every shift preserves both lane and sign. There are no exterior writes.

**Falsifiers and scope.** Run `python3 -B crease/referee/radii.py`. The direct inverse checker pulls every pivot through the actual previous world folds and compares all original crossing sites and signs to the predicted formula. Of 1,072 phases, 776 also underwent full material sweep. Peak n was 386,547,059,523. The run challenges 2,528 positive profile levels and 131,080 forward tail writes, both lanes and both orientations. The nested cases reach k=10 and d=5. Six negative controls use both directions. Simple doubling 6,12,24 creates midpoint increments 9,9 so the first tip lies exactly on the second midpoint. Taking U=R₁ or R₂−R₁=2U can make a terminal hinge contact an old tip. These controls make the strict inequalities substantive.

**Reusing corrected sites.** A forward site may be reused across complete resets if its correct final sign is the same minority sign. All forward sites within each phase must still be distinct and interior. An earlier minority site can only receive that same sign because the new setup and reversed partner residues exclude it. It is therefore enough that each selected binary translate receives at least j fresh requests and otherwise only previously corrected minority sites. Price the new requests alone. The extra test in radii.py starts with physical radii 120, 960, 9,216 and switches 960 to 1,152 while keeping a physical binary gap 96 and two offsets c and c+6. Each translate goes from six new sites to two new sites and four repeated writes. Both lanes, both orientations and opposite setup senses produce 64 repeated forward writes in total and no corrupted minority sites. The extreme forward writes sit exactly at both permitted interior endpoints after excluding 37 indices per end. This is a direct forced test of the geometry, independent of a density rule for choosing the radii.
