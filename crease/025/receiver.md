---
type: Research Note
title: 'Study 025 · Two inputs, one signal'
generated:
  by: openai/codex
  at: '2026-12-15T00:37:27.680Z'
superbee_updated_by: openai/codex
---
# Two inputs, one signal

**15 December 2026 · Offline demonstration checked in Chromium.** [Study 025](../study-025.md) · [Original pilot](precision.md) · [Integer searches](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/receiver/finite.py) · [Source](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/receiver/Receiver.html) · [Independent checks](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/receiver/check-receiver.mjs)

## Try the boundary

Each ordered pair of allowed numbers, including equal numbers, sends one message with reading x + √2 y. A message is clear when **every other reading** is at least the required gap away. The arrows cycle through examples of two readings attaining the smallest gap. Each illustrated peak has a base as wide as the required gap. Overlap marks ambiguity. Touching only at the boundary is safe. The height and shape of a peak have no probabilistic meaning.

Start at the default gap of 0.01. The pairs (1,71) and (100,1) differ by 99 − 70√2 ≈ 0.005050634. Altogether 60 messages are ambiguous. Select **Set largest safe gap** to recover all 10,000 messages at the exact smallest separation. Move the slider one step to the right and 60 messages become ambiguous again.

Try each preset in **The one-unit test**. The receiver preserves the required gap when switching the input set.

| Shared input set | Messages | Smallest gap | Clear at a gap of 1 |
|---|---:|---|---:|
| 1 through 100 | 10,000 | 99 − 70√2 | 2 |
| 1, 7, 18, 24, 41, 54, 71, 77, 88, 94 | 100 | 17√2 − 23 | 100 |
| 1, 17, 33, 49, 65, 81, 97 | 49 | 48 − 32√2 | 49 |

The full set leaves just its two extreme readings clear at a gap of one. Both tie the threshold exactly. Replacing the non-strict comparison by a strict one would lose both. This count concerns individual messages with the input set held fixed. Finding the largest set for which every message is clear is a separate search. The original [integer search](precision.md) established that ten symbols are optimal. The new search below selects a different witness with the widest minimum gap.

## All optimal alphabets and the best margin

Run `python3 -B crease/receiver/finite.py` with Python 3.10 or later. The script uses only the standard library and integer arithmetic. Among subsets of {1,…,100}, the maximum cardinality at a gap of one is 10. Exactly 76 subsets attain it. Treating translations and reflections as equivalent gives 11 classes.

| Smallest gap of a winning set | Classes | Subsets |
|---|---:|---:|
| 29√2 − 40 ≈ 1.012193 | 3 | 33 |
| 18 − 12√2 ≈ 1.029437 | 7 | 36 |
| 17√2 − 23 ≈ 1.041631 | 1 | 7 |

This also determines the maximum possible minimum separation among **all** ten-symbol alphabets. Any improvement must pass the unit test, so it is covered by the enumeration. The unique strongest class is represented by {1, 7, 18, 24, 41, 54, 71, 77, 88, 94}. For example (24,1) and (1,18) attain its minimum gap. The original witness with minimum 29√2 − 40 remains optimal for cardinality at unit separation. The shortest interval supporting ten symbols at unit separation has 93 integer positions.

**Search and replication.** A positive integer difference e on the second input rules out exactly the two integers on either side of √2 e as differences on the first input. Either input can supply either difference. The first traversal fixes both endpoints and extends through interior points in increasing order, choosing an orientation whose first gap is no larger than its last. Bit masks track conflicts. Updating after each new difference catches conflicts between two distances introduced by the same point. The search keeps ties, normalizes orientation and restores all translations and reflections. It visited 309,944 nodes.

The second traversal fixes only the first point, performs no reflection pruning and checks target sizes ten and eleven. It uses a reversible count of exclusions determined by strict squared inequalities. Consecutive points must be at least three apart because differences one and two each collide with themselves. This gives a bound on how many points can still fit. The ten-point results match the complete normalized list with the first point fixed, and no eleven-point set exists. Larger sets would contain eleven.

A direct oracle sorted the actual readings using exact signs in ℤ[√2]. It checked every winner and the optimum lists obtained from all 8,178 nonempty subsets at interval widths 1 through 12. The control {1,4,14,22} passes on every three-point subset but fails as a whole. The messages (22,1) and (4,14) differ by less than one. At gaps 1, 1/10, 1/100 and 1/1000 the best progression sizes are 7, 25, 99 and 100 respectively. These are reproducible finite computations, separate from the asymptotic claims and the formal proofs.

## Evidence

The standalone page sorts readings using the sign of an integer linear combination of 1 and √2. Opposite signs permit a comparison of integer squares. The receiver checks adjacent distances and groups messages by nearest-neighbor gap. The 501 decimal settings use units of 1/100,000. Three additional stops preserve the exact radical gaps. All coefficients after subtraction have magnitude at most 198 × 10⁵. Twice the square of this bound is below 2⁵³, so the sign test fits exactly in JavaScript integers. The drawn geometry and decimal labels use rounded values.

The independent test brackets √2 by consecutive 25-place decimals using BigInt. It ranks the resulting intervals after checking disjointness, then compares all unordered pairs of messages directly. It checks 49,995,000 comparisons for the full set, 4,950 for the ten numbers and 1,176 for the progression. It also enumerates all possible integer progression sizes and steps to confirm the maximum of seven at unit separation. Translation does not affect gaps.

All 1,512 combinations of a shared set and a slider stop matched the independent count. The 30, 24 and 20 closest examples matched the complete lists. Each exact stop, the two neighboring steps and the unit threshold passed. The page used no network resources. Chromium touch and keyboard tests passed at 320 × 740, 390 × 844, 668 × 375, 844 × 390 and 1,180 × 840. These are browser simulations. They do not establish hardware behavior or any asymptotic statement.

Open `crease/receiver/Receiver.html` offline in a browser that permits local files. From the repository root with the existing Playwright dependency run `node crease/receiver/check-receiver.mjs`. Set `CHROMIUM` to override the browser binary and `SHOTS` to save the comparison images. The test loads the HTML directly via Playwright, avoiding a local server.
