# What can an optimal writer do with imperfect answers?

**Crease / Signals · 14 December 2026** · [Interactive experiments](index.html) · [Full-strip proof](code.md) · [Covering](cover.md) · [Error placement](guards.md) · [Graph entropy](modes.md) · [Precision](precision.md) · [Explicit lower bound](hard.md)

An optimal exact writer and a tight count of its possible outputs suffice to determine the price of storing an approximation **when a fixed decoder is allowed**. A small counterexample below shows precisely why this argument stops short of determining the price of printing all the answers directly.

The strongest cross-domain lead is a question about coordination. If neither member of any neighboring pair may be wrong at the same time as the other, how much does partitioning the sites cost? The [graph result](guards.md) gives an exact finite optimization. The [follow-up](modes.md) separates retaining the best asymptotic compression from supporting every safe pattern. The [precision study](precision.md) is a different transfer from folding to scalar classifiers.

## What was established

| Question | Result | Evidence |
|---|---|---|
| Store indices, decode with a common lookup table | Worst and typical coefficient 1−H₂(D) | Lean rational cuts for 0<D≤1/2. Logarithmic interpretation below. |
| Print every site on a strict strip | Lower coefficient 1−H₂(D), upper 1−2D | Lean. A sharper [earlier argument](../stack/readout/distortion.md) depends on an interleaved writer. |
| Require at least one correct neighbor out of every pair | Decoded coefficient 1−log₂ φ≈0.305758 | Lean finite recurrence, decoder construction and count. Hand limit. |
| Require independent choices across odd and even error sites | Decoded coefficient 1/2 | Hand result and 1,005 graph and partition checks. |
| Allow fractional pivots in a scalar reflection classifier | Size Θ(max{√N,N/(log₂ N+q)}) with q fractional bits | Hand proof, separate real-pivot count, exact simulator and ReLU compiler. |
| Give an individually computable word with a large cost | Polynomial lower bound with at most J writes per site for any fixed J | Hand proof, full write-profile inequality and finite controls. Unlimited rewriting remains open. |

