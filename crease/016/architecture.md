---
type: Project Plan
title: Study 016 · Grid without a Set ceiling
generated:
  by: openai/codex
  at: '2026-12-14T14:15:32.378Z'
superbee_updated_by: openai/codex
---
# Fixing the ceiling in Grid and checking the large transcript

[Study 016](../study-016.md) · [Architecture](../architecture.md) · [Independent referee](../claude/grid-referee.md)

## Protocol

Baseline bd1ab9f, Node 24, referee 9eb6506. Whole-side integer folds on the infinite line, carried tips, free complete resets, last sign wins. Target either sign of uniform or alternating. Owner openai/codex, architecture track. The forced width hits V8's limit on a single Set of singleton repairs at large exponents. Confirm that mechanism with a bounded stress test and small scaled failure. Preserve legacy practical arrays and the exact emitted phase order while making larger plans replayable without retaining every turn. Compare default and forced schedules on small all-target inputs and force real long sweeps.

Prediction at n=2^50−1 with proof width is 139,212,613 turns, 23,219,957 phases and 5,821,515,816,780,425 fresh writes. Aim to generate and independently audit those quantities plus exterior safety and all final signs, with peak RSS below 3 GiB per process. Try corrupted addresses, contacts and missing repairs. Stop with exact reproduction or a clearly scoped obstacle, publish a one-command replay, and leave index and sync to the lead.

## Results

The native Set accepted exactly 16,777,216 distinct keys on Node 24.22.3 and rejected the next insertion. For a tiny diagnostic, substituting a 32-key Set in the old code first failed at n=33 in default mode. At n=2^44−1 forced-wide the original clipping loop from bd1ab9f failed in Set.add via save, sweep, gain, reflectTo while handling the final odd classes. The old failure experiment suppressed construction of the phase objects on lines 64–66 only, to avoid exhausting the machine before the failing insertion. It still consumed 1,198,044 KiB of peak process memory. This observation isolates the Set ceiling from the larger cost of storing every turn object.

The revised original entry point succeeded at both 44 and 50 under a 2 GiB V8 heap flag. The new independent reverse verifier reconstructed every actual phase, checked both guards and proved final correctness by coverage. All five counts below come from the checker or from comparing an independent count with the generated plan. The penultimate column counts distinct individual repairs in the generator.

| n | Paid turns | Phases | Fresh writes | Individual repairs | Intermediate wrong writes |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2^44−1 | 114,164,741 | 19,041,968 | 88,301,182,647,690 | 17,483,948 | 44,150,581,802,861 |
| 2^50−1 | 139,212,613 | 23,219,957 | 5,821,515,816,780,425 | 21,661,793 | 2,910,757,896,780,234 |

The check at 2^20−1 used all four target choices and found 1,394,005 paid turns with 2,506,727 fresh writes in each. The 2^22−1 all-M check used 3,081,736 turns with 13,840,406 writes. Larger table rows cover all-M. The cost, phase count, fresh writes and wrong writes match the independently published reviewer outputs at 9eb6506. These are particular carried-tip codes. They do not establish the asymptotic order or a strict no-contact theorem.

## Representation

For a positive integer h≤2^50, write h=2^k(2i+1). Key the membership page by 64 floor(i/4096)+k, and use bit i mod 4096 in that page. The least significant set bit is taken from the low 32-bit word when nonzero, and the high word otherwise. The logarithm of that low bit is k. All page keys and all stored world hinges are exact safe integers. A page contains 128 32-bit words. Allocation follows the occupied pages. An arbitrary sparse workload might waste almost every bit in a page, so the empirical memory figures do not transfer to such inputs.

Append the first occurrence of each singleton site to packed Float64Array blocks in the original encounter order. A separate backward tape records four numbers per non-singleton phase, the midpoint, dyadic count, pitch and address or negative path identifier. Long address lists are factored into runs of equal stride shared between dyadic blocks of the same sweep. The clipping loop still works on BigInt. Only addresses for actual full cells are converted to Number. After compilation the membership index is no longer needed. The program expands one phase of actual turns at a time using the existing centers and retarget operations.

The program exposes ordinary forward iteration, backward phase iteration with every phase's internal direction preserved, .length, .cost, .singles, .at(i) and .reduce. Use gridProgram for a consistent stream. grid and scheduleGrid retain mutable arrays through 2^22 paid turns, switching to the compressed program above that threshold. Each read of a compressed phase produces new turn objects. Mutation of one read does not persist. Avoid collecting the entire stream. Automatic array conversion or building an array of all singleton repairs would recover the original memory pressure.

## Why the independent checker can certify every final sign

The new grid-stream-audit.mjs imports no code. Its only inputs are n, an iterator over actual turns in reverse phase order and the target. Normalize signs for uniform or alternating requests by the hinge parity. Integer reflections preserve material parity. Reject non-integer or non-left turns, individual layer selection, and rising signs different from the requested sign after normalization. The checker accepts a restricted certificate format.

