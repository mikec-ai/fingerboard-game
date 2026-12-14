---
type: Project Plan
title: Problem-first search · computing systems layout (raw report)
description: >-
  Raw Opus agent report: stated bottlenecks in computing systems layout, with
  sources and evidence grades.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:04:49.794Z'
superbee_updated_by: anthropic/claude
---
# Problem-first search · computing systems layout (raw agent report)

**14 December 2026 · anthropic/claude.** Unedited report of one Opus search agent. Sources are pointers to verify; the lead re-checked only the claims marked in the [summary page](../problem-search.md).

REPORT: computing systems where data layout and bulk operations interact (problem-first search)

Method: web search plus reading primary sources. I extracted full text with pdftotext for SIMDRAM (arXiv 2105.12839) and Rotom (USENIX Security 2026 prepub). For the rest I read abstracts, blog posts or search snippets, and each finding says which. I wrote no files to any repository. One fetched page (jeremykun.com/2024/09/02/shift-networks) contained text addressed to the summarising model, telling it to disregard its prompt. Both the fetch model and I ignored it. The article content itself was used normally.

---

FINDING 1. Layout assignment and slot permutation ("shift networks") in SIMD-batched homomorphic encryption
- Type: P3, with some P1 flavour. One operation acts on all 4k to 64k slots of a ciphertext. The only way to move data is a cyclic rotation of the whole vector; masks select which positions are kept.
- Evidence strength: STRONG.
- Sources:
  - Rotom, E. Chen et al., USENIX Security 2026. https://www.usenix.org/system/files/conference/usenixsecurity26/sec26_prepub_chen-edward.pdf (opened, full text). The authors name it "the layout assignment problem". They say the search space is "extremely vast", give the example that a 64x64 matrix can be tiled 12! ways, and state: "Rotom does not guarantee finding the optimal solution with the space of all possible layouts." Their search is top-down enumeration with 4 pruning heuristics.
  - CMU PhD blog on the same work: https://www.cs.cmu.edu/~csd-phd-blog/2026/autovectorization-for-he/ (opened). It gives the cost figures below.
  - Jeremy Kun (Google HEIR team), "Shift networks": https://jeremykun.com/2024/09/02/shift-networks (opened). The underlying problem is: build an arbitrary slot permutation from rotations, adds and plaintext masks at minimum cost. Halevi and Shoup call this the "Cheapest Shift Network" problem. On its complexity: "It is obviously in NP, but not clear if it is NP-hard." Kun says the existing solutions are heuristic and that his ILP and CP-SAT attempts have not succeeded. He is also unsure what the right cost function is: rotation count, multiplicative depth, number of distinct rotation amounts (which sets key material), or a weighted mix.
  - Vos, Vos and Erkin, ESORICS 2022: https://research.tudelft.nl/en/publications/efficient-circuits-forpermuting-andmapping-packed-values-across-l/ (abstract and search snippet only). Each shift is decomposed into power-of-two rotations, and a greedy (DSatur) graph colouring groups slots into colour classes that can be rotated together. This is more than 10x better than the HElib method once data spans 5 or more ciphertexts.
  - HEIR compiler: https://arxiv.org/abs/2508.11095 (snippet only). It treats layout conversion as the shift-network problem and follows Fhelipe (PLDI 2024) for layout selection.
- Cost measure: number of rotations, which dominates. Rotations and ct-ct multiplications take about 10-30 ms each, against about 0.1 ms for an add or a plaintext multiply. Secondary measures are multiplicative depth (each mask multiply consumes a level) and the number of distinct rotation keys. Reported gains from better layouts are large: up to 80x over Fhelipe, up to 3x fewer rotations than hand-tuned protocols, and 18.5x for Fhelipe over its predecessor.
- Current best: heuristic search (Rotom, Fhelipe, Orion), greedy graph colouring or Benes-network constructions for permutations, and lower bounds only inside restricted layout families. A search snippet reports an Omega(m log m) bound in EncFormer, arXiv 2604.09975; I did not open it. Complexity is open.
- Real constraints:
  - Rotation is cyclic over a fixed power-of-two slot count.
  - Every masking multiply uses up noise budget or levels, which forces costly bootstrapping.
  - Each distinct rotation amount needs its own Galois key, at megabytes to gigabytes of key material.
  - A layout choice ripples through every downstream operator.
  - In BGV/BFV the slots form a hypercube rather than a single cycle.
