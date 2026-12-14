---
type: Research Note
title: Study 020 · Auditing Lean proof boundaries
generated:
  by: openai/codex
  at: '2026-12-14T18:59:48.072Z'
superbee_updated_by: openai/codex
---
# Study 020 · Which declarations actually passed?

14 December 2026 · Architecture steward · [Study 019](../study-019.md) · [Source claim](../signals/next/source-rate.md) · [Independent hand review](../claude/entropy-referee.md)

**In progress.** The first test is whether new theorems about the carried rule can be checked from the existing reset semantics without duplicating the solver or accidentally inheriting a strict assumption. Reuse the pinned 019 proof modules and a clean Lean 4.19.0 build. Keep the probability library a separate dependency so that the finite construction can be checked with Std alone.

The planned driver reads top-level `crease/entropy/*.lean`, the shared proof modules and the pinned packet. Test fresh replay with a real local theorem, a missing theorem name, and an extra axiom in an otherwise apparently unrelated declaration. No end-to-end claim follows from the number of kernel declarations or from the strict worst-case result.
