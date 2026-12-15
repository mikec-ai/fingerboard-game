---
type: Project Plan
title: Research atlas · Crease
generated:
  by: openai/codex
  at: '2026-12-15T16:08:08.578Z'
superbee_updated_by: openai/codex
---
# Research atlas · Crease

[Recipe](project.md) · [Results](experiments.md) · [Comparison matrix](comparison.md) · [Architecture](architecture.md) · [Grooming](grooming.md) · [Foundation](foundation.md)

## What changed our decisions

| Contrast | Experiment and consequence |
| --- | --- |
| [FOLD and Rabbit Ear](code/formats.md) vs [precise plan checking](code/verification.md) | M and V can give identical coordinates. Keep signed turns as the program, regenerate frames from checked moves, and corrupt a sign in negative tests. |
| [Animation and physics](code/simulation.md) vs [physical constraints](papers/physical.md) | Endpoint poses do not establish clearance. Sample from immutable snapshots. Preserve stack information only for questions that need it. |
| [Published substring search](papers/simple.md) vs [fold-and-cut](papers/related.md) | Credit Erickson for the DP observation and Hu et al. for closely related two-choice pruning. Compare both ends in a quadratic table. |
| [Search implementations](code/algorithms.md) vs [precreasing and parity](papers/precrease.md) | Symmetry caching from a construction solver and integer parity suggest sharing across strips. Four ablations reduced 8,190 decisions to 1,087. |
| [Prefix algorithms](papers/strings.md) vs [spacing and three squares](papers/spacing.md) | A related inequality has a different predicate. Prove A1 spacing directly and check the bridge to the solver. |
| [Motion and layer order](code/algorithms.md) vs [thickness](papers/physical.md) | An external checker accepted 32,760 final stacks across four solver configurations counting repeated solutions separately and rejected the same number of deliberately corrupted ranks. This evidence covers final order only. |

The [initial survey](literature.md) is historical. Primary notes identify examined sections, algorithm assumptions, pinpoints, reproduction probes and missing evidence. The matrix compares hand-coded techniques, without automatic review of whole repositories. No priority or state-of-the-art claim.

## Foundation opportunities at the time

1. **Prove the capacity reduction or break it.** Review the smallest failure and the proof obligation that every merge of coincident straight marks persists until all bend together. Try to disprove equal future costs for two histories with the same signed loads. Include lost feasibility. Keep this model separate from physical claims.
2. **Measure costs of reuse.** Compare cold single inputs, repeated families, and a frozen unseen mixture. Measure solved fraction, exact cost, elapsed time and peak bytes including key construction. Reject any claim of faster code from entry counts alone. Archive adversarial uniform, alternating and Fibonacci cases.
3. **Continue the literature search.** Follow Hu et al. §3 and Arkin et al. §8 forward, plus complementary word symmetry and center-exempt antipalindrome references. Seek an equivalent or faster published bound before claiming novelty. Test one external solver under matching rules if found.
4. **Defer a language front end.** The checked move program already connects search to replay. Revisit syntax when a second validated model or repeated human task makes concrete demands on it. Never infer continuous feasibility from this certificate.

## Study 007 · New evidence

[Linear mixed strips](study-007.md) · [Outside techniques](exploration.md) · [Prior-art check](007/prior.md) · [Signed constraints](007/exploration.md)

A static index can serve the entire decision problem even when a fold changes the remaining assignments. The key is to separate geometry from sign validity. The argument applies to Akitaya's feasibility rule. Do not import it into the shortest-schedule or capacity experiments without a new proof. The follow-up queue is now split between the earlier A1 questions above and rejection certificates for mixed strips.

## Study 008 · One schedule for every completion

[Decision and schedule](study-008.md) · [Priority objection](008/priority.md) · [Extreme proof](008/review.md) · [Longest history](008/exploration.md)

One can exhaust the left end and then the right. No sums of widths are needed. Each new root is a free sign before pins. A common geometry schedule maximizes the number of turns and supports a linear-time minimum forcing set. Lean proves the reduced decision and common schedule. The forest deductions, connection to layers and full optimized runtime use separate arguments.

The live implementation is in the local research branch. The next bridge to formalize is from the gap test to the coordinate model, including contact exactly at the outer edge, followed by the equivalence of both directional sweeps to the specification. For human-facing explanations keep the rejection-certificate experiment in the [exploration queue](exploration.md).

