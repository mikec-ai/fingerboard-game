# Crease 020 · Entropy and the price of a fold

A fold turns an entire side of an infinite paper strip over an integer axis. Every straight material crossing writes the same sign in world coordinates, so the sign seen on a reversed layer flips. An old tip can touch the hinge without taking new ink. Each phase starts flat after a free complete reset. Later signs replace earlier ones. We require every paid turn to have a straight crossing and forbid even temporary marks outside sites 1 through n. Thickness and physical stack motion are outside this model.

## A finite theorem for individual inputs

Let T be the minimum number of paid turns that write all n signs of a given sequence, starting from blank. Choose any positive k and assign nonnegative integer lengths ℓ(w) to the k-bit words such that the sum of 2^(−ℓ(w)) over these words is at most one. Lean proves [sliding](Upper20.lean). For any integer e ≥ 2 and all sufficiently large n, **simultaneously for every sequence** x,

    e floor(log₂ n) k T ≤ (e + 5) (Σᵢ ℓ(xᵢ … xᵢ₊ₖ₋₁) + 4n).

The sum includes all n starting positions from zero. It can read k−1 additional symbols. The physical program stays inside the first n sites. The threshold depends on the fixed code, k and e. It is much too large to infer a practical crossover. There is no probability assumption on x.

### Why overlapping blocks?

For an alternating source starting in a uniformly random phase, every second position always shows the same bit on one path. Estimating the source distribution from that one alignment can miss half of the possible blocks. [Offset20](Offset20.lean) averages costs across all alignments and keeps one that costs at most the mean. This yields a bound in terms of the ordinary sliding sum.

### How to read the proof

| Question | Lean modules |
| --- | --- |
| Is T attained, and which programs count? | [Carried20](Carried20.lean), [Study 019's carried count](../credits/PriceReset.lean) |
| How can a turn write the next bit without damaging the earlier ones? | [Roll](Roll.lean), [BlockBand](BlockBand.lean), [RollCompile](RollCompile.lean) |
| How are many copies of a block selected and written together? | [BlockLane](BlockLane.lean), [BlockCorrection](BlockCorrection.lean), [BlockStep20](BlockStep20.lean) |
| Why do blocks with lower prices take fewer turns? | [Weight20](Weight20.lean), [Slice20](Slice20.lean), [Class20](Class20.lean), [ClassOffer20](ClassOffer20.lean) |
| How is every single remaining sign accounted for? | [Sweep20](Sweep20.lean), [Cover20](Cover20.lean), [PriceSum20](PriceSum20.lean) |
| Are valid parameters guaranteed to exist? | [Scale20](Scale20.lean), [Upper20](Upper20.lean) |

The per-class estimate spends at most m(ℓ+1) + N/2^ℓ units of its main budget for m selected blocks among N rows. The second term sums by the code-length inequality. Splitting each class into two halves ensures enough unused rows for the selector. Setup, margins and literal cleanup are charged separately. The selector and its density and separation proofs come from [Study 019](../credits/README.md).

[Primitive20](Primitive20.lean) restates the whole result in terms of the crossings at individual hinges, the written sequence and the sum of phase lengths. Its all-zero example instantiates the finite code at every positive block width. [Productive20](Productive20.lean) proves that allowing idle turns gives exactly the same minimum. Simply deleting an idle turn can change the answer. The proof transports any reflected coordinate system and changes later hinge positions and senses accordingly.

The rule about old tips matters. [Roll](Roll.lean) includes a five-site example, and [Offset20](Offset20.lean) checks that reducing the protected margin by a single column would invalidate the separation argument.

## Verify the deterministic theorem

Use Python 3.9+ and Lean 4.19.0 on PATH. Work from the repository root with the full Git history, including object 345f0e377b729ca39ffd2ac99aefe4f2331d1237 for AllPacket.lean. Pick a new output directory.

```sh
python3 -B crease/entropy/verify.py --output /tmp/crease-020-std \
  --require Crease.Entropy.sliding --require Crease.Entropy.count_cheap \
  --require Crease.Entropy.prepend_le
```

The verifier pins the earlier proof sources, builds from scratch and replays safe declarations in Lean's kernel using Init and Std. It checks the axiom dependencies of the project, including declarations without an explicit print command. Only propext, Classical.choice and Quot.sound are allowed. The default run covers the finite proof. A source law requires an additional probability argument.

[Superbee study and review record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-020.md)

## Independent finite controls

Run `python3 -B crease/entropy/check.py`. The script recomputes prices with integer binomial coefficients, tracks a short fold sequence on an explicit array, samples all phases of periodic sources and enumerates dictionaries with overlapping entries. Deliberate changes test what fails without the spare bit in the code, with one fewer guard column, with only a single block alignment or with excessive dictionary weight. These small checks test the interpretation of the proof. They do not reach its length threshold.
