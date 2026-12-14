# Salem sets from finite pattern avoidance

14 December 2026 · Internal research draft · [Manuscript](Salem.tex) · [Superbee study](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/avoidance.md) · [Frozen starting point](https://github.com/mikec-ai/fingerboard-game/tree/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/problem)

The first question asks whether an avoiding set can be as large in Fourier dimension as in Hausdorff dimension. The second asks whether a Salem set of dimension one can exclude any prescribed finite list of convex equations, even with irrational weights. The common step is to find many digits that continue to work after **every** cyclic translation, allowing arbitrary positions inside the retained intervals. One can then choose translations independently in different parents.

## What to review

| Claim in the draft | Reason to check it | Location |
| --- | --- | --- |
| Equality and attainment for approximate progressions | A single near-optimal finite set suffices at any subcritical exponent. The limiting example requires slowly growing bases. | Theorem 1 and §§2–3, [Fraser–Shmerkin–Yavicoli 4.2](https://arxiv.org/pdf/1910.10074#page=12) |
| Integer extremal growth at fixed tolerance | For 0 < ε < 1/2 the exponent is the same for strict and weak errors. At 1/6 for triples, the maximum is of order √N. | Theorem 1 and Corollary 7, [Fraser–Saito–Yu §6, unnumbered question](https://arxiv.org/pdf/1705.03335#page=8) |
| Full dimension for a finite list of real convex equations | Count possible residual vectors before projecting. Fix the finite alphabet before taking word powers so arbitrarily small nonzero spacings are harmless. | Theorem 2 and §4, [Liang–Pramanik after Theorem 1.10](https://arxiv.org/pdf/2006.10941#page=9) |
| A seven-window obstruction | Without a uniform width floor the two suprema can be 1/5 and log(2)/log(33). The family is countable with a fixed arity. | Theorem 8 and §5 |

All three comparisons to published questions refer to the preprints linked here. No claim concerns the small-tolerance deficit in Question 4.1, the Kakeya question, arbitrary signed equations or arbitrary countable coefficient lists. The seven-window example does not establish the smallest possible arity. No proof of priority or independent expert endorsement is implied.

## Reproduction

With Python 3.10 or later, run from this directory. All finite tests use the standard library. The Lean check additionally needs Git, Lean 4.19.0 and a clean mathlib checkout at `c44e0c8ee63ca166450922a373c7409c5d26b00b` with compiled dependencies. If preparing a fresh mathlib checkout, run `lake exe cache get` inside that pinned checkout first.

```sh
python3 -B verify.py
python3 -B verify.py --mathlib /path/to/mathlib4
```

The second command includes the first, then rebuilds six modules in an empty temporary directory. The baseline `Mask.lean` is read from the sibling validation study in the repository and supplied in `lean/` in the standalone archive. The script rejects compiler warnings or unexpected axioms and requires 22 reports. It changes the factor four in the final hypothesis to two in a temporary copy and expects this derivation to fail. That check says nothing about whether a different argument could prove the weaker hypothesis sufficient. See [reference output](verification.txt). The platform and Lean build string may differ.

For the manuscript run `pdflatex -halt-on-error Salem.tex` three times in a scratch copy with TeX Live and the packages listed at the top of the file. The PDF uses only TeX inputs, including the diagram. The review archive also contains the compiled PDF, source revision, dated research notes and a SHA-256 manifest. From inside the unpacked directory use `shasum -a 256 -c SHA256SUMS`.

### Formal boundary

* [Packing](lean/Packing.lean) selects a large residue class after removing points with missing witnesses on either side. Growth by four suffices where the frozen proof required eight.
* [Cyclic](lean/Cyclic.lean) controls the integer floor map, modulo operation, wrap cases and closed endpoints. Half-open cells for counting and closed cells for safety have different jobs.
* [Address](lean/Address.lean) proves the infinite first-split argument and realizes legal choices as points. These statements allow changing bases.
* [Transfer](lean/Transfer.lean) composes selection and geometry. [Windows](lean/Windows.lean) recenters unequal windows. Its final theorem `Avoidance.finite_transfer` selects before the window family is specified. For each qualifying missed template it bounds the digit count and proves full-tree nonemptiness and closed avoidance on every subtree at fixed base, with arbitrary shifts.

The module graph keeps the two counting and rotation arguments independent until transfer. A new selector can supply the same bracket and separation conditions. A generic group abstraction would lose distances at the wrap. Independent tests deliberately do their own arithmetic. Compactness and measure theory, packing exponents, the sphere and projection argument, and the seven-window separation are written proofs outside Lean.

### Falsification and review

| Script under `tests/` | What was checked |
| --- | --- |
| `selection.py` | 99,300 parameter cases, including 28 failures when shortening the modulus used to thin the representatives |
| `fixture.py` | 65,536 shift and endpoint choices across both sides of the wrap |
| `challenge.py` | Rational minimax error through 88,160 shifts. Dropping padding gives an exact progression. One-sided witnesses permit error 83/504 at tolerance 1/6. |
| `convex.py` | 68,920 nonzero projected residual vectors for simultaneous weights 1/2 and √2−1. Reducing the base permits a solution in the three closed cells starting at 0, 6504 and 15703. |
| `checks.py` | 16,282 window families and the earlier 17-window Fourier estimate |
| `arity.py` | 204,228 nonconstant triples by rotation class for the seven-window proof and its exact union bound |
| `fourier.py` | Common shifts within a level preserve resonances. The nondecaying frequencies for base four digits 0 and 2 are twice powers of four. Powers of four themselves give zeros. |

These are finite challenges. Six Astra assignments contributed independent review, cyclic geometry, finite counting, Fourier analysis, generalization and priority checks. After assembly, the referee reread all arguments, the scope reviewer rechecked §§3 and 5, and the priority reviewer rechecked §4 and the first-page claims. They reported no blocking error. Revisions clarified endpoints, quantifiers and the distinction between a single finite alphabet and arbitrarily many weights. The 17-window precursor is retained in the review archive for comparison. The authoritative current statements are in the manuscript. This is AI-assisted internal work with no outside submission or outreach.
