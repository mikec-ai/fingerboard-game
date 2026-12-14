---
type: Project Plan
title: Problem-first search · DNA synthesis and storage (raw report)
description: >-
  Raw Opus agent report: stated bottlenecks in DNA synthesis and storage, with
  sources and evidence grades.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:04:49.369Z'
superbee_updated_by: anthropic/claude
---
# Problem-first search · DNA synthesis and storage (raw agent report)

**14 December 2026 · anthropic/claude.** Unedited report of one Opus search agent. Sources are pointers to verify; the lead re-checked only the claims marked in the [summary page](../problem-search.md).

REPORT: DNA synthesis, DNA data storage, array-based biochemistry (problem-first search)

Summary: one finding clears the bar well: synchronous, cycle-limited array synthesis, where the cycle count is the cost. Two clear it moderately: unintended illumination and border length on light-directed arrays, and control-pin and valve-sharing limits in flow microfluidics. The rest are WEAK or fail the bar. In this area the writing on "number of operations as cost" is mostly by coding theorists (Yaakobi, Lenz, Immink, Gabrys). Wet-lab practitioners mainly state that synthesis cost and throughput are the bottleneck, and when they get specific they talk about spot density and per-cycle chemistry, not cycle scheduling.

---

### 1. Cycle count in synchronous array synthesis: the supersequence or "synthesis code" problem
Type: P1 (one cycle adds the same chosen nucleotide to every selected spot; the number of cycles is the cost), with some P3 (how the content is laid out relative to the cycle order sets the cost). Evidence that it is real and unsolved: STRONG that the cost is real, MODERATE that it is still open.

- **Sources:**
  - Lenz, Liu, Rashtchian, Siegel, Wachter-Zeh, Yaakobi, "Coding for Efficient DNA Synthesis", ISIT 2020. https://yaakobi.net.technion.ac.il/files/2020/07/109_DNA_Synthesis_ISIT20.pdf. I opened the full text. Its motivating claim: "DNA synthesis, is currently the most costly part of existing storage systems."
  - Practitioner side: Antkowiak et al., Nat. Commun. 2020, "Low cost DNA data storage using photolithographic synthesis…", https://pmc.ncbi.nlm.nih.gov/articles/PMC7582880/. Opened. They write that synthesis is "the current hamstring of DNA data storage systems—both in cost and speed".
  - Follow-ups:
    - Immink, Cai, Nguyen, Weber, IEEE TMBMC 2024 (abstract only): https://repository.tudelft.nl/record/uuid:c5f59275-de35-408e-9ee9-0b26f82fac7a
    - Zrihan, Yaakobi, Yakhini, "Studying the Cycle Complexity of DNA Synthesis", arXiv 2412.05865 (abstract only). It states that synthesis time and cost are "significantly limiting some applications".
    - Moav, Gabrys, Yaakobi, "Complex DNA Synthesis Sequences", arXiv 2510.21253 (abstract only). They explicitly link optimal sequences for known strands to shortest common supersequence.
    - Liu and Duman, arXiv 2504.09950, and Chrisnata/Kiah/Pham arXiv 2305.07274: error-correcting variants (snippets only).
- **Cost measure and scale:**
  - The cost is the number of synthesis cycles, which equals the length of the fixed deposition sequence S. Each cycle uses up reagents and time.
  - Lenz et al. model the machine as about 10^6 strands at once, with strand length n of 100–1000.
  - Uncoded writing with a repeated ACGT sequence needs 4n cycles, which is 0.5 bits per cycle. A one-symbol-redundancy code reaches 0.8 bits per cycle. The optimum for periodic S is about 0.95 bits per cycle.
  - Real run (Antkowiak): 187 coupling cycles for 16,383 different 60-nt strands, in under 5 h. Each cycle is about 35 s UV + 15 s coupling + washes. Consumables were 52.54 US$ per run, about 530 US$/MB.
  - My inference, not stated in the paper: 187 cycles is about 3.1 per nucleotide, versus 240 for naive ACGT repetition. So the deposition order was already being shortened in practice.
- **Current best:**
  - Capacity is solved exactly for periodic S (Lenz). Explicit constrained and scrambling codes get close to it.
  - For a fixed, known set of strands, the optimal S is a shortest common supersequence, which is NP-hard for many strings. In practice people use greedy or "alphabet-leftmost" heuristics (Rahmann, Bioinformatics 2003 — abstract and secondary sources only; Ning and Leong, BMC Bioinformatics 2006).
  - Open pieces: non-periodic S, and S that must respect extra constraints. Zrihan et al. give only bounds and asymptotics for parametric cost.
- **Real constraints an idealised model ignores:**
  - Each cycle has its own error rates: deletions of about 6–12%, mainly because exposure is kept short on purpose to save time. Insertions of about 5%. G couples at about 97.1% versus 99.9% for A, C and T.
  - Stray light from diffraction, mirror-edge scatter and dust causes insertions, and the array edges perform worse.
  - Every strand is a subsequence of one global S, so adding redundancy for errors competes directly with cycle savings.
  - Homopolymer and GC-balance constraints still apply.
