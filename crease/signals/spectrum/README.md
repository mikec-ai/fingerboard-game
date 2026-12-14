# Spectral multiplicity and decoding sums

[Superbee record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/weights/spectral.md) · [Research note](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-spectral-decoder-v1.pdf) · [Earlier construction](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-symmetric-square-v1.pdf)

Given the sum of two iid samples from an atomless measure, a decoder lists at most L unordered pairs. Write α(h) for the mass shared by the input law and its rotation by h. For any finite set H of rotations, the sum of α(h)² over H is at most L plus |H| times the probability of a miss. Including 0 and one nonzero h forces single-answer error at least α(h)²/2. The constant is sharp on the circle for general atomless laws. A separate compactness argument shows that infinitely many overlaps of mass at least δ imply an input restriction of mass at least δ with atomless conditional pairs. No density of the sum is needed here.

This constrains possible solutions to the [square case of Ryzhikov’s question](https://arxiv.org/pdf/2406.08409#page=8). The note gives no construction or impossibility theorem for exact recovery with an absolutely continuous sum. Priority has not been established.

## Rebuild and test

Use Python 3.10 or later, Git, elan and a compiled mathlib checkout at the exact revision below. For a fresh checkout run the first four commands outside this directory, then return here for the last command. A compiled checkout suffices without a network connection.

```sh
git clone https://github.com/leanprover-community/mathlib4.git mathlib4
git -C mathlib4 checkout --detach c44e0c8ee63ca166450922a373c7409c5d26b00b
(cd mathlib4 && lake exe cache get)
export MATHLIB="$(cd mathlib4 && pwd)"
python3 verify.py --mathlib "$MATHLIB"
```

The verifier checks the pinned revision and tracked files, uses Lean 4.19.0 from that checkout and compiles in a fresh temporary directory. Audit imports only the external prerequisites into a clean environment for a second kernel replay of all local safe declarations. It rejects new axioms, partial or unsafe theorem entries and transitive dependencies outside propext, Classical.choice and Quot.sound. The 308 safe declarations include 222 theorem entries, including private and generated facts. The 96 excluded entries are implementation code. These counts are bookkeeping for replay. They do not count independent mathematical results.

The last stage confirms failure of proofs after three isolated mutations to the carry sign, plan delay and factor two. The script also runs both Python checks. Standalone finite tests need only Python with assertions enabled.

```sh
python3 tests/controls.py
python3 tests/trellis.py
```

To typeset the note, run pdflatex twice on Spectral-Decoder.tex with a TeX Live installation. The archive supplies the built PDF and a reference transcript.

## Claim map

| Source | What the kernel checks |
| --- | --- |
| lean/Overlap.lean | Atomless iid product, measurable list-hit set, almost sure separation under finitely many opposite shifts, the translated mass bound and list inequality. The submeasures are arbitrary and dominated in both positions. |
| lean/Rare.lean | Finite superlevel sets and countable positive overlaps under finite-list approximation. Single-answer bound with any admissible common submeasure. |
| lean/PairCode.lean, lean/Recognize.lean | Modular division, one correction, a common outgoing bit, recognition against a boundary competitor. |
| lean/Parameters.lean, lean/Alphabet.lean | Guard inequalities from the construction and simultaneous parameters for all distinct pairs in an arbitrarily large finite alphabet. |
| lean/Delay.lean, lean/Count.lean, lean/Seeds.lean | Fixed delayed plan, encoding every safe stream, agreement up to the last symbol, four-prefix bound, uniqueness, finite telescoping and seed alignment under the explicit first-table and protection hypotheses. |
| lean/Cut.lean | A concrete two-level collision with distinct second tables. Both coordinates differ at the first level, so a rule with immediate feedback could choose the differing second labels. |
| lean/Audit.lean | Dependency audit and replay driver. |

**Written bridges.** Taking the maximum common measure, atom enumeration by quantiles, compactness and equivalence of restrictions, the sharpness examples, dyadic precision theorem, real tail bounds, window construction, geometric and spectral conclusions are written arguments. The Lean stream statements start with supplied delayed plans and legal carries. They do not construct random paths or use a formalization of spectral theory.

**Finite controls.** The tree-code test orients lifts by distinct tags, excluding equal finite tags. Weighted tests compare true integer posterior scores with the strongest finite subset of rotations of each size. The small carry grid enumerates possible pairs directly and tests the conclusion at toy parameters. It does not instantiate the large-scale hypotheses. The trellis and series checks are described in the [exploration record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/weights/spectral-explore.md).
