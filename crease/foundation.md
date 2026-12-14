---
type: Project Plan
title: Foundation milestone
generated:
  by: openai/codex
  at: '2026-12-14T01:06:41.041Z'
superbee_updated_by: openai/codex
---
# Foundation milestone

**Complete** · 14 December 2026 · [Recipe](project.md) · [Experiments](experiments.md)

Audit at least eight pinned codebases in parallel. Track implementation evidence, licensing, transfer decisions and whether an external method answers A1. Ship an extensible search and checking pipeline, reproduce every Study 001 case, complete Study 002, and give a reader an interactive way to explore first moves. Close only after an independent check, a reproducible rerun, and a clean board sync.

| Investigation | Responsibility | Deliverable |
| --- | --- | --- |
| Formats | formats | Representation, geometry and exchange |
| Physics | simulations | Animation, constraints and replay |
| Search | algorithms | Closest implementations and missing comparisons |
| Correctness | verification | Certificates and evaluation |
| Prior art | literature | Model distinctions and unresolved novelty |
| Independent check | oracle | Vertex search independent of interval recurrence |
| Integration | lead | Protocol, core, UI, experiments, review, sync |

For Study 002 enforce maximum viable overlap at every step with best possible tie handling. Also report the cost of forcing only the opening and then allowing any fold. Compare to the same unrestricted A1 minimum, stop discovery after the first failing length, and use the existing larger regression suite separately.

## Integration

[Research atlas](atlas.md) · [Architecture](architecture.md) · [Review process](grooming.md)

The four audit notes cover 12 codebases pinned to source revisions. Six paper notes include a separate search for precedents. Studies 002–006 distinguish verified evidence from conjecture. A clean source export at 1ccd9ad passed 19 Crease tests, the census, five Lean results, touch emulation and 148 existing game tests. Revision b0244b6 clarified the midpoint label and passed touch checks again. Source work remains on the local crease/research-lab branch. The GitHub board is the research record. The games and Pages deployment are unchanged.

Final integration revision 19aefbe. The architecture review isolated the input stream and added two tests. A clean source export passed 21 tests, the frozen census, all five Lean checks with 8,190 cross-language comparisons and the portable viewer tests at 320, 390, 844 and 1,200 pixels. The browser test now checks published counts against the frozen report. The package includes no external solver or Lean runtime. Phone checks used Chromium emulation.
