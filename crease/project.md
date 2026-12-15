---
type: Project Plan
title: Crease · Research recipe v0.24
generated:
  by: openai/codex
  at: '2026-12-15T03:04:36.509Z'
superbee_updated_by: openai/codex
---
# Crease · Research recipe v0.24

Make the shortest valid folding program legible to a human. Long-term success means a reproducible improvement over the strongest comparable published approach on a meaningful problem. A faster demo alone does not qualify. Keep a [research atlas](atlas.md) and an append-only [experiment record](experiments.md).

## How to label central claims

A central result stays **conjectural** or **provisional** on this board until its stated conclusion has a complete Lean proof. An exception must explain the specific formalization gap and list the available evidence. A proof of a subclaim changes the label for that subclaim alone. Independent model review and literature checks run alongside formalization. See [verification practice](grooming.md).

## Run this loop for each study

1. Specify the paper, target, legal motion, objective and what a verifier can actually certify. Write down at least one falsifiable hypothesis, a stopping condition and the cheapest counterexample test.
2. Search papers, citations in both directions, implementations and datasets. Check publication dates, corrections, licenses, benchmark hardware, unfolding rules and whether the output is a decision, witness or optimum. Record mismatches and unresolved searches. Reproduce the strongest matched baseline before claiming progress against prior art.
3. Freeze the scoring rule, code revisions, inputs and budget. Start with exhaustive small cases. For larger studies separate development families and unseen families, group reversals and M/V swaps, freeze seeds and hashes before tuning. Once seen, move a holdout into the regression suite.
4. Implement a simple baseline, challenger and independent checker. Require every claimed solution to replay. Cross-check optimality by exhaustive oracle or matching lower bound when possible. A timeout is unknown. Invalid answers are failures. Save and shrink disagreements before optimizing.
5. Report paired costs, solved fraction, lower-bound gaps, wall time and peak memory where relevant. Use equal resources, repeated runs and spread for timing. Include losses and ties. Re-run the winner from a clean checkout and remove each proposed improvement in turn.
6. Give each study one human moment. Show a surprising example beside the previous method, let the reader predict the outcome, step the difference and change the input. Show the evidence and the boundary of the claim. Promote to 3D only when it explains something the simpler diagram hides, such as layer order or interference.
7. Append the result, negative evidence, artifact, next bet and any rule change with its reason. Advance the version when the recipe changes. If the objective is exhausted or incomparable, change the question explicitly and start a separate table. Sync the board after the study.

## Changes and next gate

v0.1 aimed to find a valid sequence. v0.2 switches to shortest programs because every unit strip here admits end folds. Keep all 8,190 examples as visible regressions. Never use them as unseen evidence. The [first study](experiments.md) gates the next one. A future compiler can share a small trace of hinge, side and bend with the renderer while keeping the verifier separate from search.

## v0.3 · Scrutinize, compare, disprove, simplify

Parallel batches have a [grooming reviewer](grooming.md) and an [architecture reviewer](architecture.md) with separate document and code ownership. Assign paper and implementation reviewers by problem family. Reconcile findings before publishing. The [foundation](foundation.md) gives the first handoff. Bring these roles back at integration during active work.

- Pin a source. Record the precise section or lines, model, objective, license for code, what transfers and what fails. Keep abstracts distinct from examined proofs. Follow citations across fields before making any originality claim. The second review found earlier work missed by the initial survey.
- Add the technique to the [comparison](comparison.md). State what two approaches treat differently. Try removing one difference. Construct the smallest case on which the simplification must fail. Keep the negative example. In particular, an interval alone fails under capacity constraints.
- Challenge a positive result with an independently written oracle. For an important mathematical rule, write the smallest precise theorem in Lean and compare the executable predicate with the reference implementation. State the gap between proof and code. A bound on tested lengths and a universal theorem are different evidence.
- Measure each simplification separately. Separate compiler runtime, memory, emitted move count, cached decisions and witness validity. Compare languages only with the same algorithm, corpus and evidence standard. Keep the browser in TypeScript, use Python for experiments or independent tools, and trial Rust on a profiled bottleneck. NumPy fits regular batches. A versioned program can cross these language boundaries.
- Before claiming generalization, group by the strongest established symmetry. For unrestricted A1 keep reversals and independent flips of odd and even signs in one split. Do not reuse this reduction for a policy that privileges the leftmost move.

