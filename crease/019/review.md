---
type: Research Note
title: Study 019 · Independent credit replay and integration audit
generated:
  by: openai/codex
  at: '2026-12-14T17:45:33.477Z'
superbee_updated_by: openai/codex
---
# Study 019 · Independent credit replay and integration audit

14 December 2026 · [Goal](../study-019.md) · [Model check](../018/model.md) · [Recipe](../project.md)

The target is the first-hit weighted proof in the [printed draft](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/proof.tex). The preliminary hand schedule uses J = ⌊s^(1/8)⌋, t = J⁷ and K = 8J². The integrated proof fixes J by accuracy first, as detailed below. The [earlier tilt experiments](../018/tilt.md) and [parallel signals work](../signals/next.md) have separate assumptions. The [earlier independent referee](../claude/allwords-referee.md) considered the 1.8 argument. It gives no independent verdict on this sharper coefficient.

## Whole-strip verdict

**The formal statement has the right quantifiers for the strict, full-reset, end-free integer-coordinate model.** I found no hypothesis that assumes a successful plan, a choice of hard word, a supply of admissible hinges or a feasible accounting tree. The conclusion gives existence and paid cost. No speed or memory bound for a complete compiler follows.

* `Crease.Credits.upper` in `Strip.lean` takes an accuracy, explicit finite scale conditions and a size threshold. The proof derives the schedules, builds the root and subprograms and attaches a `Price.Tree` to the very same program with equality of costs. The two child lifts act on 3i and 3i−2. They leave the parent’s completed 2 modulo 3 class intact. Terminal children pay one turn per site. Temporary wrong signs are allowed.
* `Crease.Credits.sharp` in `Sharp.lean` takes integer d ≥ 2 and length n ≥ sufficient(d). It instantiates e = 7d, obtains admissible J = Limits.size(e), B, D independently of the input word and fixes n₀ = sufficient(d) = 2^(2^threshold(e,J)). This is an enormous finite integer. Even d = 2 gives J = 2926. For each n ≥ n₀ and every binary target a certified program costs at most (1+1/d)n/⌊log₂ n⌋. At that same n at least one target requires at least (1−1/d)n/⌊log₂ n⌋. A duplicate-free collection of n-bit words at or below the latter budget has size strictly below 2·2ⁿ/n. These assertions cover every sufficiently large integer n. The hard target may depend on n.
* `Lower.recover` proves that extending any binary word to an integer function preserves its bits on the n sites. The blank-strip equivalence in `Blank.lean` is independent of all axioms. For every position, `play p u` equals `play p blank` if the latter is present, otherwise it equals u. Consequently a program producing all signs on blank memory satisfies `Complete` for every incoming memory and conversely. The corollary `sharp_blank` states both worst-case inequalities on blank directly. This avoids restricting the lower bound to unusually robust programs. Singleton phases can produce every prescription, so there is no unattainable target making a lower bound vacuous.
* The formal result is an integer approximation scheme. To state a real limit for the largest minimum, let d be arbitrarily large and use log₂ n / ⌊log₂ n⌋ → 1. No claim of optimal cost on every input, constructive generation of the hard targets or practical crossover size follows.

## Semantic challenge

I compared `Script.lean`, the reset geometry and execution, `PriceHard.lean` and the pinned `AllPacket.strict` definition to the rules on page 1 of the hand draft. Four possible loopholes were worth checking.

1. **Exterior writes.** `Reset.Allowed` inspects final phase ink. A straight crossing becomes a tip with both adjacent vertices coincident. All subsequent reflections keep the two adjacent images equal. `stable_write` and `crossing_inside` rule out a transient exterior bend even if a later phase changes a sign. The quantifier ranges over every integer, including the two exterior rays.
2. **Emptiness and tips.** At every prefix `ContactFree` requires an actual preimage of the hinge and requires every such preimage to have distinct adjacent images. Thus each paid turn creases at least one site and includes no old folded tip. A site from an earlier, fully unfolded phase is a different matter. The paper allows creasing it again.
3. **Accounting.** `Reset.turn` reflects an entire open world side and records a common sense on increasing crossings and its complement on decreasing ones. `play` starts each phase flat and keeps latest writes. `cost` charges every turn, including setup, while empty phases have no effect. The lower-bound machine uses a crossing label, side, sense and one reset bit per turn. The machine may overcount. `Printed` requires all bits to be genuinely written before any conversion of blank cells to false.
4. **Publication transfer.** I reread [Cardinal et al., pp. 2–3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=2), [Theorems 3–4, pp. 7–9](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=7) and [Arkin et al., §2, Fig. 5](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6). Cardinal PDF SHA-256 `e056b4b45e4bab1c1c8a55ea3683e7a114685af9bb970688845f42ef0fe607a3`. My assessment agrees with the [previous model audit](../018/model.md). The upper program fits the ideal all-layers model under the following geometric interpretation.