## Study 009 · Which structure survives each objective?

[Portfolio](study-009.md) · [Single threshold](009/challenge.md) · [Multiple scales](009/dyadic.md) · [Failure witnesses](009/cuts.md) · [Partition](009/review.md) · [Prior art](009/prior.md)

A single strip supports multiple queries. For fully signed strips, restriction makes the optimum monotone under trimming and makes feasibility hereditary. Two directional mirror limits per mark feed both the shortest program and the obstruction scans. For partially signed strips, a geometry-only partition with relative signs serves peak load, counts and repair. A cost table indexed only by surviving boundaries would lose promises made to unknown marks.

### Queue at the close of Study 009

1. Try to falsify the near-linear optimization result against the full revised Uehara chapter and algorithms for shortest two-ended word derivations. Ask an external reviewer only with authorization. Close the formal gap from gap comparisons to coordinate turns and formalize the light-turn exchange, including failed searches and exact threshold crossings.
2. **Resolved in [Study 010](study-010.md).** Test whether inclusion-minimal obstructions can be recovered in linear or near-linear time under partial assignments. Reject merely checking opposite fixed marks. The forced relative signs of marks can persist through many turns. Begin with mixed vertex enumeration and an independently computed frontier by sliding endpoints.
3. Reduce the extra logarithm in the optimization index. Charge all binary lifting tables, sorted events, reconstruction and retained versions. The threshold solver still beats the hierarchy on the archived 16,384-mark families. Keep the practical reference when attacking the worst case.
4. Investigate the shortest route under a cap on simultaneous fresh-bend weight. An arbitrary history can merge partition groups. Equal surviving endpoints can hide different accumulated weights. Begin with a separation example or prove a sufficient state representation before proposing an algorithm.

## Study 010 · Which constraints survive a cut?

[Result](study-010.md) · [Prior art](010/review.md) · [Lean](010/proof.md) · [Oracle](010/oracle.md) · [Scale](010/demo.md) · [Exploration](010/exploration.md)

The second Study 009 question has a linear answer. A visible pair of panels forces a midpoint fold on its own substrip. The spans of affected marks nest or are disjoint. A cut keeps exactly the spans with both terminal panels present. Pair reflected sign classes once per join. The resulting static index supports all mixed-sign cut decisions, minimal failures, completion exponents, additive repair and optimal tie counts. See the result for cost assumptions and scope. Treat this as a single advance pending external review.

### Priorities at the close of Study 010

1. **Shortest program with unknown signs.** Use the same pins M???V?? from the puzzle but set all eight widths to 1. Every completion folds. Three turns require three exact halvings. The first equates mark 1 with the opposite of 7, the second equates 7 with the opposite of 5. Hence 1 and 5 must agree. A test that forgets this promise accepts three turns. The exact optimum is four. Complete to MMMMVVM and turn left onto right at 1, 4, 6 and 7 with senses M, M, V, M. The independent A1 vertex search confirms 20 completions of optimum four, eight of five and four of six. Determine which additional constraints a chosen opening introduces beyond those forced by visibility. Try to compress only those unresolved promises.
2. **Formal and independent review.** Check whether known folding algorithms imply the visibility theorem and sign-class reduction. The [review](010/review.md) lists uncovered sources. Finish the gap-to-coordinate bridge and prove the class and range-minimum arguments. Track the shortest-program priority question in parallel with that work.
3. **Remaining optimization work.** Keep the Study 009 logarithmic-factor and capacity questions separate. Retain the practical threshold baseline. For a fast rejection explanation, try replayable parity paths tied to visible spans. An inclusion-minimal interval gives a location, while a proof of impossibility should explain it.

### A family for the shortest-program challenge

Take N=2^k equal unit panels with k≥3. Prescribe just marks 1 and N/2+1. The minimum is k if their signs agree and k+1 otherwise. Each turn leaves at least half the width. To reach width one in k turns, every turn has to halve. Choose the left half as moving by symmetry. The first halving puts mark 1 on N−1 with reversed orientation. The second also puts mark N/2+1 there with reversed orientation. Both remain straight until the final turn. Equal pins permit this schedule using the opposite world sense at N−1. If pins disagree, first fold the leftmost panel at 1. This consumes the first pin. The same k hinges N/2, 3N/4, …, N−1 now work, with only the second pin to satisfy. The initial extra fold leaves the midpoint turn legal since its left part is shorter by one panel.

