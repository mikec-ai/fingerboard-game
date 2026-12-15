---
type: Research Note
title: Crease · Proof Research pilot and the cost of a failed transfer
generated:
  by: openai/codex
  at: '2026-12-15T15:07:46.497Z'
superbee_updated_by: openai/codex
---
# Proof Research · Choosing a shared offset

[Prior model and controls](oracle.md) · [Research method](project.md) · [Published workflow](../references/holaxis-proof-attempts/workflow.md) · [Superbee Plugins #75](https://github.com/Holaxis-ai/superbee-plugins/pull/75)

## What a later researcher should find

The [question](../research-questions/offset-choice.md) is whether one offset can meet the scaled average bound. There are two approaches to the [same target](../research-claims/offset-choice.md). The first uses a fixed offset. The second permits the choice to depend on the scores.

- [Always choose zero](../proof-attempts/offset-zero.md) fails on 951 of the 3,304 original periodic inputs. For periods two and three with zero phases, stride two gives scores 3 and 1 and a budget of 5. Doubling 3 exceeds 5.
- [Choose a witness by averaging](../proof-attempts/offset-average.md) passes all 3,304 controls. Both counts come from the [same enumeration](../research-sources/offset-enumeration.md). The [Lean argument](../research-sources/offset-lean.md) applies an existing Mathlib finite sum theorem. Given a total bound it proves the selection step for every nonempty finite set. The compiler's total bound remains a separate obligation.

A reviewer can follow the target's incoming `tests claim` links, inspect `observed result` and `drawn from`, and trace the repair via `revises attempt`. A possible premise has a `tries using` link. The reasoning dependency belongs on the claim. The attempt outcome and claim assessment have distinct meanings.

## Transfer check on 12 additional cases

Fix the goal of finding an allowed index i with k times score(i) at most C. These are deterministic controls of the same argument. They do not measure discovery speed or establish a new mathematical result.

1. Four new periodic schedules use (p, q, k, a, b) equal to (10,11,3,0,0), (11,13,5,2,3), (12,15,6,0,1) and (14,21,7,2,2). At length L = lcm(p,q,k), count the union of hits in phases a and b by residue modulo k, with cap L/p + L/q. The argument applies in all four. Always choosing zero fails on the third.
2. With unrestricted choice, try (scores, cap) equal to ([],0), ([0,5],4), ([4,5],4) and ([3,3,3],8). The hypotheses fail in all four cases. Only the second has a witness.
3. Now allow only offset zero on ([3,1],5), ([1,3],5), ([7,0,1],8) and ([2,2,2],6). Only the second and fourth have a witness. The averaging argument cannot grant permission to change the offset.

Lean checked the complete lists of permitted indices for these concrete score tables. Python computed the periodic counts. Reusing a minimum without checking scope gave seven valid answers, four invalid proposals and one abstention. Checking the proof's assumptions yielded four valid answers and eight abstentions. **Three abstentions still had solutions.** Preserve the missing condition and try a direct check before calling a target impossible.

## Research process

This pilot adds five qualified Kinds and four references through the optional proof-research cookbook at [15ee539](https://github.com/Holaxis-ai/superbee-plugins/tree/15ee539d5bee0eb3cb21b6ef0503ebdd3c8ead58). It leaves the historical notes untouched. Open a separate attempt only for an independently reusable method, failure or comparison. Keep ordinary search notes on the question. For a later effectiveness study, compare matched sessions using notes alone, structured attempts and optional hints. Count verified completions, repeated dead ends, cost and reviewer time on unseen questions. This pilot does not make that comparison.