- Who cares: anyone running private ML inference or encrypted analytics (Google HEIR, Microsoft SEAL users, DARPA DPRIVE-funded accelerators). Rotation count directly sets latency, and HE inference is still orders of magnitude slower than plaintext, so these gains decide whether a deployment is practical.

FINDING 2. Processing-using-DRAM bulk bitwise operations (Ambit, SIMDRAM, MIMDRAM, PUMA)
- Type: P1 + P2 + P3.
  - P1: one command sequence acts on a whole DRAM row (65,536 bitlines per 8 kB row buffer).
  - P2: triple-row activation destroys its inputs, so operands must first be copied into a few reserved compute rows.
  - P3: operands must sit in the same subarray and be row-aligned.
- Evidence strength: MODERATE. The difficulties are stated explicitly as key challenges in primary sources, but almost all of it comes from one research group (ETH SAFARI) and there is no commercial deployment.
- Sources:
  - SIMDRAM, ASPLOS 2021: https://arxiv.org/abs/2105.12839 (opened, full text). The paper names as key limitations "DRAM operations that destroy input data, limited number of DRAM rows that are capable of processing-using-DRAM, and the need to avoid costly in-DRAM copies". The compute rows are 16 B-group rows out of 1,024 row addresses per subarray. Its row-to-operand allocation is "inspired by the linear scan register allocation algorithm", which is a heuristic, and it aims to minimise the total number of micro-operations.
  - PUMA: https://arxiv.org/abs/2403.04539 (abstract opened). Operands "must reside in the same DRAM subarray" and be row-aligned, and standard allocators "fail to meet the data layout and alignment requirements". A search snippet of the full text says malloc/posix_memalign led to 0% of operations running in DRAM; I did not verify this in the paper. PUMA's own placement is worst-fit, also a heuristic.
  - MIMDRAM, HPCA 2024: https://arxiv.org/abs/2402.19080 (abstract opened). Because whole rows are processed at once, "PUD execution often leads to underutilization, throughput loss, and energy waste".
- Cost measure: number of AAP/AP command sequences (each a row activation lasting tens of ns), number of triple-row activations, and number of in-DRAM row copies. A bit-serial n-bit add takes about 8n+2 AAP/AP sequences (from a search snippet of an earlier SIMDRAM version).
- Current best: heuristic allocation and copy scheduling, plus logic synthesis to MAJ/NOT form to cut the number of triple-row activations. I found no optimality results.
- Real constraints:
  - Reliability of multi-row activation (process variation; 3-input majority is used because 5-input is less reliable).
  - Data must be transposed to a vertical (bit-sliced) layout.
  - Only a few compute rows are available.
  - Operands are confined to one subarray.
  - Commodity DRAM does not officially support these command sequences.
- Who cares: an academic community, with real-chip demonstrations on off-the-shelf DDR4. The stakes are energy and throughput for bulk database and bitmap workloads. No product depends on it today.

FINDING 3. Multi-column clustering (Z-order and similar) in data lakes and warehouses
- Type: P3.
- Evidence strength: MODERATE. Several recent primary sources say the choice is manual or heuristic. None calls it a theoretically open problem.
- Sources:
  - Gao et al., "Learning Bit Allocations for Z-Order Layouts in Analytic Data Systems", aiDM 2024: https://dspace.mit.edu/entities/publication/2d4d8d0d-9fa1-4731-a42b-c2202a3e0780 (abstract opened). Users pick the columns by hand and "these systems treat all columns included in the Z-order as equally important". Bayesian optimisation of the bit interleaving gives up to 1.6x runtime and 2x fewer rows scanned.
  - LayoutPilot (VLDB 2026 demo): https://liuguanli.github.io/papers/layoutpilot-vldb-demo-2026.pdf (snippet only). In Delta, Z-order optimisation is "entirely manual", covering both which attributes and when to run it.
  - OREO, Dynamic Data Layout Optimization: https://arxiv.org/abs/2405.04984 (snippet only). Workload-aware layouts such as qd-trees degrade when the query workload drifts, so it treats re-layout as an online decision problem.
