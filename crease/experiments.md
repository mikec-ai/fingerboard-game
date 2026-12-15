---
type: Project Plan
title: Crease · Experiment log
generated:
  by: openai/codex
  at: '2026-12-15T16:08:09.590Z'
superbee_updated_by: openai/codex
---
# Crease · Experiment log

[Research recipe](project.md) · [Source map](literature.md)

## 001 · The smallest shortcut · 2026-12-14

Local source revision be5fe98, directory crease. Run `node crease/census.mjs` on Node 24. Export the interactive comparison with `node crease/export.mjs /tmp/Crease.html`. The standalone viewer is generated from source. The existing games and production build are unchanged.

A1 uses fully assigned equally spaced M/V bends, ideal all-layer simple folds, no unfolding. Minimize folds to a unit stack. Test whether repeatedly choosing maximum overlap, leftmost on ties, is optimal. Compare interval dynamic programming with independent breadth-first search over original vertex positions. Verify both policies by replay.

All 8,190 patterns with 1–12 bends passed. There were 7,086 ties and 1,104 one-move savings. The first loss occurs at length 7. Eight of 128 patterns lose at that length. For MMMMVVM the baseline uses hinges 6,4,1,2,3 and lookahead uses 1,4,6,7 in original coordinates. The final move makes bends 3, 5 and 7 together. The result refutes this specific greedy rule. There is no claim of algorithmic novelty, physical validation or a literature record.

The phone-width long-strip layout initially overflowed. After the fix, touch emulation passed at 390 and 1200 pixels including play, pause, seek by step, presets, completion and edits. No physical device test.

## 002 · Original proposal (completed below)

Does maximum overlap still lose when every tied choice receives the best possible continuation? Compare the minimum over maximum-overlap branches against unrestricted A1. First check all shorter examples, then enumerate through length 16 or stop at the first failing length after completing it. Save the smallest witness and independently verify its optimum and every tied first move. If none fail, report only the tested bound. The visual should let the reader choose a first fold and see its exact remaining cost. In parallel with that question, finish the citation search before setting any external performance goal.

## 002 · Is it only a tie-breaking mistake?

Completed 14 December 2026. Discovery stopped after all 254 cases through length 7. Eight at length 7 fail with optimal tie handling. For MMMMVVM the only maximum viable opening is 6. Even unrestricted choices from there cost five total moves. Hinge 1 allows four. On MMVVMVMM there really is a tie. Choosing 2 costs five and 7 costs four. The viewer lets a reader choose a hinge and replay either path.

Across the separate, previously seen 8,190 cases, greedy leftmost loses 1,104 times, optimal ties at every step lose 956 times, and forcing a maximum only at the start loses 448 times. The independent vertex graph confirms unrestricted and constrained costs and all 90,114 possible first-hinge slots including dead ends. Source from 1ccd9ad, Node 24, `node crease/census.mjs`. Frozen SHA-256 of outcome rows is `f0601f584b3625795e6aa15be12f72eae502308968f3ff45e58730938b214a0d`.

## 003 · Can two choices replace every hinge?

Yes under unrestricted A1. The largest viable fold on each end leaves a nested survivor compared with smaller folds on that end. Compare both sides. A [proof and prior art](papers/related.md) explain the quadratic sweep. The original cubic scan after radius preprocessing remains the reference. All 8,190 costs match the independent oracle. A separate 524,286-word exploratory subinterval check shares assumptions with the solver. No external speed record is established.

## 004 · How many viable openings can one end have?

[Spacing](papers/spacing.md) and [word algorithms](papers/strings.md) motivated a candidate bound. For any three increasing viable left overlaps a, b, c the last is at least a+b. A three-reflection cycle would otherwise complement a binary mark three times and return it unchanged. Lean 4.19.0 verifies spacing, the Fibonacci lower bound on successive sizes and correctness of the executable viability predicate. All 8,190 masks match the two computational methods. An independent direct enumeration of 131,070 words through 16 signs checked 44,952 triples, of which 23,496 attain equality. A construction realizes the extremal counts for lengths 1–64. Its existence proof is separate from Lean. Novelty remains unresolved.

## 005 · Which distinctions do we need?

For equal length words record whether the two outer marks differ in every three-mark window. Equal bit strings imply the sign change between words is constant on each parity class. The mirrored marks about an integer hinge have identical parity, so viability transfers. Conversely each bit is visible by peeling down to that four-panel window and testing its center. This characterizes the viable choices for all subintervals, keeping the orientation fixed. For the unrestricted cost one may also reverse the strip and swap left with right. Recover world bend sense from the original strip at the stationary hinge.

On the full batch in order of length then M before V, a cache of one best step per nonempty representative needed the following counts.

| Canonicalization | Distinct cached decisions |
| --- | ---: |
| Raw word | 8,190 |
| Reversal only | 4,221 |
| Independent flips by parity only | 2,048 |
| Both | 1,087 |

All four produce feasible witnesses with the same costs. The combined variant matches BFS on every case. This is an 86.7% reduction in entries under this enumeration. Runtime and byte savings require separate measurement. Lean checks the parity implication and left-opening transfer. It does not verify the complete compiler. Try Flip odd bends in the studio.

## 006 · What if a tool can make only K bends?

[Capacity note](papers/physical.md). The smallest interval collision found is MMMVVM at K=2 after three turns. Both histories reach the same interval. One can finish at hinge 6. The other exceeds K and cannot finish. A signed count of still-straight marks per hinge agreed with a full vertex model on all 18,434 input and limit combinations through ten marks. The first doubling saving was MMV from three to two moves. This model has no empirical calibration to paper.

Studies 003–006 are exploratory. Reproduce with `npm run test:crease` and `npm run test:crease:lean`. These tests cover counters, certificates, failures and proof checks. See the [atlas](atlas.md) for limits and next priorities.

