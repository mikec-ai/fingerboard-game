# Study 007 · Mixed strips

Given a sequence of positive panel widths and mountain, valley or unknown directions, decide whether all hinges can be bent using all-layer simple folds. Return a sequence when possible. A positive result need not finish at width one or minimize moves. [Research record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-007.md) · [Derivation](note.tex)

## Try it

From the repository root with Node 24 and npm dependencies installed, use `npm run dev` then `/crease/mixed/demo/`. For a single portable page run `node crease/mixed/demo/export.mjs /tmp/Mirror.html`. The saved page needs no server.

```ts
import { linear } from './linear.ts'
import { assignments } from './assignments.ts'

const gaps = [2,1,1,2]
const result = linear({gaps, signs:'M??'})  // 2M left then 3V left
const editor = assignments(gaps)
editor.set(1,'M')
editor.exponent()                         // 1, two possible labelings
editor.set(3,'M')
editor.exponent()                         // null, no labeling
```

The input has n signs and n+1 gaps. Gaps are positive safe integers and their sum must also be safe. A move's at field is a one-based original boundary index, not a distance. Its sign is the world bend for a face-up layer. The shorter side turns and the longer stays fixed, left moving at midpoint ties. Thus later coordinates still match surviving original marks. A failed result contains only the successful prefix. Prefix replay alone cannot certify infeasibility.

## Reproduce

- `npm run test:crease:mixed` typechecks and runs unit tests, exhaustive decisions and dynamic count checks. The independent exponential oracle is for small cases only.
- `npm run test:crease:mixed:lean` uses Lean 4.19.0 from elan or the LEAN variable. Seven checked statements cover gap queries, reuse and bounds on abstract operations. The TypeScript correspondence, the greedy lemma and counting argument are outside those proofs.
- `npm run test:crease:mixed:ui` exercises the standalone viewer in Chromium via Playwright. Set CHROMIUM to override /usr/bin/chromium.
- `node crease/mixed/bench.mjs > /tmp/run.json` emits independently reproducible counts and variable timings. [Archived run](timings.json) includes repetitions, raw measurements and CPU details. The hash identifies the inputs in run order. The geometric stress cases are designed examples. There is no claim about a natural distribution.
- `pdflatex -output-directory=/tmp crease/mixed/note.tex` builds the research note. The optional numeric timing table describes the archived run.

## Changing a component

[model.ts](model.ts) is the only shared dependency of the two planners. [baseline.ts](baseline.ts) implements the paper's outside-in refinement by testing each gap directly. [linear.ts](linear.ts) replaces that test with a precomputed index. A gap comparison counts an equality or order test between two gap values. It includes index construction but excludes index arithmetic and sign checks. [oracle.mjs](oracle.mjs) imports neither planner. It tracks original vertices and explores legal turns irrespective of any future geometry obstruction. [assignments.ts](assignments.ts) compiles the all-unknown route into a constraint forest for single-mark updates. [census.mjs](census.mjs) checks the completions by enumerating fully assigned words in the oracle. The demo still recomputes a full route when a mark changes. Only the count update and query take constant time after compilation.