This handoff observation was tested separately from the release. Repeat with the exported source at the repository root and Node in module mode. All 64 choices through 262,144 panels passed. An initial test put the constrained sense one step too early. Alignment after the second turn is distinct from bending on the last turn.

```js
import { replay } from './crease/mixed/oracle.mjs'
for (let k=3; k<=18; k++) {
  const n=2**k, h=n/2
  const gaps=Array(n).fill(1)
  const turns=Array.from({length:k},(_,i)=>n-(h>>i))
  for (const p of ['M','V']) for (const q of ['M','V']) {
    const strip={gaps,signs:p+'?'.repeat(h-1)+q+'?'.repeat(h-2)}
    const moves=turns.map((at,i)=>({at,left:true,sense:i===k-1 ? (q==='V'?'M':'V') : 'M'}))
    let ok=true
    try { replay(strip,{foldable:true,moves}) } catch { ok=false }
    if (ok!==(q===p)) throw Error('Halving mismatch')
    if (!ok) moves.unshift({at:1,left:true,sense:p})
    replay(strip,{foldable:true,moves})
  }
}
```

## Study 011 · How much history must a shortest program remember?

[Decision and release](study-011.md) · [Independent challenge](011/oracle.md) · [Formal scope](011/proof.md) · [Exploration](011/exploration.md) · [Review](011/review.md)

A projected word suffices to describe what remains after a mixed turn. Counts alone fail on `M????VM`. Reversal of a program exposes two walks with limited growth. Their ranges restrict the number of turns of each parity, while doubling limits the number of marks those turns can hide. The resulting solver is exact in the strip model with an exponential general state bound. For N panels and p initial pins there are at most N² times the sum of C(N−1,j)2^j for j from 0 through p states. Projection never multiplies a pin. This gives polynomial growth for each fixed p with degree depending on p.

### Priorities at the close of Study 011

1. **Attack dependence on pin count.** Can one achieve f(p) times a fixed polynomial in N, or exhibit a large family of distinguishable histories? Try equal endpoints, equal parity ranges, equal counts, then compare residual costs and admissible suffixes. Start from the 010 family above and the 011 collision. An optimum-preserving merge needs an argument that also covers unequal widths.
2. **Seek a genuinely independent challenge for 009 and 010.** The directed limit equivalence is now proved. Optimized tables, range operations and visibility-class merging remain. Check the gaps listed in the literature review before claiming originality. No external reviewer has been engaged.
3. **Compare fairly on new workloads.** A measured threshold baseline beats multiscale on the current suite. Benchmark the direct decision scan against the guarded and indexed versions, give all methods the valley shortcut and separate successes, easy rejections and deep obstructions. Include the cost of returning a path only where it is required. Keep the existing archive as a regression suite.

## Study 012 · Capacity, signs and optimal continuation sets