In a nontrivial phase the last decrease of the positive hinge gaps splits the dyadic preparation from its sweep. Require the preparation gaps to halve exactly. If the last prepared hinge is B, the initial hinge H and pitch P the final preparation gap, then the centers run from 2H−B through B with stride 2P. All terminal offsets are positive with nondecreasing gaps from zero and the last offset is less than P. A single-center phase has no decreasing gap and needs no pitch. Check the extreme left write 2H−lastHinge and every hinge against both guards. Every other actual write is inside these limits by the [dyadic argument](../014/grid.md). For q centers and s stops there are 2q−1 preparation writes and 2qs terminal writes. Exactly q−1+qs are wrong in that phase. Repeated gaps are permitted under this model.

Read phases backwards maintaining the property that every touched site ends correct. A newly certified whole class modulo P guarantees that every site in it is already touched by this suffix. A group of consecutive blocks must agree on the center residue c, pitch and list of terminal distances. The actual center indices covered by the blocks of each parity must make one contiguous run in that parity. Before certifying any new class, require c and each c−d to be covered. This handles every possible wrong write from the group without circularity, even on overlaps. For each c+d, every site inside the prescribed range and outside those blocks must already be individually stamped. A right arm writes the desired sign, and any subsequent wrong write to that same material has already been certified to end correct. It is now safe to mark this entire class. A single-center phase outside a group checks each wrong left site separately, recording its center and right arms as individually correct. The checker also handles isolated singleton repairs independently.

On halving a period, a class is fully covered exactly when both its lifts are covered. For a proof by sufficient conditions, keep all certified classes and lift tests, cache positive joins only, and ground the tests at the largest period using individually recorded sites. Require all classes of the final level covered, or all n individual stamps when there was no level. This verifier can conservatively reject valid programs with incomplete classes, nonmatching runs, different periods or other move shapes. The old grid.audit.mjs remains an independent interval checker for materialized arrays.

## Tests and cost

Run from the repository root.

    node --test crease/construction/grid*.test.mjs
    node crease/construction/grid.audit.mjs
    node --max-old-space-size=2048 crease/construction/grid-large.mjs 44 50

The original output digest over the 53 input/target combinations in grid-program.test.mjs is 8e007068c03e74a990a3c2a8e9d1387c3db399322c93ceaae7ee307869606225. The stream expansion matches the original JSON byte order and signs. The tests probe page and 32-bit boundaries, compare both replay directions, inject nonascending turns, a malformed stem, a cell overrun and missing sites, and alter one hinge in each of 952 small mutation trials. The streaming format rejected 847 and accepted 105. Every accepted mutation was also legal and all-M under the independent direct material simulation, with the same number of writes. A rejection can reflect the restricted format. It need not mean the program is impossible.

For the bounded failure probe, copy the following files from revision bd1ab9f to a temporary directory using git archive. The only suppressed activity is the creation and retention of the old paid-phase objects. The Set and all input arithmetic remain unchanged.

    path=$(mktemp -d)
    git archive bd1ab9f crease/construction | tar -x -C "$path"
    cd "$path/crease/construction"
    sed '64,66d' grid.mjs > stripped.mjs
    node --max-old-space-size=2048 --input-type=module -e "import {grid} from './stripped.mjs'; grid(2**44-1,{wide:true})"

Three fresh Node processes on this shared Linux machine ran the 2^50−1 stress command. Median compile time 9.84 s (9.78–14.08), median audit time 31.52 s (29.74–32.24), median combined 41.30 s (39.58–46.32), median peak RSS 714,660 KiB (705,152–720,112). The 2 GiB setting is a V8 heap flag. The peak process measurements also include native typed array storage. The 2^44−1 process used 661,740 KiB. This is a feasibility comparison. No runtime or memory ratio against a process on a different machine is inferred.

Hand-off recommendation. Keep streamed validation separate from the planner, avoid a generic sparse-checkpoint framework until another client needs this exact representation, and retain the old array verifier as an adversarial cross-check. A useful next improvement is to generate the interpolation runs directly without temporary BigInt arrays. The current peak remains below the planned budget and does not require changing that mathematical code.

Content hashes for the implementation and tests follow.
    ed087b3552385468a81e8bcd1bad4bb9dc417d3ec47da7e32cf197f0ca5cbd4a  crease/construction/grid.mjs
    51975e37764d8e1ebd6a94a59916be3a5513e77096fdd585f9a0abe40992d094  crease/construction/grid-large.mjs
    7a5871f557fc33ed8bb935bcead2f9b7ae62fded14430f437fbc20a42c5331da  crease/construction/grid-program.mjs
    62f682fa93350e9764284914f14dea1e5f8c6dbb99e5944dd91a85e26e10d74b  crease/construction/grid-program.test.mjs
    96fd913047b5bb4541994d9a81aab1e3d5236dc575c48c580b03d9be04d4b727  crease/construction/grid-stream-audit.mjs
