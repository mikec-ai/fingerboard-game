# Every binary word with all layers

**Later review.** [A new argument](referee.md) proposes coefficient 1. [Lean cost accounting](AllCost.md) now covers part of the original method. The remainder records the earlier draft.

**Research draft · 14 December 2026.** The [seven-page argument](all-words.tex) gives a deterministic polynomial-time construction for every length-n binary mountain/valley word. Under the strict whole-side, end-free rule with free complete resets, the worst-case minimum F satisfies

    (1 − o(1)) n / log₂ n ≤ F(n) ≤ (1.8 + o(1)) n / log₂ n.

The [journal version of Cardinal et al.](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) asks after Theorem 4 whether the all-layer model permits the same upper bound they obtain with some layers and reverse unfolding. This draft proposes an affirmative answer and a smaller upper coefficient. It assumes ideal zero thickness, integral positions, no exterior bends, no old tip at any subsequent axis in a phase, and the last sign at each site survives. Complete resets are the only unfolding used. The exact leading constant, an explicit polynomial-time generator of worst-order hard words and external review are still open. No publication priority is asserted.

## How to challenge it

**Check geometry first.** Set centers 25, 73, 121 and 169. Fold the right side over the left successively at 97, 49, 25, 23, 17 and 5. The first three folds create seven bends. The next three have offsets 2, 8 and 20 from 25. Each one reaches four requested sites left of the centers and four opposite signs right of them. The requested sites are all 2 modulo 3. Every setup or mirror site is in a different residue class. Step through the [interactive example](Six-Turns.html) or check every prefix with all-check.py. Equal consecutive jumps can cause forbidden tip contact. See also the [Lean geometry](AllPacket.lean).

**Check coverage next.** In each subproblem write the majority sign in each of two lanes, 2 and 5 modulo 6. Group remaining minority indices into translates of a Hilbert cube, a set of subset sums of well-separated shifts. Find shifts by retaining a dense cell and pairing it with distant translates. If too many points concentrate nearby, move to that dense cell and start again there. A declining bound on negative log density pays for such moves. Keep enough final bases to choose many offsets with strictly increasing jumps. The paid turns of the tail then each fix a whole cube. Recursing on the other two classes leaves those sites untouched.

**Check cost last.** Count one turn per offset plus d+1 setup turns for d shifts. A proposed shortcut that counted several offsets as one turn failed. The integral in section 5 prices each batch as the remaining density decreases. Section 6 includes rounding to powers of two. The [independent internal review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/all/review.md) records how weaker arguments failed. See the [original hard-word problem](HARD.md) for the distinction between an upper bound for every word and an efficient way to select one hard word.

## What runs

From crease/signals, or the extracted standalone package, use Python 3.10+ with NumPy for the compression tests. The fold compiler and interpreter use only the standard library. Lean 4.19.0 with Std suffices for the geometry. The longer test may take several minutes.

```sh
sh check-all.sh
sh check-all.sh --long
lean +leanprover/lean4:v4.19.0 AllPacket.lean
pdflatex -interaction=nonstopmode -halt-on-error all-words.tex
pdflatex -interaction=nonstopmode -halt-on-error all-words.tex
```

A phase is a list of (world axis, moving side, face-up sense) triples. Reset completely between phases. An empty word needs no phases.

```python
from allfold import compile_word
from runpy import run_path
word = "MMVMVVMVMMVVMMV"
stats = {}
program = compile_word(word, stats=stats)
replay = run_path("all-audit.py")["replay"]
assert replay(word, program) == sum(map(len, program))
print(program, stats)
```

| Policy | Purpose |
|---|---|
| base | Greedily tile by perfect halving phases, take the majority orientation per axis, then repair individually. An executable strict comparison inspired by the classic halving bound. |
| cube | Finite schedule with optional depth, tails and cells parameters. |
| fast | One shift by default, three pivot choices and local halving for subproblems below 2,048. |
| proof | Section 2 parameters with singleton fallback at small sizes. The asymptotic proof applies here. |
| auto | Return the shortest of these four emitted witnesses. Statistics refer to the selected witness. A tie keeps the earlier candidate in the order base, fast, cube, proof. |

### Replayed results

| Input | Halving | Tuned | Cube | Proof parameters |
|---|---:|---:|---:|---:|
| 65,536, uniform | 32,784 | 8,067 | 8,495 | 9,007 |
| 65,536, Thue–Morse | 32,783 | 26,853 | 34,512 | 35,872 |
| 65,536, tailored de Bruijn | 28,015 | 26,701 | 35,392 | 37,046 |
| 65,536, SHAKE seed 0 | 32,491 | 29,030 | 37,342 | 39,142 |
| 262,144, SHAKE seed 0 | 130,434 | 105,604 | 143,782 | 146,663 |
| 1,048,576, SHAKE seed 0 | 523,696 | 390,516 | 541,844 | 561,374 |

The [26-row census](all-census.csv) includes all four costs, correction counts and input hashes. The tuned method won these cases. The proof settings took the fallback for every minority search here. The million-mark tuned run made 17,820 batches, reducing paid turns by 25.43% against base. No runtime savings follow. For special families the existing dedicated solvers can do much better. For example the [Thue–Morse compiler](CUBIC.md) costs only hundreds of turns at this scale.

- The independent [material interpreter](all-audit.py) checks both infinite guards, old tips, side, orientation and final ink. It agrees with a vertex oracle on 81,812 short candidate transcripts. It exercised all five policies on 2,047 words through length ten, 1,080 randomized layouts, clipping and illegal-move mutations, both directions, a forced two-shift correction and a concentrated 1,228,800-site case. [Audit details](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/all/audit.md).
- [Arithmetic checks](all-check.py) cover 131,054 nonempty subsets of intervals through length 16 and 208,000 exact depth choices. These complement the proof.
- The Lean theorem AllPacket.packet covers the single-phase setup, exact tail preimages and slopes for the right-moving half. Separate lemmas give mirror symmetry. No end-to-end formalization of the global compiler, clipping, arithmetic argument or optimality is claimed.

The [separate lossless compression test](ALL-CODEC.md) uses the earlier observation about interleaved signed groups. The all-words proof does not imply a compression gain on arbitrary files.
