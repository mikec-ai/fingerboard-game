---
type: Project Plan
title: Where methods disagree
generated:
  by: openai/codex
  at: '2026-12-14T01:05:46.310Z'
superbee_updated_by: openai/codex
---
# Where methods disagree

[Research atlas](atlas.md)

This is a screening tool. We manually encode a technique from each source, join pairs sharing at least one task and compare state, operation and result. The source link carries the precise assumptions. Run `node crease/research/compare.mjs --json` for all matched pairs. A single difference suggests an experiment. Even identical labels can hide different move semantics.

Of 25 entries and 300 possible pairs, 91 have a common task. The 16 closest pairs below differ on at most one axis.

| Pair | Difference | What to test |
| --- | --- | --- |
| FOLD projection × Rabbit Ear | operation | Does replacing the move preserve the viable successors and costs? |
| Arkin §8 × Akitaya 2020 | result | Does an optimum or certificate for one goal settle the other? |
| Arkin §8 × Hu §3 | operation | Does replacing the move preserve the viable successors and costs? |
| Arkin §8 × Dumitran §3.3 | operation | Does replacing the move preserve the viable successors and costs? |
| Arkin §8 × Boneh et al. | operation | Does replacing the move preserve the viable successors and costs? |
| Arkin §8 × Crease A1 | None recorded | Check exact domains and prior art before attributing any improvement. |
| Arkin §8 × Crease load experiment | state | Can two histories merged by the smaller state have different futures? |
| Akitaya 2020 × Akitaya 2023 mixed | state | Can two histories merged by the smaller state have different futures? |
| Akitaya 2020 × Crease A1 | result | Does an optimum or certificate for one goal settle the other? |
| Hu §3 × Dumitran §3.3 | operation | Does replacing the move preserve the viable successors and costs? |
| Hu §3 × Boneh et al. | operation | Does replacing the move preserve the viable successors and costs? |
| Hu §3 × Crease A1 | operation | Does replacing the move preserve the viable successors and costs? |
| Dumitran §3.3 × Boneh et al. | operation | Does replacing the move preserve the viable successors and costs? |
| Dumitran §3.3 × Crease A1 | operation | Does replacing the move preserve the viable successors and costs? |
| Boneh et al. × Crease A1 | operation | Does replacing the move preserve the viable successors and costs? |
| Crease A1 × Crease load experiment | state | Can two histories merged by the smaller state have different futures? |

## Evidence and assumptions

| Approach | Tasks | State | Operation | Result |
| --- | --- | --- | --- | --- |
| [FOLD projection](code/formats.md) | geometry | mesh | reflect faces | coordinates |
| [Rabbit Ear](code/formats.md) | geometry, replay | mesh | split and transform | coordinates |
| [OrigamiSimulator](code/simulation.md) | geometry, motion | mesh | integrate forces | pose |
| [rigidori-animation](code/simulation.md) | motion | angles | evaluate formula | pose |
| [rigid-origami](code/simulation.md) | design | mesh | extend pattern | shape score |
| [Map folding count](code/algorithms.md) | packet, stack | ordered stacks | reflect packet | count arrangements |
| [origami-lab](code/algorithms.md) | optimize, design | rational marks | construct line | shortest construction |
| [Beloch](code/algorithms.md) | replay, stack | ordered stacks | execute command | frames |
| [DeepMind checker](code/algorithms.md) | stack, geometry | face ranks | check constraints | final validity |
| [VAL](code/verification.md) | replay, check | actions | execute command | goal reached |
| [LRAT](code/verification.md) | check | clauses | derive clauses | contradiction |
| [BenchExec](code/verification.md) | check | run log | classify | termination status |
| [Arkin §8](papers/simple.md) | packet, optimize | interval | reflect packet | shortest sequence |
| [Akitaya 2020](papers/simple.md) | packet, prefix | interval | reflect packet | feasibility |
| [Akitaya 2023 mixed](papers/simple.md) | packet | induced signs | reflect packet | feasibility |
| [Hu §3](papers/related.md) | prefix, optimize | interval | align cut marks | shortest sequence |
| [Cardinal](papers/precrease.md) | packet, optimize | marks and geometry | fold and reset | minimum precreasing |
| [Demaine thickness](papers/physical.md) | stack, optimize | ordered stacks | assign levels | crease width |
| [Ku and Demaine](papers/physical.md) | geometry, design | offset facets | widen hinges | flat clearance |
| [Dumitran §3.3](papers/strings.md) | prefix, optimize | interval | copy square | shortest sequence |
| [Boneh et al.](papers/strings.md) | prefix, optimize | interval | delete opposite arm | shortest sequence |
| [Three Squares](papers/spacing.md) | prefix | prefix lengths | compare copies | spacing |
| [Anti-palindromic compositions](papers/spacing.md) | prefix | parts | compare mirrored parts | count compositions |
| [Crease A1](foundation.md) | packet, optimize, prefix | interval | reflect packet | shortest sequence |
| [Crease load experiment](foundation.md) | packet, optimize | signed loads | reflect packet | shortest sequence |