[Decision](study-012.md) · [Formal statement](012/proof.md) · [Sparse solver](012/sparse.md) · [Sign registration](012/scale.md) · [Pin lower bound](012/pins.md) · [Gray codes](012/exploration.md) · [Prior art](012/prior.md) · [Other team's review](claude/review.md)

At the tight deadline the number of normalized successful shapes on free unit strips is exactly P(2D), where D is the number of panels missing from 2ᵏ and P counts ordinary binary partitions. Other strips can only lose shapes. Budget search, registered signs and sparse decoding share this observation. Count it as one algorithmic advance with several implementations. At the same interval and depth a p-pin input can require Θₚ(Nᵖ) different optimal continuation sets, yet the family has a common optimal suffix. This rules out an explicit-state strategy while leaving a one-witness algorithm possible.

### Solver priorities

1. **Combine independent reviews with the formal model.** The [Claude audit](claude/lean.md) connects reduced histories with a layered interpretation. The [joint proof](012/compose.md) now checks the executable minimum for the specified layered model. Next certify witness extraction or the projected sign summary, then the cost of the executable loops. Keep the proof of code performance separate from finite timing.
2. **Exploit common suffixes.** Can one select a single optimum in f(p)poly(N) without enumerating distinguishable continuation sets? Try a representative family argument. A universal family must survive the pin construction and the same-interval counterexample from 011. Use strong partial-sign comparators as they become available on the independent branch.
3. **Attack large D.** Find a compact certificate or stronger negative bound for the first deadline above a power-of-two panel count. The current count can be very large even before adding one turn. Compare against direct endpoint, power-of-two and parity probes. A combination of budget and pin count is a separate parameter.
4. **Prior art and comparison.** Keep the [hairpin lower-bound analysis](012/hairpin.md) separate from a real reduction. Reconcile the ongoing [Claude review](claude/review.md) against its exact baseline before adopting further claims. The 2015 chapter and portions of the 2026 source remain unchecked.

### First priority at the close of Study 012

Can we close the gap for all-layer precreasing with free complete resets? [Read the new bound and exact controls](012/reset.md) and [compare the precise published questions](012/frontier.md). The first hinge forces every subsequent write in its phase to have an opposite twin. A weighted count of unfinished sites then costs Ω(log² n) for uniform signs or pleats. Lean checks the arithmetic conditionally. Before another round of speed tuning, try to violate pairing, find a mismatch in the material or unfolding assumptions, or recover an earlier proof in the literature. A finite-end counterexample already exists. Treat the [kneading connection](012/kneading.md) as a separate symbolic result. Any map extension first needs a proof that the section choices and objective decompose.

## Study 013 · Full resets and historical programs

[Results](study-013.md) · [Two-color argument](013/prior.md) · [Sharp arithmetic](013/blocks.md) · [History](013/history.md) · [Independent review of 012](claude/reset-review.md)

Lean proves the end-free all-layer lower bound from actual integer motion, and a bound one smaller for a relaxation with a rigid moving color, fresh bends and complete resets. The asymptotic gap appears in both the 2012 MIT notes and 2020 JAIST slides. The [literature search](claude/novelty.md) has explicit gaps. Priority and outside review are pending.

### Decision at Study 013

1. First scrutinize the mapping from Arkin's simple folds into the two-color rules. Compare the independent review tracks against the exact endpoints. In particular, a theorem that starts with alternating writes has a different scope from deriving them from material colors. Challenge the separate all-layer strictness argument. Do not generalize to partial rewinds.
2. Use the [archive track](013/history.md) to define a reconstruction task with hidden intermediate states. Benchmark a solver on held-out drawings only after defining what discrepancies a human can actually score. The [reusable ruler](013/guide.md) already suggests separating preparation from application cost.
3. For no-unfolding programs, include Claude's [anchored recurrence](claude/assigned.md) and [mixed bounds](claude/mixed.md) before timing additional solvers. Keep the fixed unit-width and unknown-sign questions separate. Their running-time and optimality claims are distinct.

## Study 014 · Matching order for full resets

[Study and decisions](study-014.md) · [Grid proof](014/grid.md) · [Large-scale audit](014/grid-audit.md) · [Independent critique](014/review.md) · [Selective route](014/pleat.md) · [Two interactive checks](014/demo.md)

The proposed order is Θ(log² n) for uniform and alternating targets in the specified whole-side model. The proof permits an old tip to touch a later axis without receiving a sign. It combines the 013 lower bound with a backward construction in which powers of two are recorded far enough apart to transfer together. A narrower rule forbidding even tip contact leaves an extra log log n factor in our whole-side upper bound. These are hand results supported by formal components and independent transcripts, pending outside scrutiny. The published literature already states a quadratic logarithmic upper bound.

### Decision at the end of 014

Seek a fresh review of the signed representative argument and the exact exposed-layer semantics before any public novelty claim. For a formal follow-up, extend the [verified geometric primitives](014/finite-lean.md) to the [traversal](014/slots.md), clipped full cells and interpolation. For a separate mathematical problem try eliminating tip contact without losing the order. Keep [Claude's no-unfolding minimization problem](claude/some-layers-min.md) separate.

## Study 015 · One sign changes the price

[Results and protocol](study-015.md) · [Response to the Grid review](015/fable.md) · [Periodic classification](015/periodic.md) · [Recursive schedule](015/chunks.md) · [Undo a single fold](015/rewind.md) · [Applications](015/demo.md)

Two mixed parities suffice to change the optimum under complete resets to Θ(log² n / log log n). With exactly one mixed parity the written order remains Θ(log² n) even banning old tips. With neither, a strict recursive construction comes within an iterated logarithm of the lower bound. The [audit](015/review.md) proves this factor is inherent to that schedule. The [separate model review](claude/models.md) also motivated a simple shifted construction when partial rewinds are allowed. These are model-specific written results supported by formal components and checked programs.

### Decision at the end of 015

The highest-value proof task is composition of the Lean mixed block over every clipped boundary. The algorithmic task is to combine outer transfer with inner refinement, since rescheduling the present recursion cannot remove its overhead. For comparison across papers check endpoints, the unfolding rule, allowance for carried tips and visibility separately. No external priority claim or outreach.

## Study 016 · The last writer

[Study and release](study-016.md) · [Lean theorem](016/lean.md) · [One residue](016/anchor.md) · [Carried upper](016/price.md) · [Strict obstruction](016/alternate.md) · [Review and lower](016/review.md) · [Stress test](016/architecture.md) · [Checkpointing](016/weighted.md)

The end-to-end Lean compiler and converse now settle exactly when a fixed motif admits cost o(log² n) in either whole-side complete-reset model. Both parities must contain both signs. The universal window floor gives the matching order for that branch. The hand upper on uniform or alternating targets with carried tips now has leading coefficient 3, against the lower coefficient 1/2. Neither is a claim about selecting individual layers. The strict zero-mixed case still has the iterated-log gap. A new obstruction rules out concentrating the entire suffix history on a few regular classes at a positive fraction of middle scales.

### Decision at the end of 016

Attack the strict gap by tracking the entire touched support in reverse, counting how a dispersed support can double. Challenge the new mirror-pair lower bound and the three-preparation construction under separate review. The candidate stronger linear correction at the end of 016/review is exploratory. Formalize the paired batch before its scheduler. Preserve Packet as the uniform practical control. Do not infer priority, physical validity or an all-model result.

## Study 017 · Folding by the golden ratio

[Study and release](study-017.md) · [Construction](017/golden.md) · [Independent challenge](017/review.md) · [Formal scope](017/lean.md) · [Practical comparison](017/upper.md)

The strict order gap from Study 016 closes in a written proof. Strict uniform and alternating signs cost Θ(log²(n+1)) paid turns on the whole line with full resets. The same programs are allowed under tip contact. Together with Study 016 this gives Θ(log² n / log log n) when both parity subsequences of a fixed repeated motif contain both signs and Θ(log² n) otherwise. The upper bound in the latter case can also be applied separately to fixed residue classes. Constant factors remain unresolved.

### Decision at the end of 017

Formalize the all-length schedule, especially the existence and enumeration of each translation, before seeking an external referee with permission. Continue reducing the large finite overhead separately. Investigate which dispersed supports enable cheaper reuse. The [signals track](signals/astra.md) is a separate nonperiodic challenge on another branch.

See the [handoff after Study 017](../context-notes/crease-after-017.md) for starting revisions, parallel assignments and verification criteria.

## Study 018 · Paying only for new creases

[Integrated verdict](study-018.md) · [Model review](018/model.md) · [Earliest batch](018/implementation.md) · [Deterministic credits](018/tilt.md) · [Signals sharp proposal](signals/frontier.md)

The original universal 1.8 bound survived internal review. The signals team proposed coefficient one. A second written argument here gives the same candidate rate by a different method. It uses shortest intervals, weighted symmetric pairs and the exact cost of descending ranks. For every binary target the proposed upper cost is (1+o(1)) n/log₂ n. Counting gives the matching lower term for almost all binary targets. Study 017 still matters for inexpensive fixed motifs. No finite optimum or practical constant follows.

### Decision at the end of 018

Independently attack the weighted selection and its connection to geometric coverage. Formalize the per-center credit and the first-hit partition in Lean. Index claims by proof, meaning the original 1.8, the signals Fourier proposal, or the separate credit proof. The old 017 scheduling gap in formalization remains live. Coordinate finite experiments with [signals](signals/next.md).

## Study 019 · The sharp price of folding

[Theorem and evidence](study-019.md) · [Integrated proof](019/selector.md) · [Referee](019/review.md) · [Next handoff](../context-notes/crease-after-019.md)

The hard-word and almost-every-word coefficient one is now machine-checked for integer strict all-layer folds with complete resets. Both directions concern certified programs, using the same turn semantics and no exterior bends. The alternate [Claude referee report](claude/sharp-referee.md) addresses the earlier signals hand proof. The Study 019 proof avoids the Fourier lemma entirely.

### Decision after Study 019

Prioritize independent audit of the ideal-paper inclusion and the exact published statement. Track efficient schedules and smaller sufficient lengths separately from correctness. Author contact still needs explicit permission.

## Study 020 · Entropy and folding

[Study and limits](study-020.md) · [Independent formulation](020/review.md) · [Reproduction](020/architecture.md) · [Handoff](../context-notes/crease-after-020.md)

For every stationary ergodic binary source the minimum number of turns in the carried-tip, whole-side model with free complete resets, times log₂(n)/n, converges almost surely to its Shannon entropy rate in bits. Lean verifies this for the actual minimum and for an independently written description of the motion. The same lower bound applies with strict contact prohibition. The upper proof uses carried tips. An alternating source of random phase and a fair independent source have identical one-site distributions but coefficients zero and one.

### Current decision

Probe the strict upper bound for dependent sources. A two-state source that rarely changes sign is a strong diagnostic. Coordinate with [the signals team](signals/synthesis.md) before duplicating work. Maintain separate tracks for physical inclusion, practical size, and literature review. Author contact requires the user’s permission.

## Study 021 · From cyclic shifts to Fourier decay

[Theorem and handoff](study-021.md) · [Independent review](021/review.md) · [Sparse sampling](021/exploration.md)

The two avoidance manuscripts share a choice problem. Lean proves that a single sequence of cyclic translations controls every frequency at every level and that the limiting coefficients decay under an explicit population growth condition. One exponential potential and one summable estimate replace the random choice argument for existence. The highest-value next proof identifies the limiting coefficients with the transform of a measure supported on the desired set. Preserve this revision for review as work continues.

## Study 022 · A probability measure and a quantitative avoidance example

[Proof, controls and next steps](study-022.md) · [Internal review](022/review.md) · [General fixed masks](022/architecture.md)

The limit coefficient identification from Study 021 is complete. Under its explicit growth condition the same law on the nested intersection has subcritical power decay. For fixed masks the proof now includes critical Hausdorff measure and dimension. The base-four example has dimension 1/2 and an exclusion radius of at least one fourteenth of a three-term progression's gap. A coarse endpoint obstruction can disappear after one refinement. Preserve such cases for a two-level test. The general optimal-dimension claim is separate.

## Study 023 · Which apparent progressions survive?

[Results and next steps](study-023.md) · [Independent review](023/review.md) · [Search](023/exploration.md)

For fixed masks with per-parent cyclic shifts, a cubic test decides universal avoidance and a positive relative gap. Lean verifies the exact threshold for masks requiring the second cut and constructs examples with dimension approaching one as the gap shrinks. At base 57 the maximum rises from six to eight retained digits. Finite maximality comes from a separate exhaustive search.

## Study 024 · The one-fourteenth limit

[Proof and evidence](study-024.md) · [Independent review](024/review.md) · [Interactive explanation](../artifacts/crease-024-the-one-fourteenth-limit.md) · [Fable’s wider range](claude/transfer-values.md)

The largest Hausdorff dimension of a subset of the line missing at least one of any three equally spaced targets by at least 1/14 of the spacing is log 2 / log (10/3). Lean proves the upper bound, compact attainment and matching suprema for cyclic masks, ordinary cells and full-support measures with subcritical decay. Independent rational arithmetic verified Fable’s nine wider-range case trees. The Lean value is specific to 1/14.

## Study 025 · Unique decoding and precision

[Study and evidence](study-025.md) · [Finite receiver](025/receiver.md) · [Rank argument and Claude handoff](025/referee.md) · [Three-input code](025/triple.md) · [Claude’s revised conjecture](claude/hypothesis-discrete-fourier.md)

The largest alphabet giving unit separation for a weighted sum has an ordinary limiting exponent. A single compact carrier of that dimension decodes uniquely and carries all strictly subcritical Fourier powers on one measure. The sharp Fourier dimension and the code exponent coincide at 1/h for h rationally independent weights, and at 1/2 for every nondegenerate two-input slope. The sharp theorem concerns ordered inputs. The general equality and the precise three-input value for (1,2,5) remain open in this study. A new code reaches 0.322903 against a ceiling of 1/3.

Next audit the prefix-tagged unordered Sidon candidate and try to close the (1,2,5) gap. A columnwise symmetrization alone loses the pairing of prefixes and suffixes.

## Study 026 · One bit of history

[Proof and handoff](study-026.md) · [Referee](026/referee.md) · [Sharp examples](026/converse.md) · [Claude’s review of the predecessor](claude/balance-referee.md)

One prefix question per digit preserves balanced solutions under passage from integer alphabets to compact sets. Lean constructs a witness at the finite exponent with every subcritical Fourier power on a single full-support probability. This proves the lower direction of corrected Conjecture C, including simultaneous systems, and gives an unconditional unordered Sidon example at dimension 1/2. There are ordered examples at each rational dimension in (0,1]. The matching obstruction for paired systems is a written proof. The general reverse inequality remains open. The [two-row test](026/grooming.md) explains why splitting a simultaneous system into single rows cannot establish it.

## Breadth · What is the price of separate work?

[Verdict and review handoff](breadth.md) · [Assembly](breadth/assembly.md) · [Distribution](breadth/distributed.md) · [Reversible logic](breadth/reversible.md) · [Circuit controls](breadth/circuits.md) · [Shared proof](breadth/architecture.md)

The key test is what can be deleted or shared. Three capped models agree on one stationary ergodic source. Across independent contiguous lanes, assembly joins and relay pins pay a separate maximum per lane. The three-stage reversible oracle can pool across lanes. The price ratio is bounded by two and approaches two in the example. Layout effects persist with identical counts of all windows through an increasing length. These are written deductions, pending external and literature review. The generic entropy principle alone was retired. Work on the Fourier converse remains paused.

## 15 December 2026 · Earlier comparison and folding control

[Verification record](law.md) · [Placement](law/placement.md) · [Code 36825b08](https://github.com/mikec-ai/fingerboard-game/tree/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law). Clean Lean replay across 240 modules, 5,726 safe declarations, 4,281 distinct theorem names, 44 required endpoints. Assembly and relay share a projection count, a codebook argument and one normalized limiting price with errors. That replay left the reversible upper bound open, so its factor two compared against a benchmark. A different comparison, optimizing information and output weight separately, loses an unbounded factor on the actual fair input laws. Classical precedents matter and independent novelty review remains open.

Moving the same nine bits changed the exact height-four folding cost from 64 to 84 despite matching all windows through length eight. The one-break control separates placement from a claim about randomness. A stricter parity-controlled test has an integer certificate and a provisional hand argument.

## 15 December 2026 · Matched machine costs

[Verification record](oracle.md) · [Guide](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-sharing.pdf) · [Source b2f8a49e](https://github.com/mikec-ai/fingerboard-game/tree/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle)

The three central claims passed a fresh Lean kernel replay. For independent stationary ergodic binary lanes of equal lengths with a shared error budget, assembly and relay minima converge to A and three-stage reversible gate minima to C in the specified units. For C > 0 the limiting ratios lie in [1,2]. One fair lane and d−1 constant-one lanes at c = d−1/2 and zero error approach the upper endpoint as d grows through powers of two, after the size limit. Separately optimizing information and load can underestimate all three prices by an unbounded factor.

This closes the machine comparison. Priority is unsettled. The packed and spaced layout theorem, full success exponent and any general connection to folding remain separate.

## 15 December 2026 · Unique sums and the dedicated mathematics board

[Fourier review, checks and active handoff](signals/unique.md) · [Proof Research review](signals/unique/methods.md). The written d/h argument survived internal review. Only the finite moment and union estimate have Lean coverage on that route. The parity experiment recovered 153,255 multisets and the separate-column control failed. The finite Erdős 241 study now has a separate public repository and [Superbee question](https://github.com/mikec-ai/math-research/blob/board/research-questions/us-241.md). A verified equivalence and a smaller logarithmic correction leave the leading factor open.