Update the recipe when a failure or demonstrated improvement shows a better way to work. At review, state which evidence changed a decision and retire any ritual that added no signal. No unmonitored recurring jobs are implied.

For the early bibliography see the original [source map](literature.md).

## v0.4 · Outside techniques and fair comparisons

[Study 007](study-007.md) added a [cross-domain explorer](exploration.md) alongside the architecture and grooming roles. Seek outside techniques for specific costs, then stage one falsifiable experiment per lead. The signed-graph transfer survived an independent count and edit test. A new model gets a separate result table.

A footnote changed the baseline from cubic to quadratic. Check notes, preprints and later editions before freezing any comparator. The first implementations stopped scanning at different boundaries. Align ordering and termination when isolating a change, then assert matched trial counts. Include preprocessing, easy inputs, failure cases and at least one adverse family for the new method. Distinguish operation counts from timings. Record evidence for the implementation separately from the paper's bound. For formal claims list the exact theorems, the assumptions taken from papers, and what is connected to code only by tests or human-readable reasoning.

## v0.5 · Verify the choice, then test the implementation

[Study 008](study-008.md) exposed two ways a successful comparison can mislead. Matching prefixes would reject a valid change of hinge priority. Equating a proof of the reference algorithm with a proof of optimized code would overstate verification. Select the comparison according to the claim.

- For a decision rule, write a specification that permits all candidate choices. Check positive **and** negative answers against it. Give an executable reference and inspect proof dependencies in an empty build directory. Document each gap between mathematics, reference model, optimized code and the real material.
- For a claim about every solution, try to disprove it with sets of solutions, including cases with several histories. Test the universal claim before adding fixed choices. Then vary the pins. A single witness cannot establish a count or an extremum.
- Compare identical traces only under identical policies. Otherwise verify both witnesses, isolate the claimed invariant and try changing the representation. Reversals, width ranks and changed sign pins require different predictions.
- Verify the published edition and ask a separate reader to argue that the contribution is already implied. Include their strongest objection. Rerun the exact archive from a clean directory, verify the manuscript against raw numbers and retain the case where the new idea loses.

## v0.6 · Automate the challenge and release

[Study 009](study-009.md) added a fast counterexample search, a reproducible release, and three different ways to reuse the structure of a strip. Aim for **3–10 independent advances**. Keep a candidate in the portfolio only with a precise claim, a matching benchmark or mathematical comparator, an independently checkable failure condition, and an account of how prior work could imply it. Count related corollaries once. Reserve state-of-the-art language for results that survive an external priority and correctness check.

1. During changes to assigned unit solvers run `npm run crease:quick`. It compares 1,212 outputs. Pass a trusted new candidate to the [failure reducer](009/architecture.md) and preserve its smallest known failure as a regression. For other models introduce a matching negative control before optimizing.
2. Before scaling, look for independent queries sharing one input. Group them by exact geometry or symmetry only when that preserves the result. Record the mapping back to witnesses and compare against ungrouped cases. The [obstruction challenge](009/cuts.md) batches sign words into masks and freezes the digest from independent searches.
3. Run `npm run crease:check` for the full solver audit. Archive raw measurements once, feed both the document and the interactive comparison from them, and verify the archive digest. Keep fresh timings separate. Report easy and adverse inputs, including complete losses. A better worst-case bound may come with a worse measured implementation.
4. At handoff run `npm run crease:release -- --out /tmp/new-directory` from a committed checkout with the listed tools. Use a new path. Verify SHA256SUMS, the actual source revision, portable pages, evidence report, limitations, and central Superbee sync. The [release contract](009/architecture.md) replaces the manual sequence of copying files, rebuilding figures, running proofs and writing checksums.
5. Keep the next target in the [atlas](atlas.md). Distinguish a new question from a stronger answer to an old one. Keep original hypotheses, failures and later additions visible. The release gate runs on demand.

## v0.7 · Challenge the structure and the comparison

In [Study 010](study-010.md), exploiting a nested family of constraints removed the need for a general dynamic graph. An adversarial input that defeated a sliding baseline became easy for a reference that tried the two end trims. Future full-index studies should use both lessons.

