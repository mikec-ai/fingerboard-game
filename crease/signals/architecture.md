---
type: Research Note
title: 'Audit · Two searches and 1,108 independent replays'
generated:
  by: openai/codex
  at: '2026-12-14T14:57:23.159Z'
superbee_updated_by: openai/codex
---
# Signal experiments · Verifying the page itself

[Parallel track](../signals.md) · [Architecture](../architecture.md) · [Earlier verification boundary](../016/architecture.md)

Run `node crease/signals/audit.mjs` from the repository root. I used Node 26.12.1 and Python 3.12.12. This audit needs only the two runtimes, their standard libraries and the checked-out sources. It reads the trusted inline script in the offline HTML, supplies five minimal document fields for the initial draw and calls its real forward solver. A fresh Python process supplies the test corpus, autocorrelations and backward prices in memory. Nothing is fetched or cached on disk. The document stub exercises initialization. Browser layout and interaction require a separate test.

## What passed

The 554 targets comprise all 512 nine-mark strings, 24 distinct normalized eight-mark Golay members, 16 ten-mark members and the two twelve-mark examples. All autocorrelation vectors agreed. For each target the search costs agreed both with contact allowed and with contact forbidden. The two existing independent replays took only phases of world-space hinge, side and sense. Both verified all 1,108 plans and disagreed with the target for every final-sense mutation. The vertex replay also matched the page's touched sites and sign masks on all 6,363 paid turns, including intermediate writes.

Of the 554 carried plans, 156 actually touched a previous tip. Rechecking those in strict mode rejected all 156. In 72 plans the column checker reported at least one buried crossing. The general carried comparison therefore uses whole-side motion without a separate visibility requirement. Counts describe the plans selected by this solver. A different optimum can have different contact behavior.

The twelve-mark split survives a narrower test. For VVMMVVMVMMMM the six-turn carried optimum has one tip contact at phase 1, turn 3, hinge 10. It passes the ordered checker with exposure required on the swing face. For VVMVVMVVVMMM use the seven-turn strict plan, which passes that same check. The unrestricted carried optima supply lower bounds under the additional restriction, so those two costs still hold. This observation concerns these two words only.

## Architecture decision

The forward solver stores translated panel centers, orientations and correctness bits. The backward solver enumerates vertex geometries and tracks target positions still requiring a final write. Preserve those separate models and the independently written guard and contact tests. Sharing geometry could turn a single bad rule into agreement across both searches. A final correct sign map alone could conceal a bad intermediate write. Keep both the turn-level and endpoint checks.

I rejected a second copy of the page solver and a saved price table because either could pass after the page changes. No new planner interface or external package is needed. Another planner using the same rules can emit the existing phase arrays. A visibility-aware optimum needs a state that distinguishes layer order, or a proof that it can be omitted. The current audit guards the 32-bit packed search key at all four tested lengths. Recheck that bound and memory costs before adding a longer preset. These are finite checks, with no inference of physical feasibility or all-length optimality.