Extend each unit edge linearly. The unit-edge invariant and integral axes ensure no interior of an edge contains a new hinge. Each new axis meets only straight through-joints. The two open world sides partition the rigid parts consistently. Turning an entire side through a half-circle keeps all its off-axis points in the open half-plane away from the stationary side at intermediate angles. A moving stack lands reversed and its sheet orientations flip. After the first turn, every occupied open unit interval carries an even alternating orientation list with the same first orientation. Reversing and flipping that list and concatenating with the stationary stack preserve this invariant. At a strict hinge the through-joints run between the same two incident stacks in order. Hence the top crease is accessible and a common swing induces exactly the two signs in the coordinate semantics. Each phase can be unwound completely in reverse, retaining its latest signs.

This last geometric argument is by hand. Lean tracks integer coordinates and signs. It does not encode layer order, continuous motion or physical interference. Conditional on this inclusion, the uniform upper bound more than meets the coefficient asked about after Theorem 4. The lower bound for a larger model permitting partial rewinds needs its own counting argument, such as the separately published Theorem 3. The reset-bit count in this project alone cannot certify it. Outside review, priority, verification of an executable whole compiler and nonzero-thickness applications remain separate.

## Clean-room verification

Run `python3 -B crease/credits/verify.py --output /tmp/credits-report` with Python 3.9 or later and Lean 4.19.0 on PATH. The optional flags `--lean /path/to/lean` and `--jobs 1` through `--jobs 4` select the executable and concurrency. The default is three processes, each running Lean with two threads.

This rebuild copies sources to an empty temporary workspace, resets LEAN_PATH, orders modules by imports and reads the bundled `crease/signals/AllPacket.lean` or the [pinned source](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/AllPacket.lean). Both paths require SHA-256 `bba77fea85d9fec39d4dc4bdf8e641a28dd5b4482ec5b3a11a4a60dc8dde4efd`. The verifier checks every explicit axiom report and additionally collects transitive dependencies from every freshly imported theorem declaration. This second count includes compiler-generated and private theorems. Acceptable axioms are propext, Classical.choice and Quot.sound. Counts of declarations do not measure distinct mathematical results.

The output directory contains `build.log`, `check.log`, `cases.jsonl`, `answers.jsonl` and `audit.json`. The JSON summary ties module and theorem counts to hashes of that source snapshot and its replay. Use the final release summary for counts as integration continues. I reran the verifier on an offline copy with no repository metadata. Both JSONL streams were byte-identical. The controls rejected a changed AllPacket file, sorryAx and an unknown axiom.

## Independent selector

Run `python3 -B crease/credits/check.py` from the repository root for the Python comparison. After building the Lean modules on LEAN_PATH under Lean 4.19.0, run from `crease/credits` on Linux.

```sh
python3 -B check.py --cases | lean --run Export.lean /dev/stdin | python3 -B check.py /dev/stdin
```

The 327-row input and output streams had SHA-256 hashes `915db1aac4faa06bf189dd3325dd4df6787e162b48528c08d42ee24d52b1b654` and `902c772ebf51844cb3fe4d1183211775afa35fbfde57399f833cce8765428932`. Comparison preserves multiplicities and checks chronological radii exactly. The two lists of labels are compared independent of order. If no winners exist, the export suppresses any unused draws.

The oracle enumerates ordered pairs U,V at each width, sums exact rational probabilities and replays each candidate history from scratch. It freezes payment at first success. The [reference selector](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/credit.py) uses a common integer denominator and live counters. Both Python implementations agreed on eligibility, winning prefix, centers and the entire reference trace. All 327 actual Lean exports matched the three returned lists. There were 124 empty results and 15, 80 and 108 results at prefix lengths one, two and three. The suite reached 313 tied draw choices, 17 nonascending winning prefixes and 92 winning centers with one extra hit.

| Change to the oracle | Changed, sorted radii | Changed, chronological radii | First chronological difference |
| --- | ---: | ---: | ---: |
| Drop provisional zero | 326 | 326 | 1 |
| Keep counting after first success | 5 | 5 | 31 |
| Break draw ties in reverse order | 54 | 58 | 4 |
| Reverse only the scale order | 31 | 37 | 4 |
| Exclude equality from eligibility | 8 | 8 | 83 |

In row 31 the correct prefix [1,4] reaches center 11. Continuing to count produces [1,4,4] and improperly groups 6 with 11. Corrupting the winner, radius multiplicity, eligibility or integer type in row 3 also caused the comparator to reject each malformed certificate.

Row 91 catches a fifth error. Reversing [1,3,14] preserves the multiset and all endpoints, but center 15 now reaches j = 4 after just two draws.

Row 327 uses N = 32, t = J = 2, j = 3, R empty and S = {1,4,6,7,8,10,12,16,18,19,20,22,24,25,28,31}. The exact scaled widths are 2 and 8 with disjoint allowed radii. Both first choices earn 2,038,431,744 scaled credit. Ascending widths pick radius 1, then 5 and return centers 11,17,23. Descending widths pick 6 and then 1, losing all centers. This tests a choice of tie order outside the large-scale hypotheses. The original candidate order depended on the caller. The revised Lean game sorts widths internally, so the input [8,2] now agrees with the frozen reference.

## Two distinct failure modes