1. Ask when two constraints really cross. Try equal adjacent heights, nontrivial chains through missing values and both reflected directions. Charge separately for repeated constraints, distinct constraints and independent merges. Retain the earlier approach and its failure mechanism in the notebook.
2. Run `npm run crease:quick` on each change. It now checks 1,212 unit-strip outputs plus 3,126 mixed sections. Include a known-bad solver that must fail. Translate small failures by padding and slicing. This exposed an old sentinel tied to graph size instead of position. Treat a timeout as an unresolved run. For counts and prices, search for ties that increase as well as decrease.
3. Give a reference a cheap success probe and try an adaptive search when output is sparse. Test a hard case for the first baseline and an easy case for the strongest alternative. Match query sets and disclose which optional features were disabled. Keep all raw samples and disclose winners per family and size.
4. Recheck an independent implementation after simplifying the proof. Distinguish a theorem about reduced motion from tests of a fast implementation. Make the source archive the input to the final check. The current release tests four viewers, including every sign edit in the new puzzle, runs both lab audits, and builds four papers. Verify the transition between computed and formula-based displays separately.
5. Record the smallest example that will challenge the next project. On eight unit panels, M???V?? admits every completion but any three-turn program would contradict the two pins. The [atlas](atlas.md) records a four-turn witness and an independent census.

## v0.8 · Measure which cases require the general algorithm

The [ten-study retrospective](retro-010.md) found that two simple tests certify 9 of 15 Study 009 timing cases. Only 162 of 8,190 short unit words are covered. Neither set estimates a workload distribution. The shared evidence now calls for three distinctions.

1. Keep correctness regressions, deliberately constructed stress inputs and previously unseen performance cases separate. Freeze a new family or seed before tuning. Treat reversals and equivalent relabelings as related. Where cheap tests can settle cases, give the same tests to every method and report coverage, fallback cost and end-to-end results separately. Include construction, memory and witness or query cost when relevant.
2. Separate a direct improvement on an explicit published bound from a proof of originality and from a measured comparison with our own implementation. Name the closest known derivation and the assumption it would need. Record any independent replication and the reviewers' scope. Count one core result once even when it yields several products.
3. Before merging two histories in an optimizer, try to find equal proposed states with different optimal continuation costs. Test the same input as well as separate strips. Preserve the two right-turn histories for M????VM from the retrospective whenever a mixed shortest-program experiment begins.

## v0.9 · Separate pruning, measurement and proof

[Study 011](study-011.md) exposed three ways a real gain could be overstated.

1. **Check a bound before using it.** Compare it to independent optima, including all free, impossible and unequal-width cases. Preserve a small example where the bound is strict. Log exact hits, separately test the integrated optimizer and replay its plans. Add one simplification at a time. Record solved states and wall time separately. Counting fewer states alone supports a search reduction.
2. **Charge for a workload.** Freeze query prefixes, hit mix targets, cheap tests and answer requirements. Include preparation, fallback, route allocation and memory. Show successes as well as failures. Report the first *tested* prefix that wins against every comparator there and thereafter. A later-discovered shortcut goes in a separate analysis and into every applicable comparator on the next fresh family. The random wide batch in 011 was entirely rejected by a cheap local check.
3. **Make the evidence travel.** Run the new study from its extracted archive with one documented command. Check published data rows against the archived samples. Identify the exact statement checked by Lean and list the remaining bridge to executable code. Keep the cross-domain precedent and the folding-specific inference distinct. Evidence from project agents is internal evidence.

Use `node crease/review/check.mjs` for 011 and `npm run crease:quick` for 009–011 during development. The full release from 011 has five papers and five offline viewers.

## v0.10 · Count the right objects and keep independent baselines

[Study 012](study-012.md) found a useful identity and a misleadingly easy benchmark. Apply these rules before accepting the next gain.

1. Define exactly what a counter measures. Commit the objects, equivalence of mirrored sides, treatment of direction choices, exact versus at-most budget and stopping rule. Include a small strict test outside the equality regime. In 012 the binary partition formula gives five successful normalized scripts an upper bound of ten at four panels in three turns. The viewer counts dead leaves as well. The solver need not visit those leaves.
2. A shortcut found after freezing is a test of the claim. Preserve the original result, add the shortcut to every appropriate method on a new declared family and report each group separately. The primary 100× target in 012 was missed even though the new seven-turn family exceeded it. Include timeouts without replacing missing samples, and separate preparation, verification and search counters.
3. When another investigator has their own code, pin both revisions. Read their actual statements and check the union of dependencies in a scratch directory. Distinguish a proof of a numerical recurrence from a proof about original material, or a runtime bound on an implementation. Reference the other investigator's records in place. Send corrections through our shared records and leave their source branch under their control.
4. For a related hardness result write both legal moves and targets explicitly. Seek a smallest separator in each direction. A counterexample to direct identity leaves a nontrivial reduction open. Retain citations to an algorithm and its lower bound separately when author lists differ.

