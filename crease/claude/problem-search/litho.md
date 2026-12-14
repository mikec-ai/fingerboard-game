---
type: Project Plan
title: Problem-first search · chip patterning (raw report)
description: >-
  Raw Opus agent report: stated bottlenecks in chip patterning, with sources and
  evidence grades.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:04:50.847Z'
superbee_updated_by: anthropic/claude
---
# Problem-first search · chip patterning (raw agent report)

**14 December 2026 · anthropic/claude.** Unedited report of one Opus search agent. Sources are pointers to verify; the lead re-checked only the claims marked in the [summary page](../problem-search.md).

## Report: semiconductor patterning and mask-step economics (problem-first search)

**Method.** I used web search and opened sources where I could. Several PDFs could not be fetched: some were blocked and some were scanned images. For each source I say whether I opened it, saw only a search snippet, or am recalling it. I wrote no files to any repository.

---

### Finding 1: Forming 3D NAND staircases and their multi-depth contacts. The cost is litho, etch and trim cycles, and each operation can handle only a limited number of layers.

**P1** (one operation acts on many layers; the number of operations is the cost; each operation has a hard capacity). **Strength: MODERATE.** Recent patents state it clearly as a throughput and cost problem. The fixes are clever engineered schemes, not a recognised optimisation theory.

1. **Sources.**
   - **Hong Xiao, *3D IC Devices, Technologies, and Manufacturing* (SPIE Press).** I opened the sample chapter and extracted its text: https://electronicimaging.spiedigitallibrary.org/samples/PM265.pdf. It says that "10 different contact-hole depths can usually be etched in one etch process". As a result, a 32-pair stack (about 40 contact depths) needs 4 masks and 4 etches.
   - **EE Times Japan (Fukuda).** Snippet only: https://eetimes.itmedia.co.jp/ee/spv/1810/26/news023_2.html. Without resist trim, a 32-pair staircase needs 32 litho+etch cycles; trim is what shortens this.
   - **YMTC, US10529732B2.** I opened it on Google Patents, partially, through a summariser: https://patents.google.com/patent/US10529732B2/en. The background says the existing multi-cycle trim-and-etch processes for dual-deck staircases have low throughput and high cost. Splitting the stack into x platforms lets one shared set of trim-etch cycles serve all of them, which cuts cycles and photomasks.
   - **YMTC, US11069705B2.** Opened (partial): https://patents.google.com/patent/US11069705B2/en. It uses staircase-division masks. With parameters X1, X2, X3 it gets 2·X1·(2·X2−1)·X3 steps spread over 2·X1·X2·X3 levels; the example gives 120 steps over 72 levels. Stated aim: fewer masks, thinner mask layers, fewer trims, higher wafers per hour.
   - **Coventor (a Lam company), Yu De Chen, SemiEngineering, Aug 2019.** Opened (summarised): https://semiengineering.com/advanced-patterning-techniques-for-3d-nand-devices. One scheme uses 3 stair masks, 3 litho steps, 7 etches and 6 trims to form more than 16 staircases. Each etch removes 4 ON pairs, and each trim consumes about 740 nm of resist. A split mask divides the stack across the Y direction to save X-direction area and masks.
   - **AVS 2014, PS-MoA8.** Snippet only: https://www2.avs.org/symposium2014/Papers/Paper_PS-MoA8.html. Early staircase processes had low throughput because of the many resist-trim steps.
   - **Micron, US8609536.** Opened: https://patents.google.com/patent/US8609536. The starting resist width must exceed the per-step trim multiplied by the number of steps.
2. **Cost measure.**
   - Number of litho masks, etch steps and trim steps for N word-line layers. N is now 200 to 300+ per device, usually built as 2 or 3 decks.
   - For contacts: number of contact masks, at about 10 depths per etch.
   - Area of the staircase region (die cost).
3. **Current best approach.**
   - Trim-etch: one mask yields several steps, limited by the resist budget.
   - Division or split masks, and "chop" masks that shift whole blocks of stairs down by a fixed number of layers. These are combined so that a few masks produce many distinct levels.
   - All of these are engineered constructions in patents. I found no paper that treats choosing the sequence as a formal optimisation problem, and no optimality or hardness claim.
   - I could not find a source stating a binary 1/2/4/8-layer chop (log2 N masks) scheme. I believe such schemes exist, but that is recalled and unverified.
