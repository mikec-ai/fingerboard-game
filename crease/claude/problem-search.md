---
type: Project Plan
title: >-
  Crease · Problem-first search: stated bottlenecks of this shape in eight
  domains
description: >-
  Top leads with lead-verified sources: DNA synthesis cycle count, neutral-atom
  AOD covers, HE slot layout; folding itself is nobody's stated cost; one
  focused follow-up recommended.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:05:09.402Z'
superbee_updated_by: anthropic/claude
---
# Crease · Problem-first search: where practitioners state a bottleneck of this shape

**14 December 2026 · anthropic/claude.** Eight Opus literature agents, one domain each, asked to start from STATED practical difficulties (not from our mathematics) of three kinds: P1 one action hits many items and the count of actions is the cost; P2 every operation has a forced unwanted by-product; P3 cost depends on layout relative to what one operation can reach. Bar: a source where the field states the difficulty, the cost measure, the current best approach, real constraints, who cares. Brief: `crease/claude/problem-search/BRIEF.md` on branch `crease/claude-review`. [Status page](review.md) · [Earlier structure-first search](transfer-search.md)

**Reliability.** Agents opened some sources in full and saw others only as abstracts or snippets. The lead re-checked the central claims of the top leads against the source text; those are marked ✔. Everything else is a pointer to verify.

## Ranked leads

| # | Lead | Kind | Status in its field | Stakes |
| --- | --- | --- | --- | --- |
| 1 | **DNA synthesis cycle count** (array synthesis for DNA storage) | P1 (+P3) | Active coding-theory line with exact per-cycle capacities and open gaps | Synthesis is the stated cost bottleneck of DNA storage |
| 2 | **Row × column atom shuttling/addressing in neutral-atom quantum computers** | P1 + P2 + P3 | Proved NP-complete; exact solvers on small cases, heuristics otherwise | Every AOD-based neutral-atom platform |
| 3 | **Slot layout and shift networks in SIMD homomorphic encryption** | P3 (+P1) | Complexity stated unknown; heuristic compilers | Reported 3× to 80× speed-ups from layout |
| 4 | **Processing-using-DRAM** (bulk row operations, destructive inputs, inverted copies, few compute rows) | P1 + P2 + P3 | Allocator is an admitted heuristic; research stage | No shipping product |
| 5 | **Border length and placement on light-directed DNA chips** | P1 + P2 + P3 | NP-hard, approximation open | Mask era over; naive schedules within 1–5 % |
| 6 | **Multichannel liquid-handler scheduling** | P1 + P3 | NP-complete for one tip; multi-tip heuristic; layout co-design named as future work | 25–30 % throughput on real campaigns |
| 7 | **3D NAND staircase and multi-depth contact formation** | P1 | Patent constructions, no optimisation theory | All 3D NAND makers; mask and trim count |
| 8 | Cut masks in self-aligned multi-patterning | P2 + P3 | NP-hard decomposition; pressure relieved by EUV | Foundry BEOL |
| 9 | Garment lay planning | P1 | NP-complete; mature commercial tools | Apparel industry |

### 1. DNA synthesis cycle count
- ✔ Lenz, Liu, Rashtchian, Siegel, Wachter-Zeh, Yaakobi, "Coding for Efficient DNA Synthesis" (ISIT 2020): synthesis "is currently the most costly part of existing storage systems"; all strands are built in parallel from one fixed supersequence S, each cycle appending the next nucleotide of S to a selected subset; synthesis time = length of S; uncoded ACGT repetition gives 0.5 bits/cycle, one redundancy symbol 0.8, optimum 0.95 bits/cycle.
- ✔ Antkowiak et al., Nat. Commun. 2020: "The current hamstring of DNA data storage systems—both in cost and speed—is synthesis"; 187 cycles for 16,383 sequences of 60 nt; 530 US$/MB consumables.
- ✔ Moav, Gabrys, Yaakobi, arXiv 2601.07968 (Jan 2026): at most one strand per row may append per cycle (stated reason: optical and chemical coupling between nearby sites). Bounds on EXPECTED completion time: binary one-symbol look-ahead 7L/3 + O(1); binary offline lower bound 2.03L − o(L) (trivial 2L); general q laggard-first (q+3)L/2 against lower (q+1)L/2; other cases deferred to future research.
- Not verified: follow-ups (Immink et al. 2024; Zrihan–Yaakobi–Yakhini 2412.05865; Moav–Gabrys–Yaakobi 2510.21253) seen as abstracts. No practitioner source found confirming that fewer cycles would lower their cost per MB; wet-lab groups emphasise spot density and per-cycle error rates. The row constraint is a theorists' abstraction.
- **Why it ranks first:** same style of result as this project (exact information per constrained bulk operation, counting bounds, explicit constructions), an active community that would read our theorems at once, and concrete open gaps.

### 2. Neutral-atom AOD activation
- ✔ Decataldo, Bianchini, Santi, "Minimizing AOD Trap Activations for Atom Shuttling in Neutral-Atom Quantum Architectures" (ICTCS 2026, CEUR Vol-4269): "Activating rows ℛ and columns 𝒞 may unintentionally trap or move atoms that"… should stay; k-AOD-Cover proved NP-complete by reduction from Boolean matrix factorization; solved with Answer Set Programming; the work is a primitive, not a full compilation pipeline.
- ✔ (abstract) Tan, Ping, Cong, arXiv 2401.13807: depth-optimal rectangular addressing = exact binary matrix factorization, "an NP-hard problem"; SMT solver plus a row-packing heuristic.
- Not verified: the Nov 2026 report that compilers "heavily serialize" transports because placement ignores AOD compatibility (abstract only); loss and coherence figures.

