# What survives when we remove the paper?

**14 December 2026 · Crease / Signals** · [Stack results](../README.md) · [Approximation and entropy](distortion.md) · [Lean compiler](Grid.lean) · [Finite Hamming bound](Lossy.lean)

On N consecutive integer addresses, the worst-case and typical minimum sizes of the classifiers defined below are both

    (1 + o(1)) N / log₂ N.

This remains true with branching and arbitrary real weights on the output. The first half of the proof is a compiler checked in Lean against Study 019. The second half counts the entire, much larger, classifier family by a separate hand argument. The same counting method extends to approximate answers. These are internal results for independent review. Novelty is unestablished.

## Which circuit?

An input is an integer x in 1,…,N. Evaluate the same rooted forest twice, once at x−1/2 and once at x+1/2. Each node takes a scalar u from its parent or the input and has an integer pivot b. It emits a scalar b+|u−b| or b−|u−b| for its children and exposes a binary threshold feature [u>b]. Branching shares a computed value. One node costs one unit across the two evaluations.

For each node v subtract its left feature from its right feature, obtaining Δᵥ(x) in {−1,0,1}. Predict by the sign of

    a₀ + Σᵥ aᵥ Δᵥ(x).

All weights and the intercept may be arbitrary real numbers. Resolve ties in one fixed direction. Impose no geometric feasibility, phase order, tip avoidance or exterior restrictions. For the upper bound only, disjoint chains, integer coefficients, no intercept, and a nonzero margin suffice. The two evaluations, threshold taps, weights and final summation are all part of this cost convention. Counting conventional Boolean gates, individual scalar operations, parameter bits or elapsed time gives different questions. In particular the upper construction can use exponentially large integer weights.

This builds on [Claude's threshold dictionary](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/ambitious.md) and [Study 019](https://github.com/mikec-ai/fingerboard-game/blob/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/credits/Sharp.lean). [Zeger et al.](https://arxiv.org/abs/2403.01046) study reflection features in deep networks. The classifier and its cost must be specified before comparing bounds.

## 1. Constructive side

One turn becomes one node. Evaluate two **panel midpoints**, rather than tracking a history of marks. Adjacent integer sites always remain a unit apart. On their intervening panel the motion is affine because the pivot is integral. Thus, in doubled coordinates, the two states are precisely f(x−1)+f(x) and f(x)+f(x+1), where f is the current integer position.

The two features differ exactly when a straight branch crosses the pivot at x. Their signed difference tells its orientation. Tangent contacts contribute zero. After a crossing the two neighbors have equal images and stay equal, so at most one node per chain can contribute to that address. This reasoning works for carried contacts as well. Multiply each contribution by the desired sense of its turn and give the j-th chain magnitude 2ʲ, starting at j=0. The last contributing chain wins because its weight exceeds the sum of its predecessors.

[Grid.lean](Grid.lean) defines the classifier from scalar max/min, indicators and sums, independently of the fold semantics. The lemmas `step`, `chain`, `price` and `score` prove the correspondence and node count. Importing `Crease.Credits.sharp_blank` gives `Crease.Grid.grid_upper` for **every** Boolean labelling, with the same integer error parameter and number of units. This direction is machine-checked. It does not need a new analysis of the original averaging proof. A more compact output evaluator for these particular weights can scan chains in order and keep the last nonzero vote.

## 2. Why arbitrary real outputs do not change the leading term

There are at most 4ᵗ shapes for a forest with t nodes. Add a dummy root and order the children, then use one opening and one closing parenthesis per edge. This enumeration can overcount. The order of evaluation of independent branches has no effect because the readout adds their contributions.

The 2N samples use N+1 distinct half-integers spanning length N. Every scalar map above is 1-Lipschitz and preserves the half-integer lattice. At each node subtract the parent's value at the leftmost sample from the whole incoming vector. The centered entries are integers in [−N,N]. The pivot relative to that origin is a half-integer. There are at most 2N choices inside that range. Outside the range, one representative on each side suffices. The feature is then constant and the next centered vector is the current vector or its negative. For each relative pivot and either output direction, the new centered vector and all feature differences are determined. This argument is recursive, so unbounded integer translations cannot encode additional sample information.

Hence at most (8·(2N+2))ᵗ feature matrices occur. For a fixed matrix, its N rows in t dimensions have at most

    2 Σᵢ₌₀ᵗ binom(N−1,i)

affine threshold labellings, by [Cover's function-counting theorem](https://isl.stanford.edu/~cover/papers/paper2.pdf#page=1) after adding an intercept coordinate. Ties are resolved by an arbitrarily small bias shift. Small generic perturbations preserve all finitely many strict dichotomies, so degeneracy can only lower the bound. Equivalently one may count regions cut out by N central hyperplanes in t+1 coefficient dimensions.

For t=O(N/log N), the logarithm of this last factor is O(t log(eN/t)+1)=o(N), with t=0 treated separately. Summing through t, the number of different tables is at most

    2^(t log₂ N + o(N)).

For every fixed ε>0, the fraction of tables realizable below (1−ε)N/log₂ N is at most 2^(−εN+o(N)). Together with Section 1 this proves the asserted sharp law. It even holds in every intermediate family containing the compiled chains and contained in these forests, at the same unit price. Equivalently, the longest consecutive grid on which t such nodes realize **every** labelling has size (1+o(1))t log₂ t, by monotonicity and asymptotic inversion. This statement concerns consecutive grids. Arbitrary sample sets of unbounded diameter are outside the count.

## 3. What the Shannon–Lupanov comparison means

For m input bits take N=2ᵐ and index the truth table in binary order. The leading expression is then 2ᵐ/m, as in the [Shannon–Lupanov bounds for fan-in-two Boolean circuits](https://www.math.toronto.edu/rossman/2429-L2.pdf). The equality concerns maximal and typical sizes. An individual function need not have comparable costs. A constant table takes a constant-size ordinary Boolean circuit or a bias alone in our larger classifier. A strict strip must touch all N positions, hence needs at least ⌈log₂(N+1)⌉ turns even by the elementary doubling bound. The stronger uniform-word proof uses additional structure.

A hinge carries an integer address and acts on the current scalar state. A two-input Boolean gate sees two bits. Converting a comparison or arithmetic operation to gates has a price. Likewise a general Boolean circuit need not have a short representation by these forests. No gate-for-node equivalence or new lower bound for general circuits is implied. Explicit **linear** lower bounds for ordinary Boolean circuits already exist, for example [this ECCC report](https://eccc.weizmann.ac.il/report/2026/260/). Superlinear lower bounds for specific efficiently computable functions in the unrestricted model are a very different challenge.

The scope of the counting proof is testable. Allow arbitrary real hidden pivots and the finite centered lattice argument is lost. Allow general multi-input hidden gates and the tree count no longer suffices. Charge for weight precision and the compiled readout needs a fresh argument. These are promising places to look for a real separation.

## Reproduce

With Python 3.10+ and Lean 4.19.0, run from the repository or offline kit root.

```sh
python3 -B crease/signals/stack/readout/examples.py
python3 -B crease/signals/stack/readout/check.py --output work/grid-audit
```

The audit builds 68 modules from source, including the pinned Study 019 dependencies, and replays 2,435 safe declarations including 1,796 theorems. Its only reported axioms are propext, Classical.choice and Quot.sound. In a Git checkout the pinned lab and packet commits must be available locally. The kit supplies the same sources offline. The 327 small arithmetic comparisons are inherited tests of the underlying study. They do not exercise its asymptotic threshold.
