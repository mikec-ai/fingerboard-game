---
type: Project Plan
title: Problem-first search · stacked and folded products (raw report)
description: >-
  Raw Opus agent report: stated bottlenecks in stacked and folded products, with
  sources and evidence grades.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:04:50.638Z'
superbee_updated_by: anthropic/claude
---
# Problem-first search · stacked and folded products (raw agent report)

**14 December 2026 · anthropic/claude.** Unedited report of one Opus search agent. Sources are pointers to verify; the lead re-checked only the claims marked in the [summary page](../problem-search.md).

## Report: stacked and folded product manufacturing (problem-first search)

**Summary.** I found two findings that clearly meet the bar (garment fabric spreading and cutting, and press-brake bend sequencing). One more meets it only in part (sequential lamination in HDI printed circuit boards). Two are real bottlenecks, but no scheduling or layout problem is stated for them (stacking in battery cells, stack height in PCB drilling). Several sub-domains produced nothing that meets the bar. The one documented case where an operation acts on many layers at once and the number of operations is the stated cost is garment cutting. There the cost is the number of lays, and the lay height is capped. It is explicitly called NP-complete and is solved with heuristics.

### 1. Garment fabric spreading and cutting, and cut order planning (cost = number of lays)
- **Type:** P1, with a weak P2 aspect. Face-to-face spreading produces mirrored left/right parts on purpose, so they are not an unwanted by-product.
- **Evidence that the difficulty is real and unsolved:** MODERATE. It is real, has money attached, and is stated to be NP-complete. But commercial cut-planning tools exist, and the recent academic work is on large instances, not on a gap that is open in principle.
- **Source:** Shang et al., "A Heuristic Algorithm for the Fabric Spreading and Cutting Problem in Apparel Factories", https://arxiv.org/abs/1903.07557. I opened the full text.
  - The paper says: "FSCP is an NP-complete combinatorial problem for the solution space rises exponentially with the number of required garment styles and sizes, and fabric types and colors". It credits this to Jacobs-Blecha et al. 1998, IIE Transactions.
  - A related claim that cut order planning is "an NP-hard nonlinear optimization problem" appears in a 2025 arXiv paper (https://arxiv.org/pdf/2508.16611). I saw only a search snippet of it.
- **Cost measure:** the number of lays, which drives cutting-bed use. The paper says machine costs "rely on the lay number". Waste comes from over-cut components.
  - Hard constraints are a maximum fabric length on the cutting bed and a "maximum allowed fabric layer number". The objective is to minimise lays while cutting exactly the required components, with no extras.
  - The paper tests 500 cases. The paper says spreading and cutting costs are "a great proportion" of total manufacturing cost; I did not find a figure in dollars per lay.
- **Best approach:**
  - Classic model: a mixed-integer formulation (Jacobs-Blecha 1998).
  - Heuristics in use: tree search (Rose and Shier 2007), state-space search (Nascimento 2010), iterated greedy (Shang 2019), and GA/simulated annealing for the version combined with 2D marker layout (Bouziri and M'Hallah).
  - Recent work: a lexicographic MILP with Gurobi (2025) and deep reinforcement learning (2025).
  - Status: heuristic. The paper computes lower and upper bounds, but I did not read the gap results.
- **Constraints a clean model would ignore:**
  - The ply-height cap comes from the cutter. Vendor maximums I saw (search snippets only) run from about 25–90 mm for automatic reciprocating-knife cutters to 16–29 cm for manual straight knives. The real cap depends on the fabric and on compression.
  - The marker (2D nesting) length is coupled to how many sizes go into one lay.
  - Nap and one-way fabrics forbid face-to-face spreading. A practitioner page notes nap one-way face-to-face "is the most time-consuming method of spreading": https://onlineclothingstudy.com/2023/11/fabric-spreading-modes-in-cutting.html (I saw only a snippet).
  - The paper also restricts each lay to a single fabric type and colour.
- **Who cares:** the whole apparel industry, every production cycle. This is a mature operations-research topic with commercial CAD/CAM tools (Lectra, Gerber/Lectra; I am recalling these from memory and did not check them).

### 2. Press-brake bend sequencing (cost = set-ups, tool changes, part reorientation and handling)
- **Type:** P3-like. The cost depends on which bends can be reached and done together without a collision and without flipping the part. Orientation choice (flipping the part) is an explicit binary variable per bend.
- **Evidence that the difficulty is real and unsolved:** MODERATE. The combinatorial hardness is explicitly stated. However:
  - I found no NP-hardness proof.
  - Machine makers ship automatic sequencing.
  - The remaining pain is mostly computation time inside collision checking plus job-shop setup, not a missing theory.
- **Source:** Duflou, Kruth and Van Oudheusden, "Methods for the sequencing of sheet metal bending operations", International Journal of Production Research 1999, DOI 10.1080/002075499190239: https://quaoar.su/files/papers/sheet_metal/Duflou%20et%20al.%20-%201999%20-%20Methods%20for%20the%20sequencing%20of%20sheet%20metal%20bending%20operations.pdf. I opened the full text.
  - The paper calls it "a rather complex combinatorial problem". It gives the search space as n!·2^n (a permutation of the bends, times two orientations per bend), with n of 12 or more typical and about 20 "realistic".
- **Cost measure:** total set-up (tooling) time plus handling time between bends. It is modelled as a TSP in which the arc costs depend on the history of earlier bends.
  - Trade press (search snippets only, https://www.thefabricator.com/thefabricator/article/bending/how-to-reduce-press-brake-setup-times and related articles) gives the share of setup time as anywhere from 6% to 42% of bending time. Offline programming is reported to cut setup by about 36% (vendor figure).
- **Best approach:** hard precedence constraints derived from collision geometry, plus penalty rules of thumb (for example "outside bends first"), then branch-and-bound or A*-type search. The method is heuristic and near-optimal. Response times are targeted at seconds to minutes.
  - Commercial auto-sequencing is standard in vendor offline software (Amada, LVD, Trumpf; from memory, not verified).
- **Constraints a clean model would ignore:**
  - The 3D collision check is expensive per candidate.
  - Gauging/backgauge feasibility and accumulated angle tolerance.
  - Operator handling and weight.
  - Tool segmentation and station layout.
- **Who cares:** every sheet-metal job shop. Duflou notes that for small batches, planning "could easily become a more resource-consuming activity than the actual shop floor production".

### 3. Sequential lamination in HDI printed circuit boards (cost = number of lamination cycles, set by the via layer-span structure)
- **Type:** P3. Which layer pairs each via must connect decides how many press cycles are needed.
- **Evidence that the difficulty is real and unsolved:** WEAK as an unsolved problem, STRONG as a cost.
- **Source:** "Connect the Dots: Sequential Lamination in HDI PCB Manufacturing", I-Connect007 column (July 2025 per the search listing): https://iconnect007.com/article/146315/connect-the-dots-sequential-lamination-in-hdi-pcb-manufacturing/. I opened it. It says: "sequential lamination is one of the most expensive cost drivers in the PCB manufacturing process".
- **Cost measure and scale:**
  - Rule of thumb from that column: about one week of lead time per lamination.
  - A vendor blog (unverified, no sources given) claims +40–60% cost and 95–97% yield per cycle, and says a 2+N+2 board needs five lamination cycles and three drilling passes: https://dev.to/abc_8b09c7009ee0029b85665/hdi-pcb-manufacturer-pricing-sequential-lamination-vs-any-layer-what-each-cycle-costs-1nim
- **Best approach:** rules of thumb and early co-design with the fabricator. Prefer 1+N+1 or 2+N+2 over 3+N+3, and staggered over stacked microvias. No optimisation formulation is stated. The layer-span structure is mostly forced by routing density, so there may be little freedom to optimise.
- **Constraints:** registration error that builds up over cycles, resin reflow, thermal exposure of the earlier layers, and via-fill and planarisation steps.

### 4. Electrode stacking in lithium-ion pouch and prismatic cells
- **Type:** nominally P1, but the operations place one sheet each and there is no scheduling or layout content.
- **Evidence that the difficulty is real:** STRONG that it is a real throughput bottleneck. It is not a scheduling problem.
- **Sources:**
  - Müller et al., "Simulation Based Approach for High-Throughput Stacking Processes in Battery Production", Processes 9(11):1993, 2021: https://www.mdpi.com/2227-9717/9/11/1993. I opened it. It says: "established stacking systems represent a bottleneck for the high-throughput ESC production". It attributes this to pick-and-place moving sequentially, with downtime built in.
  - Beckhoff/TU Berlin case study (vendor material), https://www.beckhoff.com/en-en/company/applications-and-references/linear-transport-system-eliminates-slow-pick-and-place-process.html (summary only): per fold, from more than 1 s down to 0.7 s, with a 0.35 s target. A 50 Ah cell has up to 53 electrodes. Accuracy falls at higher speed from vibration and inertia. The separator's mechanics and moments of inertia are named as the long-run limit.
  - A patent snippet says single-sheet stacking is 2–6x slower than winding.
  - Basler (vendor): less than 1 s per sheet, and less than 200 µm edge deviation accepted: https://www.baslerweb.com/en/use-cases/stacking-battery-assembly/
- **Cost measure:** seconds per sheet or per fold.
- **Best approach:** a hardware race (Z-folding, lamination-stacking of pre-laminated bi-cells, paddle wheels).
- **Who cares:** a large amount of money is attached. But the limit is mechanics (inertia, separator tension, alignment), not the count of operations or their ordering.

### 5. PCB drilling stack height
- **Type:** P1. There is a hard limit on how many panels can be drilled per stroke.
- **Evidence that the difficulty is real and unsolved:** WEAK.
- **Sources (search snippets only):** https://atlaspcb.com/blog/pcb-drilling-aspect-ratio-limits and https://jlcpcb.com/blog/pcb-via-drilling-optimization. Typical stacks are 2–5 panels of 1.6 mm FR-4, and 1–2 for thick high-layer boards. The limit comes from drill deflection, position error and drill wear.
- **What is missing:** no optimisation problem is stated. The trade-off is just accuracy against machine time per board.

### Checked and not reportable
- **Composite ply stacking sequence (symmetric and balanced laminates).** I opened Ntourmas et al. (Nottingham/Airbus), "MILP formulations of the stacking sequence and blending optimisation", Composite Structures preprint 2021, https://lirias.kuleuven.be/retrieve/636033.
  - Symmetry and balance are design rules entered as linear constraints. Symmetry halves the variables; it does not create a cost in manufacturing operations.
  - The hard part is blending (ply-drop continuity across zones) and the mismatch between continuous lamination parameters and discrete stacking sequences. MILPs solve realistic cases to global optimality in about 10–30 s.
  - AFP or hand layup of a mirrored sequence is not described as a difficulty anywhere I looked. Not a match.
- **MLCC and laminated cores, bookbinding/imposition, filter pleating, origami-inspired fabrication.** I found no source stating an open scheduling or layout bottleneck. From memory:
  - Imposition and signature folding are fully solved by software (rule-based layouts).
  - MLCC cost is driven by layer count, thickness and yield, not by how operations are ordered.
  - Pleating is a continuous process.
  - In origami and pop-up MEMS, the number of folds is mentioned as a cost but is not a scheduling problem.
  - I did not spend searches on these, so treat this as "not found", not "proven absent".

### Answers to the brief's two questions
- **Operation count with real money attached:** garment lays (large but unquantified cost, NP-complete, heuristics plus commercial tools); press-brake setups and flips (6–42% of bending time, heuristic, commercial auto-sequencing); HDI lamination cycles (expensive, rules of thumb).
- **Mature solvers already exist for:** bend sequencing, cut order planning (commercially), composite stacking sequence (MILP), and imposition.

**Single finding I would bet on as most real and least solved:** garment fabric spreading and cutting / cut order planning. It is the only case where one physical stroke acts on a stack of plies under a hard height cap, the stated objective is the number of such strokes, and the literature calls it NP-complete and solves it with heuristics. It is still only moderately "unsolved", because commercial tools exist and the exactness requirement (no over-cut) and the coupling to 2D markers dominate the difficulty.

**Question I would ask a practitioner (a cut-room planner):** "On a typical order, how far is your planned number of lays above the trivial lower bound (total plies needed per marker divided by the maximum lay height), and what is one lay worth to you in table-time and labour? In other words, is there more than one or two lays per order left to win, or is all the remaining cost in marker efficiency and fabric waste?"

