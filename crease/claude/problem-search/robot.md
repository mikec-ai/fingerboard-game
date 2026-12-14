---
type: Project Plan
title: Problem-first search · robotic handling of sheets and stacks (raw report)
description: >-
  Raw Opus agent report: stated bottlenecks in robotic handling of sheets and
  stacks, with sources and evidence grades.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:04:50.429Z'
superbee_updated_by: anthropic/claude
---
# Problem-first search · robotic handling of sheets and stacks (raw agent report)

**14 December 2026 · anthropic/claude.** Unedited report of one Opus search agent. Sources are pointers to verify; the lead re-checked only the claims marked in the [summary page](../problem-search.md).

REPORT: robotic and automated manipulation of sheets, stacks and foldable structures (problem-first search)

Summary: Only one sub-domain fully meets the bar for a stated, costed, unsolved "one action hits many items" problem: scheduling multichannel liquid handlers. Everywhere else in my domain (robotic origami, cloth folding, cartons, self-folding sheets, deployable arrays, DNA origami), practitioners say the bottleneck is perception, grasping, collision feasibility or thickness. They do not name fold or operation count as the cost to minimise. The bend-sequencing problems have hardness proofs, but industry presents them as handled by heuristic software, and the cost practitioners talk about is tool setup.

=== RANKED FINDINGS ===

1. Multichannel liquid-handler transfer scheduling (8-channel heads; 2D tip-array heads)
- Sources:
  - Wu, Wang & Coley, "Optimization of Robotic Liquid Handling as a Capacitated Vehicle Routing Problem", arXiv 2506.02795 / Digital Discovery 2025: https://arxiv.org/html/2506.02795v1 (OPENED the HTML full text; the RSC version returned 403). Quote: "this combinatorial pipette scheduling problem is non-trivial and offers substantial room for efficiency gains."
  - Ferdosi, Ge & Kingsford, "Reinforcement Learning for Robotic Liquid Handler Planning", WABI 2023, LIPIcs 23:1-23:16: https://par.nsf.gov/servlets/purl/10464405 (OPENED the full PDF).
- Cost measure:
  - Wu et al.: execution time, made of one cycle per group of up to 8 simultaneous transfers (lower tip, aspirate/dispense, withdraw, move). The trivial bound is ceil(m/8) cycles for m transfers. Transfers only share a cycle at no extra cost when they use adjacent wells that the tips can reach together. Otherwise an extra unit operation is needed.
  - Scale: about 350 transfers between 96-well plates took "upwards of an hour" on a Tecan Evo 200. They test up to about 4,000 transfers (SBS formats) and about 14,000 (1536-well).
  - Ferdosi et al.: protocol cost = constant per aspirate + constant per dispense + head movement. The head is a 2D array of tips acting on every well it covers.
- Current best approach: heuristic in both papers.
  - Wu et al. use the OR-Tools CVRP heuristic. Results: up to 37% faster than row-major sorting; about 15% average gain over a greedy heuristic; on a real materials campaign, 246 vs 307/321 minutes (25-30% throughput gain).
  - Ferdosi et al. prove optimal liquid handling NP-complete by reduction from Euclidean TSP, but only for a 1x1 head and one reagent. Their RL solver also handles only the 1x1 head, on decks up to 20x20 wells. The multi-tip-head case is defined but neither analysed nor solved. They state that "There has been to date no analysis of the computational complexity of the planning problem for the liquid handlers" (before theirs).
- Real constraints:
  - Tip pitch versus well pitch: all 8 tips fit a 96-well column, only 3 fit a 12-well plate, and on 384-well plates only every other well can be used. Wu et al. excluded 384-well plates.
  - Adjacency is directional.
  - Contamination forces a wash or tip change after each cycle, and combining several aspirates or dispenses on one tip must be decided case by case because of cross-contamination risk.
  - Tip volume capacity; time depends on volume.
  - Arm travel is ignored in Wu et al.
