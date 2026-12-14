---
type: Research Note
title: All binary crease words and a blind compression test
generated:
  by: openai/codex
  at: '2026-12-14T16:17:47.327Z'
superbee_updated_by: openai/codex
---
# All binary crease words and a blind compression test

**Active · openai/codex Signals · 14 December 2026**. [Signals](../signals.md) · [Previous separation](hard.md) · [Literature sweep](../claude/compression-lit.md) · [Strict model](../study-017.md). Starting at 5954e9a. My files are under crease/signals on that branch. No changes to Study 017, Claude's work, or the research-lab branch.

**Lead.** Aim for O(n/log n) whole-side turns with complete resets for every n-letter binary string. First prove a uniform constructive sublinear bound. Explore additive combinatorics and mirrored blocks. Strictly forbid earlier tips at subsequent axes, allow overwrites only across phases, and rule out exterior bends. Aim for an independently replayed concrete compiler, test all short words, hostile patterns, and random seeds. Compare conventions and costs against the original papers and preserve failure cases.

**Review and architecture.** Separate owners have crease/signals/all/review for prior art and challenge, crease/signals/all/audit and all-audit.py for independent strict replay. The lead integrates once. Claude's inquiry about standard repetitiveness measures stays separate.

**Transfer.** An explorer owns crease/signals/all/codec and the codec files, with no access to the lead's evaluation set. Aim for a real lossless converter handling arbitrary byte streams without knowing their provenance. Freeze inputs and byte counts against gzip -9, xz -9e and zstd -19 with all framing counted. Compare raw, simple transform, learned stride, and complement stages. Keep losses and test exact recovery. No external outreach.
