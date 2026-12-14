---
type: Project Plan
title: Problem-first search · storage media with constrained writes (raw report)
description: >-
  Raw Opus agent report: stated bottlenecks in storage media with constrained
  writes, with sources and evidence grades.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:04:50.006Z'
superbee_updated_by: anthropic/claude
---
# Problem-first search · storage media with constrained writes (raw agent report)

**14 December 2026 · anthropic/claude.** Unedited report of one Opus search agent. Sources are pointers to verify; the lead re-checked only the claims marked in the [summary page](../problem-search.md).

## Report: data storage media with constrained writes (problem-first search)

**Summary.** Several real, practitioner-stated placement and ordering problems exist in this domain. Most of them are either already characterised (NP-complete, or solved exactly), or the real obstacle is predicting the workload rather than combinatorics. Only one finding combines P1 and P2 with an allocator that its authors call heuristic, and that one is in a research-stage technology. I found four findings that meet the bar and ranked them below. Five more areas were considered and rejected, with reasons.

---

### 1. Processing-using-DRAM (Ambit / SIMDRAM / real-chip FCDRAM): destructive row-wide operations, forced inverted copies, and allocating the few compute rows
- **Source (opened, first ~100k characters of the HTML):** SIMDRAM, Hajinazar et al., ASPLOS 2021, https://arxiv.org/abs/2105.12839. Their sentence: "a TRA overwrites the original values of the three input rows with the MAJ output." Background is Ambit, MICRO 2017, https://www.pdl.cmu.edu/PDL-FTP/NVM/ambit-bulk-bitwise-dram_micro17.pdf (search snippet only). On real DDR4 chips: Yüksel et al., HPCA 2024, https://arxiv.org/abs/2402.18736 (snippet only). That paper reports in-DRAM NOT working on commodity chips with a 98.37% average success rate. NOT works by driving the *inverted* sense-amp value into another row.
- **Cost measure:** the number of AAP (row copy, about 2x a normal access latency) and AP (triple-row activation) commands per operation, called a "µProgram". Each command acts on a whole 8 KB row at once, so the work is bit-serial across thousands of columns. One snippet says the forced copies "double or even triple" the row activations per logic operation. The SIMDRAM division µProgram has 56 µOps. A single MAJ node needs 3 AAP copies plus 1 AP.
- **Forced by-products (P2):** a triple-row activation destroys all three operands. NOT always lands as a complemented copy in the dual-contact-cell row, or in the neighbouring subarray on real chips. So operands must be copied in first and outputs copied out later.
- **Current approach:** logic is turned into a MAJ/NOT graph with a greedy optimiser. Rows are assigned by an allocator "inspired by the linear scan register allocation algorithm". The paper makes no claim of optimality or hardness. It admits the naive MAJ graph "is likely inefficient".
- **Real constraints:** only about 6 temporary rows plus 2 dual-contact-cell pairs per subarray. Data must be laid out vertically (transposed). Operations work only within one subarray. On commodity chips the operations fail some of the time (about 2% for NOT), and timing violates the DRAM specification.
- **Who cares:** a very active research line (ETH/CMU SAFARI group, several follow-ups such as MIMDRAM, Proteus and PULSAR). Nothing is in shipping products. The claimed payoff is order-of-magnitude throughput and energy gains for bulk bitwise and arithmetic work, so the command count translates directly into that payoff.
- **Classification:** P1 + P2 (also P3, because the vertical layout decides what one command can reach). **Evidence: MODERATE.** The allocator is openly heuristic, but no source I found calls the problem open or limiting.

