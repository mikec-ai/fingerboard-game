---
type: Project Plan
title: Problem-first search · addressing many elements with few controls (raw report)
description: >-
  Raw Opus agent report: stated bottlenecks in addressing many elements with few
  controls, with sources and evidence grades.
generated:
  by: anthropic/claude
  at: '2026-12-14T19:04:49.579Z'
superbee_updated_by: anthropic/claude
---
# Problem-first search · addressing many elements with few controls (raw agent report)

**14 December 2026 · anthropic/claude.** Unedited report of one Opus search agent. Sources are pointers to verify; the lead re-checked only the claims marked in the [summary page](../problem-search.md).

## Report: addressing many elements with few control operations

**Summary.** One family clearly passes the bar: row-by-column addressing in neutral-atom quantum computers. There, one control operation selects a set of rows and a set of columns, and it acts on every site where those rows and columns cross, including sites you did not want. The minimum number of such operations is a Boolean / binary matrix factorization (BMF) problem. Two recent primary sources call it NP-hard and solve it with exact solvers on small cases and heuristics otherwise. The same mathematics appears in cross-referenced microfluidic chips and in passive-matrix OLED driving, but there the evidence is weaker or the field has moved on. Most of the other areas in my remit did not meet the bar.

### Finding 1. Crossed-AOD activation and addressing in neutral-atom arrays: fewest row-by-column operations
**Kind:** P1, P2 and P3. **Evidence that the difficulty is real and unsolved: STRONG.**

- **Background.** An AOD (acousto-optic deflector) is the device that makes the movable optical traps. A 2D AOD switches on a set of rows R and a set of columns C, and it creates traps at every crossing in R × C.
- **Sources.**
  - Decataldo, Bianchini, Santi, "Minimizing AOD Trap Activations for Atom Shuttling in Neutral-Atom Quantum Architectures", ICTCS 2026, CEUR Vol-4269 paper 47. https://ceur-ws.org/Vol-4269/paper47.pdf — **opened, full text read.** Quote: "Activating rows ℛ and columns 𝒞 may unintentionally trap or move atoms that should remain fixed".
  - Tan, Ping, Cong, "Depth-Optimal Addressing of 2D Qubit Array with 1D Controls Based on Exact Binary Matrix Factorization", DATE 2024. https://arxiv.org/abs/2401.13807 — **abstract only.**
- **What is being minimised.**
  - Decataldo et al.: picking up atoms to move. The array is a matrix of 1 (must move), 0 (must stay) and * (empty site). The goal is to cover every 1 with as few rectangles R × C as possible, and no rectangle may contain a 0. The cost is the number of AOD activations.
  - Tan, Ping, Cong: the same rectangle structure, used to deliver single-qubit Rz pulses. The cost is the number of rectangles, which they call depth: one rectangle is one pulse.
- **Scale.** Arrays have hundreds to thousands of sites. Each activation or transfer costs time; ATLAS (Finding 2) puts each static-to-mobile trap transfer at about 60 µs. This is one primitive inside a stage-by-stage compiler, repeated at every stage.
- **Best current approach.**
  - Decataldo et al. prove the problem NP-complete by reduction from Boolean matrix factorization. They solve it exactly with Answer Set Programming. Runtime grows steeply: their timing table runs from about 0.01 s on the smallest instances to several hundred seconds, with time-outs at the largest size. They list MaxSAT, integer programming, approximation algorithms and existing BMF solvers as open directions, and they have not yet tested on instances taken from real compiler pipelines.
  - Tan, Ping, Cong use an exact SMT solver plus a "row packing" heuristic that comes close to optimal on their benchmarks. They use fooling sets for lower bounds and say these are not always tight.