* **Mass.** Row 1 has N = 2, S = {0}, R empty, W = 2, t = J = j = 2. Center 0 qualifies with Z = 9/2 entirely from provisional zero. The only allowed radius 1 kills it, reducing credit 24 to zero. Excluded mass 1/2 exceeds the allowed 1/512. To test the exact boundary, use 512 abstract draws with increment counts 3, 507 and 2 for increments 0, 1 and 2 respectively, τ = 3/2. This attains Z = 3/2 and permits exclusion of one increment-two draw. The drift inequality holds at every time and tally below j for j = 2,3. Replacing all increments by zeros and allowing every draw breaks eligibility and the first step. These are scalar tests.
* **Multiplicity.** Of 203 nonempty outputs, 106 repeat at least one radius. Of 435 reported centers, 269 have fewer than j *distinct* active marks. In row 7 the prefix [2,2] at centers 4, 8, 20 scores four occurrences at just two active marks per center. The synthetic widths [4,8,16] have overlapping permitted draws. This demonstrates the need to prove separation before reusing a selector certificate as geometry. These fixtures deliberately shrink widths and budgets and cannot estimate the asymptotic constant.

## Is the theorem vacuous?

Of the 327 small inputs 291 meet N ≤ J|S|, one uses exactly the scale formula, zero meet the averaging width constraint and zero meet the opening forbidden-mass constraint. These tests exercise the executable on forced parameters.

I reviewed the assumptions and outputs of `Selector.lean`, `Prefix.lean` and `Lane.lean`. `Game.common` requires an eligible live population and a law whose excluded mass is bounded at every history of length below K. `Game.solve_contract` records first success in chronological order. `Lane.selection` proves its finite result from J ≥ 257, J ≤ j < 2J, t = J⁷, N ≥ t^(2t+1) and N ≤ J|S|. The positive density inequality forces a nonempty group. The projected `Lane.covers` statement counts endpoint occurrences. Use the separate `Law.distinct` lemma with a cell and adequate gaps before claiming distinct physical sites.

For a small abstract example satisfying the game hypotheses exactly, take the 512 draws above as three copies of symbol 0, 507 copies of 1 and one each of 2 and 3. The increment is min(symbol,2), all draws have endpoints and only symbol 3 is forbidden, independently of the history. With J = 2, j = 3, K = 32, a = 3, d = 2 and initial center [0], a direct Lean instantiation of `Game.solve_contract` checked and returned ([2,2],[0]). This tests the abstract game. Such a distribution need not arise from a geometric lane.

`Feasible.lean` proves nonvacuity for fixed parameters. For J > 0 and C > 37, let B = 256 J⁶ (2J)^j, A = (C − 37)^(2^r), D = T C^r 2^P C^(2^r). It suffices that

* P ≥ (⌊log₂ B⌋ + 1) 2^r,
* N ≥ max(C, ⌊C D/A⌋ + 1).

The first follows from the bound on tilt. The second forces enough width even before padding. `Feasible.eventually` verifies the resulting fit and reserve inequalities for every dense coloring for all larger P and then all sufficiently large N. `Feasible.dense` exhibits the first ⌊N/2⌋ sites active and all other sites empty at J ≥ 3, N ≥ 2. To apply this to the dense harvest also impose its bounds on J, j, C, T and m. These are sufficient thresholds for one fixed-depth application. The independent whole-strip proof below supplies the joint schedule and accounts for repeated batches.

## From an accounting tree to a finite ratio

`Ratio.lean` isolates the remaining numerical schedule from the price proof. Given e ≥ 2 and an instance of `Price.total`, require

* e(1 + 8J² + s) ≤ s²,
* e(2B + 17 + 2D) ≤ J,
* eL ≤ (e + 1)P,
* 6e ≤ L,
* eL 2^b (2 fixed(L) + 1) ≤ n.

The first three upper bounds multiply to a relative factor at most (1 + 1/e)³ ≤ 1 + 5/e. Each of the last two terms costs at most 1/e. `Ratio.compare` proves eL(T+r) ≤ (e+7)n. `Ratio.tree` derives this directly from a `Price.Tree` with its logarithm and cutoff inequalities. The argument proves the positivity needed for cancellation from these same hypotheses. The whole-strip theorem discharges these hypotheses for every sufficiently large length and every target.

## Strict replay

Row 3 has N = 18, S = {1,8,10}, R = {17}, widths [2,16], t = 2, J = j = 3. The selected radii [1,8] around center 9 lift to sites 2+6i on a 113-crease word. Starting with the reusable site 104 already V, both the right program at (58,31,10,8) and the alternative left program (55,82,103,104) set sites 8,50,62 to V and restore V at 104. Complete resets and singleton turns initialize and repair the remaining signs. The checker follows every material vertex, both exterior rays, contact and last writes. Replacing the final right axis 8 by 4 causes contact with an old tip at material site 58. This is a finite strict-coordinate replay of one selected group. It does not verify ordered layers or compile arbitrary selectors.

**Recommended recipe change.** Log both activation counts and counts satisfying the assumptions needed for the next theorem. Keep an intentional failing control for each missing bridge. Here the score agreement alone would have obscured 269 centers without enough distinct marks.
