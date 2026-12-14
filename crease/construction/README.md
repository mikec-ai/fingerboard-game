# Study 014 · The cost of starting flat

Try [the sixteenth crease](demo/index.html) and [two out of four](demo/crimp.html). Both work offline. In the first, try a first hinge of 10, then cut the strip. In **Replay a plan**, compare Sweep and Rays on 255 sites at turn 129. The second page lets you see what extra signs appear when you turn the whole packet.

[Paper source](note.tex) · [Superbee record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-014.md) · [Scope audit](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/014/review.md) · [Independent review by Claude](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/some-layers.md)

## What we can show

Every turn rotates a rigid portion about an integer hinge. A complete reset is free. The last sign at each material site wins. No exterior site can ever bend. Consider n consecutive marks with either a uniform or alternating target. Write m = floor(log₂(n+1)) and T = m(m+1)/2.

| Unfold | Motion | Necessary turns | Sufficient turns | Evidence connecting the bounds |
| --- | --- | --- | --- | --- |
| Complete | Entire world side, infinite ends, old tips carried | T | O(m²) via Grid | Shared discrete model. Formal lower bound and geometric primitives, written scheduling proof |
| Complete | Same, cut at 0 and n+1 | T−1 | O(m²) via Grid | Finite lower bound and restriction of an end-free transcript |
| Complete | Exposed successive layers, alternating signs | T−1 | O(m²) via Crimp | Lower bound transferred via the ordered-color model. Upper bound permits stationary tips and independent choice of viewing face |
| Complete | Exposed successive layers, uniform signs, genuine flat folding on infinite material | T | O(m²) via Grid | Transferred lower bound on actual flat folds. Uses whole-side motion including carried tips with independent viewing face for the upper bound |
| Complete | Entire world side, no tip contact, infinite ends | T | O(m² log(m+1)) via Pebble | Lower bound inherited by restriction. See the stronger bound in Study 015 |
| Partial rewinds allowed | Entire world side, infinite ends, uniform or alternating | T | O(m²) even without contact | Separate [fold-tree lower bound](https://github.com/mikec-ai/fingerboard-game/blob/232f869/crease/claude/finite-ends/lean/Reverse.lean) and Study 015 shifted construction |

[Study 015](../transfer/README.md) gives explicit ceilings for every n, an ordered-layer check through 2²⁰, and a new construction without tip contacts. The guaranteed Grid width gives a ceiling with leading term 40a², for a=max(2,⌈log₂ n⌉), and an additional term of order a^(8/5) with a large constant. The adaptive planner has a 52a² leading ceiling including fallback. Individual runs at smaller spacings certify only those particular programs. Requiring exposure on the swing face rules out the default Grid transcript at n=116.

A previously bent tip can touch a later hinge in Grid. It rides with the moving packet. Only straight crossings get fresh signs. Page 10 explains the ordering and viewing-face assumption. The selective pleat proof allows stationary tips behind an exposed packet. The separate conservative verifier rejects any old tip at a whole-side hinge. This distinction matters when comparing an implementation to a physical definition.

[Cardinal et al., Theorem 1](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=5) already report an O(log² n) upper bound. Page 11 tests two particular operations that we could not reconstruct with complete resets. The proposed bounds here use an independent construction and the counting results from Study 013. No priority claim, general optimum, or physical-sheet validation. The [ISAAC version, Theorem 1](https://erikdemaine.org/papers/PleatFolding_ISAAC2009/paper.pdf#page=5) uses reverse unfolding and exponent 1+√2. The journal statement uses complete unfolding. Our literal replay of the disputed steps leaves that proof unresolved. Neither issue affects the shifted rewind construction or Grid.

## How to run

Use Node 24, Lean 4.19.0 with its standard library and Python 3.12. Run in this folder with the sibling reset folder intact. Set LEAN to the absolute path to lean if necessary. The core suite uses no network, repository metadata or package installation.

    sh verify.sh --proof
    sh verify.sh
    node counts.mjs
    PLEAT_LONG=1 node --test selective.test.mjs
    GRID_WIDE=1 node grid.audit.mjs

The first command compiles a clean copy of the Study 013 and 014 modules and audits 53 + 50 dependency reports. The full command also runs the Node tests, the independent Python interpolation and finite-window checks, and a symbolic last-write audit through 2^50 sites. The last two commands are extended checks. The deliberately loose proof parameters are expensive at large sizes.

- **Grid** spaces checkpoint representatives on an odd multiple of the period. Extra grid addresses let one preparation transfer many records. See pages 8–10, grid.mjs and slots.mjs. The default tries smaller widths with checked paths. The wide option uses the proof width. Both have the same asymptotic bound.
- **Crimp** uses layer selection only at the second hinge of an adjacent pair, in pleat.mjs. The selector is essential. Reversing every even sign can change which face is available.
- **Pebble** carries each checkpoint separately and avoids old tips. **Rays** treats single distances separately. **Sweep** uses the smaller of two covers by paths with nondecreasing steps. It is often shorter than Grid in the reported range. These are upper bounds on the minimum turn count. The viewer compares Rays and Sweep and includes the two small witnesses from Study 013.
- **Verification** uses verify.mjs for whole sides and selective.mjs for a conservative class of packet motions. The latter tracks exposure, both exterior rays and propagation through material. The independent grid.audit.mjs derives signed progressions from the actual hinges and checks all final signs, without expanding the strip. Its accepted format is narrower than the set of all legal turns. A passed audit certifies the discrete coordinate rule.
- **Formal scope** spans the geometric and counting theorems on page 12. FiniteSweep.lean proves arbitrary prepared sweeps with full cells. FiniteGain.lean proves the single-address suffix extension with tighter clipping. The full schedules, their cost estimates, continuous physical interpretation, and correspondence to the JavaScript code are separate arguments.

Each plan is a sequence of phases. Each phase starts flat. A turn has world hinge h, moving side left and rising sign sense. A decreasing crossing gets the opposite sign. An optional layers count denotes selected exposed crossings. The planner takes n from 0 to 2^50. Dense replay is suitable only for modest n.

    node --input-type=module <<'JS'
    import {grid} from './grid.mjs'
    import {auditGrid} from './grid.audit.mjs'
    const n = 2**50
    console.log(auditGrid(n, grid(n)))
    JS

## Study 016 · Grid at the guaranteed width

The [Grid referee](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/grid-referee.md) found that V8 exhausted its single Set capacity when the original planner saved more than 2²⁴ distinct edge repairs. Grid now records dyadic blocks and runs of equally spaced addresses, with packed pages for the edge repairs. Iteration expands one phase at a time. The order and signs are unchanged.

Use **gridProgram(n, goal)** for a consistent replayable stream. It exposes length in phases, cost in paid turns, singles in final individual repairs, at(i), reduce, ordinary iteration and backwards(). The last method reverses the order of phases and keeps every phase in its original turn order. Each read produces fresh phase arrays. Changing a phase does not modify the compressed program.

For compatibility, grid and scheduleGrid return ordinary mutable arrays through 2²² **paid turns**, including all the original default benchmarks. Larger outputs automatically use the stream interface. Use at(i) for indexing a stream. To avoid exhausting memory on large plans, consume each phase and discard it. The legacy auditGrid expects an ordinary array. The following independent checker reads only the stream of actual turns and the requested target.

    node --input-type=module <<'JS'
    import {gridProgram} from './grid.mjs'
    import {auditGridStream} from './grid-stream-audit.mjs'
    const n = 2**20-1
    const goal = {wide:true, first:'V', pleat:true}
    const plan = gridProgram(n,goal)
    console.log(plan.length,plan.singles,plan.cost)
    console.log(auditGridStream(n,plan.backwards(),goal))
    JS

    node --test grid-program.test.mjs
    node --max-old-space-size=2048 grid-large.mjs 44 50

The stress inputs are 2⁴⁴−1 and 2⁵⁰−1 sites. The second program has 139,212,613 paid turns and 21,661,793 distinct individual repairs. The stream checker tests both unbounded ends and the last sign at every site. It supports left-moving dyadic Grid blocks with nondecreasing address gaps, whole-side contact permitted, expected rising signs and descending periods in reverse order. A rejection can mean an unsupported proof format. It says nothing about material thickness, partial unfolding, or general optimality.

## Optional independent comparison and viewer checks

With the separate review revision available in Git, run the following to compare Sweep, Pebble and Crimp against Claude's unmodified stack simulator. The extracted package does not include that branch. Its simulator encodes cell 59 as its own separator and uses 32-bit sign masks. The adapter restricts movement checks to sizes 1–58 and compares complete signs through 31. It checked 16,178 movements including 668 selective ones, and 186 complete words. Claude's other computational reviews concern different solvers.

    git show 0eca42f76e59464af7318c34f5c7083e9fc87cc9:crease/claude/some-layers/sim.mjs > /tmp/crease-014-independent.mjs
    node cross.mjs /tmp/crease-014-independent.mjs

With Playwright and Chromium installed, run the offline interaction checks below. Set CHROMIUM to override the browser executable. The tests use emulated mobile and desktop viewports. Physical-device testing remains open. The paper builds with pdfLaTeX, including Palatino, TikZ and microtype.

    node demo/pack.mjs
    node demo/check.mjs
    node demo/crimp-check.mjs
    pdflatex -halt-on-error note.tex
    pdflatex -halt-on-error note.tex

To rebuild the distribution from a committed Git checkout with these dependencies, run `sh release.sh /path/to/output`. This exports HEAD, compiles the draft, regenerates the table, extracts the new ZIP, verifies its checksums, runs the extended suite and tests both extracted HTML files. The optional comparison against Claude's branch is separate.