### 2. Interlaced magnetic recording (IMR): bottom-track writes destroy neighbouring top tracks; hot/cold track placement
- **Source (opened, full text):** Hajkazemi, Kulkarni, Desnoyers and Feldman (Northeastern / Seagate), USENIX ATC 2019, https://www.ccs.neu.edu/~pjd/papers/atc19-hajkazemi.pdf. Their wording: earlier algorithms are "poorly characterized, and are either slow or require more memory" than the drive controller has.
- **Cost measure:** extra disk rotations and the write amplification factor. A naive read-modify-write of one bottom-track sector costs t_seek + 5.5 rotations, against t_seek + 0.5 rotations on a conventional (CMR) drive. That is 5 extra rotations, or 6 for sequential writes. Worst-case data movement is two tracks (under 5 MB), compared with a whole 256 MB zone on SMR.
- **Current approach:** heuristics. These are track flipping (swap hot bottom tracks with top tracks), selective track caching, and dynamic track mapping. Related work (Wu et al., the Three-Phase / Top-Buffer / Block-Swap schemes; snippet only) is also heuristic. The heuristics work when writes are concentrated: in one trace, 100 tracks take 80% of writes. They help little when hot data is spread out, and latency for traces w09 and w87 stays well above CMR.
- **Real constraints:** top tracks hold about 90% of a bottom track's capacity, so a flip leaves a remainder behind. The drive controller has little memory, about 3 bits of mapping state per bottom track. The drive must stay crash-consistent, which needs a backup region. Rotational latency dominates.
- **Who cares:** IMR was a HAMR-era capacity path for Seagate. I could not confirm that it has shipped (my belief is that it has not). The capacity gain over SMR and CMR is real but unquantified in this source.
- **Classification:** P2 + P3. **Evidence: MODERATE.** The difficulty is stated in a primary source, but the solutions are workload-driven heuristics and nobody calls the problem hard.

### 3. Racetrack (domain-wall) memory: placing data to minimise shifts
- **Sources (opened via ar5iv):** ShiftsReduce, Khan et al., ACM TACO 2019, https://arxiv.org/abs/1903.03597, and "Generalized Data Placement Strategies for Racetrack Memories", Khan et al., DATE 2020, https://arxiv.org/abs/1912.03507. The latter states, citing Chen et al., that "finding an optimal multi-DBC placement is an NP complete problem". Mao et al. (PKU, snippet only) call scratchpad allocation NP-complete.
- **Cost measure:** the number of shifts. For one track cluster with one port, the cost is the sum over consecutive accesses of the absolute difference in offsets. Prior work cited there says shifts can be more than 50% of the memory's energy and up to 26x SRAM access latency. ShiftsReduce cuts shifts by up to 52.5%.
- **Current approach:** the authors frame it as single offset assignment from DSP compilers. Exact solutions use an ILP, but that ILP found no solution for about 30% of instances within 3 hours. The heuristic plus genetic-algorithm refinement comes within 8.2% of the ILP, or 1.3% with the GA, on instances the ILP solved. The multi-cluster heuristic is up to 38% worse than the GA.
- **My observation, not the authors':** the single-port, one-cluster cost is a weighted minimum linear arrangement on the access-transition graph, which is classically NP-hard. So the "hard" label is settled, not open.
- **Real constraints:** one access port per track, because extra ports cost area. All tracks in a cluster shift in lock-step. Track length is bounded at N domains. Shift faults and position errors are real in devices but ignored by these papers.
- **Who cares:** simulation-only research. Racetrack memory has no commercial product.
- **Classification:** P3. **Evidence: MODERATE.** The hardness is real but already known, and the technology is niche.

### 4. Tape recall ordering (linear and serpentine LTO)
- **Source (opened, full text):** Honoré, Simon and Suter (IN2P3 / CNRS), ICAPS 2022, https://arxiv.org/abs/2112.09384. Their own statement is that a two-dimensional (serpentine) model "would quickly become intractable". Earlier: Cardonha and Villa Real, https://arxiv.org/abs/1810.09005 (snippet only). They conjectured the linear problem NP-hard and proved the version with release times NP-hard.
- **Cost measure:** mean service time per request, or total locate (seek) time. Mounting a tape takes about one minute, and a tape is about 1 km long.
- **Current state:**
  - The linear model is now solved exactly: an O(n_req^3 · n) dynamic programme, plus faster O(n_req · n · log² n_req) variants that beat earlier greedy methods on IN2P3 logs.
  - The complexity under a compact input encoding is still open. The approximation ratio of SimpleDP is only known to lie in [5/3, 3].
  - The real serpentine geometry is not solved by theory.
  - In practice, drives compute a "Recommended Access Order" (RAO) internally. Sources: IBM, https://www.ibm.com/docs/en/STAKKZ/RAO_Open_Function.html; CERN CTA, https://eoscta.docs.cern.ch/rao/configuration/ (snippets only). CERN's CTA also runs its own linear and SLTF (shortest locate time first) heuristics. A vendor-funded paper (Horison/Fujifilm) claims 40–60% seek-time improvement.