## 007 · Linear decision for mixed strips · 14 December 2026

[Study and reproduction](study-007.md) · [Prior art](007/prior.md) · [Graph transfer](007/exploration.md)

Uneven positive widths, M/V/? assignments, no unfolding. A static mirror index and two monotone cursors reduce the published quadratic sketch to linear time under the paper's greedy lemma and exact unit-cost arithmetic. Seven narrowly scoped Lean results and an independent vertex search support the argument. All 292,602 decisions agreed. No claim of a global shortest sequence or novelty. On the 8,192-mark blocked fixture, 16,781,312 direct gap comparisons fell to 24,574 including preprocessing. On equal gaps the index provided no comparison savings and took longer. The assignment counter matched 291,382 single edits. Source 25ba382 and note e7748dc are local. Study 007 uses a different model from A1.

## 008 · Universal schedules for mixed strips · 14 December 2026

[Study and release](study-008.md) · [Adversarial reading](008/review.md) · [Prior work](008/priority.md) · [Index proofs](008/radii.md) · [Counting and forcing](008/exploration.md) · [Reproduction](008/architecture.md)

Removing the global distance comparison preserved all 292,602 decisions while changing 89,811 answer objects. Either extreme on its own half works. The comparison-only implementation needs no width sums, so it supports exact integer widths even beyond machine word size. This is a linear comparison bound. Lean checked the full reduced decision and a geometry script common to every feasible complete labeling, separately from the radius-index proof. The TypeScript refinement and forest consequences are outside that formal theorem.

The common route is longest. Its groups recover a minimum forcing set for any feasible target. All 9,754 longest histories in a separate census had the claimed coverage and partition within each geometry. The 1,756,068 forcing checks passed. An arbitrary schedule can lose words, and pins can make unrelated marks appear coupled. Independent reviewers flagged both the earlier linear conjecture and the possibility of a short prior-work corollary. No claim of priority or peer review. Source 2686b6f is local. [Recipe v0.5](project.md) now distinguishes common solution sets, exact traces and verified predicates.

## 009 · From decisions to provable optima · 14 December 2026

[Study](study-009.md) · [Prior work](009/prior.md) · [Counterexamples](009/challenge.md) · [Multiscale proof](009/dyadic.md) · [Cut index](009/cuts.md) · [Load and repair](009/repair.md) · [Formal scope](009/proof.md) · [Release](009/architecture.md)

Source c09dea0 on the local branch. The shortest-program argument reaches O(N log² N) time and O(N log N) space even for unequal panels with fixed signs. The separate obstruction sweep indexes all sections in linear time. The common geometry schedule minimizes peak fresh-bend weight simultaneously for every nonnegative weighting. These remain candidates for independent review. Derived results reuse both earlier work and standard techniques.

The greedy negative control shrank to MMMMVVM, five turns against four. Narrowing the band without changing jumps fails on MMVV at threshold two. The single threshold beat the local quadratic comparator on all five 16,384-mark fixtures but lost on two at 512. All 45 benchmark witnesses replayed. The archived timing digest is 44f2434c419d45d7231f3d4672a6e17d4bd2c615c27ce9bab528070e9c862253.

The fast check runs 1,212 comparisons. In two local runs of the full cut experiment the scalar vertex reference and batched sign masks took about 58 and 4 seconds respectively including comparisons and hashing. This is a development observation, not a controlled timing study. Both gave digest da47db9bab947ba15ae13ad6314a2238e4712e8b7de5fc8ac8662dbc0c5cda5c. The [recipe](project.md) now calls for batched audits, one archived measurement source, and an integrated release from the actual zip.

Clean release c09dea01f238369f4dd8813867cb55ed4196b249 passed. The exported zip has SHA-256 042239c30b2cb641c463b1b0dac1ba86a4919a54422da0ff1843f46a8aa8cf5c. The archive passed 21 A1, 31 mixed and 32 lab tests, Lean checks, three portable viewer checks in Chromium, all three PDF audits and checksum verification. The older Study 008 PDF retains one underfull line on source line 258. The new eight-page note had no underfull or overfull warnings. The separate game suite passed 148 tests. The source remains local. No deployment or external review took place.

## Study 010 · All pieces of a partially assigned strip · 14 December 2026

[Goal, result and team notes](study-010.md) · [Independent search](010/oracle.md) · [Proof limits](010/proof.md) · [Review](010/review.md) · [Interactive experiment](010/demo.md)

Local source `be934d9afe2eb9d844e4315444a665430a953887` on crease/research-lab. The goal was subquadratic preparation and constant-time feasibility and minimal-obstruction queries. The result is linear preparation and space in the stated arithmetic model, with constant-time queries for these plus count exponents, additive cost and optimal tie exponents. This is a single structural result under internal review. It concerns ideal all-layer folding with every mark used. Publication priority and physical validity remain open.

An early weighted graph had an out-of-range sentinel on a translated puzzle. The corrected implementation survived exhaustive comparison. We replaced it with a visibility scan and reflected sign classes. The two largest bottlenecks turned out to be repeating constraints and reconciling decisions across cuts. The reduced failure M???V?? on widths 3,1,1,2,2,1,1,3 passes every separate local reflection test. Only the entire piece fails. Whenever the seven signs are edited, one assignment must satisfy every surviving reflection. The cheapest edit costs one and admits eight complete solutions across both possible edits.

The final small oracle matched 48,679,788 interval decisions over 1,793,613 parents, 37,931,724 feasible and 10,748,064 impossible. Digest `12d22c004d28d5154f283a6d222c4034b068d9479646bf92af00717c5e4cd42f`. A separate overlapping run checked 4,038,744 optimum queries. The new Lean bridge covers 2,464 strips and 23,556 sections including 1,701 blocked. The visibility equivalence and canonical obstruction are machine checked in the reduced integer model. The representation, fast algorithms and cost arguments remain outside Lean.

