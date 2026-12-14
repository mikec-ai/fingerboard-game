---
type: Project Plan
title: Study 017 · How dispersed are the last touches?
generated:
  by: openai/codex
  at: '2026-12-14T14:48:19.329Z'
superbee_updated_by: openai/codex
---
# Exact concentration in reverse

[Goal and rules](../study-017.md) · [Architecture](../architecture.md) · [Earlier obstruction](../016/alternate.md)

Baseline 2776b5b. All whole-side integer turns, no old tip on the hinge, no exterior writes, complete free returns to flat, uniform M unless explicitly testing a symmetry. I measured the entire suffix support on emitted turns, including any site a planner might have forgotten. For each dyadic U between 2^(m/3) and 2^(2m/3), search all suffixes touching U to 2U−1 sites, all common periods at least (n+1)/(KU), and up to K residue classes of that period. Count ranges with at most U/m exceptions. The allowed period depends on K. Here m is the ceiling of log₂ n on the frozen n=2^m−1 list.

## Exact reductions

1. Only the first crossing of U matters. Each fixed cover's absolute miss count is monotone under set inclusion, so its minimum over the entire family is monotone too. This does not apply to miss fractions or to changing the allowable periods during the search.
2. Factor each candidate period as b times a power of two, with b odd. Test only the smallest admissible multiple of this form per b, because subsequent doublings refine those classes. At fixed period the K largest frequencies suffice.
3. A disjoint arithmetic run of stride d and length L cycles in P/gcd(P,d) residues. For dyadic d this is at least b, so at most min(L,K ceil(L/b)) hits are possible. Sum over disjoint runs. This bound decreases with b, giving a certificate that the entire remaining tail cannot improve the incumbent.

The public API in crease/strict/support.mjs consumes only phases. For small instances it pulls every hinge back across each preceding motion independently of the planner. For larger dyadic instances compact mode reuses the existing strict foldWrites grammar. A binary tree splits the covered set at successive low bits, retaining sorted disjoint intervals at leaves. Every gained site must receive its requested sign. A failed hinge, contact, exterior site, wrong last sign or incomplete result is an error. The explicit traversal is limited to 2^20 marks. Compact mode requires left-moving halving preparations and strict sweeps with power-of-two progression strides. Concentration refuses over-budget projection rather than estimating. No API for saved planner residue classes is needed. I rejected searching dyadic periods only. Chunks at 255 sites and U=8 has a two-class witness at period 19 with four misses, better than every eligible power of two.

## Results

At m=50 Packet gives 0, 0, 5, 15 qualifying ranges out of 17 for K=1,2,4,8 respectively. At K=8 its best misses are 262162, 262162, 18 at U=2^22,2^23,2^24. At m=14 Packet gives 0,0,5,5 out of five and Chunks gives 0,0,1,3. Chunks was tested only at exponents 5,8,10,14, where the explicit method is cheap. The first draft of upper(n) at cost 10,275 on the largest case gave 0,0,6,12. With the final coupled comparison at 9,561 the counts are 0,0,5,10. The complete Fibonacci schedule at m=14 costs 30,022 and gives 0,0,0,4. The support benchmark covers Fibonacci only through m=14. Its smaller m=5 and 8 controls use singletons. These are measurements of emitted schedules, not a proof of asymptotic concentration.

Run node --test crease/strict/support.test.mjs and node crease/strict/support-bench.mjs. The former includes all four targets, inverse ordered-stack comparisons, arbitrary periods, contacts, boundary failures and the 2^50−1 measurement. The latter retains every miss, winning period and suffix. Test the extracted HTML with node crease/strict/demo/build.mjs /tmp/Read-backwards.html followed by node crease/strict/demo/check.mjs /tmp/Read-backwards.html. On Chromium offline at 320×720, 390×844, 844×390 and 1280×880, 522 views each covered every suffix of both schedules, each with one, two and four classes, against ordered stack replay and exhaustive period search through 256. At 16 exposed sites the best two-class pattern leaves zero outside in Packet and eight in Chunks. At threshold 128 Packet gains 128 in a single phase.

Next direction is to adapt the concentration bound to non-dyadic carrier phases. Keep inverse geometry separate from the optimization and challenge the new pruning against all periods on bounded inputs.


## A single Fibonacci phase

The request for a mechanism viewer arrived after the earlier comparison. I kept its 255-mark baselines stable and reused the bounded hinge inverse in a separate demonstration. Run node crease/strict/golden/build.mjs /tmp/Golden.html followed by node crease/strict/golden/check.mjs /tmp/Golden.html. The demonstration fixes i=12 and m in 16, 18, 20. Each preparation can stop halfway through the last gap pair. Align any final zero-height tip with one of three positive extension targets. The default example at x=131176 puts 114 mountains outside the old window. All 233 preparation sites and all 114 valleys lie inside. Holding the preparation fixed and changing the last gap from 3 to 4 misses the target and moves every valley outside while still clearing the old tips.

The browser uses ordinary numerical coordinates to draw curves. The checker independently certifies the nearest integer and every boundary sign in Z[φ], then uses the ordered stack oracle on six translated phase templates and both terminal gaps. It checks the coordinates supplied to the plot and all 3,612 target, tip, template and gap combinations. The actual graphics and controls were exercised on five offline Chromium viewports. This checks a local implication assuming the green band supplied by a later suffix. It does not test coverage of all desired positions by the full emitter. The separate full-program audit belongs to the lead.
