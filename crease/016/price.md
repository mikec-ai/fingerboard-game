---
type: Project Plan
title: Study 016 · Price of guaranteed preparation
generated:
  by: openai/codex
  at: '2026-12-14T14:27:43.167Z'
superbee_updated_by: openai/codex
---
# Study 016 · Price of guaranteed preparation

[Study protocol](../study-016.md) · [Grid](../014/grid.md) · [Independent report](../claude/grid-referee.md) · [Previous price](../015/fable.md)

## Protocol

Starting source bd1ab9f. Consider uniform and alternating targets, both leading signs. Keep all material ends, full resets only, a whole side turns, an old tip may coincide with an axis but is never freshly written. Compare worst-case upper coefficient 40 and lower 1/2 in log₂² n. The target is an explicit improved proof valid at arbitrary n with a full clipping argument, executable witnesses and independent checks. Do not assume simple operations outside the stated model. The 014 measured counts are separate from this price. Use the same 015 development suite and powers and irregular lengths. Keep adaptive and guaranteed modes separate. Scope limited to this note and crease/universal/price*.

## Results

The old explicit constant 40 drops to **7/2 by a new executable compiler**, then to **3 by a hand refinement**. The latter is (3a²+O(a²/log₂ a)), for (a=max(2,⌈log₂ n⌉)), all n ≥ 1, either sign and uniform or alternating. Thus the ratio to the lower leading coefficient is six. This upper bound does not give an optimum. No priority, general physical claim, or formal proof of these upper bounds.

The proofs are in crease/universal/price.tex and price-three.tex. They use clipped batches of arbitrary center count. Two complementary axes c and c+P/2 known modulo P allow a single preparation on centers c+kP. End repairs are at most two per requested arm. Sweeps use nondecreasing gaps, so old tips may be carried.

### Reduction to 7/2

Keep one record per live power and an S-grid, P=JS. With top x congruent to S/4, choose G=x±P/4 on the grid. Reflect all powers X in G by two preparations. The top reflection supplies x+P/2. A single paired batch at x, alternating the requested arm at distances S/4,3S/4,..., generates the finer S/2-grid. One more paired batch at x reflects the images back, giving X+P/2. Lower powers now survive halving. Thus four preparations per scale contribute 2a². During a doubling scan a paired axis gains both lifts of the new power in one preparation. Retained regular labels choose a nearby shift by the pigeonhole principle. Store both endpoints before descent so that each doubling scan occurs after the top axis has been paired and consumed. With four depths the first scan is free in the variable cost a−l, and each other depth generates each exponent at most once with l≥e+2. This adds at most 3a²/2. Peak stack O(a^1/4) keeps filler period O(a^3/4), giving lower terms O(a^7/4).

### Reduction to 3

Dropping to three depths directly fails to make the dense grid term negligible with this interpolation width. Instead use three depths of branching b and a final block of m≈(log₂ a)/4 entries, b³≈a/m. Scale perturbations by R and choose L=2^k−1 with even k>m and L>36K where K is the peak. Give regular endpoints positive labels divisible by 3. Interior exponents i of each block take label −2^(i−a) modulo L. These units are distinct even up to sign within a block and disjoint from regular labels. Each interior power equals JU·2^i modulo P with J=LR and LU=1 mod 2^a. Thus its top axis is ±P/4 and the preceding paired top supplies P/2, giving G=0 a complementary axis. This saves one preparation per level except at most three levels per block. Interior doubling after the first has gap P/2^(l−i) because U≡−1 modulo enough powers of two. The first doubling may use two preparations. J=O(b³), so all exceptions, filler and clipping terms total O(a²/log a). See price-three.tex for interpolation details and the sign safety argument. Independently challenged by the study referee agent, including the starting regular label changed to 3 to keep the paired first stop away from zero.

### Evidence

Run node --test crease/universal/price.test.mjs. The checker reads actual hinge sequences, reconstructs arbitrary-count preparations and requires every setup mark to be overwritten. It uses the independent Study 015 last-writer audit. Ordered-column inverse replay covers n=0..192 for all four targets. Larger progression checks cover powers, neighbors and irregular lengths through 2^50. The proof-width mode groups arithmetic runs and frequently only counts the enormous witnesses. The hand refinement has no material transcript generator.

For j=5,8,10,14,20,30,50 and n=2^j−1:

- priceProgram(n,{wide:true}) uses guaranteed width and costs 35, 264, 1036, 16403, 1048604, 49352481, 278912186.
- priceProgram(n,{adaptive:false}) tries smaller spacings, giving 35, 264, 1037, 10695, 66727, 371866, 941308. All seven passed the separate Claude symbolic verifier from 9eb6506.
- priceProgram(n) also tries an untagged carry variant and takes the cheaper, giving 35, 200, 333, 721, 1593, 3828, 11945. This is not competitive with every Study 015 Packet count and has no bearing on the proof coefficient.

Questions for review include improving the spacing estimate, reducing the number of live endpoint classes, and exploiting the shared-axis refinement in finite witnesses without paying the enormous proof-width constant.