- **Real constraints a model would ignore.**
  - The ban on covering a 0 is the forced-by-product constraint: switching on a row and a column hits every crossing.
  - AOD rows and columns cannot swap order while moving, and paths must not collide.
  - Each move loses atoms with some probability and heats them.
  - Coherence time is limited. One estimate is that a 1000-atom defect-free array survives only about 7–70 ms, with about 0.5 ms per single-site move. I saw this only in a search snippet (atommovr, Quantum 2026); I did not verify it.
  - For Rz pulses, it is unclear whether a site can be hit twice (partition versus cover) and whether different angles force separate rectangles. Neither appears in the abstract.
- **Who cares.** Every neutral-atom company that uses AODs, plus the academic compiler groups (UCLA/Cong, TUM/Wille, and others). Shuttling overhead is a main cost in these machines.

### Finding 2. Parallel atom transport and rearrangement scheduling: number of parallel AOD move batches
**Kind:** P3 and P1. **Evidence: MODERATE** (widely stated as a limit; complexity mostly not stated formally).

- **Sources.**
  - Tan et al., "Enola", arXiv 2405.15095. https://arxiv.org/html/2405.15095 — **search snippet only.** It states that AOD rows and columns must keep their order, and it groups compatible moves by finding independent sets in a conflict graph.
  - Cheng and Liang, "Efficient AOD-Transport Compilation for Neutral-Atom Arrays", arXiv 2611.19994 (Nov 2026). https://arxiv.org/abs/2611.19994 — **abstract only.** It reports that existing compilers (PowerMove, ZAC) often "heavily serialize" transports because their placement ignores AOD compatibility. This is a direct statement that layout decides how much can move in parallel.
  - Nakaji et al., arXiv 2506.05536 — **snippet only.** Calls the minimum number of AOD moves a chromatic-number problem, which is NP-complete.
  - atommovr (Harle, Chen, Bao, Bernien, Quantum 10, 2177, 2026). https://quantum-journal.org/papers/q-2026-07-29-2177/ — **abstract page opened.** Derives lower bounds on time-optimal rearrangement and says open-source benchmarking code has been lacking.
  - ATLAS (Savola and Paler), arXiv 2511.16303 — **abstract opened.** Move count grows as M^0.55; per-move loss is swept from 0 to 0.05.
- **Cost measure.** Number of parallel AOD moves or Rydberg stages, total transport time, and atom loss. Wang et al., arXiv 2210.10364 (abstract opened), give a "Tetris" method with about L moves for an L × L target.
- **Best current approach.** Heuristics: greedy maximal independent sets, Hungarian-algorithm assignment, Tetris-style row/column sweeps. Optimal scheduling is not established.
- **Real constraints.** Order preservation, finite acceleration, about 60 µs per trap transfer, atom loss on each move, and loading that is random each shot so the plan must be computed in real time (FPGA-based in Wang et al.).
- **Who cares.** Assembly time and moves during computation limit array size and how fast the machine can repeat cycles. Being able to assemble arrays of thousands of sites is cited as not yet achieved.

### Finding 3. Cross-referenced and broadcast-addressed digital microfluidic chips: concurrent droplet moves under row/column electrode addressing
**Kind:** P2 and P1. **Evidence: MODERATE that it was real; WEAK that it is still a live bottleneck.**

- **Sources.**
  - Xiao and Young, IEEE TCAD 2011. https://webarchive.lib.cuhk.edu.hk/20210407140955mp_/http:/www.cse.cuhk.edu.hk/~fyyoung/paper/tcad11_biochip.pdf
  - Xiao and Young, CrossRouter, ASP-DAC 2010.
  - Xu and Chakrabarty, broadcast addressing, DAC 2008, and a cross-referencing method in TCAD 2008.
  - Huang, Ho, Chakrabarty, TCAD 2011. https://experts.illinois.edu/en/publications/reliability-oriented-broadcast-electrode-addressing-for-pin-const/
  - **All seen as search snippets only.**