For 012 use `node crease/slack/check.mjs`. The release builds six papers and six viewers. The cross-branch proof is an additional check with its own pinned inputs. The normal release has no dependency on a sibling branch.

### Choosing the next problem

Before optimizing a solver again, look for a named gap with a precise shared set of operations. Record both the published upper and lower bound, their distinct model assumptions and a minimal example that changes when one assumption is removed. For a candidate proof, have an independent critic reconstruct the legal moves from the source. Reserve one search that never uses the proposed bound for pruning. Distinguish the geometry, the arithmetic implication and the empirical tests in the handoff. [First example](012/reset.md) · [Scope check](012/frontier.md).

## v0.11 · Check what a model omits

[Study 013](study-013.md) added two tests for research claims.

1. For a lower bound proved in a relaxed model, explicitly map each allowed operation into the relaxation. Name the rule that preserves old information, the choices that are simultaneous, and the restrictions dropped. A success in the relaxation needs its own physical replay. Identify a minimal move that would invalidate the inclusion. Record which steps are machine-checked and which interpret a paper.
2. For historical sources, identify the copy, scan, page or canvas, and exactly what is visible. Distinguish the date of that copy from a proposed origin. Label a reconstruction and any new optimization separately. If a second sheet is used, account for the preparation, reuse, transfer cost and the workpiece independently. See [the historical source trail](013/history.md).

## v0.12 · Prove the move and audit the transcript separately

[Study 014](study-014.md) made three changes to the loop.

1. Identify the rotating face, stationary side, old tips, exposed crossings, propagation around folded ends, and both unbounded rays. When a geometric rule ignores tangent tips, check the order on both adjacent columns at a tie. Record what a stricter implementation rejects and provide the best witness that avoids this ambiguity.
2. Verify a large transcript from its actual turns without passing private state from the planner. If compression is possible, specify the class of supported transcripts, prove the coverage argument, cross-check against direct replay and corrupt final writes deliberately. Test both practical heuristics and the worst-case proof construction on a large enough instance to activate the mechanism.
3. Rebuild the release from committed sources. Run the checks on the extracted package, including the exact HTML copies. Distinguish machine-checked primitives, written inductions, a bounded replay, a claim about the literature and an independent review. Preserve the cases where a simpler older schedule still wins.

## v0.13 · Verify that the intended mechanism ran

1. Freeze the inputs, comparison family, contact and unfolding rules, and algorithm revision. Name whether a certificate used a fallback, adaptive width or guaranteed width. Add counters or a witness for each relevant branch, including the first bad boundary. A tiny passing example can miss the entire claimed mechanism.
2. When the proof regime is unreachable, derive a symbolic ceiling with the rounding terms included. Force the same branch at smaller parameters, test against an independent oracle and distinguish proof, forced replay and default measurement. Try a lower bound on the proposed schedule itself before optimizing its constants.
3. For transfers compare a strong matched baseline in the destination domain, then bring the winning method back. Measure losses. Price retained states separately from working memory and storage for the controller. For periodic layouts test one missing write whose expected value equals the default.
4. When reviewers work from other branches record a pinned revision and isolate conflicting proof modules. Link the result to the rule and source edition it uses. Preserve review findings and correction notes side by side. Examples from [Study 015](study-015.md) include [the cost envelope](015/fable.md) and [partial rewinds](015/rewind.md).

## v0.14 · Test the compiler that was proved

