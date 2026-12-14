# Exact certificates for crossed-row neutral-atom pickups

**14 December 2026 · Crease / Signals.** All 161 retrievable instances of the published AOD-Cover benchmark have independently checked minimum activation counts. They include **32 published timeouts**, with all 20 of the largest 17 × 18 matrices. The authors' best known feasible counts were already optimal in every retrievable case. This contribution establishes optimality. It saves no activations relative to those incumbents.

[Results and encoded matrices](results.csv) · [Compressed certificates](evidence.zip) · [Independent verifier](verify.py) · [Same-host check](paired.csv)

## What was tested

[Decataldo, Bianchini and Santi, Definitions 1–3 and Table 1](https://ceur-ws.org/Vol-4269/paper47.pdf) model crossed acousto-optic deflector (AOD) pickups using an array of cells. A 1 must be covered at least once. A 0 must never be touched. An empty cell, coded −1, has no constraints. Pay one activation to select arbitrary nonempty sets of rows and columns, hitting the full Cartesian product. Overlap is allowed. The goal is the minimum number of activations.

Their public [data snapshot](https://github.com/fradeca01/Min-AOD-cover/tree/2b395db866e8517cf50a978849065cb9cdb01e87) contains 180 result records in [results_all.csv](https://github.com/fradeca01/Min-AOD-cover/blob/2b395db866e8517cf50a978849065cb9cdb01e87/results_all.csv), but just one of the 20 matrices of size 255. We excluded the missing 19. We used the supplied numeric facts, preserving orientation. For example, the largest files declare 17 rows and 18 columns. The authors’ runner records the last objective in its optimum field even on a timeout. We treated this as a comparison value after solving. The optimization program never reads the authors' results.

| Cells | Available | Original certified | Original timeout | Certified here | Range of optima |
|---:|---:|---:|---:|---:|---:|
| 25 | 20 | 20 | 0 | 20 | 2–5 |
| 35 | 20 | 20 | 0 | 20 | 3–5 |
| 64 | 20 | 20 | 0 | 20 | 4–6 |
| 100 | 20 | 20 | 0 | 20 | 5–7 |
| 130 | 20 | 20 | 0 | 20 | 6–8 |
| 160 | 20 | 19 | 1 | 20 | 7–9 |
| 225 | 20 | 9 | 11 | 20 | 8–11 |
| 255 | 1 | 1 | 0 | 1 | 8 |
| 306 | 20 | 0 | 20 | 20 | 10–13 |
| **Total** | **161** | **129** | **32** | **161** | |

The original comparison used Clingo 5.6.2 and a 1,200 second limit on Intel hardware. A separate matched control on an Apple M4 Max used a fresh process for each method and each of the 20 largest files, alternating which method ran first. Both received three seconds of wall time including interpreter startup. The original [encoding](https://github.com/fradeca01/Min-AOD-cover/blob/2b395db866e8517cf50a978849065cb9cdb01e87/cover_clean.lp) had to report a proved optimum. Our process had to emit the cover and the full integer certificate, which was checked outside the time limit. The candidate produced five proofs within that deadline (006, 008, 013, 015, 016). Clingo produced zero. Neither finished the other fifteen. Single short trials are sensitive to machine load. These figures are evidence of computational tractability on a particular benchmark.

## What transferred

The [earlier graph study](../../synthesis/guards.md) asked which choices may be combined freely. Here two required cells are incompatible if either opposite corner is forbidden. Pairwise compatibility of a set of required cells is **sufficient** for a single activation. Any crossing of a represented row with a represented column is witnessed by a pair of the set's cells, possibly the same cell. Taking the entire rectangle therefore introduces no forbidden corner. A feasible cover partitions the demands by assigning each to one covering activation, giving a coloring of this incompatibility graph. A coloring conversely gives a cover. It need not partition the actual illuminated cells.

We used the equivalent rectangle optimization directly. Maximal biclique enumeration and covering have precedents including [role mining](https://arxiv.org/abs/2407.15278) and [mixed integer formulations](https://optimization-online.org/wp-content/uploads/2024/07/Compact_MIP_Formulations_for_the_Minimum_Biclique_Cover_Problem_HV.pdf). The AOD paper itself proposes integer programming in §5.1. Our benchmark result draws on that suggestion and existing algorithms. We make no algorithmic priority claim, and the folding reflection geometry did not enter the proof.

1. For each row record its permitted columns. Generate distinct nonempty intersections of those sets. For each intersection take every row that admits all its columns. This includes a superset of every valid activation. Extra 1s are harmless. In the largest batch there were just 597–2,110 such choices per matrix, out of 34,359,345,153 nonempty pairs of subsets before feasibility tests.
2. A demand can be dropped if every way of satisfying another remaining demand also satisfies it. A candidate can be dropped if a retained candidate covers a superset of its remaining demands. Break ties consistently and repeat. Solve the resulting binary set cover with the SciPy interface to HiGHS. This provides a proposed upper witness. Its optimality flag is never used as a proof.
3. Check all proposed activations against the original demands. For the lower bound choose a subset of demand points and rule out covering even those with one fewer activation. The checker obtains its own candidate set by enumerating **all** subsets of columns, taking all permitted rows and re-extending columns, then projecting to those points and retaining inclusion-maximal patterns.

### Integer proof of impossibility

At a node with k activations left assign nonnegative integer weights to the remaining points. Let W be the total and U the maximum weight hit by any legal activation. If W > kU we are done. Otherwise pick a remaining point. In any feasible solution one activation covers it, and the weight of that activation must be at least W−(k−1)U. Check every candidate satisfying both conditions. A child proves impossibility after deleting its hit points and decrementing k. A child covering a superset of the same remaining points also refutes the smaller choice, since adding obligations cannot help. This proves the root claim by induction. There is no assumed disjointness.

The generator uses LP dual values to suggest weights, multiplied by 100,000 and rounded. The verifier recomputes all inequalities from the integers. It bounds the number of entries by 400 and each weight by 10⁸, so the CSR integer sums fit in signed 64-bit arithmetic. No solver library or floating-point comparison is needed for this verification. The independent verifier accepted 54,279 tree nodes across 161 matrices. In the largest batch, file 006 needed a single inequality, while 009 needed 23,571 nodes.

### Negative controls

We exhaustively checked the reduced optimum against enumeration of all 49 nonempty row-column selections on every one of the 19,683 ternary 3 × 3 matrices. The verifier's projected candidates agreed with the solver on each nonempty demand set. Requiring disjointness on 1s changes the answer on 54 inputs. Treating empty cells as forbidden changes it on 5,268. For example, the two overlapping 2 × 2 selections in the following matrix cover all 1s in two activations. Banning overlap takes three. Reading the star as empty is essential in the second example, where one action suffices instead of two.

~~~text
* 0 1       * * *
0 1 1       * * 1
1 1 1       * 1 *
~~~

We also removed an activation, deliberately hit a forbidden cell, collapsed a needed branch into a leaf, dropped all children at a required split, increased the purported impossibility budget, and erased a leaf's weights. The verifier rejected all six.

## Reproduction

From this directory, the offline check needs Python 3.12 with NumPy 2.3.5 and SciPy 1.17.0, the versions tested. Run Python with assertions enabled. The controls and optimizer additionally require highspy 1.16.1.

~~~sh
python3 -B package.py
python3 -B controls.py
~~~

The CSV includes normalized numeric inputs. Each row is a base-three integer, least significant digit first, with the digit equal to the signed cell value plus one. The archive contains XZ-compressed JSON certificates indexed by the original basename. Each pair in activations represents bit masks of rows and columns with bit 0 for index 0. The points list is zero-based. Every node lists its weight vector, optionally followed by a pivot and a list of candidate-mask and child pairs. The original source file SHA-256 is included. For an independent raw input check and a complete new generation, use an empty scratch directory.

~~~sh
scratch=$(mktemp -d)
git clone https://github.com/fradeca01/Min-AOD-cover.git "$scratch/source"
git -C "$scratch/source" checkout --detach 2b395db866e8517cf50a978849065cb9cdb01e87
python3 -B package.py --source "$scratch/source"
python3 -B solve.py "$scratch/source" "$scratch/certs" --jobs 5
python3 -B verify.py "$scratch/source" "$scratch/certs"
~~~

To rerun the matched control, install clingo==5.6.2 in a separate Python 3.11 environment and point the second argument at that environment's interpreter.

~~~sh
python3 -B compare.py "$scratch/source" /path/to/clingo-environment/bin/python
~~~

The saved generation run used five parallel processes, with a 60-second MIP phase limit except eight seconds for 17x18_009 during development. That exception stopped the MIP early at an unproved incumbent of 10. The separate integer certificate subsequently proved it optimal. The clean generator gives every MIP up to 300 seconds to find a candidate. Rerunning 17x18_009 with this uniform setting produced the identical compressed certificate in 360.17 seconds, of which 184.34 seconds were spent on the MIP. Its SHA-256 is 37f2167f2cf58f30337bc587ddffb8f6db7afaa972df2f46e3eccf11afcba732. The median largest-batch generation time in the saved run was 7.89 seconds, with a maximum of 160.25 seconds. These are diagnostic times from an exploratory run. The recorded setup, MIP and total times are seconds per instance, including certificate search in total but excluding process startup, archive compression and independent verification. Full proof files can vary with the LP basis and optimization version. The meaningful repeatability requirement is acceptance of a proof at the same optimum. The solver is a benchmark implementation for these nonempty input instances. Its enumeration is exponential and can be impractical for larger matrices. An absent witness, timeout or failure to construct the lower tree yields no conclusion.

## Decision

The static pickup benchmark has a reproducible new set of certificates. The next test, if real compiler traces become available, is to compare stage-by-stage pickup counts and runtime against an existing compiler under identical occupancy and transfer constraints. No position update, collision, reordering, motion duration, thermal or error cost was tested here. These matrices are synthetic. Nothing in this test establishes a quantum hardware improvement.