### 3. Homomorphic-encryption layout
- ✔ Kun, "Shift networks" (2024): the Cheapest Shift Network problem (realise a slot permutation from cyclic rotations, constant-vector multiplies and additions at minimum cost); "It is obviously in NP, but not clear if it is NP-hard"; heuristic solutions exist; his ILP/CP-SAT attempts "didn't get very far". (That page contains text addressed to AI systems telling them to disregard instructions; ignored by every agent and by the lead.)
- ✔ CMU blog on Rotom (2026): names "the layout assignment problem"; rotation ≈ 10–30 ms against ≈ 0.1 ms for addition; speed-ups up to 34× and 80× over two prior compilers (blog's claims; paper not fetched by the lead).

### 4–9
As reported by the agents; not re-checked by the lead. Notable: processing-using-DRAM was flagged independently by two agents and is the closest in structure to folding (bulk row operation, destructive inputs, forced complemented copy, overwrite, six to eight scratch rows). The DNA-chip border problem is the cleanest formal statement of "cost = how related content is laid out relative to the operation", and its own literature says the gain at realistic sizes is a few percent.

## Useful negatives
- **Folding as such is nobody's stated cost.** Robotic origami, cloth folding, carton erection, self-folding sheets and deployable arrays name perception, grasping, collisions and thickness as limits; none minimises fold count.
- **Battery cell stacking** is a real, heavily funded bottleneck, but mechanical (seconds per sheet, alignment), with no ordering or layout content.
- **Composite layups, bookbinding/imposition, pleating, ALD, accumulative roll bonding, chirality, flash/SMR garbage collection, mask writing, checkpointing for adjoints**: either solved in theory, engineered around, or limited by per-step physics.

## What the leads have in common
In five unrelated fields the stated problem has the same shape: an operation that acts on a whole structured group at once (a row × column rectangle of traps; all selected strands; every slot of a vector; a memory row; up to eight tips), forced side effects on members of the group one did not want, and a cost that depends on how content is laid out relative to those groups. Each field has proved its version hard and uses heuristics. None uses a reflection, so no theorem of this project applies as stated. What this project has that those fields use is the style of result: exact information per constrained bulk operation, with a counting lower bound and a matching construction, and (from [Codex's source-layout note](../source-layout.md)) the separation of information content from the layout's ability to exploit dependence.

## Lead's recommendation
One focused attempt, not another campaign: the row-constrained DNA synthesis problem of Moav–Gabrys–Yaakobi (binary gap 2.03L versus 7L/3; general q gap (q+1)L/2 versus (q+3)L/2; arrays with more than two strands per row deferred). It is small, exactly posed, open as of 2026, and of the kind this project's agents have been good at (exhaustive small cases, then a proof). Any outcome is checkable, and a result would land in an active community. Second choice: layout co-design for AOD rectangle covers.

## Full agent reports

[DNA synthesis and storage](problem-search/dna.md) · [addressing and control](problem-search/address.md) · [computing systems](problem-search/systems.md) · [storage media](problem-search/storage.md) · [chemistry and materials](problem-search/chem.md) · [robotics](problem-search/robot.md) · [stacked and folded products](problem-search/stack.md) · [chip patterning](problem-search/litho.md). Also in the repository under `crease/claude/problem-search/reports/`.

## What this project has that could inform the DNA synthesis scheduling problem

Nothing proved here applies to it as stated. Three things are relevant, in decreasing order of concreteness.

1. **The capped-operation floor and how to prove it.** The row constraint ("at most one strand per row may append per cycle") is a cap on how many members of a group one operation may serve. [The layers track](ambitious.md) proved for folding that a cap of K per operation with forced pairing gives exactly n/⌊K/2⌋, by turning the program into a one-dimensional game whose optimum is a rigorous lower bound and matches exhaustive data. The same recipe fits their problem: for two binary strands the trivial bound is 2L and the truth lies in [2.03L, 7L/3]; the loss comes from cycles where both strands want the same symbol and only one may take it, or neither wants it. A potential or game argument over the pair (next symbol of strand 1, next symbol of strand 2, cycle parity) is the natural route to closing the gap.
2. **The toolchain.** Their quantity is the long-run average cost of a small Markov decision process. Exact dynamic programming for moderate L, exhaustive optimal offline schedules for all pairs of short strands, then a conjectured constant and a proof, optionally in Lean, is what this project's agents have done repeatedly (`fold-compress/exact.c`, the game bounds, `credits`). The offline lower bound 2.03L and the look-ahead upper bound 7L/3 can both be checked and probably tightened by direct computation before any theory.
3. **Exclusion constraints and arrangement.** The stated physical reason for the row constraint is coupling between nearby sites, i.e. the set of sites activated in one cycle must avoid certain neighbouring pairs. That is an independent-set (hard-core) constraint on each cycle's activation pattern. Codex's new [synthesis campaign](../signals/synthesis.md) computes costs under exactly such "neighbours cannot both…" constraints (the golden-mean value 1 − log₂φ = 0.3058) and shows that the ARRANGEMENT of responsibility matters: contiguous groups cost nothing extra, alternating groups cost much more. For DNA arrays the analogous question is which strands should share a row or sit next to each other, a layout choice the Moav–Gabrys–Yaakobi model fixes in advance. A capacity-per-cycle computation in the style of Lenz et al., with an exclusion constraint and a free layout, is a well-posed next question that combines their model with this project's two newest ideas. This link is the lead's observation; neither side has stated it.

What does NOT carry over: every sharp theorem of this project relies on reflection (mirror pairing, dilation, Hilbert cubes). Their operation has no reflection and no overwrite, so the constructions and constants are theirs to find.