1. Export actual programs from the checked constructor and replay them in an independently written interpreter. Record all rejected inputs as well as successful examples. Distinguish legality, the last write at every requested site, the cost theorem and what, if anything, is known for the converse.
2. Keep separate columns for the proof construction, any optimized implementation and the best prior executable with the same rules. A leading term should never determine the current default on its own. If a parameter never reaches its asymptotic branch at supported sizes, force that subroutine in isolation and disclose the gap.
3. For a structural lower bound, say exactly what is being restricted. Distinguish sites remembered by a planner from sites touched by its output. Try an independent phase shape, changing moduli and sparse exceptions. Preserve the smallest counterexample to an attractive weaker premise.
4. Check outside applications against a specialist baseline under identical storage and replay semantics. Account for model state, planner work, occupied slots, actual recomputation and numerical accuracy separately. Recover the componentwise tradeoff where possible.
5. Keep one human-scale trace with a short action that illustrates the theorem. Test every finite choice when feasible, including the beginning, interim errors, correction and end. Verify a large real transcript separately. [Study 016](study-016.md) demonstrates this split.

## v0.15 · Challenge necessity and sufficiency separately

When a construction uses many related placements, prove both directions. Every selected placement must be harmless. Every requested site needs an actual selected witness with the right sign, including both clipped boundaries. Move each fit threshold by one, remove a member of each union and corrupt the decisive sign. Distinguish genuine failure from surplus work. Compare actual emitted turns with an independent reconstruction. For a sparse large-instance audit state exactly which geometric facts are supplied by proof. Keep the practical winner and the asymptotic construction in separate columns.

[Study 017](study-017.md) reduced several candidate endings to two. Keeping just the last one broke the density guarantee. Changing a final gap by one kept the motion legal but defeated the sign guarantee.

## v0.16 · Check whether the proof ever runs on the benchmark

Before reporting a successful replay, count how often the mechanism carrying the mathematical bound actually ran. Find a necessary input size from its stopping rules. If possible, construct a witness at that threshold, check its predecessor and verify the individual turn sequence with an independent oracle. State precisely how a compressed test changes storage or control flow. Label scaled controls separately.

For a claimed resolution of a published question, record the literal numerical threshold and model bridge. Separate the claims of each revision, including a later simpler derivation. A challenge to one proof need not invalidate another. For a selection rule that counts hypothetical outcomes before discarding illegal ones, challenge the provisional multiplicities, the cost of exclusion and what happens after the first successful prefix.

[Study 018](study-018.md) reproduced all 26 frozen rows, yet zero minority batches fired under the original proof policy. The earliest possible batch was far outside directly storable inputs. This changed the recommended audit.

## v0.17 · Verify that the operation reaches the claim

For each mechanism, count how many fixtures activate it and how many satisfy the assumptions of the next theorem. Preserve a failing control capable of detecting a missing connection. At integration, check the final quantifiers from inputs to output on the actual machine, including the price of that same output. For formal results rebuild from pinned sources and audit theorem dependencies, then send the declarations to the kernel in a clean environment. Distinguish this replay from a second implementation of the checker.

[Study 019](study-019.md) found a real tie-order difference and examples with duplicate endpoints despite identical selector logic. Its finite cost induction only became a result for every word after producing a legal program with the charged cost. The published-model inclusion is still a separate obligation.

## v0.18 · Test whether an obstruction survives refinement

When a local check fails on a boundary case, separate a true witness in the final object from an obstruction in the approximation. Keep the boundary values exact. Identify the shared choices a continuation must respect, then try one more refinement under all of them. A local failure can justify rejecting a construction only when the check is necessary or a violating continuation is certified. Check consistency of nested samples separately from their finite distributions.

[Study 022](study-022.md) kept a base-four candidate whose first split contains an exact progression. Both possible refinements remove an endpoint the witness needs. The converse control independently permuted each uniform address list. Marginals remained correct while parent links failed. Preserve a frozen reviewed revision and continue independent work on the next missing implication.

## v0.19 · Check the order of choices

Before generalizing a local test, write down which choices are shared while two addresses have the same prefix, which become independent after they split, and which stay fixed across depths. Distinguish every history from one selected history. To claim necessity, construct one compatible infinite witness and replay its tail exactly. To claim sharpness, exhibit the matching target and compute its actual miss, including equality at the boundary.

[Study 023](study-023.md) changed the verdict in base twelve by varying only the sharing rule. A failed first binary mask followed solely by singleton masks also defeats a proposed extension of necessity to changing schedules. Retain both controls when changing the construction. Compare dimension at the same tolerance before claiming a better tradeoff.

## v0.20 · Compare the finite optimum with a growing family