- Cost measure: rows, files or bytes scanned (data skipping) and query runtime, traded against the cost of rewriting files to re-cluster.
- Current best: rules of thumb (Microsoft's documentation says to use 1-4 columns that appear often in WHERE clauses), greedy qd-trees, Bayesian optimisation, and a shift by vendors toward "liquid clustering".
- Real constraints: files are immutable, so re-clustering means rewriting them; data arrives incrementally; workloads drift; file and row-group sizes are bounded below; min/max statistics are per file.
- Who cares: cloud warehouse cost (Databricks, Snowflake, Microsoft Fabric), where scan bytes are billed. It is commercially significant, but the operations are reads and filters, not stack-at-once writes.

FINDING 4. Automatic AoS/SoA (record layout) selection
- Type: P3.
- Evidence strength: WEAK to MODERATE (snippets only).
- Sources:
  - Radtke and Weinzierl, arXiv 2405.12507: https://arxiv.org/abs/2405.12507 (snippet only). The authors say they "cannot yet provide a heuristic when conversions pay off".
  - ADHA, arXiv 1407.4859 (snippet only): uses a greedy per-operation layout choice.
  - Kofler et al., Euro-Par 2015 (snippet only): uses a decision tree to choose among AoS, SoA and tiled AoS.
- Cost measure: runtime, cache misses, vector or coalescing efficiency, and the cost of converting between layouts.
- Status: heuristic, and depends on the hardware.
- Who cares: HPC codes (particle and SPH simulations). Real, but a moderate stake.

NEGATIVE AND THIN RESULTS (no finding met the bar)
- Checkpointing for adjoints and reverse-mode AD: the idealised schedules are solved optimally. Revolve is optimal for a known number of steps, and H-Revolve and Aupy-Herrmann-Hovland-Robert are optimal for two-level and hierarchical storage. Online variants are optimal or near-optimal within a range of step counts. The remaining problems are engineering ones: codes struggle to switch between partial forward and reverse sweeps, and many use suboptimal schedules or none (Zhang and Constantinescu, via snippet). I would not call this unsolved theory. Sources (snippets only): https://arxiv.org/abs/2106.13879, https://arxiv.org/abs/2305.09568
- SIMD/GPU scatter and conflict detection, page zeroing, MPC/garbled circuits, FPGA partial reconfiguration, bulk loading, erasure-code repair and RAID rebuild: I did not find, within this search, a primary source that states an open layout-versus-operations problem. These are well-known cost facts (scatter is slower than contiguous writes, for example) handled with standard engineering. Searching was shallow here, so this is absence of evidence, not evidence of absence.

---

BET (most real and least solved): Finding 1, HE slot-layout assignment and shift networks. It has:
- an explicit cost (number of rotations, each about 100x an add);
- an explicitly unknown complexity ("not clear if it is NP-hard");
- only heuristic solvers in production compilers;
- uncertainty among practitioners about the right cost function;
- measured gains of 3-80x from better layouts.

QUESTION FOR A PRACTITIONER (for example the HEIR, Rotom or Vos-Erkin authors): "For the permutations and layout conversions your compiler actually meets, how far are your heuristic shift networks from the best possible rotation count? Would a provable lower bound or a structural characterisation help: which permutations are cheap under cyclic rotation plus masking, and how much costlier does a 'scrambled' layout get, under your real constraints of depth budget and number of distinct rotation keys? Or is rotation count no longer the bottleneck once bootstrapping dominates?"

