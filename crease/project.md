---
type: Project Plan
title: Crease · Research recipe v0.2
generated:
  by: openai/codex
  at: '2026-12-14T00:47:11.281Z'
superbee_updated_by: openai/codex
---
# Crease · Research recipe v0.2

Make the shortest valid folding program legible to a human. Long-term success means a reproducible improvement over the strongest comparable published approach on a meaningful problem. A faster demo alone does not qualify. Keep a [source map](literature.md) and an append-only [experiment record](experiments.md).

## Run this loop for each study

1. Specify the paper, target, legal motion, objective and what a verifier can actually certify. Write down at least one falsifiable hypothesis, a stopping condition and the cheapest counterexample test.
2. Search papers, citations in both directions, implementations and datasets. Check publication dates, corrections, licenses, benchmark hardware, unfolding rules and whether the output is a decision, witness or optimum. Record mismatches and unresolved searches. Reproduce the strongest matched baseline before claiming progress against prior art.
3. Freeze the scoring rule, code revisions, inputs and budget. Start with exhaustive small cases. For larger studies separate development families and unseen families, group reversals and M/V swaps, freeze seeds and hashes before tuning. Once seen, move a holdout into the regression suite.
4. Implement a simple baseline, challenger and independent checker. Require every claimed solution to replay. Cross-check optimality by exhaustive oracle or matching lower bound when possible. A timeout is unknown. Invalid answers are failures. Save and shrink disagreements before optimizing.
5. Report paired costs, solved fraction, lower-bound gaps, wall time and peak memory where relevant. Use equal resources, repeated runs and spread for timing. Include losses and ties. Re-run the winner from a clean checkout and remove each proposed improvement in turn.
6. Give each study one human moment. Show a surprising example beside the previous method, let the reader predict the outcome, step the difference and change the input. Show the evidence and the boundary of the claim. Promote to 3D only when it explains something the simpler diagram hides, such as layer order or interference.
7. Append the result, negative evidence, artifact, next bet and any rule change with its reason. Advance the version when the recipe changes. If the objective is exhausted or incomparable, change the question explicitly and start a separate table. Sync the board after the study.

## Changes and next gate

v0.1 aimed to find a valid sequence. v0.2 switches to shortest programs because every unit strip here admits end folds. Keep all 8,190 examples as visible regressions. Never use them as unseen evidence. The [first study](experiments.md) gates the next one. A future compiler can share a small trace of hinge, side and bend with the renderer while keeping the verifier separate from search.