- **Real constraints:** hundreds of wraps in a serpentine. U-turn and acceleration penalties. The locate-time model is proprietary to the drive. Updates in place are avoided because they damage nearby data.
- **Who cares:** CERN/LHC, weather centres and hyperscaler archives. The IN2P3 paper estimates tape cuts archive costs about 6x versus disk. The money is real, but the remaining gain is latency and quality of service, not capacity.
- **Classification:** P3 (ordering versus geometry). There is no stack or by-product structure. **Evidence: STRONG** that the serpentine case is theoretically open. **WEAK** that better theory would change practice, since drive firmware already handles it.

---

### Considered and rejected (does not meet the bar, or already solved)
- **SMR band cleaning and NAND garbage collection / write amplification / zoned namespaces / Flexible Data Placement (FDP):**
  - The difficulty is real and worth money. Dropbox reportedly stored about 20% more per drive on host-managed SMR (snippet only, https://www.datacenterknowledge.com/cloud/how-dropbox-re-architected-its-cloud-to-use-higher-density-storage). An FDP study estimates 2x lower SSD cost from separating data (arXiv 2503.11665, snippet only). Western Digital says the host-side software work for SMR is "substantial" (snippet only).
  - However, write amplification under greedy and cost-benefit cleaning has mature analytic models (Desnoyers; Van Houdt's mean-field work; recalled from memory). The open part is predicting data lifetimes, not combinatorial layout.
  - One partial fit: an erase acts on a whole block (P1-like), and an SMR write clobbers downstream tracks (P2). Practitioners avoid this by design, with append-only zones and in-order page programming. They do not schedule around it.
- **NAND program/read disturb:** handled by the rule of programming pages in order within a block, plus read-reclaim and refresh. I found no source framing it as a hard scheduling problem.
- **Crosspoint RRAM/PCM half-select and sneak paths:** a real problem, but every source I found treats it at circuit level (V/2 and V/3 biasing, selector devices, write margins). None states a write-ordering or data-layout problem.
- **Rowhammer:** mitigated by refresh and tracking of aggressor rows. It is not a constructive placement or scheduling problem of the kind asked for.
- **Holographic multiplexing:** this is literally a case where later exposures partially erase earlier ones (P2). But the exposure-schedule problem was solved in closed form in the 1990s: decreasing exposure times, giving efficiency about (M/#/M)². The technology is also essentially non-commercial (snippets only, e.g. https://core.ac.uk/download/216105118.pdf).

---

**Single bet (most real and least solved):** finding 1, compute-row allocation and µProgram scheduling in processing-using-DRAM. It has stack-at-once operations whose count is the cost (P1). It has forced, destructive and inverted by-products (P2). It has a layout that decides reach (P3). And its allocator is openly a register-allocation heuristic with no optimality analysis. The caveat is that it is a research technology, not yet a product. If the bet must be on money rather than openness, choose finding 4 (serpentine tape ordering), but drive firmware already captures most of that value.

**Question I would ask a practitioner (SAFARI group / SIMDRAM authors):** "On real kernels, what fraction of your AAP/AP commands are copies forced by destructive triple-row activation and dual-contact-cell negation rather than useful computation, and how far is your linear-scan row allocator from the optimal command count when only 6–8 compute rows are available?"
