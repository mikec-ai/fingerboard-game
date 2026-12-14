---
type: Project Plan
title: Study 016 · A verified mixed compiler
generated:
  by: openai/codex
  at: '2026-12-14T14:21:54.268Z'
superbee_updated_by: openai/codex
---
# A verified compiler and decision theorem for periodic folding

[Study 016](../study-016.md) · [Earlier block theorem](../015/lean.md) · [Hand classification](../015/periodic.md) · [Window argument](../015/period-review.md)

**Protocol.** Start from bd1ab9f. The previous Lean proof stopped at a single mixed block. Resolve clipping on both sides, global sign propagation, actual formal scheduling, finite motif recognition and the full claimed order. Reject a solution that assumes other classes will finish the work. In particular test motifs shorter than n and longer than n, odd periods and cases with no full cells. Keep the two unbounded guards, count paid turns and forbid every old folded tip at a later axis. Use Lean 4.19.0 and Std only. Compare exported turns with the independent stack and progression checkers.

## Checked statements

The new theorem Crease.Universal.Fast.compiler accepts any finite nonempty binary word w with both signs appearing on each parity of its infinite repetition. The executable test accepts is equivalent to this mathematical condition by accepts_iff. The compiler takes w and n and emits an actual list of physical phases. For a=max(4,1+floor(log₂ n)), with Nat.log2 0=0, the theorem proves

    Legal n (compile w n)
    ContactFree (compile w n)
    cost (compile w n) · floor(log₂ a) ≤ 64 · length(w) · a²
    ∀ initial memories u, every site i from 1 through n ends at request(w,i).

Each phase starts flat, may never bend an exterior site, and cannot touch an earlier tip. M is true. This is an end-to-end theorem of the Lean constructor. No scheduler, partition, choice function or clipping invariant is an input assumption. The JavaScript emitter remains an independent construction.

## Why this compiler is simpler to verify

Process each class modulo p=length(w) separately, including odd p. Possible errors after a pass lie in just one class at larger stride. Repair this class recursively before moving to the next starting residue. A repaired orbit cannot leave any site wrong that it ever touched. Overlaps between orbits are therefore safe. Duplicated preparations and edge repairs are charged.

For residue x, find the first d with 0<d<p such that x−2d demands the other sign. From any same-parity opposite request y, take d=((x−y)/2) mod p. The stride is P=pU, the new width W=QP. Choose c=(x−d) mod W. The mandatory offsets d+jP for j=0 through Q−1 cover x modulo P on their positive arms. Auxiliary marks have this same residue modulo p, giving both arms the correct sign. The only possible defects are at c modulo W.

Full centers have indices 1 through H=floor((n+1−W−c)/W). Two overlapping power-of-two blocks per parity suffice, including empty lists. Only indices −1,0,H+1 can miss in-range arms. Reserve up to 3Q singletons. Four preparations with their sweeps and these singletons cost at most 4(floor(log₂ n)+1)+2Q(Q+1)+3Q. For s=floor(log₂ a/2), first use 1+3s binary rounds. Then use 1+floor(a/s) rounds at Q=2^s. Room holds because 2^(1+3s)=2Q³. The final stride exceeds n and one singleton completes each orbit. Counting all charges gives the displayed bound.

## The converse and the exact decision theorem

The formal work now also covers the converse. Fast.strict_criterion and Fast.loose_criterion are equivalent decision theorems, respectively forbidding and permitting an old tip at a later axis. For every nonempty motif w,

    accepts w = true
    ↔ ∀ d : Nat, ∃ N : Nat, ∀ n ≥ N, ∃ legal program starting blank
           with the required signs and cost · d ≤ a².

Thus a finite computation on the motif alone answers whether cost o(log² n) is possible. Fast.criterion works for any additional program restriction accepting every contact-free program. The uniform threshold given by the proof is intentionally huge. The program itself runs at all n without computing a threshold.

For rejected words, Fast.rejected transfers the earlier triangular bound to the monochromatic parity, including the case where only the even sites are monochromatic. For 2^m−1 ≤ floor(n/2), every legal complete program has m(m+1)/2 ≤ cost. In particular a² < 8 · cost at n ≥ 8. This stronger converse requires legal exterior behavior.

## A fully checked lower bound for every motif

For any nonempty motif of length p let r=p/2 if p is even and r=p otherwise. For any natural h with 2^(2h) ≤ n+1, Crease.Universal.Window.lower gives

    h² ≤ 4 · (floor(log₂ h) + 1) · r · cost.

Take h=floor(log₂(n+1)/2). Together with the compiler this proves order log² n / log log n for every fixed accepted word. The lower bound only uses whole-side integer turns, persistent marks between complete resets, a blank start and the final in-range requests. It permits old-tip contact and even exterior writes.

The proof follows the earlier window argument through the binary recursion. FastPair verifies local straightness before the first hit and opposite ink at mirrored interior pairs afterwards. FastWindow erases the root residue from the shorter child's palette. Its bins(k,r) is defined by the partial Pascal-row recurrence with both axes one. It bounds the number of marks plus one on a clean interval and is at most (k+1)^r. FastBad cuts at bad writes for counting, retaining the original k turns on every counted interval. With L and M errors before and after, respectively, the result is

    L + 1 ≤ (M + 1) · (k + 1)^r,     L − M < 2^k.

FastLower replaces the real logarithmic potential with integer arithmetic. Choose a budget C+1 ≤ 2^s where C is total cost. Work backwards. A short phase of length at most h adds at most 2^h per paid turn to the error bound. A longer phase multiplies it by at most 2^(sr). With g longer phases, induction on actual programs gives

    gh ≤ C,     n+1 ≤ (C+1) · 2^(h+srg).

Thus h ≤ s+srg when 2^(2h) ≤ n+1. If h ≥ 2s then h² ≤ 2srC. When C < h² take s=2(1+floor(log₂ h)), valid for h ≥ 32. When C ≥ h² the bound is immediate. At h < 32 combine the individual capacities by A+B−1 ≤ AB for positive integers to get C ≥ 2h, then use h ≤ 8(1+floor(log₂ h)). This argument needs no assumption of progress in every phase.

## Independent replay

Run `sh crease/construction/verify.sh --universal` with Lean 4.19.0 on PATH. After the Study 013, 014 and 015 dependencies, the eleven modules CoverCells, MixedPass, MixedBatch, LiveOrbit, FastPrice, FastPeriodic, FastPair, FastWindow, FastBad, FastLower, FastCriterion produce 47 dependency reports. While LEAN_PATH is still set the command runs `node crease/universal/fast.audit.mjs`. The runner uses FastExport.lean and both independent JS oracles. No npm packages required.

At the first replay, 963 requests included all 126 motifs of lengths 1 through 6 at seven lengths and three larger families at powers, adjacent lengths and off-grid values. The finite classifier agreed on every request. The compressed checker accepted all 613 emitted programs. Of those 580 also passed dense ordered-stack replay. At 2^50−1 the programs cost 11,477 turns for MMV, 14,738 for MMVV and 25,626 for VVMVMMV. These are measured prices of this Lean compiler. Optimality at those lengths is unknown.

The upper bound in these eleven modules concerns accepted motifs. The complementary upper construction needs separate evidence. Priority, physical validity on thick material and identity between source languages are outside the proof.
