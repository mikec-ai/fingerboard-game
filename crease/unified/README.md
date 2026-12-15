# One bit of history

[Paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-026-57ba32f.pdf) · [Interactive example](Tags.html) · [Manuscript source](History.tex) · [Kernel replay](replay.txt) · [Study log and reviews](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-026.md)

Open `Tags.html` locally. The two pairs 00 + 11 and 01 + 10 have the same sum in every column. Give each sender one extra bit answering “Did your message begin with 11?” The totals now differ. A later digit can ask about a different prefix. The schedule eventually tests every finite prefix, spending one bit at a time. Computing that bit can require reading many earlier digits.

## What transfers

Take any finite family of integer matrices with row sums zero. A solution to one matrix is **balanced** if the columns at every equal value sum to the zero vector. All rows in a matrix act on one tuple. Each matrix in a family is a separate test. Repeated values are allowed.

Let r(N) be the largest size of a subset of {0,…,N−1} on which every solution is balanced. Write D for the limsup of log r(N) / log N. There is one compact set in [0,1] satisfying the same tests, of Hausdorff dimension D, with one full-support probability measure giving Fourier decay of order s/2 for every 0 ≤ s < D. For real coefficients the finite test uses a residual of magnitude at least one in some row for each unbalanced tuple. A common bound on absolute row sums suffices, even for an infinite family.

| Result in namespace `Crease.Transfer` | Where to read |
| --- | --- |
| `integer_systems` and `real_systems` | [Systems](Systems.lean), [finite maximum and limsup](PrimeRate.lean), [SalemCarrier](Transfer.lean), [integral](MomentIntegral.lean) |
| `sidon_transfer` gives dimension 1/2. Equal pair sums force an unordered match, including repetitions. | [Theorem](SidonTransfer.lean), [permutation convention](Specialize.lean) |
| `rational_spectrum` gives an ordinary finite rate limit and a compact example for each 1 ≤ r ≤ h ≤ p, p prime. The rank-r map recovers all h ordered inputs at dimension r/h. | [Theorem](Spectrum.lean), [finite counts](ValuationCount.lean) |
| `order_iff` characterizes the obstruction to low-order projection tests by alternating blocks of columns. | [Criterion](SparseOrder.lean) |

**Proof map.** [One bit](TagBit.lean) and [recovery](Recovery.lean) separate the arithmetic from the analytic argument. The [path law](MatrixLaw.lean) fixes the measure. [Finite moments](MomentFinite.lean) average independent grid entries indexed by earlier fresh symbols. [Selection](TagSelection.lean), [continuity](MomentContinuity.lean) and a [frequency mesh](Mesh.lean) give one table for all subcritical powers. The [transfer](Transfer.lean) combines these with the dimension bounds.

**Limits.** Lean proves the Hausdorff dimension and decay witness explicitly. Identifying the numerical Fourier dimension uses the standard Fourier energy inequality in the paper. The upper bound for arbitrary competing sets in the paired examples, the general Bₕ application and the adaptive query argument are written proofs. The general converse remains open. There is no endpoint decay claim. This is an internally reviewed draft. See [Cruz, Theorem 2 and Question 1](https://arxiv.org/abs/2411.06302) for related work. We make no claim of priority.

## Reproduce

Run from the repository or extracted archive root. The proof needs Python 3.10+, Git, Lean and Lake 4.19.0, and a clean Mathlib checkout at `c44e0c8ee63ca166450922a373c7409c5d26b00b`. With elan installed, prepare the dependency once, or use an existing checkout with compiled dependencies.

```sh
git clone --depth 1 --branch v4.19.0 https://github.com/leanprover-community/mathlib4.git mathlib4
(cd mathlib4 && lake exe cache get)
sh crease/unified/verify.sh --mathlib "$PWD/mathlib4" --jobs 3
```

The wrapper stages only the modules here and [Wave](../balance/Wave.lean) in a temporary directory. The [verifier](../balance/verify.py) checks the pin and toolchain, compiles from source, requires the named theorems locally and replays the local declarations in a fresh Lean environment. The report for proof revision `57ba32f` covers 47 modules and 358 safe declarations including 284 theorems. Its axiom list is `propext`, `Classical.choice`, `Quot.sound`. The figures include the shared module.

The finite controls need only the Python standard library. Run with assertions enabled.

```sh
python3 -B crease/unified/check_systems.py
python3 -B crease/unified/systems_memory.py
python3 -B crease/unified/check_moments.py
python3 -B crease/unified/converse.py
```

These check collisions, restricted memory, exact finite moments and modular rank. They include broken variants to expose errors that positive examples alone would miss. They do not test asymptotic statements.

Optional browser checks use Node 24, Playwright and Chromium. Rebuilding the paper takes pdfLaTeX with the packages listed in [History.tex](History.tex).

```sh
npm ci --ignore-scripts
CHROMIUM=/usr/bin/chromium node crease/unified/check-tags.mjs
(cd crease/unified && pdflatex -halt-on-error History.tex && pdflatex -halt-on-error History.tex)
```