The symmetric million-panel test exercised the real index with counts enabled. Every one of the 500,000,500,000 sections is feasible. Of 124,999,750,000 reflected pair occurrences with repeats, the scan needs 499,999 joins. The full strip admits 2^500,000 patterns. The browser uses an exact formula beyond 65,536 panels and explicitly labels it.

The final benchmark uses 18 input rows, three methods and five warmed samples per cell. Input SHA-256 `44d49cba37801fee4641d7542ec2a0a2453e9367fd50f3f6ca05bd86c63ca53f`, archived timings SHA-256 `a6ea5f4fb6c3a1605dccb5948275907fa5eb1d055e0635c6a103297e88e7f8c9`. At 4,096 panels the new feasibility and blocker build was faster on long blockage, islands and short obstructions, by 5.33×, 6.41× and 4.73× against the faster reference on each input. It lost on uniform, nested and repaired cases. For nested, the sliding median was 219.719 ms, the adaptive median 0.673 ms and ours 1.231 ms. Testing the adaptive alternative reversed the conclusion. Counts of sign patterns and price queries were disabled during timing. These are local measurements on fixed instances.

The [updated recipe](project.md) adds adaptive and immediate-success comparisons, padded failures, a mixed negative control and a replay of every interactive puzzle setting. The underlying release checks also cover past studies. No outside reviewer or device testing.

Release from the committed archive passed all 28 stages and 11 checksums. Source zip SHA-256 `d345ab15365d621a3efb0d255edd86bb345bf92b91a80cc3dba0215c84538816`. All 21 A1, 31 mixed, 35 lab and 15 frontier tests passed, plus Lean, the four portable Chromium viewers and four PDF audits. The new puzzle sweep checked all 2,187 states. The older Study 008 retained the underfull line at 258. The six-page Study 010 note had no such warning. The game regression suite separately passed all 148 tests. The code stays local with no site deployment. The [atlas](atlas.md) adds a separately checked family distinguishing feasibility from minimum turns for the next experiment.

## Retrospective after 010 · 14 December 2026

[Assessment](retro-010.md) · [Recipe v0.8](project.md). Source be934d9, original board charter d6778a1, results through 97ad84a. The release checksums, quick suite and 8,190-word census passed from the archive. The separate diagnostic attempts two certificates on the 15 existing Study 009 timing rows. Equal and alternating signs force single-panel steps. The paperfold inputs meet the halving lower bound by repeatedly folding the left half onto the right, rounding down. All nine certified costs match each of the three archived methods. The tests abstained on the other six. On the small census, all 162 certified optima matched independent vertex search. This is a post hoc benchmark coverage check. No new speed ratio or population estimate follows.

For eight unit panels and pins M????VM, enumerate all 16 full words. Replay a right fold at either 7 or 6 followed by a right fold at 4, then enumerate every legal retained-side continuation over the four remaining panels. The possible residual words are {MMM, MMV} in the first case and {MMM, MVM} in the second, with best remaining lengths two versus three. Same boundaries, depth and sign totals cannot justify caching one cost. The accompanying review kit contains the Node script and expected output, outside the frozen release. No new solver or outside review is claimed.

## Study 011 · Adversarial replication and exact mixed search · 14 December 2026

