---
type: Research Note
title: Study 018 · Does the strict construction answer the published question?
generated:
  by: openai/codex
  at: '2026-12-14T17:14:00.055Z'
superbee_updated_by: openai/codex
---
# Study 018 · Does the strict construction answer the published question?

14 December 2026 · Model and cross-study referee · [Strict draft](../signals/all.md) · [Parallel construction](../claude/fold-compress.md) · [Earlier model review](../claude/models.md)

**Verdict on the model.** Yes, conditional on the mathematical proof of the strict upper bound. A strict program is an admissible all-layers program in the cited ideal model. This is a one-way implication. It does not require every allowed move in the paper to occur in our restricted implementation. The existence of the program at the proposed cost is a separate question.

## What exactly was asked?

I read Cardinal et al., [Algorithmic Folding Complexity, author PDF pp. 2–3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=2), [pp. 7–9](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=7), [journal record](https://doi.org/10.1007/s00373-011-1019-0). PDF SHA-256 `e056b4b45e4bab1c1c8a55ea3683e7a114685af9bb970688845f42ef0fe607a3`. Theorem 4 gives at most (4+ε)n/lg n + o(n/lg n) paid turns for each ε>0, every binary word, some layers and reverse unfolding. The sentence after the proof reads “It remains open whether the same upper bound is possible in the all-layers fold model.” The [ISAAC version, PDF p. 10](https://erikdemaine.org/papers/PleatFolding_ISAAC2009/paper.pdf#page=10) asks the same question. The arbitrary-string question survives the separate disagreement about the uniform construction and unfolding in Theorem 1.

Evaluate the proposal twice. For the order question, a uniform O(n/lg n) construction suffices. For the actual coefficient in Theorem 4, a limit superior of at most 4 suffices. Merely showing o(n) would settle neither. If correct, the draft's 1.8 clears both thresholds. A larger upper coefficient only establishes the order. A leading coefficient describes a limit, never a guaranteed ratio for each finite input.

## Model inclusion argument

Use the all-layers definition and last-fold convention on pp. 2–3 together with [Arkin et al., §2, figure 5 and the paragraph below it](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6), which Cardinal et al. cite for simple folds.

1. The line starts flat. Piecewise slopes ±1 and integral translations are preserved by integral reflections. A world hinge meets material only at integral points. The exterior guards must apply to every crossing of both rays, including setup turns and wrong signs.
2. The strict rule excludes every old tip at the new axis. Every layer there passes straight through. The top joint is exposed, and the material separates consistently into those lying on each world side. Rotate the chosen whole side rigidly. At each interior angle every moving point off the axis is in the open half-plane away from stationary material. The moving part keeps its own order until it lands as a reversed stack above or below the stationary layers. This is the ideal simple-fold motion with superposition allowed.
3. After the first fold all occupied open unit intervals carry an even alternating stack of material orientations with the same first orientation. Reversing the order and flipping all orientations preserves such a list. Concatenating two such stacks preserves the invariant, including when one is empty. At a strict hinge the left and right incident stacks therefore carry all the same through joints in order. A common swing gives opposite signs on reversed layers, exactly as in the draft. The first flat fold itself has one crossing.
4. Unwind the phase completely in reverse order. This costs zero and preserves the last sign, even at creases written in multiple phases. Thus no partial rewinds, tip-only turns, selected-layer extraction, edge assistance or arbitrary one-step unfolding are required. There is no conclusion about finite thickness, layer limits or real machinery.

The counting direction needs separate reasoning. For the strict full-reset model, one actual material crossing identifies the world axis after the reset choice. Side, sense and reset give at most 8n instructions per turn. Summing through floor((n−√n)/(lg n+3)) excludes all but a vanishing exceptional fraction of the 2ⁿ targets from this short budget. The paper's Theorem 3 uses a distinct count for the more permissive model. Inclusion alone would transfer an upper bound to that model, not this lower bound.

## Adversarial layer-order check

I replayed [allfold.py at 345f0e3](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/allfold.py) against the independent [ordered stack checker at 7a16d17](https://github.com/mikec-ai/fingerboard-game/blob/7a16d17bc4947d787af4f253b10ca85c4164d29e/crease/transfer/tips.mjs). For n in 4095, 4096, 4097, 65535, 65536, 65537 take the n-byte SHAKE-256 output on ASCII `018-model`, mapping each low bit 0 to M and 1 to V. Pass each policy to compile_word. Preserve each phase and map (h,side,sense) to {h,left:side==='L',sense}. Call auditTips with strict true and visibility 'swing'. Compare directly, with no global sign flip.

| Policy | Total turns | Total crossings | Reported minority batches |
| --- | ---: | ---: | ---: |
| proof | 126,967 | 900,353 | 0 |
| fast | 92,730 | 846,297 | 3,588 |
| base | 103,665 | 312,471 | 0 |
| cube | 121,270 | 915,851 | 1,752 |
| auto | 92,730 | 846,297 | 3,588 |

All 30 programs passed, with exact signs and zero tip contacts. These six inputs use prefixes of one stream. The proof policy exercised no minority batch here. Counts on this set cannot establish its asymptotic cost.

For a local falsifier take n=193 and move the whole right side at hinges 97,49,25,23,17,5. Test all 64 sense assignments and the 64 reflections with hinges 194−h moving the left side. Each gives 31 crossings in six turns. Change the last 5 to 11 before reflection. All 128 fail with tip contact on turn six. This preserves the sign-independent geometry test while isolating the lost strict gap.

## Priority and ownership

The [Ito et al. precursor, pp. 67–69](https://www.kurims.kyoto-u.ac.jp/~kyodo/kokyuroku/contents/pdf/1649-10.pdf#page=2) states a half-linear bound. It adds imaginary paper away from powers of two. Check that padding against both rays before using it as an executable end-free comparator. Cardinal et al. already draw the link to information complexity on p. 4.

A targeted screen found no earlier all-layers resolution. I screened OpenAlex's seven returned journal citing titles, ten Semantic Scholar journal citation entries, and OpenCitations records for both editions. Three 2026 Springer abstracts concern [final crease count for compatible stacks](https://doi.org/10.1007/978-3-032-42866-0_7), [fold-and-cut alignment](https://doi.org/10.1007/978-981-96-6561-7_26) and [equilateral map folding](https://doi.org/10.1007/978-981-96-6561-7_19). Those were abstract checks only. The ISAAC OpenAlex citation lookup was rate limited, Semantic Scholar did not resolve its DOI and citation indexes disagree. No claim of priority or current open status follows from this search.

The [compression sweep](../claude/compression-lit.md) correctly isolates the general question, but its final o(n) criterion is too weak. The [carried stamp proposal](../claude/fold-compress.md) allows contacts and claims coefficient 64. Its strict-open row concerns its own route. It supplies no independent validation of the strict proof. [Signals frontier](../signals/frontier.md) owns separate layer cap, sharper constant and formalization experiments. Keep this review pinned to 345f0e3, separate from those moving branches and the prior [fixed-motif handoff](../../context-notes/crease-after-017.md).

## Integration review · coefficient one

**Separate drafts.** The [Claude report at 1ec9aae](https://github.com/mikec-ai/fingerboard-game/blob/1ec9aae/crease/claude/allwords-referee/REPORT.md) checks the 1.8 manuscript at e74ee76. Its TeX and Python agree byte for byte with 345f0e3. The report says 2,046 words through length eleven, a typo. Its test covers 4,094 nonempty words and the reported 20,470 programs. The [compressed execution](implementation.md) sharpens the lower threshold for activating that draft's proof branch. The [signals follow-up at f19af7a](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/referee.md) proposes coefficient one via Fourier smoothing. Neither report supplies a referee verdict on the research-lab proof below.

**What I challenged.** The lead's direct credit argument shares the idea of reusing correct signs with the signals proposal. It replaces the [intermediate first-hit argument](tilt.md) with different parameters and a single weighted greedy choice for all lengths. I checked the current credit.py and compiler.py against that replacement. I found no blocking step. The following qualifications matter.

- With J=⌊s^(1/8)⌋, K=8J² and t=J⁷, the smallest scale still has log width L−O(s) because (2t+1)lg t=o(s). The weighted triangle identity in the tilt note applies unchanged. Restrict to centers with Z≥1+1/J. The same original scale and radius distribution must be used for every center.
- Suppose a pending center has b hits and positive credit τᵇw, where w=K−i−2J(j−b). For a valid draw adding Δ, the next multiplier before truncation at zero is w−1+2J·min(Δ,j−b). It is at least w−1+2J·1_{Δ≥1}, even when the draw overshoots. Replacing that indicator by Δ would fail at b=j−1, Δ=2. If a is the original probability of both endpoints reusable, expected next credit divided by τᵇ is at least (w−1)Z+2J(Z−a)≥w+1. Here a≤1 and the integral w is at least one. Zero credit needs no drift estimate.
- Excluding repeated scales and tiny radii costs at most Kτ²(i+3)/t ≤ 256/J+96/J³ in those normalized units, below one for J≥257. This is a sufficient asymptotic test far beyond the experiments. The mean of **total** next credit over allowed draws therefore suffices. Freeze the credit on first reaching j and never invalidate it on later draws. The code can ignore frozen credits in the maximization because they add a constant. If no center remains pending, stop immediately.
- Each of at least N/(4J³) good centers starts with credit at least K/2. Only frozen centers can retain credit after K draws, each at most Kτ^(j+1). The largest first-hit group shares a single prefix of k≤K radii. Its density is at least 1/(128 J⁶ τʲ). For a padded bin of width ⌈N/C⌉ chosen by maximum count, density loses at most a factor 1+C/N. This gives the required 1/(256 J⁶ τʲ) before the [shortest-window extraction](density.md). Passing this last density straight from a balanced partition to padded bins without slack would be unjustified.
- The charge telescopes by ranking only newly covered sites. For q initial eligible requests in the lane, the cost at remaining count i is proportional to lg((N−q+i)/i). This increases as i falls. The product of the ratios over i=1,…,q is exactly binomial(N,q)≤2ᴺ. Crossing a dense/sparse threshold can be covered by the same charge with an extra nonnegative sparse surcharge. Reusable writes and offset counts never enter the rank decrement twice.

**Additional finite controls.** Independently evaluated the exact pre-exclusion drift on 153,844 cases, including 66,314 with positive probability of overshoot. Minimum drift in normalized units was 1.5 on this grid. Sweep J=2,…,5, integral τ from 2 through 2J, three valid increment masses in multiples of 1/12 with sum ≤1 and Z≥1+1/J. Use each j from J to 2J−1, deficits 1 and j, and remaining budgets 2J·deficit+1 and K. This is a scalar check. It neither reaches the sufficient exclusion threshold nor simulates a long phase.

I also rebuilt the eligibility test by exact rational enumeration of every ordered draw and compared all returned radii and center sets against credit.py. Use N=32, J=4, j=4,…,7, widths 4,8,16 and minimum ratio 4. For seed x=0,…,23, sort the 32 indices by their corresponding bytes in the 32-byte SHAKE-256 output on the single byte x, ties by index. Take the first 8, 12 or 16 as active and the rest of the first 16 as reusable. Maximize next credit over unused widths and allowed radii, breaking ties by least width then radius. All 288 results agreed, including 116 empty selections, 64 two-draw groups and 108 three-draw groups. These artificial widths test scores only. They do not meet the theorem's spacing assumptions. The [Lean reserve](formal.md) checks a conditional arithmetic lemma. No end-to-end Lean certificate or practical performance follows.
