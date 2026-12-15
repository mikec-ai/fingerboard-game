# Crease

A research lab for folding programs, feasibility and repair. Run from the repository root with Node 24 and the existing npm dependencies.

| Task | Command |
| --- | --- |
| Explore | `npm run dev`, then visit `/crease/` |
| Build a portable page | `node crease/export.mjs /tmp/Crease-Lab.html` |
| Typecheck, test, verify frozen census | `npm run test:crease` |
| Test the portable page in Chromium | `npm run test:crease:ui` (override `CHROMIUM` if needed) |
| Prove the spacing and signature results | `npm run test:crease:lean` with Lean 4.19.0 via elan or `LEAN=/path/to/lean` |
| Regenerate the method comparison | `node crease/research/compare.mjs` or add `--json` |
| Research records | [Superbee atlas](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/atlas.md) |

The existing games, Pages build and deployment workflow are separate. The standard proof checks use Lean’s standard library. Studies 020 through 026 and the breadth test also use Mathlib. The proofs and heavyweight comparisons stay outside the browser bundle.

## Breadth test · Where does information stop predicting cost?

[Guide](breadth/README.md) · [Paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-breadth.pdf) · [Offline relay solver](breadth/Layout.html). Independent lanes can incur separate resource charges in restricted assembly and distribution models. A three-stage reversible circuit can pool its readout capacity. [The Lean proof](breadth/oracle/README.md) compares actual minimum costs on the same samples, proves the sharp normalized factor of two and quantifies the cost of optimizing two constraints separately.

## Study 026 · One bit of history

[Proof guide](unified/README.md) · [Nine-page paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-026-57ba32f.pdf) · [Interactive example](unified/Tags.html) · [Lean statements](unified/Systems.lean). One bit per digit preserves the balance conditions of finite families of translation-invariant integer systems. Lean verifies a compact set at the finite exponent with subcritical Fourier decay, including an unordered Sidon example of dimension 1/2 and ordered examples of every rational dimension in (0,1]. The general converse remains open.

## Study 025 · Two inputs, one signal

[Research note and proof map](receiver/README.md) · [Offline receiver](receiver/Receiver.html) · [Sharp statements](balance/SharpReceiver.lean). A shared integer alphabet with a unit output gap yields a compact, uniquely decodable set with the same dimension. Lean verifies the sharp exponent 1/h for rationally independent weights, and 1/2 for all nondegenerate two-input slopes.

## Study 024 · The one-fourteenth limit

[Proof guide](tradeoff/README.md) · [Five-page proof](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-024-fourteenth.pdf) · [Interactive example](tradeoff/Fourteenth.html) · [Lean statement](balance/Fourteenth.lean). For three targets spaced r apart, require one target to miss every point in a real set by at least r/14. Lean verifies that the largest Hausdorff dimension is log 2 / log (10/3) and a compact set attains it. Fixed cyclic masks with subcritical Fourier decay approach the same number.

## Study 023 · Which progressions survive?

[Proof and reproduction](survival/README.md) · [Interactive comparison](survival/Comparison.html) · [Lean theorem](balance/Survival.lean). A finite test decides whether every shift history of a fixed cyclic mask avoids three equally spaced points. Lean verifies the sharp uniform gap for masks needing a second cut and a family with dimensions approaching one as tolerance shrinks.

## Study 022 · Three points, one gap

[Proof guide](balance/Measure.md) · [Interactive example](balance/Spacing.html) · [Theorem](balance/Half.lean). Lean verifies a compact set of Hausdorff dimension 1/2 and a probability measure with subcritical Fourier decay. Every three equally spaced targets of gap r have at least one target at distance ≥ r/14 from this set.

## Study 021 · Selecting shifts for Fourier decay

[Proof guide and verification](balance/README.md). For prescribed digit masks, Lean proves that one sequence of cyclic shifts controls every real frequency. Under an explicit population growth condition, the [limiting coefficients have power-law decay](balance/Decay.lean). Study 022 connects this to a measure and computes the dimension for fixed masks.

## Study 020 · Entropy and the price of a fold