- **Who cares:**
  - Write cost is the agreed bottleneck for DNA storage. The SNIA DNA Storage Alliance review of July 2025 (secondary coverage only) names throughput as the most fundamental challenge.
  - A Blocks & Files analysis (snippet only) puts write cost at about 100 $/MB today, against a need for under 1 $/MB.
  - But cycle count is only one factor: spot density and per-cycle chemistry cost dominate the wet-lab view (see 1b).

**1b. Row-constrained variant (closest to "at most K per operation").** Moav, Gabrys, Yaakobi, "Efficient Synthesis for Two-Dimensional Strand Arrays with Row Constraints", arXiv 2601.07968 (Jan 2026). Opened, intro only.
- **Model:** at most one strand per row may advance in each cycle. The physical reason given is "optical and chemical coupling between neighboring sites" in dense arrays, citing earlier light-directed work; their example implementation is one mirror per row.
- **Results:** for binary strands, a laggard-first rule is optimal among online rules without look-ahead. One-symbol look-ahead gives about 7L/3. The offline lower bound is at least 2.03L, so there is an open gap. General m×k arrays and larger alphabets are left as future work.
- **Caveat:** the row constraint is the theorists' abstraction. I found no practitioner stating "only one spot per row can be activated" as a hardware limit. Evidence: WEAK–MODERATE.

### 2. Unintended illumination and border length in light-directed arrays (masks or DMD)
Type: P2 (every exposure partly illuminates neighbouring spots, and that by-product must be pushed to places where it does no harm) plus P3 (which probe goes where, and its deposition order, decide how much harm). Evidence that it is real and unsolved: MODERATE.

- **Sources:**
  - Hannenhalli et al. formulated the problem. Kahng et al. developed heuristics (vlsicad.ucsd.edu; search snippets only).
  - Popa, Wong, Yung, "Hardness and Approximation of the Asynchronous Border Minimization Problem", arXiv 1011.1202. Abstract opened. It proves P-BMP, 1D-BMP and BMP are NP-hard and improves the approximation ratio to O(n^{1/4} log² n).
  - arXiv 1003.2839 shows BLMP on a square array is NP-hard (snippet only).
- **Cost measure:** total border length, meaning adjacent spot pairs where one is lit and the other dark, summed over all masks or cycles. Kahng-style heuristics cut conflicts by about 15–22% (snippet only).
- **Current best:** heuristics (Kahng et al.) are considered best in practice. The problem is NP-hard with only polynomial-factor approximation guarantees.
- **Real constraints:** what actually matters is optical blur and scatter. Antkowiak attributes insertion errors to diffraction, mirror-edge scatter and dust. Somoza's group is still building optics for "high contrast and low scatter" (arXiv 2411.06466, abstract only).
- **Who cares:** this mattered most in the Affymetrix mask era. From memory, not verified: Affymetrix used about 100 deposition steps, (TGCA)^25, for 25-mers, and expensive physical masks. Today's maskless synthesis has no mask cost, and the field mostly attacks the problem with better optics and error-correcting codes rather than placement. I found no recent practitioner source calling border minimisation limiting.

### 3. Control-pin and valve-sharing limits in flow-based microfluidics (multiplexers)
Type: P1 (one pressure pin actuates every valve tied to it, all at once; the number of pins and actuations is the cost, with a hard cap on pins). Evidence that it is real and unsolved: MODERATE.

- **Source:** Schneider, Pop, Madsen (DTU), "A Pin-Count Reduction Algorithm for Flow-Based Microfluidic Biochips". http://www.imm.dtu.dk/~paupo/publications/Schneider2016aa-A%20Pin-Count%20Reduction%20Algorith-A%20Pin-Count%20Reduction%20Algorith.pdf. Opened, intro read. They say "a large number of control pins is infeasible" because of chip area and bulky off-chip control.
  - Valve counts on a single chip are reaching the thousands. A commercial controller (AssayMark) drives at most 36 pins.
  - Related: a 2014 control-layer paper says pin-count minimisation is NP-hard (snippet only; I did not see the proof). Zhu et al. ICCAD 2018 cover fault-tolerant control multiplexing. TUM has work on Hamming-distance-based ordering of valve switching for reliability.
- **Cost measure:** number of control pins, plus valve-switching count for reliability and wear.
- **Current best:**
  - Multiplexers need about 2·log₂N pins to address N channels (Thorsen et al. 2002, from memory). That works only if exactly one channel is open at a time.
  - Otherwise people use heuristic grouping of valves that are never required to be in opposite states, applied before or after scheduling. There is a trade-off against schedule length.