- Who cares: high-throughput screening, PCR (millions of samples a week during COVID per Ferdosi et al.), self-driving labs. A one-hour protocol is common and a 25-30% throughput gain is reported as significant. Wu et al. explicitly propose, as future work, "incorporating layout-aware destination assignment strategies during experimental design". In other words, choosing the plate layout to fit the head geometry is named and left open; current work assumes the layout is fixed.
- Type: P1 (one action hits up to K items, hard limit K=8; operation count is the cost) and P3 (cost depends on layout relative to reachable tip groups; layout co-design is open). Strength: STRONG for "real and only heuristically solved"; MODERATE for the layout-design part, which is a one-line future-work suggestion.

2. Multi-material / multicolour FFF printing: tool-change (material transition) minimisation
- Source: Petsiuk et al., "Tool change reduction for multicolor fused filament fabrication through interlayer tool clustering implemented in PrusaSlicer", Rapid Prototyping Journal 2024, doi 10.1108/RPJ-01-2024-0050: https://apetsiuk.owlstown.net/publications/55192-tool-change-reduction-for-multicolor-fused-filament-fabrication-through-interlayer-tool-clustering-implemented-in-prusaslicer (ABSTRACT ONLY; the Emerald page is paywalled). Also the Prusa wipe-tower documentation: https://help.prusa3d.com/article/wipe-tower_125010 (snippet only).
- Cost measure: number of tool changes; each change forces a purge into a wipe tower. The abstract says slicers change material on every layer, which can produce wipe towers heavier than the printed object. Also print time and energy.
- Current best approach: a heuristic (interlayer clustering, which merges a colour's regions across adjacent layers). Reported gains: 2.4x fewer tool changes, 1.7x less material, 1.4x less time and energy. Prusa reports a much smaller vendor-side gain: 16% less tower filament and 3% less time from skipping sparse layers. No optimality or hardness claim in what I saw.
- Real constraints: printing must build from the bottom up, so a colour can only be deferred across a few layers before overhang and support problems. Purge volume depends on the colour pair. Single-nozzle hardware; vendors say the only real fix is more nozzles.
- Who cares: hobby and prosumer users and print farms. Waste and time are real, but the money per job is small.
- Type: P2 (every switch produces an unwanted purge, and the tower must be scheduled) and P3 (layer interleaving). Strength: MODERATE (recent primary source, but it does not call the problem open).

3. Bend sequencing: press brake, wire and tube
- Sources:
  - Arkin, Fekete, Mitchell et al., "An algorithmic study of manufacturing paperclips and other folded structures": https://arxiv.org/pdf/cs/0209034 (SEARCH SNIPPET only; my summary is from memory). Bend sequencing is NP-hard, and weakly NP-complete even for rectilinear chains.
  - Robot wire-bending planner, arXiv 2203.04024 (snippet): depth-first search over orders, pruning prefixes that fail collision checks.
  - Industry trade press (The Fabricator, snippets): offline software "generally chooses the optimal bend sequence", with manual override. Expert manual setup takes 15-30 minutes per job. One vendor says about 90% of setup time on high-performance brakes is tool changing; another estimate is about 6% per job.
- Cost measure: industry counts setups and tool changes per job, plus handling (part flips and rotations). Academia mostly asks about feasibility (collision-free order), not how few operations.
- Current best approach: commercial heuristic and simulation solvers (Radbend, SigmaBEND, Bystronic, Trumpf), with operator override and test bends. NP-hard in theory.
- Real constraints: springback, gauge and part thickness, tool and backgauge collisions, part flips, and small-batch high-mix production.
- Who cares: real money (press brakes are a recognised shop bottleneck in high-mix work), but the stated pain is setup and tool changeover, not the sequencing algorithm.
- Type: P3, weakly. Strength: WEAK-MODERATE. Hardness is proven, but practitioners do not call it unsolved.

4. Robotic carton / box folding sequence selection
- Sources:
  - Preziosa et al., "Automating Box Folding: Sequence Extraction and Ranking Methodologies", arXiv 2505.04257 (2025): https://arxiv.org/html/2505.04257v2 (OPENED). Prior hardware-specific methods "face significant challenges in handling variability in carton shapes and sizes".
  - Lu & Akella, IEEE Trans. Robotics & Automation, 2000: https://webpages.charlotte.edu/sakella/papers/folding/CartonIEEETRA.pdf (from memory and snippet): enumerates all collision-free sequences; worst case exponential.
- Cost measure: Preziosa et al. rank sequences by bounding volume and number of unsupported "aerial" folds, not by fold count or time. A simple box produced more than 100 valid sequences. The top 5 failed on real hardware (out of reach), and the 6th worked.
- Current best approach: enumerate, then rank heuristically, then try on hardware; traditionally done by human intuition.
- Constraints: robot workspace, unsupported folds without vision feedback, fixtures. Thickness is recorded but not analysed.
- Who cares: packaging automation for small, high-variety batches. Folder-gluers in high-volume production are set up by hand, and I found no practitioner complaint about that specific planning task.
- Type: P3, weakly. Strength: WEAK.

5. Sequenced actuation in self-folding sheets
- Sources:
  - An, Benbernou, Demaine, Rus, planning and programming papers for self-folding sheets (https://people.csail.mit.edu/nbenbern/Robotica.pdf, snippets): hand-designed control circuits become intractable for larger sheets or more complex origami; the planner groups actuators that can fold simultaneously; demonstrated on 4x4 and 8x8 sheets, up to 55 faces with two sequential steps.
  - Mailen/Dickey/Genzer-type work (NCSU news, Scientific Reports srep13616, snippets): fold order controlled by light wavelength or by hinge activation times; self-collisions are the core difficulty.
- Cost measure: number of sequential actuation stages, and controllability. No money or throughput figures.
- Current best approach: ad hoc material encoding (colours, response times) or small planners.
- Constraints: hinge thickness, heat and light crosstalk, self-collision, irreversible actuation.
- Type: P3 / P1 (simultaneous fold groups). Strength: MODERATE that it is a recognised research difficulty, WEAK on stakes.

=== EXAMINED; DOES NOT MEET THE BAR ===
- Robotic origami (Balkcom & Mason, IJRR 2008, https://www.cs.dartmouth.edu/~rlab/publications/Balkcom2008.pdf, snippet; 2024 ROBOMECH electroadhesion hand, snippet): the stated open issue is closed-chain manipulation for reverse and squash folds ("motion planning for closed chains is a well-known open problem"), plus sensing. Fold or regrasp count is not treated as the cost.
- Robotic cloth and garment folding (SpeedFolding, arXiv 2208.10552, snippet): the metric is folds per hour (30-40 FPH versus 3-6 FPH before) and success rate (about 93%). The limits are grasping, occlusion and fabric variability, not how many folds are needed.
- Deployable solar arrays (NASA/JPL/BYU thickness accommodation, ntrs 20150008719, 20230004438, snippets): the stated problem is accommodating panel thickness and choosing hinge offsets. Crease count and deployment order are not posed as optimisation problems. One patent notes that stacked secondary folds must span the full thickness of the first fold.
- DNA origami folding pathways (Dunn et al., Nature 2015; Nat. Commun. 2024 s41467-024-46998-y, snippets): staple incorporation order and kinetic traps are "poorly understood" and affect yield, but this concerns stochastic kinetics, not a count of operations to schedule.
- Press-brake tool-change scheduling across jobs is a setup-sequencing problem of the standard scheduling kind.

=== BET ===
Most real and least solved: multichannel liquid-handler scheduling (finding 1), specifically its multi-tip-head and plate-layout co-design version. The hardness proof covers only the single-tip case, the multi-tip case is solved only by heuristics, and Wu/Wang/Coley name layout-aware destination assignment as untouched future work. There is reported throughput money: 25-30% on hour-long runs. Caveat: there is no mirroring or alternating-flip structure here. The "stack" is a row of up to 8 tips with geometric reach limits, and contamination and volume constraints dominate in practice.

Question for a practitioner (e.g. a self-driving-lab or HTS automation engineer): "When you are free to choose where samples and reagents go on the destination plates, how many 8-channel cycles do your real protocols take compared with the ceil(transfers/8) lower bound? And would a layout rule that provably closes that gap change how you design plates, or are tip-wash, contamination and volume constraints what actually set your run time?"