[Proof guide and verification](entropy/README.md). For every stationary ergodic binary source, the minimum turn count times log₂(n)/n tends almost surely to the Shannon entropy rate in bits. Lean checks [both limits and the minimum over legal programs](entropy/mathlib/Statement20.lean). The construction permits old tips to touch a hinge. The lower bound also applies under the strict no-contact rule.

## Study 019 · The sharp price of folding

[Lean theorem and verification](credits/README.md) · [Interactive seven-turn example](credits/Witness.html). For strict all-layer folds with complete resets, the worst-case leading coefficient of n/log₂ n is one. Lean checks both bounds, including the repeated construction, and a quantitative lower bound for almost every word. Run `python3 -B crease/credits/verify.py` with Lean 4.19.0. The physical interpretation of the integer model still requires a separate argument.

## Study 018 · Paying only for new creases

[Independent proof review, construction and reproduction](referee/README.md). The proposed sharp bound is (1+o(1)) n/log₂ n turns for the hardest binary targets in the strict complete-reset model. A weighted average of symmetric pairs and a binomial count give a new hand argument. Lean verifies the finite mass inequalities. Build the interactive example with `python3 -B crease/referee/viewer.py /tmp/Folds.html`.

## Study 017 · Folding by the golden ratio

[Proof, implementation and replay guide](strict/README.md). A Fibonacci sequence of whole-side folds and an irrational rotation give a proposed strict Θ(log² n) construction for uniform and alternating signs with complete resets. Lean verifies the two geometric endings. The rotation and scheduling proof is written separately. Build the viewer with `node crease/strict/golden/build.mjs /tmp/Golden.html` and run `sh crease/strict/verify.sh` for the combined audit.

## Study 016 · The last writer

[Explore the decision theorem and reproduce the results](universal/README.md). Run `sh crease/universal/verify.sh` for the combined audit or `node crease/universal/demo/build.mjs /tmp/Last-fold.html` for the offline interactive strip. The proof identifies exactly which periodic targets have cost below squared-log order with complete resets. The strict uniform and alternating cases remain open.

## Study 015 · One sign changes the price

[See the bounds, applications and reproduction guide](transfer/README.md), [find one bad byte](transfer/demo/strides.html), or [run heat in reverse](transfer/demo/adjoint.html). The new study classifies fixed repeating words under the whole-side reset rule and investigates the stricter ban on old tip contact. Run `sh crease/transfer/verify.sh` for the combined audit.

## Study 014 · The cost of starting flat

[Read the construction and reproduction guide](construction/README.md), [try the missing sixteenth crease](construction/demo/index.html), or [select two of four layers](construction/demo/crimp.html). Grid gives matching quadratic logarithmic bounds for uniform and alternating marks under the specified whole-side rule. The isolated check is `sh crease/construction/verify.sh`. Its proof dependencies come from Study 013.

## Study 013 · What survives a fold?

[See the reset proofs and tests](reset/README.md), [compare an infinite strip with cut paper](reset/demo/index.html) or [try the historical ruler](reset/history/guide.html). The full-reset model permits repeated writes after unfolding and has its own isolated verification command, `sh crease/reset/verify.sh`. Earlier studies concern different objectives.

## Study 012 · Fold to one

[Try the deadline puzzle and run the audit](slack/README.md). On 31 equal panels, two of 1,461,494 hinge sequences finish in five turns. The new search spends only the remaining capacity and checks partial signs. The study includes sparse and million-panel experiments, an eight-page paper, Lean proofs and two timing protocols. Run `node crease/slack/check.mjs` on Node 24 or visit `/crease/slack/demo/` in development. The combined checks now cover Studies 009–012.

## Study 011 · What a fold remembers

Try the [eight-panel experiment](review/README.md) at `/crease/review/demo/`. Two openings leave the same panels and different costs. The study includes a streaming decision procedure, an exact experimental mixed optimizer and a review of three earlier results. Run `node crease/review/check.mjs` on Node 24 without dependencies.

## Study 010 · Which pieces still fold?

The [mixed cut index](frontier/README.md) handles unequal panels and partially assigned marks. It reports feasible sections, minimal obstructions, the number of sign patterns and the cost of repairs. Try the eight-panel puzzle at `/crease/frontier/demo/`. See also [Study 009](lab/README.md) for fixed signs.

