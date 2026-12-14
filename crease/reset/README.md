# Study 013 · What survives a fold?

Start with [the five-site experiment](demo/index.html). Try **Shortcut**, switch between cut paper and an infinite strip, and inspect the second hinge. Both this file and [the historical ruler](history/guide.html) work offline.

[Historical sources and ruler proof](history/README.md) · [Research log](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-013.md) · [Draft source](note.tex)

## Results under complete resets

Starting blank, aim for n consecutive sites all mountain, all valley or alternating. Only a full return to flat is free, and the last bend at each site wins. For n ≥ 2^m−1 put T = m(m+1)/2. The formal endpoints are lower bounds on every successful program.

| Model | Bound | Lean endpoint |
| --- | --- | --- |
| Infinite integer strip, all layers, no exterior marks | T | Full.lean · Crease.Reset.full_lower |
| Same, with a fractional final band | Piecewise linear potential, rounded up | Full.lean · Crease.Reset.fractional |
| Two rigid colors with fresh switches at the hinge | T−1 | Result.lean · Crease.Colors.color_lower |
| Only the odd sites are prescribed with one common sign | Same two bounds, applied to the count of odd sites | Full.lean · odd_only and Result.lean · color_odd |

Read [the definition after Fig. 5 in Arkin et al.](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) beside [Cardinal et al. §1](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3). The proposed transfer of the second bound to some-layer folds rests on these rules. One color rotates rigidly. New joints separate colors. Every old bent joint remains within one rigid component until a full unfolding. A switch therefore writes the difference of the two incident panel rotations, alternating along the strip. The current mathematical review question is whether this covers every allowed paid move. Lean proves the bounds in the specified discrete models. This interpretation of the papers is a separate argument.

The two-color rules omit accessibility, collisions, exterior checks and even the straightness test at a new hinge. These omissions enlarge the trace set. A bound on all such traces applies to a more restricted process once inclusion is justified. In particular, a successful trace in the larger model may be physically impossible. A partial rewind can invalidate persistence. The arithmetic witness in Sharp.lean proves sharpness only for two numerical constraints. No priority or exact general optimum is claimed.

## Reproduce

Run from this folder. Use Lean 4.19.0 with its standard library, Node 24, and Python 3.12. The core checks need no package install, Git or network. Set LEAN to an absolute path if lean is outside PATH.

    sh verify.sh --proof
    sh verify.sh

The script rebuilds from source in a fresh directory and checks 53 dependency reports, including the no-axiom tangent example. Axioms are restricted to standard Lean dependencies. The full command also runs the following independent controls.

- Original-vertex backward search through 15 uniform sites and forward agreement through 12. Panel-centered enumeration of both moving sides and senses on all effective phase histories through 15. Comparison of Lean positions and signs to this independent model.
- Breadth-first sign search through nine sites. A negative example for extending the parity theorem to arbitrary residue classes. The centroid test concerns a separate proposed strictness result.
- Finite color propagation over all hinge subsets up to eight sites with no stack accessibility test. This checks the geometric reasoning on examples. It cannot validate the interpretation of the historical paper definitions.
- Endpoint enumeration and a grid preparation search for the measuring guide. This is a different problem.

The optional browser checks use Playwright and system Chromium. Run from a checkout with npm dependencies installed, or install the Playwright package separately and set CHROMIUM to your browser executable. To rebuild the draft, use pdfLaTeX twice.

    node demo/check.mjs
    node history/check.mjs
    pdflatex -halt-on-error note.tex
    pdflatex -halt-on-error note.tex

## Proof map

- Geometry.lean defines both world directions and both sides. It proves unit lengths, crossing and tangent semantics, no rewrites and opposite twins.
- Counts.lean proves a general doubling inequality for the occupancy at one coordinate. Scores.lean derives phase progress from the geometry. Full.lean composes these results with the original numerical proof in Potential.lean.
- Colors.lean uses panel colors in material order to count signed switches. Partial.lean chains phases. Blocks.lean gives a short proof by adding a common offset to every state. Sharp.lean improves this to a loss of at most one using a budget induction. Result.lean composes the sharp theorem with the geometric trace.
- Examples.lean checks a three-site optimum, a persistent tangent, a forbidden exterior bend and a four-turn trace under the relaxed rules.