4. **Real constraints.**
   - Resist thickness consumed per trim (about 740 nm in the Coventor example), which caps steps per mask.
   - Trim CD error accumulates step by step.
   - Etch selectivity, and the depth range one contact etch can tolerate (about 10 depths).
   - Overlay between division, chop and stair masks.
   - Landing-pad width and area.
   - Height differences across the staircase complicate etching the lower steps.
   - Operations are irreversible: etch only removes material.
5. **Who cares.** All 3D NAND makers (Samsung, SK hynix, Kioxia/WD, Micron, YMTC). The step is repeated for every layer generation. Patents repeatedly cite throughput, cost and photomask count. Etch-tool vendors (Lam) market trim rate for this step.

### Finding 2: Cut, trim and block masks in self-aligned multiple patterning (SADP, SAQP, SAOP)

**P2** (spacers form on both sides of every mandrel and as closed loops, so the unwanted lines and line ends must be removed by cut masks) together with **P3** (whether cuts conflict, and how many cut masks are needed, depends on how cuts are placed relative to each other). **Strength: STRONG that it is real and costly. MODERATE that it is unsolved,** since EUV single-exposure cut/block masks have removed much of the pressure.

1. **Sources.**
   - **Siemens/Mentor Calibre blog, Abercrombie and Kotb Ali, Sept 2020.** Opened: https://blogs.sw.siemens.com/calibre/2020/09/09/samp-series-finishes-with-samp-cut-mask-decomposition-techniques/. It says "Generating cut masks for metal layers is a demanding process", and lists many simultaneous cut rules: tip-to-tip, side-to-side and corner-to-corner spacing, minimum/maximum cut length, via enclosure.
   - **Cadence/imec 5 nm tape-out post.** Snippet only: https://community.cadence.com/cadence_blogs_8/b/breakfast-bytes/posts/cadence-and-imec-announce-world-39-s-first-5nm-takeout. At 5 nm the cut mask cannot be one 193i mask and itself needs multiple patterning.
   - **imec magazine, March 2017.** Snippet only: https://imec-int.com/en/imec-magazine/imec-magazine-march-2017/first-euv-lithography-high-volume-manufacturing-solution-for-n5-beol. A single EUV block exposure is proposed to replace SAQP plus triple-immersion block patterning.
   - **Mentor SPIE abstract.** Snippet only, via the search above. Cut/block layers needed 2, 3 or sometimes 4 LE masks, depending on how close the cuts are.
   - **Hardness.**
     - General k-colour layout decomposition is NP-hard for k ≥ 3. I saw this in several snippets, e.g. https://www.cerc.utexas.edu/utda/publications/J53.pdf.
     - Qiao Li, SPIE 7823 (2010), "NP-completeness result for positive line-by-fill SADP process". Title and snippet only: https://medicalimaging.spiedigitallibrary.org/conference-proceedings-of-spie/7823/78233P/NP-completeness-result-for-positive-line-by-fill-SADP-process/10.1117/12.864302.full
     - I did not find an NP-hardness result specific to SAQP cut masks.
2. **Cost measure.**
   - Number of cut or block masks per metal layer (1 to 4).
   - Number of unresolvable cut conflicts.
   - Added line-end extension (dummy metal, which adds capacitance).
   - Context: a full mask set at about 3 nm has 60 to 100 reticles, costs $20–30M, and an EUV reticle costs $300–500k. This comes from a GCN article, snippet only and unverified: https://gcn.com/?p=22828
3. **Current best approach.**
   - Industrial: rule-based and heuristic decomposition in EDA tools (Calibre etc.).
   - Academic: ILP, SAT or SDP formulations (UT Austin/Pan group, CUHK/Yu group).
   - Coloring with three or more cut masks is NP-hard in general.
   - In practice the problem is increasingly avoided by printing cuts with EUV in one exposure.
4. **Real constraints.**
   - Overlay of each cut mask to the spacer grating.
   - Pitch walk, meaning unequal α/β/γ spaces from mandrel CD and spacer thickness. Co-optimising dose and etch is stated as required: https://ui.adsabs.harvard.edu/abs/2018SPIE10587E..04M/abstract (snippet).
   - Mandrel versus non-mandrel track identity fixes which lines can be cut together.
   - Line ends may be extended but not shortened.
   - Tip-to-tip limits.