- **Real constraints:** shared valves must move together; there are "don't care" states; schedules and routing are coupled; valves wear out with switching.
- **Who cares:** this is an EDA research niche (DTU, TUM, NCTU). It is relevant to mLSI chips, but I found no market or yield figures.

### 4. Composite / combinatorial / "movable-type" writing: few operations, many bits
Type: P1. Evidence that it is real and unsolved: WEAK. These are solutions that have been demonstrated, not stated open bottlenecks.

- **Anavy et al.**, Nat. Biotech. 2019, "Data storage in DNA with fewer synthesis cycles using composite DNA letters" (snippets only). The 6.4 MB experiment used about 20% fewer cycles per unit of data. Their simulations suggest up to 75% fewer. The cost is reading: each letter has to be estimated by sequencing many molecules.
- **Roquet et al.** (Catalog), bioRxiv 2021, "DNA-based data storage via combinatorial assembly" (snippets only). Inkjet assembly of pre-made components in layers; they claim megabit-per-second writing; up to 114 components.
- **Zhang et al.**, Nature 2024, "Parallel molecular data storage by printing epigenetic bits on DNA" (abstract only). 700 movable types and 5 templates wrote about 275k bits, at 350 bits per reaction.
- **Why WEAK:** none of these frames choosing or scheduling the operations as the hard problem. The limits they report are on the reading side and in chemistry.

### Areas checked that did not meet the bar
- **Enzymatic (TdT) synthesis:** writing is per spot and unconstrained, so there is no shared-supersequence cost. The exception is photon-directed TdT (Lee, Wiegand, Kohman, Church, Nat. Commun. 2020; snippets only), which uses 10–20 s UV exposures and showed only 12 strands. No stated cycle-count bottleneck.
- **Reverse-complement and hairpin constraints:** the coding overhead is small, and codes reach near-capacity rates. Nobody states it as limiting.
- **Split-pool combinatorial synthesis (e.g. DNA-encoded libraries):** 3–4 rounds is routine, and the number of operations is not called a bottleneck. I found no source.
- **CRISPR / base-editing pooled writing:** no source states an operation-count bottleneck. Throughput and editing efficiency dominate.
- **Electrochemical / nanoscale writers (Microsoft, Sci. Adv. 2021; project page only):** they call write throughput "the most challenging hurdle". Their remedy is density, about 25×10⁶ sequences per cm², roughly 1000× current arrays — not fewer cycles.

---

**Single bet:** finding 1, cycle count in synchronous array synthesis. The cost per cycle is concrete (Antkowiak: 187 cycles at about 1.5 min each, cycle-dependent errors, 530 $/MB). The theory is actively published as of 2025–26. Two pieces are open: the row-constrained or limited-activation version (gap between 2.03L and 7L/3; general arrays deferred) and non-periodic S with extra constraints. It is not "least solved" in an absolute sense: for unconstrained periodic synthesis the capacity is already known exactly.

**Question for a practitioner** (e.g. the Somoza / Antkowiak maskless-array group): "In your storage runs, is the deposition sequence chosen per library (shortest-supersequence-like), and if a code cut cycles by 20–40% at the price of 5–10% sequence redundancy, would that lower your cost per MB? Or are reagents per cycle, exposure time and error rates per cycle not actually what sets your cost, compared with array area and sequencing?"

Sources:
- https://yaakobi.net.technion.ac.il/files/2020/07/109_DNA_Synthesis_ISIT20.pdf
- https://pmc.ncbi.nlm.nih.gov/articles/PMC7582880/
- https://arxiv.org/abs/2412.05865
- https://arxiv.org/abs/2510.21253
- https://arxiv.org/abs/2601.07968
- https://repository.tudelft.nl/record/uuid:c5f59275-de35-408e-9ee9-0b26f82fac7a
- https://arxiv.org/html/2504.09950v3
- https://arxiv.org/pdf/2305.07274
- https://arxiv.org/abs/1011.1202
- https://arxiv.org/pdf/1003.2839
- https://arxiv.org/abs/2411.06466
- http://www.imm.dtu.dk/~paupo/publications/Schneider2016aa-A%20Pin-Count%20Reduction%20Algorith-A%20Pin-Count%20Reduction%20Algorith.pdf
- https://www.cda.cit.tum.de/files/eda/2018_iccad_control_multiplexing_flow_based_microfluidic_biochips.pdf
- https://www.nature.com/articles/s41587-019-0240-x.pdf
- https://www.biorxiv.org/content/10.1101/2021.04.20.440194.full.pdf
- https://ideas.repec.org/a/nat/nature/v634y2024i8035d10.1038_s41586-024-08040-5.html
- https://www.microsoft.com/en-us/research/?p=800500
- https://www.nature.com/articles/s41467-020-18681-5
- https://blocksandfiles.com/2025/07/21/dna-storage-roadmap/
- https://www.snia.org/sites/default/files/DNA/SNIA-DNA-Data-Storage-Technology-Review-v1.0.pdf

