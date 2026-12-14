---
type: Research Note
title: Architecture · Independent replay across 81 lengths
generated:
  by: openai/codex
  at: '2026-12-14T15:14:13.583Z'
superbee_updated_by: openai/codex
---
# Strict audit of signed Thue–Morse batches

[Challenge and construction](../batches.md) · [Baseline](../challenger.md) · [Architecture](../../architecture.md)

**Finite gate passed.** On branch crease/signals, run the following command from the repository root.

`node crease/signals/batches-audit.mjs`

The comparison starts from 4e247d7 and charges every emitted turn, including preparations, with free complete resets. The endpoint-aware baseline omits the final singleton on a power of four minus one. Using the ordinary tiler at 65,535 would inflate the comparator from 3,841 to 8,511.

The 81 predeclared lengths are 1 through 64, the triples centered on 4^m for m = 4 through 8, then 1,000 and 10,000. Both the 16-column program and the final batch program beat that baseline 67 times, tie at 1 through 14 and lose none. Comparing the two directly, batches wins 17, ties at 1 through 64 and loses none. The command prints all rows. Phases, all signed crossings and the number of last writes spoiled by one sign change refer to batches.

| Marks | Baseline turns | 16-column turns | Batch turns | Batch phases | Batch crossings |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1,000 | 504 | 268 | 240 | 59 | 1,481 |
| 10,000 | 2,058 | 768 | 472 | 67 | 15,325 |
| 65,535 | 3,841 | 1,135 | 362 | 23 | 100,991 |
| 65,536 | 3,842 | 1,136 | 363 | 24 | 100,992 |
| 65,537 | 3,843 | 1,137 | 364 | 25 | 100,993 |

## Reconstructing the actual crossings

For each turn walk its hinge backwards through earlier turns of this phase. A point on a vacated side has no preimage. Equality with a prior hinge witnesses an old tip because every earlier turn was checked for a crossing. On the stationary side retain the point and branch to its reflection with opposite sign. Only after walking all the way to the initial line does each surviving point give one material crossing. Both infinite rays were present at the start, so reject any such index outside 1 through n, including 0 and n+1. Reject an empty crossing set. Restart geometry each phase, keeping signs and the last paid turn that wrote each site.

The independent target starts with M and substitutes MV for M and VM for V. It checks all positions including blanks. A second implementation in transfer/tips.mjs reconstructs ordered panel stacks, rejects tip contact and checks exposure on the swing face. Both implementations agree on the final word, turn count and crossing count for all 243 programs.

## Attempts to break it

- Over all one-, two- and three-turn phases on seven marks with hinges 1 through 7, either moving side and either sense, both checkers reject 22,464 and accept 28, 144 and 128 at the respective lengths. A counterexample to checking fresh crossings alone is a 16-mark strip with right-side turns at 8, 6 and 4. The third turn has two fresh crossings and touches the old tip from 8. The strict checker rejects it.
- At each predeclared length change one occurrence of a turn with the most surviving writes. For each new planner, all 81 sign changes spoil exactly the predicted sites. At 65,536 one change spoils 3,072 sites in the 16-column construction and 16,382 in batches. For each planner, of 162 unit hinge displacements, 161 break motion or guard rules and one stays legal with the wrong output. None survive both tests.
- At 15 marks the opening phase moves right sides at 8V, 6M, 3V and 1M. The third turn finishes sites 3 and 13. The fourth finishes 1, 5, 7, 9, 11 and 15. The earlier V at 10 needs repair. At 256 the first three 16-column phases leave 64, 48 and zero wrong odd sites respectively. Requiring every phase to be immediately correct would reject the construction.
- Additional development checks cover all prefixes through 1,024. Both new planners have 1,010 wins, 14 ties and zero losses against the baseline. Batches beats the 16-column planner 770 times and ties 254 times. The batch programs also match direct forward material replay there. Forward replay alone permits tip contact. The strict inverse checker additionally checks both new programs at offsets of two at every power of two from 2^11 through 2^18. These checks overlap the main set and are reported separately.

## Architecture handoff

Keep phases of world hinge, moving side and sense as the only interface. The batch planner imports only oddPath from cross-batch.mjs. Its test dependencies load only when running that file as a script. The audit loads planners only in the comparison driver. The inverse replay receives no intended support, block decomposition, target signs or cost. Avoid extracting shared reflection or sign routines across planners and oracles. The independent calculations test exactly those rules. Another strict planner can enter the same driver unchanged in format. Partial rewinds would invalidate the phase boundary and need a different interpreter. A compressed audit at larger sizes needs its own coverage argument. Retain this explicit replay as its small-case adversary.

Evidence is bounded to the tested transcripts. Growth for arbitrary prefixes requires the separate mathematical argument. This internal audit gives no optimality, physical validation or priority result.

## Reproduction hashes

| File in crease/signals | SHA-256 |
| --- | --- |
| challenger.mjs | `66d1c0cb656cae6522ed6b4cbfe56fd5b9cba7711104e5bd320a3051a2f6260b` |
| columns16.mjs | `9a3b2e19fcd42e0d83d77ae861d7e4c0aee6b538f7317bf807b680e4406301db` |
| cross-batch.mjs | `d1722b8b5fd268c2f4dd7e18dc36d140835857100908f957490d7d6b7ca5f3f9` |
| batches.mjs | `9ca6755322a15b2b07ed25692a1051d51055726f658045498cee40a2213065d2` |
| batches-audit.mjs | `5caaa8aa539a4b76b064d4d19f632fe02a0dc194763f75ccbbf346dc8b3d4611` |