5. **Who cares.** Every foundry BEOL at 10/7/5/3 nm. Each extra cut mask adds a reticle plus litho and etch passes on every wafer.

### Finding 3: Complementary e-beam cutting, with shot count depending on cut layout

**P3.** **Strength: WEAK to MODERATE.** The academic statement is clear, but industry never adopted e-beam direct-write for cuts.

1. **Sources.**
   - **Kuang, Young and Yu, ICCAD 2016, "Incorporating Cut Redistribution with Mask Assignment to Enable 1D Gridded Design".** I opened the slides: https://www.cse.cuhk.edu.hk/~byu/papers/C53-ICCAD2016-1DCut-slides.pdf. Some conflicts cannot be fixed even by redistribution plus double patterning and "Requires EBL". The objective minimises total wire extension plus a weight times the number of e-beam cuts. Cuts aligned on adjacent tracks merge and do not conflict.
   - **Ding, Chu and Mak, DAC 2014, "Throughput optimization for SADP and e-beam based manufacturing of 1D layout".** Abstract only: https://home.engineering.iastate.edu/cnchu/pubs/c75.pdf (fetch was rejected). It minimises e-beam shot count under bounded line-end extension, using ILP.
   - **Related, from memory:** stencil planning for character-projection e-beam (Yu, Yuan, Gao, Pan, "E-BLOW", around 2013–15) is stated to be NP-hard.
2. **Cost measure:** e-beam shot count, which sets write time and throughput.
3. **Current best approach:** ILP plus heuristics; NP-hard formulations.
4. **Real constraints:** a bounded line-end extension per wire, a minimum distance between cuts, shot-size limits, and e-beam throughput orders of magnitude below optical lithography.
5. **Who cares:** mostly academic. Maskless e-beam direct write has not reached high-volume manufacturing.

### Finding 4: Directed self-assembly (DSA) guiding-template grouping for contacts and cuts

**P3.** **Strength: WEAK** for being a live industrial problem. The hardness statement is real, but DSA has seen limited use in high-volume manufacturing.

1. **Sources.**
   - **Du, Guo, Wong, Yi, ICCAD 2013,** DSA-aware contact layer optimisation. Snippet only, found via search. The grouping problem is "first proved to be NP-hard" and solved as weighted partial MaxSAT.
   - **UT Austin, "Directed self-assembly cut mask".** Snippet only: https://www.cerc.utexas.edu/utda/publications/J57.pdf. ILP assigning cuts to guiding templates, minimising conflicts and line-end extension.
2. **Cost measure:** number of unresolved template conflicts or extra masks; overlay quality per template type.
3. **Current best approach:** exact SAT/ILP for small cases, heuristics otherwise.
4. **Real constraints:** practitioners name DSA defect density and placement error as the actual blockers, not grouping.
5. **Who cares:** limited.

### Not reported as findings

- **Mask writing.** Variable-shaped-beam write time used to scale with shot count; one survey reports an average of 8.64 hours per mask. Multi-beam writers make write time roughly independent of pattern complexity, and 95% of eBeam Initiative luminaries say multi-beam writers are needed for EUV masks (snippet: https://semiengineering.com/luminary-panel-sees-multi-beam-mask-writers-and-curvilinear-masks-key-to-193i-and-euv). Hardware has largely solved the scheduling side.
- **Nanoimprint step-and-repeat.** The limits practitioners state are defectivity, overlay and template wear, not ordering or layout.
- **Through-stack vias.** Covered within Finding 1 (contact masks at about 10 depths per etch).

---

**Bet on as most real and least solved:** Finding 1, the order of trim, chop and division masks for 3D NAND staircases and their multi-depth contacts. Each operation genuinely acts on many layers at once and has a hard capacity: steps per resist budget, depths per contact etch. The step count is an openly stated throughput and cost driver that grows with layer count. Current solutions are ad hoc patent constructions with no stated optimality.

**Question I would ask a 3D NAND integration engineer:** "For a 300-layer staircase, once the trim-resist budget, overlay between chop masks and depths per contact etch are fixed, is your mask, trim and etch count already at what you believe is the minimum? Or is choosing the division and chop sequence still done by hand, so that a provably optimal schedule under those caps would change your cost of ownership?"

