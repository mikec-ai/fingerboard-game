# Study 025 · Two inputs, one signal

[Download the interactive HTML](https://raw.githubusercontent.com/mikec-ai/fingerboard-game/crease/research-lab/crease/receiver/Receiver.html) · [Paper source](Receiver.tex) · [Paper and demo ZIP](https://github.com/mikec-ai/fingerboard-game/actions/runs/49433019737/artifacts/16829333217) · [Lean summary](../balance/SharpReceiver.lean) · [Superbee study](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-025.md)

Save the HTML and open it locally. At gap 0.01 the pair (1,71) almost collides with (100,1). Move to gap one. Compare the 100-symbol alphabet with the best ten symbols and the seven equally spaced symbols. The full alphabet gives 10,000 messages but only two have no competitor closer than one. Every one of the 100 chosen messages is clear. The bells illustrate tolerance and do not specify a noise distribution. The ZIP requires a GitHub login and is subject to artifact retention.

## Statement and boundaries

Fix nonzero real coefficients a on h ≥ 2 inputs. Use a common alphabet in {1,…,N}. Every ordered h-tuple is a message, including repeats. Write δ₀ for the limiting logarithmic growth of the maximum alphabet size with output gap at least one, and F for the largest achievable Fourier exponent on a uniquely decodable Borel set.

* The limit exists, and **δ₀ ≤ F ≤ 1/h**. A compact set with Hausdorff dimension δ₀ supports one probability with every strictly subcritical Fourier decay power. The upper proof excludes stronger decay even for an ambient measure giving a uniquely decodable Borel set just positive mass.
* Equality holds throughout for coefficients with no nonzero integer relation, regardless of Diophantine approximation, and for **every slope (1,t) with t outside {0,1,−1}**. Those three exceptions permit no two-symbol alphabet under the ordered convention. Nothing here establishes a sharp bound for **unordered** equal-weight Sidon sets.
* For x+√2 y the exact integer exponent is one, whereas the unit-gap and Fourier exponents both equal 1/2. The sharp statement uses the supremum convention for Fourier dimension. It does not require decay at the critical power.
* At required gap N^(−β), β ≥ 0, the written result for coefficients 1,α,…,α^(h−1), α=2^(1/h), is min(1,(1+β)/h). Exceptional coefficients can lead to oscillations. See the [rank analysis](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/025/referee.md).
* For (1,2,5) the [quinary code](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/025/triple.md) gives at least log 10/log 1250 ≈ 0.322903. Full binary boxes cannot exceed log 2/log 9 ≈ 0.315465. The gap to 1/3 remains. Both bounds on constructions are written proofs with finite checks. We make no assertion of publication priority.

## Proof map

| Checkpoint | Source |
|---|---|
| Strict gap after cyclic shifts and the paired-label induction | [ReceiverPad](../balance/ReceiverPad.lean), [Paired](../balance/Paired.lean) |
| One schedule, measure and dimension | [Schedule](../balance/Schedule.lean), [ScheduleDim](../balance/ScheduleDim.lean), [Receiver](../balance/Receiver.lean) |
| Integer code exponent and transfer | [ReceiverLimit](../balance/ReceiverLimit.lean), [ReceiverCapacity](../balance/ReceiverCapacity.lean) |
| Independent real weights | [WordProjection](../balance/WordProjection.lean), [ReceiverRate](../balance/ReceiverRate.lean) |
| Arithmetic of slopes | [Quadratic](../balance/QuadraticAlphabet.lean), [Irrational](../balance/IrrationalAlphabet.lean), [Rational](../balance/RationalAlphabet.lean), [Slopes](../balance/ReceiverSlopes.lean) |
| A marked input forces correlation at every modulation | [Peak](../balance/ReceiverPeak.lean), [Average](../balance/ReceiverAverage.lean) |
| One modulation violates that correlation uniformly | [Series](../balance/ReceiverSeries.lean), [Tail](../balance/ReceiverTail.lean), [Converse](../balance/ReceiverConverse.lean) |
| Compact restriction of sampled summability | [Rows](../balance/ReceiverRows.lean), [Submeasure](../balance/ReceiverSubmeasure.lean), [Restriction](../balance/ReceiverRestrict.lean) |
| Combined Borel obstruction, sharp families and counterexample | [SharpReceiver](../balance/SharpReceiver.lean) |

## Reproduce

From the repository root, use Python 3.10+, Node 24 with the locked dependencies, Chromium, and Lean 4.19.0 with a clean Mathlib checkout at c44e0c8ee63ca166450922a373c7409c5d26b00b. Fetch the cache for imported Mathlib modules, including Mathlib.Analysis.PSeries. The [branch workflow](../../.github/workflows/crease-025.yml) includes setup.

```sh
sh crease/receiver/verify.sh --mathlib /path/to/mathlib4 --jobs 3
python3 -B crease/receiver/finite.py
python3 -B crease/receiver/triple.py
python3 -B crease/receiver/triple_orbits.py
node crease/receiver/check-receiver.mjs
```

The [full audit](https://github.com/mikec-ai/fingerboard-game/actions/runs/49432795788) at c33255cd replayed 909 safe declarations including 764 theorems in 94 cumulative modules. Only propext, Classical.choice and Quot.sound were reported. The fresh environment uses the Lean kernel again. A previous build exposed an unwanted specialization axiom despite clean headline theorem dependencies. We explicitly disabled compilation of the noncomputable auxiliaries and kept the verifier unchanged.

The finite search returns 76 maximizing placements in 11 classes at width 100. The best minimum gap on ten symbols is 17√2−23. The triple test checks a million outputs twice. The wrong modulus breaks only at depth two. The [browser job](https://github.com/mikec-ai/fingerboard-game/actions/runs/49433019737) checked 1,512 states and 74 closest-pair examples. Override CHROMIUM if necessary. Run pdflatex twice on Receiver.tex with the working directory set to crease/receiver. The paper is eight pages.