- **What the snippets say.** Cross-referencing (an m × n array driven by m + n pins) is prone to unintended droplet movement when several droplets move at once. Broadcast addressing (electrodes sharing a pin) causes extra, unwanted actuations, which hurt reliability and waste power.
- **Cost measure.** Number of droplet-manipulation time steps (assay completion time), number of control pins, and number of redundant actuations.
- **Best approach.** Graph colouring, clique partitioning, ILP and matching heuristics. The underlying problems are NP-hard in general.
- **Constraints.** Fluidic constraints keep droplets apart so they do not merge accidentally, and electrodes degrade with repeated actuation.
- **Who cares.** Mostly academic EDA work from 2007–2013. Active-matrix TFT electrowetting chips with per-electrode control have largely removed the problem in commercial devices (one arXiv paper notes the active-matrix scheme avoids it). So the problem is real but has mostly been engineered away.

### Finding 4. Passive-matrix OLED multi-line addressing / total matrix addressing: a nonnegative factorization of the image into row-by-column subframes
**Kind:** P1 and P2. **Evidence: WEAK–MODERATE.**

- **Sources.** Cambridge Display Technology patents, e.g. US 7,953,682 (Smith, Routley, Foden) and US 8,237,638. https://patents.google.com/patent/US7953682 — **search snippets only.**
- **What the snippets say.** Each subframe is one row vector times one column vector. Factorizing the image lowers peak pixel drive, and OLED lifetime falls with drive raised to a power of about 1–2.
- **Cost measure.** Peak drive, lifetime and power, rather than a count of operations; the number of subframes is a budget.
- **Best approach.** Iterative nonnegative matrix factorization, a heuristic.
- **Constraints.** Real-time computation per frame, grey levels, nonnegative drive only.
- **Who cares.** Passive-matrix OLED is a small, shrinking niche. I found no recent statement that the problem is open.

### Finding 5. Scan-test compression: linear-decompressor dependencies limit which test bits can be set
**Kind:** P2 and P3. **Evidence: MODERATE that it is real; not framed as unsolved.**

- **Sources.** Patent background sections found by search (USPTO 10963612, 10476740, 7823034 and others) — **snippets only.**
- **What they say.**
  - Only about 1–5 % of test bits are "care bits" that must have specific values.
  - Every scan cell's value is a linear function of the decompressor inputs, so each care bit adds one equation. Care bits clustered in the same shift cycle can make the system unsolvable (an "encoding failure").
  - Chains that share scan inputs create structural dependencies. These force extra "top-off" patterns and reduce coverage.
- **Cost measure.** Pattern count × shift cycles, i.e. tester time, which costs real money.
- **Best approach.** Mature commercial tools (EDT-style) with heuristic chain and decompressor design.
- **Note.** This is real money, but practitioners treat it as engineering tuning rather than an open problem.

### Considered and dropped
- **Global Mølmer–Sørensen gate counts** (Maslov and Nam 2018; van de Wetering, NJP 2021, arXiv 2012.09061, snippet only): Clifford circuits need at most 6n−8 targeted global gates, and the general lower bounds are loose. This is theoretical. Commercial ion-trap machines now mostly use individually addressed gates. WEAK.
- **March tests for memory BIST:** minimum test lengths for the standard fault models are largely known and generated automatically. I saw no claim that the problem is open.
- **Charlieplexing, phased-array calibration, superconducting frequency crowding / multiplexed lines, MEMS and DMD sequencing:** I found no stated problem of minimising an operation count. Frequency crowding is about allocating frequencies, not counting operations.

### Bottom line
**Best bet: Finding 1.** It is the most real and least solved. Practitioners state the cost (number of AOD activations or rectangles). The forced side effect is built in: every row-column crossing is hit. The problem has been proven NP-hard in two recent primary sources, it is solved only exactly on small instances or heuristically, and layout (placement) is acknowledged to decide how much can be done in parallel (Finding 2).

**Question for a practitioner:** "On real compiled circuits, how many AOD activations or pulse rectangles does a stage actually take compared with the lower bound? And is that gap, rather than the transfer time, loss per move or the order-preservation constraint, what limits your cycle time?"

