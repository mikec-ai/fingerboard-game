---
type: Convention
title: Research Observation
governs: github.com/holaxis-ai/superbee-plugins/deep-research/Research Observation
path: research-observations/
description: 'A located account of what was actually examined, separate from an inference.'
fields:
  required:
    - title
    - observation
    - locator
    - inspection_mode
  optional:
    - observed_on
    - method_note
    - limitations
  types:
    observed_on: date
  values:
    inspection_mode:
      - source_text
      - source_image
      - supplied_transcript
      - extracted_text
      - search_snippet
      - dataset
      - execution_output
      - other
  descriptions:
    observation: >-
      What the inspected material says or shows, without silently converting an
      assertion into an event or decision.
    locator: >-
      Page, section, timestamp, row, output key or other precise location within
      the linked Source; distinguish printed and viewer numbering.
    inspection_mode: >-
      The representation actually inspected; a supplied transcript or snippet is
      not inspection of an underlying recording or document.
    method_note: >-
      How the observation was made; use a method/run companion when execution
      identity and reproducibility need separate records.
    limitations: >-
      Material omissions, extraction uncertainty or scope restrictions; unknown
      is not a negative observation.
links:
  drawn from: github.com/holaxis-ai/superbee-plugins/deep-research/Research Source
  supersedes observation: github.com/holaxis-ai/superbee-plugins/deep-research/Research Observation
link_descriptions:
  drawn from: >-
    The exact Source inspected. Write this link explicitly; schema validity
    alone does not prove its presence or relevance.
  supersedes observation: >-
    A corrected observation of the same bounded material; retain the earlier
    account and explain the correction.
sections:
  - Observation
  - Evidence and method
  - Limits
x_recipe:
  id: holaxis-deep-research
  version: 0.1.0-pre.4
  of: 4
  source_digest: 'sha256:d4a5134590acc890d02e145320e22f14e7446db1756f182c59e871f83c7821af'
  definition: 'sha256:a7dea0fc0d2a6fefeb2f1ad1b83161babbfcae2cf4337d211e77bea3f667659a'
  digest_rules: 1
superbee_updated_by: openai/codex
---
# Research Observation

Normally one observation has one `drawn from` Source link. Split observations when
different inputs or locators would otherwise be obscured. This is a workflow rule,
not an automatic cardinality constraint. A source statement can be faithfully
observed while its real-world content remains false or unverified.

For how these Kinds work together, see the [Deep Research workflow](../../references/holaxis-deep-research/deep-research-workflow.md).
