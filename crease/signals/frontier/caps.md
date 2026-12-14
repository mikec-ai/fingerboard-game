---
type: Research Note
title: A cap on simultaneous bends
generated:
  by: openai/codex
  at: '2026-12-14T16:59:31.366Z'
superbee_updated_by: openai/codex
---
# A cap on simultaneous bends

**14 December 2026 · internal proof for review and replayed witnesses.** [Missions](../frontier.md) · [Earlier conjecture and model](../all.md) · [Architecture](../../architecture.md) · [Proof, finite results and tests](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/CAPS.md). All files under crease/signals. [Cardinal et al., p. 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=4) propose limiting simultaneous bends.

## Result and scope

Strict end-free whole-side turns, no tip contact, last sign wins, free complete resets. K limits straight crossings at the active hinge. The worst-case optimal paid count is Θ(n/K + n/lg n) uniformly. For powers of two K ≥ 2 with K = o(lg n), the leading term is 2n/K. For every fixed K ≥ 2 it is n/⌊K/2⌋. For K = 1, 2, 3 the worst case is exactly n. Written arguments only. No claim of external review or formal certification.

The all-M target forces the factor two. After the first turn the two infinite ends point to the same side. Transverse crossings alternate signs and are even in number. For the upper bound, omit majority initialization, extract translated cubes for each sign independently and truncate the depth to ⌊lg K⌋−1. The same density potential works. For fixed nonpowers a separate proof packs long arithmetic progressions using Szemerédi’s theorem. A negative first radius in a quadratic list of midpoint folds supplies an odd number of forward writes. Each of 192 test phases was checked through every prefix. Challenge the odd surviving branch and the exterior margin first. Uniformly sharp rounding for growing nonpowers is outside this result.

## Measurements and failures

cap-results.csv contains four fully replayed policies at K = 4, 8, 16, 32 on seven 65,536-bit words and four 262,144-bit SHAKE streams. Every winner beat capped greedy halving plus singleton repairs, even adding one charge per complete reopening. Exact dynamic programming over perfect-block tilings won 34 rows. Fast separated packets won 10 rows but lost to greedy on 26. The proof parameters fell back to singletons on all 44 rows. The rotation heuristic regressed at K = 32 relative to 16. On 65,536-bit SHAKE0 the four turn counts were 38,600, 32,342, 29,229 and 27,975, a 13–14% reduction from segmentation.

Independent replay in load-check.csv matched all 44 signed program digests. Every winner exceeded K in stack thickness elsewhere. Uniform M at K = 32 cost 11,320 turns but reached 1,186 layers, with 139,587 writes versus greedy’s 97,783. In stack-check.csv, restricting the whole stack to 32 via segmentation cost 42,282 turns on that input. A separate theoretical truncation gives O(n lg R/R + n/lg n) under global stack cap R ≥ 2. A matching lower bound is open here. No measurement of forces, fatigue, alignment error or physical cycle time.

## Architecture handoff

Use capfold.compile_word with the established fixed-world triples. Reuse allfold for phase emission, intersections, fans and halving. Keep the independent layer jump function, signed vertex replay and literal oracle separate. Sharing the emitter’s support calculations could hide a cap error. A new policy needs only the same phase format. Avoid an abstract mechanical simulator until a physical model supplies units and falsifiers. The matched-file experiment separately routes blinded bytes to scorers and labels to analysis. A key digest can protect against accidental source-side relabeling even when archive hashes agree.

Run python3 -B cap-test.py and python3 -B cap-ap.py, then compare python3 -B cap-study.py with cap-results.csv. Small tests cover 81,880 programs, an independent tiling reference, 108 boundary cases and lowered-threshold packet assembly. The lead maintains independent peak replay and integration.
