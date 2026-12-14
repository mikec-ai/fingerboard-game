# Entropy and the cost of folding a binary word

This anonymous technical manuscript accompanies the strict worst-case manuscript. The proofs use standard probability, entropy and dimension results cited in the manuscript.

## Build and test

From this directory, with pdfLaTeX and Python 3.9 or later, use a temporary output directory.

```sh
out=$(mktemp -d)
pdflatex -halt-on-error -output-directory="$out" Study020.tex
pdflatex -halt-on-error -output-directory="$out" Study020.tex
python3 -B normal.py
```

The Python check runs all 888 nonempty stage prefixes at widths 2 through 6 and 216 deterministic probes at widths 7 and 8. A full width-8 stage has 2,560 sites, 244 paid strict turns and 8,164 contacts. These are counts for this particular program. No finite optimality is claimed.

The generator's output is a list of phases of right-to-left turns described by axis and sense. The interpreter starts each phase flat, preserves memory, recomputes crossings directly and tests for exterior marks on both rays. It knows nothing about columns or dyadic classes. After the first turn the positions on each exterior ray decrease monotonically by one per site, and the endpoint checks keep all later hinges strictly above those rays.

The check rejects two tempting changes. For width 2 the simpler second guard equal to the complement of the second binary digit fails at site 10. The odd rows' setup overwrites the even rows' predecessors. Reversing the last split sense in that stage damages exactly sites 6 and 14. The valuation and two exceptional repairs in Section 6 account for these effects.

## Proof boundaries

* The pinned [Lean development](https://github.com/mikec-ai/fingerboard-game/tree/fefddb29c589450620eca4fc7aa881c3d3e6a7da/crease/entropy) proves the minimum-cost law for stationary ergodic binary sources in the carried-tip model, including the independent description of the interpreter. Its finite code theorem, formal selection and dictionary converse differ from the written proof.
* The uniform empirical entropy bound for every fixed alignment, constructive and finite-state dimension comparisons, stationary mixture corollary and both normal-sequence examples are hand arguments. They have no Lean certification here. The Python tests check only the short-program construction in Section 6. The computable hard sequence in Section 7 uses an elementary cylinder argument and potentially exhaustive search. It gives no efficient construction.
* The proof makes no claim of a strict upper source law, physical clearance, priority or speed of finding an optimal program.

## Architecture handoff

The manuscript adds no dependency to either Lean layer. The print rule, free resets, last-write memory and exterior check agree with the primitive formulation. The formal geometry consumes integer lengths satisfying the Kraft inequality. Its probability proof consumes the sliding-price bound. Keep that interface when testing a new stationary law or replacing the writer. A stricter writer needs a new proof covering tip contact. For a new planner the phase interface already suffices for the interpreter, but one using both directions would also need the second exterior-ray check after left-to-right turns.

The normal-sequence test deliberately retains a separate position interpreter. Reusing a solver's peak or guard logic could hide the failure at site 10. No common planning library or additional proof-audit wrapper is needed. Revisit abstraction only when a second executable planner needs the same interface.

## Replaying the archived theorem

The file replay.sh is the entry point supplied alongside the exported proof snapshot under Study020 in the review archive. It needs the adjacent crease directory from that snapshot. It requests all 15 release checkpoints in one run. The Python verifier and local proof inputs are from the pinned lab commit. The development depends on Lean 4.19.0 and the specific Mathlib 4.19.0 revision checked by the verifier. The earlier two-page guide is retained in the snapshot as Result.tex. The full companion paper here is Study020.tex.