All coefficients use cost times log₂ N divided by N. Worst means every target is achievable at the upper bound, with some hard target at the lower bound. Typical refers to uniform binary targets. Each fixed positive shortfall in the decoded law covers an exponentially small fraction. In the classifier result the same scale applies to worst and typical sizes. No measured training, hardware or folding speedup is claimed. The initial project [Study 019](https://github.com/mikec-ai/fingerboard-game/blob/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/credits/Sharp.lean) supplies the exact certified writer. The connection to general circuit complexity is limited by the input model, shared evaluation, real readout and cost.

## 1. Strip the problem down to two hypotheses

[Engine.lean](Engine.lean) uses a relation W(z,t) meaning that storing the binary word z can be done for price t. Write L(m)=⌊log₂ m⌋.

1. **Universal.** For every integer e≥2, all sufficiently long m-bit words can be stored with e L(m) t ≤ (e+1)m.
2. **Small.** All m-bit words attainable through price t fit in a list of length at most Σ_{i=0}^t(8m)^i.

[Strict certified writes and productive legal writes](SynthesisLaw.lean), and every pricing rule between those two predicates, satisfy these laws. No geometry appears in the rest of the transfer. This is a sufficient condition. Other counting envelopes with the same exponent work by the hand argument.

Fix rational D=a/b in (0,1/2]. A k-site table with at most 2^d entries expands a d-bit address into k bits. For a target of length N, store M=⌊N/k⌋d+(N mod k) bits. Decode each address and pass through the leftover exact bits. The codebook, block size and decoder are chosen before any target. Program size charges the writer on M sites. Lookup storage, computation and full-length physical output cost are excluded.

* [Code.lean](Code.lean) proves the seven-bit example with 16 centers and one error allowed, finite packing and a conditional reduction for an actual expanded writer. [Cover.lean](Cover.lean), [Volume.lean](Volume.lean) and [Floors.lean](Floors.lean) prove finite covering and binomial bounds. The greedy estimate has only logarithmic bit overhead.
* [Rate.lean](Rate.lean) proves that for any rational u/v≤1 strictly above 1−H₂(D), a single fixed finite table works for every precision request e≥1 and all sufficiently large N. Every target then costs at most (u/v+1/e)N/L(N) with at most ⌊DN⌋ errors.
* [Converse.lean](Converse.lean) permits **any** fixed function from a common M-bit payload to output words, 1≤M≤N. For 0≤u/v≤1−H₂(D), L(N)≥8e, the fraction attainable at cost at most (u/v−1/e)N/L(N) is strictly less than 2^−⌊N/(4e)⌋. Fix the decoder and length first. Even polynomially many options only cost a polynomial factor by a hand union bound. Raw writing is included by the identity decoder.
* The kernel uses integer powers throughout. With A=a^a(b−a)^(b−a), the comparison (2^b A)^v < 2^(ub)(b^b)^v is exactly u/v>1−H₂(a/b) by taking logarithms. Reverse weak inequality gives the lower cut. [SynthesisLaw.lean](SynthesisLaw.lean) instantiates both at 10%, using 531/1000 and 532/1000. The real limit follows by rational approximation, monotonicity and continuity. At zero errors the exact theorem supplies the upper bound, and the output count alone supplies the lower. A different fixed table may be used for each desired gap to the limit.

The binary expression is classical [rate-distortion theory](https://web.stanford.edu/class/ee376a/files/scribes/lecture19.pdf#page=2). Here the upper guarantee is worst-case Hamming distance for every input, with a synthesis price on the stored bits. Neither the expression nor the covering argument in isolation establishes novelty.

## 2. Why a decoder cannot be crossed out

[Strict.lean](Strict.lean) obtains the direct upper bound by laying down the majority sign of a suffix of length 2⌊DN⌋ and writing the remaining prefix exactly. The theorem handles every allowed radius simultaneously for sufficiently large lengths. It also transfers to the full integer grid. At D=0.10 the formal direct bounds are approximately 0.531004 to 0.8. They leave substantial room.

**A counterexample to a stronger abstract theorem.** For m≥2 define a writer of price t≥1 which can write any prefix of length min(m,t L(m)) followed by either constant suffix. Declare other cases unavailable. It is Universal by choosing t=⌈m/L(m)⌉, and Small since 2^(1+t L(m))≤(8m)^t. Yet at a budget leaving s sites in the suffix, its worst error count is exactly ⌊s/2⌋. The suffix majority always suffices and an alternating target forces that many errors. Its direct coefficient is therefore 1−2D, strictly above 1−H₂(D) in the interior. A fixed decoder still gives this very machine the sharp decoded law.

This proves sharpness of the gap for a writer with that prefix capability. The two laws by themselves do not even guarantee the prefix capability. An extra geometric or combinatorial construction is indispensable to a general proof about direct printing. The [specific remaining obligation](code.md) is to write tuples from a small prescribed book at the price of their indices, on an allowed layout. For a first concrete test try 16 representatives on seven sites at 4/7 direct cost. The current direct theorem gives 5/7. Getting 4/7 for this one book would test the missing mechanism, without yet establishing the general coefficient.

## 3. What the negative tests changed

* At five bits and radius one, simple volume division suggests six centers might suffice. The best six reach only 30 of 32. Seven suffice and ordinary greedy takes eight. Coverage needs its own proof.
* Joining unrestricted locally valid error masks can make adjacent errors. A single protected endpoint repairs a seam. See the [guard criterion](guards.md) and [shared-mode rate](modes.md).
* Rounding all hidden pivots, deleting the boundary vote, or flattening decoder weights each breaks small examples. [One chain](review.md) fits a 100,000-label fixture with 895 units at 229 fractional bits, while at 83 bits the entire class can cover less than 2^−794 of all such tables. This is a class bound, with no hardness conclusion for that particular fixture.
* Window counts from successive phases can multiply. The [explicit family](hard.md) uses priority expansion and row correlations. The three writes +,+,− already refute exact second-order truncation at an unrestricted site. This differs from the [Claude barrier](https://github.com/mikec-ai/fingerboard-game/tree/f1269f050b5d6e3425a9d16bc58182a21943df09/crease/claude/ambitious/circuits) for relaxations that forget translation.

## Reproduce

Open index.html directly in a browser. Python 3.11+ and Lean 4.19.0 suffice for the two checks below. Run from the checkout or kit root, with the Lean executable on PATH or supplied via --lean.

~~~sh
python3 -B crease/signals/synthesis/experiments.py
python3 -B crease/signals/synthesis/check.py --output work/synthesis-audit
~~~

The first runs the embedded examples and independent finite tests including the 100,000-label replay. The second reconstructs a clean proof directory, compiles 78 modules, checks 269 axiom reports and kernel-replays 2,827 safe declarations including 2,122 theorems, counting dependencies. It omits 829 code-generation declarations. Axioms reported are propext, Classical.choice and Quot.sound. The 327 inherited comparisons test Study 019 arithmetic. They do not run the asymptotic constructions at infeasible cutoffs.

In Git, the lab commit above and packet commit 345f0e377b729ca39ffd2ac99aefe4f2331d1237 must be available locally. The offline package supplies the same pinned sources. The existing [source loader](../stack/readout/check.py) is shared. The experiment and browser controls are finite checks. The classifier counts, write-profile theorem, graph theorem, coordination-rate proof and asymptotic interpretations remain hand arguments. External validation is outstanding.
