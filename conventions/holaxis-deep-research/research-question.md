---
type: Convention
title: Research Question
governs: github.com/holaxis-ai/superbee-plugins/deep-research/Research Question
path: research-questions/
description: A persistent uncertainty with bounded prior attempts and a useful next test.
fields:
  required:
    - title
    - superbee_progress_status
    - next_action
  optional:
    - outcome
    - revisit_when
  values:
    superbee_progress_status:
      - open
      - investigating
      - blocked
      - answered
      - inconclusive
      - parked
  terminal:
    superbee_progress_status:
      - answered
      - parked
  descriptions:
    superbee_progress_status: >-
      Workflow state, independent of linked claim truth. A completed download
      does not answer the question.
    next_action: >-
      The smallest useful investigation, its expected evidence and what result
      would change understanding; exploratory qualitative work need not use
      binary falsification.
    outcome: >-
      Bounded answer or limits, including contradictory and incomplete evidence.
      Not found in a search is not proof of absence.
    revisit_when: >-
      A concrete change of evidence, access, scope or method that would justify
      repeating a prior attempt.
links:
  investigates: github.com/holaxis-ai/superbee-plugins/deep-research/Research Claim
  consulted: github.com/holaxis-ai/superbee-plugins/deep-research/Research Source
  needs source: github.com/holaxis-ai/superbee-plugins/deep-research/Research Source
  found observation: github.com/holaxis-ai/superbee-plugins/deep-research/Research Observation
  answered by: github.com/holaxis-ai/superbee-plugins/deep-research/Research Claim
link_descriptions:
  investigates: >-
    A proposed explanation or claim this question tests; questions may also
    stand alone.
  consulted: >-
    Source actually consulted in the recorded bounded attempt; use needs source
    for identified inputs not yet inspected.
  needs source: >-
    An identified input still needed for the next test; this is not a consulted
    or inspected source.
  found observation: >-
    A useful located observation from an attempt; no new document is required
    for every negative search.
  answered by: >-
    The scoped answer to this question; requires reasoning, not just a
    successful tool response.
sections:
  - Question and alternatives
  - Attempts and coverage
  - Current interpretation
  - Next test
x_recipe:
  id: holaxis-deep-research
  version: 0.1.0-pre.4
  of: 4
  source_digest: 'sha256:d4a5134590acc890d02e145320e22f14e7446db1756f182c59e871f83c7821af'
  definition: 'sha256:8a50062f45a7feb3d56b40aa986d5a6730072af9b9e6812c2ab45b6ba854a062'
  digest_rules: 1
superbee_updated_by: openai/codex
---
# Research Question

Keep small attempts here: when, where, query/method, scope actually examined,
outcome, limits and repeat trigger. An optional Attempt companion becomes useful
when attempts need independent retrieval or reuse. Do not turn every task or
editorial choice into a Research Question.

For how these Kinds work together, see the [Deep Research workflow](../../references/holaxis-deep-research/deep-research-workflow.md).
