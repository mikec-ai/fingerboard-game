# Crease 020 · Entropy and the price of a fold

[The theorem](mathlib/Statement20.lean) · [Independent formulation](mathlib/Referee20.lean) · [Two-page guide source](Result.tex) · [Examples](mathlib/Examples20.lean) · [Verification](#verify-the-source-law) · [Research record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-020.md)

**How many folds does a typical pattern need?** Suppose a stationary ergodic binary source supplies mountain and valley signs. Let Tₙ be the fewest turns that write its first n signs from blank. Let Hₖ be the Shannon entropy in bits of its first k signs. In the carried-tip model, Lean proves that almost surely

    lim Tₙ log₂(n) / n  =  lim Hₖ / k.

The two limits run through all positive integers. Both exist and equal the entropy rate of the source. The statement quantifies over probability measures on one-sided binary sequences. Its sole condition on the process is ergodicity of the one-place shift, which in Mathlib includes preservation of the measure. There is no independence, mixing, finite-memory or computability hypothesis.

| Source | What Lean checks | Limiting coefficient |
| --- | --- | --- |
| Fair independent signs | Given an ergodic law assigning mass 2⁻ᵏ to each k-bit prefix, compute its entropy and apply the theorem. | 1 |
| A fair first sign followed by alternation | Construct the measure, prove ergodicity, calculate Hₖ = 1 bit for every k > 0 and derive the limit on both paths. | 0 |

At a single site the two distributions look identical. Their dependence across sites changes the leading cost. A zero coefficient only means Tₙ grows more slowly than n/log n. It gives no fixed bound on turns.

## Which folds count?

A fold turns an entire side of an infinite paper strip over an integer axis. Every straight material crossing writes the same sign in world coordinates, so the sign seen on a reversed layer flips. An old tip can touch the hinge without taking new ink. Each phase starts flat after a free complete reset. Later signs replace earlier ones. The construction uses only turns with a straight crossing. The theorem also allows idle turns. Both forbid even temporary marks outside sites 1 through n. Thickness and physical stack motion are outside this model.

For example, starting flat, turn the right half to the left at 3 and then at 2. The positions of sites 0 through 6 become [0, 1, 2, 1, 2, 1, 0]. At the next hinge, 1, sites 1 and 5 take opposite signs. Site 3 is an old tip and retains its sign. The stricter no-contact model forbids this third turn. Its feasible programs are a subset, so the lower bound applies there. The matching upper bound for general sources remains open under that rule.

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

## From individual words to the two limits

1. [Source20](mathlib/Source20.lean) defines cylinder probabilities, block entropy and its infimum per symbol in nats. [FrequencyRate](mathlib/FrequencyRate.lean) uses a product of marginals as a comparison distribution to prove subadditivity. [Rate20](mathlib/Rate20.lean) shows that the infimum is the limit via Fekete’s lemma.
2. [FrequencyCode](mathlib/FrequencyCode.lean) gives every word a finite integer length with mean at most Hₖ + 2 bits, including words of probability zero in its codebook. [Frequency](mathlib/Frequency.lean) proves convergence of one-step time averages. [Sliding20](mathlib/Sliding20.lean) converts the finite bound into real units. At fixed k the upper coefficient is at most (Hₖ + 6) / k after taking the limit in the slack parameter. Then let k grow.
3. [Carried20](Carried20.lean) counts the words within budget. At most 2(8n)ᵗ distinct length-n targets cost at most t turns. If an event of positive probability allowed arbitrarily long prefixes below the entropy rate by a fixed margin, [Lower20](mathlib/Lower20.lean) would propagate it to almost every path after a finite shift. [Speed20](mathlib/Speed20.lean) absorbs the cost of adding back that initial segment.
4. [Tile20](Tile20.lean), [ConverseKraft](mathlib/ConverseKraft.lean) and [Converse](mathlib/Converse.lean) show that those cheap prefixes would give a dictionary describing the source below its entropy rate. The key estimate charges every position lacking a match, including positions a longer match skipped. Stationarity then controls the expected charge without assuming that successive matches are independent.
5. [Rate20](mathlib/Rate20.lean) intersects countably many full-measure events and converts both sides to bits. [Statement20](mathlib/Statement20.lean) identifies the minimum by equivalence at every budget. The result concerns existence and optimal cost. It supplies no running-time guarantee for finding the optimum.

## Independent check of the statement

[Referee20](mathlib/Referee20.lean) tracks each site using its absolute distance from the hinge. A site receives ink exactly when its two neighbors straddle the hinge. The reviewer proved that this second description agrees with the original one on every program. The theorem `Crease.Entropy.Referee.expanded` displays the full Shannon sum and selects a minimizing program for every prefix, comparing it with every competitor, including those with idle turns. It reuses the limit proof. This checks the mathematical interpretation independently of the original definitions. It leaves physical layer order and clearance unmodeled.

## Verify the source law

Use Python 3.9+ and Lean and Lake 4.19.0 on PATH. Run from the repository root with Git object 345f0e377b729ca39ffd2ac99aefe4f2331d1237 available for AllPacket.lean, or from the unpacked review kit, which includes that file. Use a new output directory. The first Mathlib build can take considerable time.

```sh
git clone --branch v4.19.0 --depth 1 https://github.com/leanprover-community/mathlib4.git /tmp/mathlib4-020
sh crease/entropy/build_mathlib.sh /tmp/mathlib4-020
python3 -B crease/entropy/verify.py --mathlib /tmp/mathlib4-020 --output /tmp/crease-020 \
  --require Crease.Entropy.source_law --require Crease.Entropy.Alternating.zero_limit \
  --require Crease.Entropy.fair_limit --require Crease.Entropy.Referee.expanded
```

The helper checks the Mathlib commit and builds the imports used here. The verifier checks the pinned local dependencies, compiles all project modules in a fresh directory and replays the safe declarations in Lean’s kernel. It checks the finite layer against Init and Std alone, then reloads the external Mathlib dependencies and replays both local layers. It trusts the external libraries and audits the transitive axiom dependencies of all safe local declarations. The allowlist consists of propext, Classical.choice and Quot.sound. See `audit.json`, `build.log` and `replay.lean` in the output directory.

To package the committed revision from a full Git checkout, run `sh crease/entropy/release.sh /tmp/mathlib4-020 /tmp/review`. This reruns the checks on an exported snapshot, typesets the guide with pdfLaTeX, then tests the ZIP and its SHA-256 manifest.

### Verify just the deterministic theorem

The finite argument requires only the Lean standard library.

```sh
python3 -B crease/entropy/verify.py --output /tmp/crease-020-std \
  --require Crease.Entropy.sliding --require Crease.Entropy.count_cheap \
  --require Crease.Entropy.prepend_le
```

## Independent finite controls

Run `python3 -B crease/entropy/check.py`. The script recomputes prices with integer binomial coefficients, tracks a short fold sequence on an explicit array, samples all phases of periodic sources and enumerates dictionaries with overlapping entries. Deliberate changes test what fails without the spare bit in the code, with one fewer guard column, with only a single block alignment or with excessive dictionary weight. These small checks test the interpretation of the proof. They do not reach its length threshold.
