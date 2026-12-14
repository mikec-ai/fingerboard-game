---
type: Project Plan
title: Study 017 · Spectral structure in strict folding
generated:
  by: openai/codex
  at: '2026-12-14T14:43:17.172Z'
superbee_updated_by: openai/codex
---
# Can spectral structure replace grid concentration?

[Study 017](../study-017.md) · [Prior restriction](../016/alternate.md) · [Strict packet](../015/chunks.md)

**Protocol.** Frozen source 2776b5b. Use the infinite whole-side strip with all contact forbidden at later hinges, uniform signs, complete resets, exterior guarded. Explore additive combinatorics and spectral tests. Investigate how sets dispersed across many residue classes can grow when mirroring must occur at strict addresses. Test a rigid candidate for repeated growth against exhaustive small material histories before generalizing. Count actual support, including forgotten sites. Distinguish claims about arbitrary phases, ordered address sweeps, schedules with auxiliary coverage and the general asymptotic question. Stop with a proved upper, a quantitative obstruction in a stated model, or a small counterexample and the next discriminator. No timing, priority or physical claim intended.

## Finding

A quadratic program at almost every middle growth scale must have enough structured dispersion to support many Hilbert cubes. At one extreme random support fails this new test. At the other, repeatedly concentrating on a few residue classes runs into the [Study 016 obstruction](../016/alternate.md) under strict rules. Thin irrational rotation windows pass the cube test quantitatively. This does not prove a schedule exists or imply uniqueness of that approach.

### Hand proof and checks

The two-page argument is in crease/strict/transfer.tex. Working from the first material bend h, use its mirror to pair positive-side bends with negative-side bends of opposite sign. In any open interval on the right, split at its first bend x and take the smaller geometric width D. The two intervals (x−D,x) and (x,x+D) mirror each other forever. Record x, recurse on just the left of these two, and separately on the leftover interval. Trim by a quarter unit at every new integer boundary to avoid assigning integer endpoints twice. This matters even though the auxiliary cuts are artificial. A first implementation that omitted this trim lost carried-contact bends at 1,5,7,11 after left folds at 6,9,10,11.

For a record reached by j mirrored recursions, the j+1 selected displacements starting at h have absolute values strictly exceeding the sum of all later absolute values. Restoring by the j reflections and the reflection at h independently changes the signs on those displacements. Their signs are cumulative products of the reflection choices. The last product alone controls the assigned M or V. Thus this record expands to a signed affine Hilbert cube of dimension j+1, partitioned into two cubes of dimension j bent simultaneously. They are mirror images. The decomposition covers all actual bends outside h and needs at most binomial(L,j+1) V components of dimension j where L turns follow h. No arithmetic lattice or periodicity hypothesis enters. The result also holds with carried tips. A single turn need not be a cube. For n=19, left turns at 10,14,17,19 with increasing sense M write V at 1,7,15 on the last turn, requiring at least two cubes.

Fix m=ceil(log₂ n), k=floor(m/(60 log₂ m)) for large m. For a set A, let V(A) be the maximum total size of a packing of disjoint signed k-cubes each more than half in A, with the generator inequalities above. Take a suffix touching A, with U≤|A|<2U and 2^(m/3)≤U≤2^(2m/3). Follow prepended phases until 4U sites are touched. Assume total cost ≤m³. Each phase has at most 2^(m/8) V sites in dimensions below k by the binomial count. Split the others into disjoint k-cubes. If E sites outside the original A have been added so far, each cube of at most half density in A must use at least half its sites from E because every V needs a later correction. Thus a phase increases E to at most 3E+V(A)+2^(m/8)+1. A phase shorter than m/8 turns adds at most 2^(m/8) sites by doubling. With q longer phases, iteration gives 2U≤3^q(V(A)+2^(m/6)). For any fixed δ>0, a quadratic program can therefore have only a bounded number of dyadic middle scales with V(A)≤U·2^(−δm). Use disjoint intervals by separating even and odd exponents.

A uniformly random U-site set has V(A)=0 with high probability by a union bound of n^(k+1)·2^(2^k)·(U/n)^(2^(k−1)). But A={x: ‖xθ‖≤w} in 1,…,n with nw in the middle band satisfies V(A)=Ω(nw) for every real θ. Group the first n/2 rotations in bins of width at most w/2 and take positive same-bin differences to get Ω(nw) distinct starts of phase error at most w/2. With D=2^k, pigeonhole a positive step d≤ceil(4D/w) of phase error at most w/(4D). All points x+2ds for 0≤s<D lie in A. The binary generators give the required cube. Each start conflicts with fewer than 2D others. Pack greedily.

### Reproduction and scope

Run node --test crease/strict/transfer.test.mjs from the source root. The test reads a replay's crossing order and one representative sign per component, reconstructs every other sign by expanding the cubes, and checks disjointness, generators, turns, counts, and the complete reconstruction against material replay. All effective histories through n=11 with both moving sides and senses passed, including 5,240 strict and 25,984 additional carried histories. The test also checks strict Packet at n=4,095, all 107 phases, verifying V membership in the actual later touched support. The maximum V dimension was ten. The three-V challenge, carried boundary issue and deliberate sign corruption are fixed controls. The growth and rotation-window results remain hand proofs.

### Related work

The lead requested an additional check on prior art related to rotation windows and Fibonacci labels. I read [Baake and Grimm, Mathematical diffraction of aperiodic structures, §§4.2–4.3, pp. 9–10](https://arxiv.org/pdf/1205.3633#page=9), v1, PDF SHA-256 a11aedbf98dd7e164528b67a9e99deaa5d69162b6d8e725ca30047faa6e0ab35. Equation (10) defines acceptance by an internal window. Section 4.3 treats an irrationally modulated example with integer projection at zero modulation amplitude. Figure 12 describes the Fibonacci chain using the integer span of 1 and τ and the algebraic conjugate 1−τ. This provides precedent for the mathematical representation. The scheduling constraints, no-contact rule and upper-bound proof require separate treatment.

Crossref title searches for quasiperiodic origami, aperiodic origami, Fibonacci cut and project tiling, paperfolding sequences, and Pisot expansions surfaced [Lang and Hayes on modular origami](https://doi.org/10.1007/s00283-013-9405-5) by metadata and [Oger on repeated half-fold curves](https://doi.org/10.32917/hmj/1333113006) by abstract. These have different stated problems. OpenAlex and several Semantic Scholar queries were rate-limited. No priority conclusion follows. Next test whether a candidate's actual suffix cubes are aligned at a few orientations in internal space and whether the orientation determines a useful lift to another quadratic irrational.