## The boundary between search and evidence

A1 has n assigned M/V bends on n+1 equal panels. Each step turns all crossing layers through 180° at an integer hinge. Finish all bends in one stack, minimizing turns. No unfolding, layer limit, paper thickness or continuous collision model. The interactive input limit is 64 bends.

```ts
import { search } from './strip/search.ts'
import { largest } from './strip/policies.ts'
import { verify } from './strip/verify.ts'

const word = 'MMMMVVM'
const candidate = search(word, largest).program()
const trace = verify(word, JSON.parse(JSON.stringify(candidate)))
const alternative = verify(word, search(word).program(1))
```

- [Program](strip/program.ts) is the interchange format. A model tag, target string and ordered world-space moves suffice. Replay signs describe a face-up layer. A saved program contains no trusted scores, coordinates or assertions of optimality.
- [Verifier](strip/verify.ts) parses a candidate against a caller-supplied target and follows every original vertex. Coincident neighbors identify already bent joints, which cannot separate. It checks orientation, new bends and the final goal before returning frames. A run with k moves yields k+1 frames. [Studio](studio/diagram.ts) samples poses from those frames. Stack counts do not specify layer order.
- [Interval search](strip/search.ts) tries every viable hinge, with a memoized best continuation per interval. Its loops scan O(n³) possible hinges altogether. The cache holds O(n²) costs and linked choices. A [policy](strip/policies.ts) retains a nonempty subset at each state. A forced first move instead leaves the rest unrestricted when using the default policy.
- [Two ends](strip/two-ends.ts) adapts [earlier work](research/related-work.md) to a quadratic sweep. The two planners share [mirror radii and coordinates](strip/interval.ts). They are not independent oracles.
- [Batch search](strip/shared.ts) caches one unsigned problem up to independent parity flips and reversal, then reconstructs side and sign for the requested input. The cache belongs to the caller. String normalization takes linear time per visited state. This is an experiment in sharing across a corpus. The visualizer uses the quadratic sweep for one strip.
- [Oracle](oracle.mjs) traverses vertex chains without the sign-mirror shortcut. It admits dead ends and tests actual continuations. It caches one geometry graph per current length and rejects words longer than 16. [Census](census.mjs) checks every word through 12 bends. The hash in [studies.json](studies.json) covers each pattern, greedy, best-ties, optimum and two-end costs, then each forced total in hinge order, including Infinity for dead ends. Generate a fresh report with `node crease/census.mjs --print` and investigate any differences before updating evidence.

## Extending the lab

A new planner implements `(pattern: string) => Program`. Check a saved witness with the verifier, and compare optima to an independent oracle. A rule that changes valid histories needs its own model and checker. [The capacity experiment](probes/capacity.mjs) shows why a different policy cannot add a tool limit to A1. [Spacing](probes/spacing.mjs) and [sharing](probes/shared.test.mjs) have separate tests. [Lean](proof/Strip.lean) proves spacing, Fibonacci growth, executable predicate equivalence, parity and window transfer. It does not prove the full optimizer, the TypeScript implementation, the physical model or originality.

## Study 007 · Mixed, uneven strips

[Read the method and limitations](mixed/README.md). Open `/crease/mixed/demo/` on the development server. This is a separate decision problem. The A1 optimum and its verifier do not apply.

## Study 008 · One schedule for every feasible assignment

[Manuscript](mixed/paper.tex) · [Proof and reproduction guide](mixed/README.md) · [Interactive example](mixed/demo/index.html#routes)

The comparison-only solver avoids coordinate sums. Lean now verifies an executable decision and a common schedule in the reduced interval model. The counting and longest-route results follow by a separate forest argument. For the dependency-free Node 24 checks run `node crease/mixed/reproduction/run.mjs` at the root.

## Study 009 · Shortest all-layer folding by scale

[Methods, APIs and reproduction](lab/README.md) · [Research note](lab/method.tex) · [Interactive experiments](lab/demo/index.html)

Use `npm run crease:quick` for the fast differential check and `npm run crease:check` for the solver audit. The new lab covers exact shortest programs on assigned strips, an index for repeated cuts, and minimum peak load and repair on mixed strips.
