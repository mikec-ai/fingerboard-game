---
type: Research Note
title: Study 025 · One set from sparsely available masks
generated:
  by: openai/codex
  at: '2026-12-14T23:22:01.556Z'
superbee_updated_by: openai/codex
---
# Study 025 · One set from sparsely available masks

[Study 025](../study-025.md) · [Study 024](../study-024.md) · [Architecture](../architecture.md)

**14 December 2026 · Feasibility review.** These are proposed hand arguments and a finite control. The existing Lean theorem `measure_tower` in `crease/balance/MeasureBridge.lean` supplies the analytic construction. None of the new separation or scheduling claims below has been machine checked. A matching Fourier upper bound and literature priority need separate reviews.

## A finite invariant replaces an address argument

Fix real weights a indexed by Fin h, A = Σ|aᵢ|. Require the following property of a mask. For any vector of shifts sᵢ, place two digits uᵢ,vᵢ under the **same** shift sᵢ in coordinate i. Unless all corresponding residues agree, the magnitude of the weighted sum of residue differences must be **strictly greater than A**. This rule allows different shifts across coordinates. It protects against repeated entries and closed cell endpoints.

Proposed `separated_step`. Require the same strict gap of the label vectors of a Level. It holds at the root. A child label is M times its parent label plus a residue by `child_label`. If two weighted child readings differ by at most A, the residue contribution has magnitude at most (M−1)A. The parent readings then differ by at most A. The induction hypothesis and injectivity of the parent labels force identical corresponding parents, so their shifts match within each pair. Apply the mask property. The labels agree in every coordinate.

Proposed `separated_limit`. Equality of two readings on the limit set implies label readings at depth n differ by at most A by `scaled`. Each difference of within-cell errors lies in [−1,1]. Consequently corresponding points have distance at most 1/Pₙ for every n and coincide by `grid_tendsto`. This only needs arbitrary cell choices at each depth. No uniqueness of addresses, common parent across the tuple or extension of the triple-specific `branch` lemma is needed. Import `Avoid` for its public geometry and `Carrier` through that dependency. Keep `delayedSafe` and the progression machinery separate.

## Two sources of gap masks

Use M=Lq and digits Lj, 0≤j<q. Proposed `coset_difference`. Taking a cyclic shift modulo M preserves congruence modulo L. Two shifted labels in the same row differ by Lb with integer |b|<q. This handles wrap and leaves just a small linear form bound.

* For h≥2, α=2^(1/h), aᵢ=αⁱ, 0≤i<h, use L=(2h)^h q^(h−1). A<2h. For nonzero b, B=Σbᵢαⁱ is a nonzero algebraic integer by Eisenstein at 2. Its absolute norm is at least one and each of the other h−1 conjugate factors has modulus <2hq. Thus L|B|>2h. The same rational independence makes every integer box injective.
* For any irrational slope α use a=(1,α). Choose q at a new record minimum of dist(qα,ℤ), with preceding record p, and nearest integers v,u respectively. Records are unbounded by pigeonhole and irrationality. The ratios u/p and v/q differ since equality would increase the error. Hence 1≤|qu−pv|≤q dist(pα,ℤ)+p dist(qα,ℤ)<2q dist(pα,ℤ). For 0<|b₁|<q we get |b₀+αb₁|>1/(2q). For b₁=0 a nonzero integer suffices. Choose L=Cq with integer C>2A. This avoids any bound on consecutive denominator ratios.

## The one-level cost of Fourier decay

Apply `measure_tower` **once** to the entire mask sequence. Its compact subset of [0,1] and full-support probability `pathLaw` are fixed before choosing t. For 0≤2t<1/h take 2t<d<1/h. The required comparison is Pₙ₊₁^d≤Nₙ eventually. This yields `PowerDecay` t for every such t on the same measure. The endpoint t=1/(2h) remains outside this statement.

For qₙ=n+2 and Mₙ=(2h qₙ)^h, Rₙ=Pₙ₊₁^d/Nₙ satisfies Rₙ₊₁/Rₙ=[2h(n+3)]^(hd)/(n+2)→0. An eventual factor 1/2 proves the comparison. No factorial asymptotics needed.

**More reusable route, proposed `schedule_masks`.** Suppose for each d<D there is a safe mask with K>M^d. Take 0<d₁<d₂<⋯→D and choose mask k with Kₖ>Mₖ^dₖ₊₁. Use at least one copy of each mask. Repeat mask k until the counts at the end satisfy N/P^dₖ₊₁ ≥ Mₖ₊₁^dₖ₊₁. This terminates by geometric growth. Starting with stage 2 the corresponding inequality for dₖ holds at the start of every step in stage k and persists by multiplication. Thus Pₙ₊₁^d≤Nₙ eventually for every d<D even if the available good scales have arbitrarily large jumps. This covers both sources above and separates scheduling from number theory. Merely jumping between record denominators can fail the comparison. A single fixed q in the algebraic construction loses dimension.

For the explicit h-family, Nₙ/Pₙ^(1/h)=(2h)^(-n). Thus the critical Hausdorff measure is zero by `piece_diam` and `Measure.hausdorffMeasure_le_liminf_sum`. Generalize the fixed-mask `grid_width` using `grid_tendsto`. For a direct lower dimension proof, reuse `ball_mass`, `path_singleton_null` and `content_lower`. At each 0<d<1/h, absorb finitely many early scales in B≥1 so Pₙ₊₁^d≤B Nₙ always. For 1/Pₙ₊₁≤diam U<1/Pₙ we obtain μ(U)≤3/Nₙ≤3B(diam U)^d. Expose the private `Density.find_scale` if needed. The fixed-size theorem's positive critical measure conclusion does not transfer.

## Small adverse control

For h=2, q=2, enumerate every pair of shifts s,t in [0,2L), then every ordered pair of different vectors in {s,(s+L) mod 2L} × {t,(t+L) mod 2L}. For each difference (a,b), test whether (a−1)+(b−1)√2 or (−a−1)+(−b−1)√2 is positive by comparing integer squares for opposite signs. A scratch Python run found 0 failures among 49,152 cases at L=32 and 0 among 1,728 at L=6. At L=5, 200 of 1,200 fail the strict gap test. In particular 5(√2−1)<1+√2. This detects insufficient margin for the proof. It does not establish a collision in the infinite limit.

Recommended independent checks are a direct closed-cell comparison after two depths with distinct per-parent shifts, a tie at gap A, and a record-denominator sequence with a huge jump. Compare the raw sequence with the repeated-mask schedule at the actual lag Pₙ₊₁ versus Nₙ. Keep numerical controls independent from the algebraic certificate.
