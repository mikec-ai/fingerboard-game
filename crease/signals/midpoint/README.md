# Common midpoints inside arbitrary sets

14 December 2026 · Crease / Signals · [Worked examples](index.html) · [Pattern manuscript](Patterns.tex) · [Selection audit](review/README.md) · [Progressions](applications/README.md) · [Folding costs](constant/README.md)

A fold needs many correct pairs at the same midpoint. Can we pick their distances as well? The [previous height proof](../height/height.tex) needed a close group and a far group. Lean now checks both that selection and the recursive placement of sites. A further argument gives approximate copies of prescribed symmetric patterns with exact opposite sums in integer lattices.

## What to read first

**For the folding question** read [Radii.lean](Radii.lean) and [Tree.lean](review/Tree.lean). For a nonempty set of density α in W consecutive integers, put L = 2²⁹. If W ≥ 2¹⁶(2/α)^(2L), some scale S ≥ W(α/2)^(2L) gives one integer or half-integer midpoint and at least 2⁻²⁷ α² S distinct radii in *each* of [0.10S,0.11S] and [0.80S,0.90S]. The first theorem uses n = 2S, v = twice the midpoint and doubled radii, with no floating-point comparisons. The second produces 4ᵈ sites with the two translations, symmetry, extreme positions and separation guards needed by the earlier folding proof. It does not model motion, paid turns or layers.

**For a different application** see [Patterns.tex](Patterns.tex). For a fixed centrally symmetric shape with the center excluded, in any fixed dimension, the written proof gives a polynomial bound in the number of colors for a one-color approximate copy on the integer lattice, preserving orientation and every opposite sum exactly. Requiring its own midpoint to be in that color too permits superpolynomial counterexamples. The one-dimensional version concerns [approximate arithmetic progressions](applications/README.md). The threshold is enormous. This is an extension of a published problem with extra constraints, with no claim of priority or of settling an existing conjecture.

**For the sharp coefficient** see the [background obstruction](constant/README.md), [sufficient height](constant/upper.md) and [signed-tail obstruction](review/README.md). For n sites let L = log₂ n in those notes. At height C L, painting a separately decodable, uniform-sign background before corrections, as in Study 019, costs almost all targets at least (1 + 4/C − o(1)) n/L under the stated hypotheses. No conclusion of that form is established for unrestricted planners. The written upper bound attains coefficient one when R/(L · 2^(log* L)) tends to infinity. Here log* counts binary logarithms until the argument is at most one. The unrestricted fixed-C question remains open.

## Formal dependencies

| Verified in Lean | Source |
|---|---|
| Equal-sum energy, mixed sets, interval bounds | [Energy](Energy.lean) |
| Separated distances, counting the enlarged region | [Bands](Bands.lean), [Boundary](review/Boundary.lean), [Count](Count.lean) |
| Extracting a common sum and iterating true subwindows | [Extract](Extract.lean), [Scales](review/Scales.lean), [Select](Select.lean) |
| Distinct radii, original density and scale guarantees | [Radii](Radii.lean) |
| Recursion, symmetry, spacing and rounding of a size budget | [Tree](review/Tree.lean) |
| Pointwise complex inequality for four auxiliary relations, factor 64 | [Transport](Transport.lean) |
| Conditional finite-matrix variance and retained sums | [Variance](applications/Variance.lean) |

[Transport.md](review/Transport.md) gives an independent phase-based derivation with factor 256. The stronger formal version uses a polynomial cancellation identity, including when some inputs vanish. The Fourier averaging, pattern theorem, coloring obstruction, physical interpretation of the placement trees, full capped folding bound and leading-constant analysis remain hand proofs. The separate uncapped [Study 019](../height/paper/README.md) has its own Lean proof. The carried-tip model of Study 020 is outside this work.

## Clean reproduction

Use Python 3.11+, Git and Lean 4.26.0 through elan. From this directory the first command creates a new directory in temporary storage. It fetches [Mathlib v4.26.0](https://github.com/leanprover-community/mathlib4/tree/2df2f0150c275ad53cb3c90f7c98ec15a56a1a67), its dependencies and selected cached modules. The second check illustrates reuse.

~~~sh
tmp=$(mktemp -d)
python3 -B verify.py --prepare --mathlib "$tmp/mathlib" --out "$tmp/first"
python3 -B verify.py --mathlib "$tmp/mathlib" --out "$tmp/second"
cmp "$tmp/first/report.txt" "$tmp/second/report.txt"
~~~

[verify.py](verify.py) checks the pinned source revisions and [manifest](sources.sha256) and builds fresh local modules with warnings treated as errors. [Replay.lean](Replay.lean) checks every local theorem including private helpers and replays the safe declarations over fresh external imports. The compiler and installed Mathlib objects are trusted dependencies. Reference results with this toolchain are 11 modules, 267 safe declarations replayed, no omitted declarations, 213 theorems and only propext, Classical.choice and Quot.sound. A single changed source comment was rejected by the snapshot check.

All of the following tests use the Python standard library. The two geometry scripts also read the earlier independent checks in the parent signals directory. Run without optimization so assertions remain active.

~~~sh
python3 -B review/probes.py
python3 -B review/tails.py
python3 -B review/transport.py
python3 -B applications/check.py
python3 -B constant/barrier.py
python3 -B constant/groups.py
~~~

Use two passes of pdflatex on Patterns.tex with a full TeX Live installation. The interactive page is self-contained. It can be opened directly from a local file.

## Questions for independent review

1. Can the proof of the fixed-orientation bound be shortened, or derived directly from an earlier result on approximate configurations? The exact equalities need to survive any reduction.
2. Can an integrated writer avoid low-information initialization and reach leading coefficient one under some fixed logarithmic height cap?
3. Can the geometry and counting of strict phases be formalized against the existing movement rules? The present tree certificate supplies the input to that step.