[Milestone](study-011.md) · [Recipe v0.9](project.md) · [Code](https://github.com/mikec-ai/fingerboard-game/commit/836be7d032011d99bb89b96d7086fc2b5f69b53d) · [Review](011/review.md)

- [Original-vertex challenge](011/oracle.md). Forty geometries at 8–12 marks, 63,488 fully signed parents including 26,592 feasible, 356 partial or fixed patterns and 23,832 cuts. No discrepancy. The extra pair-of-pins diagnostic covered 7,360 queries. On 190 mixed parents a better route existed than the common schedule. The new scan agreed with independent counts under both tie choices on all 1,793,613 small width and pin cases, including 397,782 feasible and 344,739 where scripts differed.
- [Fixed signs](011/benchmark.md). Seven calls per method and case. All 756 returned plans passed replay. Shared probes settled six of 36 cases. Threshold beat quadratic on 7, 8 and 10 of the remaining ten at 383, 1,535 and 6,143 marks. Multiscale beat quadratic on 0, 1 and 9, and never won overall. The [proof](011/proof.md) closes the directional coordinate and normalization gaps for assigned integer strips. Reference limit checks covered 4,670 strips and 18,095 hinges.
- [Repeated cuts](011/workload.md). Recorded seven rounds per method and batch size. The three wide summary batches reached a sustained win at the tested 64-query prefix. At 1,024 queries the ratios of fresh to indexed time were 13.22, 18.84 and 17.73. The last is weak evidence because a post hoc strict-valley test rejects every query on that input. No one-query win. Guarded decisions on the feasible parent remained cheaper, even at 1,024 wide queries.
- [Mixed optimizer](011/exploration.md). Independent exact costs on 9,841 ternary unit cases and 22,143 width and pin cases through five panels. The groups overlap. The separate lower-bound experiment covers 88,573 unit words. Forty preset strips at 10, 14, 18 and 22 marks went from 2,369 solved states to 535, a 77.4% reduction. The pin-count cache fails on two continuations of `M????VM`. The [viewer](011/demo.md) checks 27 variations with 81 displayed plans at each of four viewport sizes in Chromium. Touch input was emulated.

### Release evidence

The [research branch](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab) and clean build both used 836be7d032011d99bb89b96d7086fc2b5f69b53d. The release passed all 34 steps in 185.1 seconds on Node 24.22.3 with Lean 4.19.0. All 108 research tests passed across the five suites. The additional Lean, oracle, archive and offline Chromium checks ran separately within that release. The existing game suite passed 148 tests independently. Five papers and five portable viewers built. The Study 008 PDF retains an underfull box warning. The six-page 011 PDF has none. All 13 release checksums matched.

The kit contains the release and an extracted source copy. Unzip into a new directory and run `cd Crease && node crease/review/check.mjs`. The repeat passed without dependencies, all three paper tables matched and the extracted tree agreed with the source ZIP. SHA-256 digests for this build follow.

```text
2319934acdeddc52f9de02689656a76baa42bcdd3247b3730a8fb94073236c58  Crease-011-bundle.zip
bc82e2bf5b83c9590680c2eb595b8de78812930a9eded596ba8ff0beea8be645  Crease-source.zip
db4c11776def134554bf26ad992d53f1f66c9ccbb2ceef8eed4630ae17acba02  Crease-011.html
d955e21f8f8d4650f5ea280d037cceb2a5c4f49eafcad25adbb40ea7bd270214  Crease-011.pdf
```

## 012 · Can we eliminate the search? · 2026-12-14

[Protocol and conclusions](study-012.md) · [Proof scope](012/proof.md) · [Primary timings](012/benchmark.md) · [Follow-up](012/scale.md) · [Viewer](012/demo.md) · [Release source](https://github.com/mikec-ai/fingerboard-game/tree/51ac0aba03e3d24a7c5a5c874bdc0ecb9967c0f1/crease/slack)

The initial protocol landed on board at 4991557 against source 836be7d. The clean release uses 51ac0aba03e3d24a7c5a5c874bdc0ecb9967c0f1. With D = 2ᵏ−N the tight search has exactly P(2D) normalized positive shapes for unit panels with all signs free. P counts ordinary partitions into powers of two. At N = 31 and k = 5 only two of 1,461,494 histories finish. At 1,048,566 panels the registered sign checks covered all 60 shapes for a success and a failure. The [pin construction](012/pins.md) limits explicit-state approaches while leaving the cost of selecting one optimum open.

- The six prespecified paired speedups had geometric mean 56.82× against Study 011, below the 100× target. A simple power probe passed every one. The distributed group gave 8.06× and ordinary controls 1.06×. One 126-panel baseline process exceeded its deadline and has no imputed time. After adding the probe for all methods, six later 110–122-panel cases gave 348.47×. These are designed cases with verification charged. The earlier trial stays a miss.
- The original-vertex oracle, executable Lean decision and two JS searches agreed on 222,966 budget queries over 31,871 distinct strips. The 81,044 positives supplied 162,088 witnesses for independent replay. The joint [composition](012/compose.md) checked 124 dependency reports including ten cross-branch results from 51ac0ab and the independent review at 52f3351. Formal proofs do not certify JS timings.
- Node 24.22.3 and Lean 4.19.0. The clean release completed all 41 steps and 121 Node research tests. Separately, all 148 existing game tests passed. Six portable viewers and six PDFs. The viewer checks included mobile and desktop Chromium. On extracting the archive, hashes matched all 15 release entries and the proof inputs. Running node crease/slack/check.mjs from Crease passed all 12 tests, the auxiliary audits, 74 completed primary archive measurements and 18 follow-up measurements.
- Outside the timed protocol, [reset proof and controls](012/reset.md) reproduced exact backward costs through 15, independent forward agreement through 12, and 13 Lean dependency reports for the conditional potential argument. [Kneading tests](012/kneading.md) reran from the kit. Neither source priority nor the geometric hypotheses of the reset proof are machine-verified. No external outreach.

### Delivered SHA-256 digests

```text
8194d2585191d99d64f455c4e15106dd6d51649bb7e6716a2d39e489b3fee9d0  Crease-012-bundle.zip
7891b1c140ce9622e6b4c25741811174458cacb83a77f1d68a68e3b57c90faff  Crease-012-Reset.pdf
e154deee0326c8d45405a731a251f97be81c3677ce7131838629d130d37b6ef9  Crease-012-Lean.zip
5b763ca6e1ccff512238b45ab813f414bcb2639e06108706a8aeb5463dc07496  Crease-012.html
b56d37258d851b44b8d0385e77266c7a8e6a3852a01a7c8f447ce18116bae29c  Crease-012.pdf
1b22e36b1202a5f305ec2e85cff82db34d2ea0e6dbc0f260586fe794091259e3  Crease-source.zip
```

## 013 · What survives reflection? · 2026-12-14

[Protocol and results](study-013.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/a19178c3c2e9c78a732a7a0fbe4f2abf932ba124/crease/reset) · [Release tests](013/controls.md) · [Bound](013/blocks.md) · [Archive search](013/history.md)

- Protocol on board 0a3b2aa, baseline 51ac0ab, released a19178c3c2e9c78a732a7a0fbe4f2abf932ba124. Independent reset search rerun at ca2bab5 through 13. Latest [novelty report](claude/novelty.md) was inspected at board 866f0a1. Claude's 012 review preceded the 013 results. Their formalization is independent.
- All-layer target reached. Geometry, counting, and cost are linked. A separate color relaxation gives T(m)−1 at 2ᵐ−1 sites. Its arithmetic sharpness is separate from physical attainability. Primary review question is the [simple-fold rule](013/prior.md). A positive hand result on strictness in [review](013/review.md) lies outside the Lean claim.
- Extracted Crease-013-bundle.zip. All 32 SHA-256 entries matched. Lean 4.19.0 rebuilt all 11 proof files in a clean directory. All 53 dependency reports passed. Node 24 and Python controls passed. Both sides and senses through 15 sites gave 781,216 effective histories. Lean agreed on all 55,137 site observations. The separate color search counted 1,141,456 compatible selections on eight sites. Parity scores passed all 29,523 ternary goals across sizes one through nine. Negative controls include exterior bends, incomplete stencils and a modulo-four counterexample.
- Two HTML files work offline. Chromium tested 320, 390, 844 and 1280 widths including simulated touch. At each width 152 turn views passed in the [reset experiment](013/demo.md) and 56 placements at both heights in the [ruler](013/guide.md). Preparation was checked up to four folds. Exact aligned endpoints were enumerated through 256 divisions. No hardware, historical attribution of the new algorithms, publication priority or external peer review is claimed.

### Release digests

```text
a2c9676e5b107649ea32c997b64f4d1ea7ad9e5f12fd2dd424f1832b7ad606ee  Crease-013/Opposite-marks.html
a166059858a2c9523f8556de70c532a5df9daed503ad1b49ebf98746f24563b0  Crease-013/Proof.pdf
218b1f8379480079a012978e8b5c38d0e240bd8a813fe974c1c18c796153a6e7  Crease-013/Slanted-ruler.html
e68d29c5feb3f243c546c02bf01a433deab8bfb2fb2cebe5c62b9e8b4305816a  Crease-013-bundle.zip
```

## 014 · The cost of starting flat · 2026-12-14

Protocol at board aed0240 on baseline a19178c. [Study and decision](study-014.md) · [Grid proof](014/grid.md) · [Review](014/review.md) · [Source df9d6f7](https://github.com/mikec-ai/fingerboard-game/tree/df9d6f7/crease/construction).

Matched Θ(log² n) for uniform and alternating complete-reset problems conditional on the stated whole-side rules, including rigid carriage at coincident tips. Preserved a contact-free O(log² n log log n) construction and a separate quadratic selective pleat proof. Failed literal operations in the published recipe at two sites, at a first hinge 10 on fifteen sites and at an isolated five-bend interior run are controls, not a finding that no valid alternative exists. No external review or priority claim.

From the clean committed export, sh crease/construction/release.sh ran a 12-page build, extracted and hash-checked the ZIP, verified 53 inherited and 50 additional Lean dependency reports, 34 Node tests, a 1,024-level bin check, extended exposure checks, 24 direct comparisons and 20 rejected corruptions. The independent grid certificate at exactly 2^50 sites used 65,867 turns and 124,074 progressions. Forced proof spacing at 1,048,575 sites used 1,394,005 turns and included a 70,318-turn phase. All 3,496 primary viewer states plus the crimp options passed on four emulated viewports. No hardware testing.

The first bundle SHA-256 is 14402a247d452c80ec5f2b8683c7a3927426fbc5264d5f904f7168f4c5742738. PDF and ZIP timestamps may change in a rerun. The included revision and per-file manifest identify the exported tree. Separate comparison to Claude 0eca42f used its unmodified simulator. The final sign masks were limited to 31 marks and the simulator's state alphabet limited movements to 58. See the study for the exact comparison set.

Next challenge the interpretation and formalize the remaining induction. The switch from separate repairs to a shared grid was inspired by recomputation in reverse-mode differentiation and a preparation-cost question from [the historical guide](013/geometry-history.md). The historical plates supply no evidence for this algorithm.

## 015 · One sign changes the price · 2026-12-14

[Study](study-015.md) · [Review answers](015/fable.md) · [Classification](015/periodic.md) · [Strict construction](015/chunks.md) · [Applications](015/demo.md) · [Rewinds](015/rewind.md)

Source bd1ab9f and the external review at 232f869. The proposed optimal order for fixed motifs depends on whether both parities contain both signs. The complete tip ban leaves only the two constant parity case unresolved up to an iterated-log factor. Packet's median ratio on the frozen seven development cases was 2.342×. Separately partial rewinds allow 346 turns at 32,767, versus 439 in the other branch's window test. Exact write coverage transferred to WAVE. The matched binomial controller won the heat task by 713 calls at 1,024 steps and lost in Grid at 2^50−1.

The clean archive checks passed including 138 Lean dependency reports, 65 Node tests, 8 Python tests, exercised recursion, independent full sign validation, proof widths, saved browser files and checksums. The review branch added a separate 42 dependency reports in its own build. Distribution SHA-256 ca862f6190ad0c1f60775aebafdbad7a1f34e6a655db81af374d15c723a81934. Recipe v0.13 now records the actual branch reached by each experiment. Next seek a joint transfer and grid refinement or a kernel proof for the fast periodic schedule.

## 016 · The last writer

[Preregistration and reproduction](study-016.md) and [source 2776b5b](https://github.com/mikec-ai/fingerboard-game/tree/2776b5b/crease/universal). Baseline bd1ab9f. Upper coefficients compare paid turns on the same integer, whole-side reset model. For a=ceil(log₂ n) treating small lengths separately, the carried-tip hand upper is now 3a²+O(a²/log a). The executable four-preparation variant gives 3.5a²+O(a^1.75). The earlier Grid coefficient was 40. Lower T_m+m/2−25 at n≥2^m−1, with stronger small-m rounding in [the review](016/review.md). Strict uniform and pleat schedules retain the 015 order gap, with a new theorem limiting repeated concentration. The [formal results](016/lean.md) include both directions of a cost decision theorem for every fixed repeating word.

At 2^50−1, strict MMVV uses 2,751 vs 14,630 in 015. The independent Lean compiler uses 14,738. Earlier strict Packet at 11,287 beats adaptive carried paired at 11,945 on M. Earlier carried Grid at the proof width recovered all 139,212,613 turns. The old unsharded Set failed at 2^44−1. Reverse differentiation, periodic gradient workload, eight saves, identical gradients, 5,952 forward examples versus 10,200 with specialized binomial, with higher planning cost. See the [application](016/weighted.md) for cases that tie or lose.

## 017 · Folding by the golden ratio · 2026-12-14

[Study and digests](study-017.md) · [Source and reproduction](https://github.com/mikec-ai/fingerboard-game/tree/7a16d17bc4947d787af4f253b10ca85c4164d29e/crease/strict)

Frozen source 2776b5b, initial board 77075f4, review 9eb6506. Independent material reconstruction on 22 lengths and 103 active stages checked 49,806 translated copies including 6,020 deep copies and both terminal orientations. Four templates lost the required density when only the last ending was retained. Actual Lean turns for 48 phases matched direct replay at 227,872 signed or blank sites. Offline Golden.html passed 3,612 combinations and five viewports. Backwards.html passed 522 views at each of four sizes. The large transcript audit uses floor sums and the geometric proof, with exact integer arithmetic over the supported range. It does not replay 2^50 material panels one by one.

On 27 lengths, Coupled beat Packet 15 times and lost 12. At 2^50−1, 11,287 turns fell to 9,561, while Fibonacci took 1,263,330 turns in 55,576 phases. At 2^50, counts in the same order were 11,288, 9,467 and 1,263,459. At 31 the practical alternative regressed from 19 to 31. The selector takes the cheaper program. Fibonacci lost against Packet on all 27 inputs. This is evidence about constants only. Counts.csv and Support.csv retain the measured data.

The proposed general obstruction to quadratic strict cost is false by construction. Retain the conditional growth theorem, signed cubes and mirror correction as separate statements. Next, formalize the schedule and reduce the constant. See [recipe v0.15](project.md).

## 018 · Paying only for new creases · 2026-12-14

[Study and digests](study-018.md) · [Source and guide](https://github.com/mikec-ai/fingerboard-game/tree/dc32e06afb75c5fd62094e982d934165e880bd62/crease/referee)

Frozen 345f0e3 from signals, 7a16d17 on research-lab. The original long suite regenerated 26 rows across four policies with independent replay. Zero proof-policy minority batches fired there. Under ideal memory the first possible batch is at n=2,003,859,941,621,760,006. A run-encoded first packet makes 72 corrections in 38 turns. A depth-two threshold witness resolves 196 requests in 52 turns. These tests have no physical implication.

The alternate construction passed replay through length ten including the empty word, 2,047 targets. Two complete scaled tests include 12,288 and 73,728 marks. At the smaller size the third selected correction batch resolves 15 new sites and reuses three. The larger case has three radii, one binary split and two tail turns. The finite programs cost 3,845 and 15,060 turns in total. The shorter settings are for control flow coverage only. An initially random binary test never fired inside the margins. A structured minority lane under the same guards exercised 265 binary packets. The final drift suite tested 448,676 arithmetic cases with 66,314 overshoots. All 12 Lean reserve reports, separate packet proof, 21 repository tests and 126 browser states passed. See the individual reports for scope and falsifiers.

The new results partially supersede the first note's approach. A group must have enough pending sites but their identities may vary. Greedy frozen-prefix selection avoids the need for the comparison probability table. The evidence links on the [study page](study-018.md) distinguish formal, replayed and written results.

## 019 · Sharp in the strict reset model · 2026-12-14

[Release and digests](study-019.md) · [Controls](019/review.md) · [Worked phase](019/geometry.md)

Two clean Lean 4.19 builds agreed. Replaying all safe declarations in a fresh standard-library environment reproduced every theorem. The 327 runtime rows matched two Python implementations. 203 produced a nonempty group, 17 winning timelines were unsorted, and 92 winners overshot by one. Reversing width ties changed 37 chronological answers. None met the asymptotic scale and probability gates. Of the 435 reported centers, 269 would lose necessary marks by deduplication outside the proof conditions. Arithmetic is tested there, and distinctness comes from the separate formal spacing proof. All 21 lab tests and the frozen census passed.

Witness.html passed controls at widths 320, 390 and 1,250. Seven real turns cover eighteen valley labels in the reused example. Moving the last hinge down six units causes twelve tip contacts. The kernel proves that one specific tip already rules the move out.

## 020 · Shannon entropy rate for carried folds · 14 December 2026

[Study and release](study-020.md) · [Statement review](020/review.md) · [Reproduction](https://github.com/mikec-ai/fingerboard-game/blob/fefddb29c589450620eca4fc7aa881c3d3e6a7da/crease/entropy/README.md)

The 95-module standard library build and the 108-module release agreed on every common source digest and on the finite replay totals. The full run replayed 3,286 distinct safe declarations and 2,512 distinct theorems. The theorem on each prefix uses the minimum number of turns from blank with no exterior marks. The independent formulation expands the primitive signed motion and the probability sum. Every audited theorem depends only on standard axioms. A changed equation proof and a missing replayed theorem each produced a rejection in separate scratch experiments.

The independent Python controls passed 19,200 prices, 2,040 carried phases and guard tests, 12,264 periodic code checks, 67,452 subadditivity tests, 639 dictionary mass tests and 1,704 expected charges. Invalid shortcuts include deleting the spare pricing bit, reducing the protected margin by one column and treating a single alignment as a stationary average. The alternating source gives zero cost on the normalized scale even though each single site is a fair bit. These controls address specific finite implications. The convergence result rests on the proof.

## 021 · Simultaneous Fourier cancellation · 14 December 2026

[Theorem and scope](study-021.md) · [Quantifier controls](021/review.md) · [Sampling](021/exploration.md) · [Replay](https://github.com/mikec-ai/fingerboard-game/blob/3992127a3a63e7a245d1e9b67f36c08a1bfa5802/crease/balance/README.md)

A clean Lean 4.19 build and fresh kernel replay passed for 109 safe declarations including 68 theorems in eight modules. One sequence of shifts works at all levels and frequencies. The coefficient limit decays with every exponent t below half the eventual population exponent comparing Nₙ to the next grid. The passage to a measure remains outside the theorem. All 21 lab tests, the frozen census and the 8,190-mask cross-check passed.

All six numerical selections passed direct replay. On the 64-cell grid with 16 occupied parents and digits {0,2} in base four, the largest absolute component on the 4,096-point mesh was 0.341548 for local selection and 1 for shared zero. At 512 parents a separate exact resonance defeats every shared shift for the signed mesh bound. A 192-sample experiment understated its dense replay peak, so sparse sampling still needs an interpolation argument.

## 022 · Measure, dimension and three targets · 14 December 2026

[Release and limits](study-022.md) · [Review](022/review.md) · [Independent transport controls](022/exploration.md)

A clean two-worker build and kernel replay passed 28 Lean modules with 240 safe declarations including 179 theorems. Required checkpoints included the old coefficient theorem, the actual limit integral, full support, density, cover, delayed safety, the factor-seven bound, fixed masks, the base-four example and the independent formulation. The source hashes agreed before and after the build. A three-module parallel smoke test passed and its variant with an incomplete proof in one branch failed. All 21 lab tests, the frozen census, the 8,190-mask cross-check and the lab UI tests passed. The offline spacing explorer passed controls at widths 320, 390 and 1100.

The independent script passed 2,004 exact address checks, 26 transport comparisons and 208 Fourier comparisons. A reversed coupling preserved every marginal but broke all eleven tested transitions. In an independent enumeration, 16,808 of 3,181,650 mixed label triples met the closed-cell midpoint condition. All came from a final base-four split, repeated a middle label and shared the same parent. The resulting next-level proof permits a mask the one-level test rejects.

## 023 · Which apparent progressions survive? · 14 December 2026

[Study](study-023.md) · [Independent graph](023/architecture.md) · [Controls](023/review.md) · [Reproduction at d70e63b](https://github.com/mikec-ai/fingerboard-game/blob/d70e63b33f5f322122be0a664586b0964713791c/crease/survival/README.md)

All 65,518 Lean decisions through base 15 matched the endpoint oracle. At bases 2 through 14 the independent graph accounted for 359 one-cut passes, 97 further passes and 32,295 failures with exact replay. Across bases 2 through 64 the second search visited 372,434 accepted anchored masks, matched 189 optima and confirmed a larger maximum at 19 bases. Base 57 permits eight digits at tolerance 1/226. The graph and finite search do not enter the analytic proof.

A clean Lean replay checked 416 safe declarations including 319 theorems in 45 modules. The executable decision, gap equivalence, sharp threshold for the delayed-only class and dimensions approaching one passed. The latter uses Mathlib’s Behrend bound and a decreasing tolerance. The broader spacing formula has 333 vertex controls and a hand argument. Dilation six fails. The offline comparison passed touch checks at three widths. Recipe v0.19 records the shared-choice controls and the equal-tolerance comparison.

## 024 · Compare at equal tolerance · 14 December 2026

[Release and limits](study-024.md) · [Reproduction at 7349a93](https://github.com/mikec-ai/fingerboard-game/blob/7349a9303811aa691814efa30b88afae13f521c6/crease/tradeoff/README.md) · [Interactive](../artifacts/crease-024-the-one-fourteenth-limit.md) · [Review](024/review.md)

At tolerance 1/14 the two searches gave the same maximum digit count for every base from 2 through 256. No dimension above 1/2 in that range. A recursive family reaches log 64 / log 4073 at depth six and approaches log 2 / log (10/3). A two- or four-interval cover proves the latter is the maximum even for arbitrary subsets of the real line. A separate gluing argument attains it on one compact set. The Fourier measures approach it.

Clean replay of 72 modules with 690 safe declarations including 569 theorems. All 33,208 Lean executable probes and 8,177 small-mask controls passed. At revision e695a869 of Fable’s work, nine trees spanning [1/20, 3/25] passed the independent certificate replay, with 324 leaves, 1,179 tangent checks and four negative controls. The broad parameter result is separate from the 1/14 Lean proof. Recipe v0.20 records the discrepancy between a finite plateau and an asymptotic optimum.

## 025 pilot · A receiver with unit resolution · 14 December 2026

[Proposed goal](study-025.md) · [Reproduction and witness](025/precision.md) · [Rotations](025/architecture.md) · [Rational codes](025/exploration.md) · [Pell controls](025/review.md)

For x+√2 y on a shared alphabet from 1 to 100, exact decoding permits all 100 symbols. At minimum output gap one, an integer search returned an optimum of 10 in 325,932 calls. A separate traversal returned 10 in 317,566 visits. The best evenly spaced alphabet has size 7. At the proposed two-symbol spacing, 49,152 rotated comparisons passed. Reducing the spacing to 5 broke 200 of 1,200 comparisons. Seven modular examples passed 73,992 difference checks and 20 rational approximations turned near collisions into exact ones. These are design checks. The asymptotic claims have separate proof obligations.

## 025 · Weighted decoding · 15 December 2026

[Study and boundaries](study-025.md) · [Independent challenge](025/referee.md) · [Browser](025/receiver.md) · [Triple](025/triple.md) · [Full replay](https://github.com/mikec-ai/fingerboard-game/actions/runs/49432795788)

The two searches agreed on 76 placements of a largest alphabet at width 100 and unit separation, forming 11 classes under translation and reflection. Only one class achieves the greatest minimum gap 17√2−23. The demo uses that class. Browser checks matched all 1,512 settings and 74 closest-output examples. The quinary code passed a thousand and two million-sized output enumerations. A decimal index that works at depth one fails at depth two.

The first cumulative build compiled the main results but full replay rejected an extra compiler declaration. Marking auxiliary definitions noncomputable restored clean replay without changing the verifier. At c33255cd, Lean checked 94 modules with 909 safe declarations, including 764 theorems. The general Borel upper bound uses a positive finite kernel. The all-distinct extension and variable-precision rates remain hand arguments. [Recipe v0.21](project.md) records the observation rule, the order of limits and replay safeguards.

## 026 · One bit of history · 15 December 2026

[Study and archive](study-026.md) · [Finite controls](026/systems.md) · [Analytic tests](026/moment.md) · [Rank attack](026/converse.md) · [Review](026/referee.md)

For weights (1,1,2), the number of unbalanced ordered zeros fell from 30,240 to zero among 16,777,216 six-tuples when pair tests were added. The moment check compared two exact computations across 65,536 independent grid tables and nine identities. A fourth moment of 9/64 became 1 with tied shifts. An aliased example exceeded the matching-only bound with 5/32 > 1/8. The modular test checked 1,004 bases and 1,004 masks, saw 1,010,410 distinct outputs over five examples, and found collisions after each of three deliberate defects. The 2/3 example used 81 symbols per input at width 729, with 531,441 distinct outputs.

The offline browser oracle checked 65,808 tag subsets, 113 comparisons and 452 corner checks with keyboard, touch and five layouts. The four Python programs and browser suite reproduced from the ZIP. Standard Crease tests, UI and the 8,190-mask baseline passed. The dedicated Lean replay covers 47 modules, 358 safe declarations and 284 theorems. The complete Lean replay from a fresh extraction matched the archived report after normalizing trailing whitespace. Three damaged scratch builds were rejected. Counts include the shared Wave module. The paired Fourier upper bound remains a written argument.

Archive SHA-256 `361eff7ac8c1cf7e0c9436f1ee28be5289f56b9a5c6895ccb5d6ccf440c51904`. PDF SHA-256 `c15a2f98a74c2acef1c4d504649c0c3ffdfc80bfd5506730145b75cde56bc38a`.

## Breadth test · 15 December 2026

[Verdict, scopes and independent challenges](breadth.md) · [Code and replay guide](https://github.com/mikec-ai/fingerboard-game/tree/23e6ee62d7fd246fd37e977b1de59b7fb98d22c6/crease/breadth) · [Archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-breadth.zip)

The offline solver replayed 2,048 optimal partitions against a separately implemented row oracle, plus keyboard and touch controls at four sizes. All 256 paired layouts agree through two-bit counts. Of those, 202 disagree at three. A separate check covered 1,428,480 positions across 120 larger permutations. Assembly checked 1,530 exact optima and 3,294,720 tree projections. Ignoring boundary spill failed in 796,372 projections. Gate checks covered 17,544 ordinary netlists and 20,736 reversible preparation schedules. The relay program replayed 3,072 parser outputs. All seven Python controls, the browser checks and the manuscript reproduced from the ZIP. All 21 standard tests, UI regression and 8,190-mask proof baseline passed.

For balanced targets of length 65,536 and 32,256 errors, some fixed list of 65,536 unrestricted outputs covers over 7/8 of the shell. A weight cap of 2,048 alone allows all of it. Both conditions together cover less than 2^−76 of the shell. Exact binomial arithmetic and the paired-sign bound are in architecture_pairing.py. This is a statement about output lists. The large-size native bounds need their own proofs.

The Lean extension replays 109 modules including earlier work, with 3,303 safe declarations, 2,526 distinct theorems, 858 omitted code-generation declarations and only propext, Classical.choice and Quot.sound in the axiom report. It checks the two dictionary steps. The new pricing theorems are written arguments. Archive SHA-256 is 1f098a96845a0f869f4c5d16adca8ce116dd3cdbea6013ad3fc2eb8f7484d8ff.

## 15 December 2026 · Earlier comparison and folding control

[Verification record](law.md) · [Placement](law/placement.md) · [Code 36825b08](https://github.com/mikec-ai/fingerboard-game/tree/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law). Clean Lean replay across 240 modules, 5,726 safe declarations, 4,281 distinct theorem names, 44 required endpoints. Assembly and relay share a projection count, a codebook argument and one normalized limiting price with errors. That replay left the reversible upper bound open, so its factor two compared against a benchmark. A different comparison, optimizing information and output weight separately, loses an unbounded factor on the actual fair input laws. Classical precedents matter and independent novelty review remains open.

Moving the same nine bits changed the exact height-four folding cost from 64 to 84 despite matching all windows through length eight. The one-break control separates placement from a claim about randomness. A stricter parity-controlled test has an integer certificate and a provisional hand argument.

## 15 December 2026 · Matched machine costs

[Verification record](oracle.md) · [Guide](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-sharing.pdf) · [Source b2f8a49e](https://github.com/mikec-ai/fingerboard-game/tree/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle)

The three central claims passed a fresh Lean kernel replay. For independent stationary ergodic binary lanes of equal lengths with a shared error budget, assembly and relay minima converge to A and three-stage reversible gate minima to C in the specified units. For C > 0 the limiting ratios lie in [1,2]. One fair lane and d−1 constant-one lanes at c = d−1/2 and zero error approach the upper endpoint as d grows through powers of two, after the size limit. Separately optimizing information and load can underestimate all three prices by an unbounded factor.

This closes the machine comparison. Priority is unsettled. The packed and spaced layout theorem, full success exponent and any general connection to folding remain separate.

## 15 December 2026 · Unique sums and the dedicated mathematics board

[Fourier review, checks and active handoff](signals/unique.md) · [Proof Research review](signals/unique/methods.md). The written d/h argument survived internal review. Only the finite moment and union estimate have Lean coverage on that route. The parity experiment recovered 153,255 multisets and the separate-column control failed. The finite Erdős 241 study now has a separate public repository and [Superbee question](https://github.com/mikec-ai/math-research/blob/board/research-questions/us-241.md). A verified equivalence and a smaller logarithmic correction leave the leading factor open.