Fix the tolerance and the quantifiers before ranking examples. Preserve the full bounded search range alongside the winning witness. When a search appears to plateau, try a recurrence with a proved growth rate. Compute the first crossing in that family, then ask for a matching upper bound that drops the finite restrictions. A crossing in a constructed family does not locate the first crossing overall.

[Study 024](study-024.md) found no improvement through base 256. The construction crossed 1/2 in base 4,073 and its asymptotic value guided a sharp upper bound for all real sets. Keep attainment, approximation of a supremum, and the arithmetic validity of another team's certificates as distinct entries. For interval certificates recheck both the endpoint implications and the numeric inequalities with outward bounds.

## v0.21 · Fix the observation rule before comparing exponents

Record which inputs share an alphabet, which permutations are trivial, whether repeated inputs count, and whether separation is exact, fixed or changes with width. Mark the order of every auxiliary limit. Use a witness where interchanging those choices changes the answer. Test a bad modulus at a second digit level and keep a control with a large jump between useful scales.

[Study 025](study-025.md) separates perfect integer precision from a unit output gap. One fixed irrational set of weights has a true limit at unit precision and oscillating exponents when precision increases. A full-width arithmetic progression witnesses the exact answer while a uniformly spaced alphabet can lose at a fixed width. For a formal release, print the theorem axioms and replay the full local declaration set. A compiler-generated specialization can pass the first check and fail the second. Preserve a recoverable checkpoint of generated files before a long parallel session.

## v0.22 · Distinguish a new formulation from a new problem

Before counting additional equations as progress, project a violating tuple to the earlier model and try extending it back. Allow repetitions exactly where the model permits them. For simultaneous constraints, find a case where each row separately has a witness yet no common witness exists. Record the change in a growing family when possible.

[Study 026](study-026.md) found that one proposed rank-two challenge reduces to Sidon while [another system](026/grooming.md) beats both individual row exponents. For a randomized proof, list the independently sampled inputs and the quantities computed from them. Freeze everything except the variables whose cancellation is being used and name any later term that can read those variables. A proof about encoded symbols can have different dependencies from one about fresh indices. Check both under the [actual construction](026/referee.md).

## v0.23 · Show what crosses between models

For a cross-domain claim, state the operations, cost unit, required output and free resources separately in each model. Remove free decoding, arbitrary wiring and target-dependent advice unless the model supplies them. Show how the shared argument produces an allowed construction or obstruction that a baseline argument misses. Mark a known general theorem as such and name exactly what each application adds.

[The breadth review](breadth/grooming.md) retained a counterexample that agrees with a writer eventually almost surely for every fixed finite-state Markov source but charges almost full price on a low-entropy ergodic source. Testing more finite-memory examples cannot fill that proof gap. State whether an upper price covers all layouts, every member of a type, an exponentially small fraction, or almost every path under one source law. For two simultaneous lower bounds, check whether one legal output can attain both.

## v0.24 · Start verification with the claim

Open a claim record at the first precise statement. Name the admissible objects, quantifiers, legal operations, objective, normalization, limits and failure test. Split the proof into independently reviewable propositions. At handoff link the exact theorem names, file revision, dependency and axiom inventory, clean replay command, and a review of the correspondence between formal assumptions and the intended model. Keep publication priority and external review in separate fields. Retain any counterexample against superseded statements.

In the [breadth test](breadth.md) the earlier replay had 109 modules. Its new reusable result covered dictionaries of affordable outputs and their neighborhoods. At that point the rate and volume bounds needed by the dictionary result still required verification for each machine. Replaying a large dependency tree says little about those missing implications. A proof that an optimization is bounded by twice another one still needs an application theorem linking each objective to minimum legal costs.

## v0.25 · Compare legal minima on matched inputs

Before comparing limits, exhibit one common input size for all models, write down the raw operation counts and their different multipliers, and check that legal programs actually exist eventually. State a ratio only for a positive denominator. Record which parameter is fixed at each limit. Use a control that would falsify a shortcut used to pass from random inputs to a typical realized sample.

The [three-machine replay](oracle.md) used these tests to remove the last construction premise. It exposed two traps. Relay pins carry half the logarithmic multiplier of gates. Independent periodic streams need not be jointly ergodic. The aligned compiler shares an offset within a row and counts missed windows separately. The resulting proof works on the same sample in all three models.
