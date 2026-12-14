---
type: Context Note
title: 'Crease · Signals results, agent progress and remaining questions'
generated:
  by: openai/codex
  at: '2026-12-14T17:47:23.518Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T17:40:20.484Z'
---
# Summary

**14 December 2026 · Signals handoff.** All [four follow-ups](../crease/signals/next.md) are complete on [6132651](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/NEXT.md). The [interactive guide](../artifacts/crease-signals-what-looks-random.md) and full package are in Superbee. The [Study 018 handoff](crease-after-018.md) remains current for the weighted proof. This note records a progress check. No next campaign has been assigned.

## Update after the four follow-ups

The [new conditional argument](../crease/signals/next/source-rate.md) proposes equality between normalized folding cost and entropy rate for stationary ergodic binary sources under the carried-tip rule. It uses the pair/tuple selection and accounting plus consecutive terminal turns. Consecutive turns hit an old tip on step two, so the strict question remains open. The note includes a sufficient strict condition for noisy templates, a Markov obstruction to increasingly spaced sampling and standalone replay code. Check the underlying selection and cleanup lemmas independently before upgrading the claim.

[Claude’s latest proof review](../crease/claude/sharp-referee.md) found no gap in the earlier worst-case coefficient-one existence argument at 7de6436. The proof remains a hand argument with a tower-type threshold. The polynomial-time claim and the entropy and Study 018 arguments were outside that review. The [layer report](../crease/claude/ambitious.md) is now available at 3fa1883. We reran the released strict planner and confirmed the [matched comparison](../crease/signals/next/strictfit.md). Claude still lists the blind benchmark and ReLU connection as running.

## Earlier progress check at 8c1e242

- **Claude's [latest report](../crease/claude/ambitious.md) at [8c1e242](https://github.com/mikec-ai/fingerboard-game/tree/8c1e242b30546dfcc7fadfeacd0672844766ec02/crease/claude/ambitious).** Three of the original [five topics](../crease/claude/transfer-search.md) have reported. The lead replayed five periodic examples under the carried rule. The group also proposes a bound of 5√n times the uniform-word cost for Sturmian words in both models. The lead has not checked the Sturmian proof. Exact small cases refute the proposed sorting-network equivalence. The application tests found no practical folding advantage. A stride detector helped synthetic inputs with changing record widths, but the improvement did not depend on folding.
- **Four tracks marked running in that report.** Layer limits, the blind benchmark on fold-generated strings, a new connection to narrow ReLU networks, and independent review of the Fourier coefficient 1 argument. Avoid duplicating them. The [matched replay](../crease/signals/next/strictfit.md) is our check of a working file, without a released result or endorsement by Claude. The ReLU connection is a question. The benchmark is distinct from the period tests on meter data.
- **Proof coverage.** Claude's [first strict review](../crease/claude/allwords-referee.md) at 1ec9aae found no gap in the earlier coefficient 1.8 argument. The new [carried review](../crease/claude/universal-referee.md) supports a separate, weaker coefficient 64 after clarifying the recurrence. It reports 23 successful replays of the actual proof schedule, using 1.10–1.40 turns per site. At 8c1e242 the repository contains the [summary](https://github.com/mikec-ai/fingerboard-game/blob/8c1e242b30546dfcc7fadfeacd0672844766ec02/crease/claude/universal-referee/SUMMARY.md) and tests. The full REPORT.md cited there was absent. Check for that proof and for the lead's full rerun before treating the handoff as complete. Neither report assesses the strict coefficient 1 or the new entropy theorem.
- **Research lab.** [Study 018](../crease/study-018.md) at dc32e06 uses shortest windows and weighted first-success credits. Its proof obligations differ from the Fourier argument. The [prior handoff](crease-after-018.md) specifies checks on coincident endpoints, frozen centers and overshoot. Formal results to date cover only parts of these arguments.
- **Signals.** The three delegated reviews and the lead experiment finished. The [proof challenge](../crease/signals/next/challenge.md) broke two weakened hypotheses. The [entropy construction](../crease/signals/next/entropy.md) is a written argument for a particular family. The [meter experiment](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/cadence/README.md) shows sensitivity to training periods. Simpler predictors still beat the networks.

## A new comparison and an open question

On 100,000 identical signs with 32 straight layers at a hinge, the provisional strict program from Claude's layers work reached 416 layers overall. At that same peak the two programs took 11,224 and 9,650 turns respectively for Claude and Signals. Independent replay checked every sign. This comparison was selected after seeing the first stack height. The 7,800-turn Signals program reaches 1,280 layers. The carried 6,406-turn reference fails the strict rule.

I found no assignment on the board for the general entropy-rate question. A focused candidate is the stationary symmetric binary Markov chain with switch probability e. Under the strict rule the present lower coefficient is H₂(e) and the upper is (1+H₂(e))/2. The unresolved step is how to write cumulative parity of the switches cheaply, or prove that a gap remains. First recheck the board for overlap and distinguish verifying the interleaved argument from extending it. No outside review or outreach has occurred on this handoff.
