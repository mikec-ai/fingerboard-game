# Prescribed averages and unique sums

14 December 2026 · AI-assisted internal research · [Superbee review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/weights.md) · [Starting point 27410f1](https://github.com/mikec-ai/fingerboard-game/tree/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance)

## What changed

The two papers answer different mathematical questions. Read [Sidon.tex](Sidon.tex) first for the new direction. Read [Weights.tex](Weights.tex) with [Infinite.tex](Infinite.tex) for the finite construction, an extension to prescribed infinite families, and the consequences of Dot’s checks. The archive includes the earlier manuscript on which the cutoff and gallery applications rely.

| Candidate result | What the argument adds | Limit |
| --- | --- | --- |
| [Cruz, Question 1](https://arxiv.org/pdf/2411.06302#page=2) | Under the usual unordered-sum convention the draft gives maximum Fourier dimension 1/2 for real Sidon sets. It gives d/h in Euclidean dimension d when each sum of h points has a unique multiset of summands. | Cruz already states the real-line lower bound. Proposition 1 there may also imply the compact upper bound. We give an independent proof. No novelty certification. |
| [Liang–Pramanik, after Theorem 1.10](https://arxiv.org/pdf/2006.10941#page=9) | All finite lists of normalized positive real coefficients, allowing repeated inputs. Integer projection and the choice of arbitrarily high digit ratios are now formal. | Fourier estimates remain written. Arbitrary countable lists are impossible. |
| [Liang–Pramanik, before Theorem 1.7](https://arxiv.org/pdf/2006.10941#page=8) | For each fixed target below one the same mask protects open neighborhoods of all prescribed weights of any finite arities. | Radius depends on the target. No fixed open patch permits dimension one. |
| Prescribed infinite coefficients | Theorem 5 gives a simultaneous approximation criterion and explicit perfect parameter sets of full packing dimension in their simplex. | These examples have Hausdorff dimension zero in parameter space. No characterization is claimed. |
| [Tian–Shang, Definitions 1.1–1.2](https://doi.org/10.1017/S0004972725100336) | Above half the least weight, any pair forces an open hit. At equality a uniform finite cardinal bound is sharp given only that weight. Below the cutoff, the previous window theorem supplies Salem attainment and a variational power law. | This applies their definition. It is not a separately named open problem. Repeated hits are essential. |
| [Fraser–Shmerkin–Yavicoli, Definitions 2.1–2.2](https://arxiv.org/pdf/1910.10074#page=4) | The seven-window example is a gallery with different attained dimension suprema. | Conditional on the earlier example. No unrestricted gallery problem was identified. |

The first-split test alone fails for unique sums. Two pairs in the same two cells may exchange tails. In the Sidon paper later symbols identify ever longer earlier prefixes. The random shift is a sum of functions of individual past symbols. This makes the translations cancel on equal symbol multisets and permits a high-moment Fourier argument. The two papers therefore have distinct random constructions.

## Verification

Run with Python 3.10 or later, from this directory. For the Lean build use Lean 4.19.0 and a clean mathlib checkout at `c44e0c8ee63ca166450922a373c7409c5d26b00b` with compiled dependencies. Run `lake exe cache get` inside that pinned checkout if it is new.

```sh
python3 -B verify.py
python3 -B verify.py --mathlib /path/to/mathlib4
```

The first command runs the four standard-library test scripts. The second reruns them and independently recompiles 18 Lean modules in a fresh temporary directory. The two inherited files come from the sibling validation and avoidance studies, or from the standalone archive. The verifier checks the exact set of 59 named reports against [declarations.txt](declarations.txt), rejects unexpected axioms, and requires a deliberately broken projection proof to fail. Compare [verification.txt](verification.txt) allowing for the local platform string. There are 53 new reports and six inherited ones. These are dependency reports for particular theorems, not 59 independent proofs of the final results.

| Entry point | Scope |
| --- | --- |
| [Main](lean/Main.lean) | `Weights.finite_weights` constructs one finite mask and proves its logarithmic size and safety over all normalized positive vectors on a finite set of allowed entries with a given arity cap. |
| [TransferWeights](lean/TransferWeights.lean) | `weights_transfer` gives nonempty paths and exact avoidance for arbitrary node shifts and any sequence of subcritical targets. `stable_transfer` gives a fixed mask with a neighborhood for each prescribed vector at one target. |
| [SidonCore](lean/SidonCore.lean) | `sum_rigid` proves uniqueness of path multisets from levelwise uniqueness, prefix tagging, bounded tails and the specified additive recursion. It has no dependence on the weights construction. |
| [Projection](lean/Projection.lean) and [Boundary](lean/Boundary.lean) | A separated finite alphabet gives an integer projection. Two checked examples show why reducing the candidate range and doubling the rejection threshold can fail. |

Counting and scale selection are separate from [geometric safety](lean/MaskBridge.lean). [Paths](lean/Paths.lean) uses the independent address library. No assumption in the formal transfer is a Fourier or dimension theorem. Slow base selection, analysis, finite-field existence, the series representation in the Sidon paper, infinite-family estimates, the approximate cutoff and the gallery argument remain written proofs.

### Falsification checks

* [grid.py](tests/grid.py) exercises 119,544 nonzero residual vectors across two alphabets with simultaneous irrational equations and checks 20,520 closed-cell assignments. It exhibits a hit when padding is removed.
* [families.py](tests/families.py) tests near-coincident generators, the thin shell and loss of safety when a permissible perturbation is widened.
* [cutoff.py](tests/cutoff.py) checks 39,746 endpoint triples and 12,800 subsets against the nearest-neighbor criterion, including exact boundary cases.
* [sidon.py](tests/sidon.py) tests finite fields, 120 unordered sums of paths, a rectangle when prefix labels are dropped and fourth-moment cancellation with independent tables. Its finite phase test illustrates the counting mechanism. It does not establish the analytic decay.

The proofs were reviewed internally on separate tracks. Further external mathematical review and a broader literature check would be needed to establish correctness and priority. No submission or outreach was performed.

### Manuscripts

Run `pdflatex -halt-on-error Weights.tex` and `pdflatex -halt-on-error Sidon.tex` three times each inside a scratch copy with TeX Live installed. The illustrated weights draft uses TikZ. The standalone ZIP also includes the PDFs, earlier draft, research notes, source revision and manifest. Check it from its root with `shasum -a 256 -c SHA256SUMS`.
