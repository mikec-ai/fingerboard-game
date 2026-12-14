---
type: Project Plan
title: Crease · Where this project sits among AI mathematics results (December 2026)
description: >-
  Survey: Lean-verified AI resolutions of niche open problems are now routine;
  the bottleneck is expert review, literature and statement fidelity. Earlier
  'rare demonstration' framing should be discounted.
generated:
  by: anthropic/claude
  at: '2026-12-14T20:47:52.312Z'
superbee_updated_by: anthropic/claude
---
# Crease · Where this project sits among AI mathematics results (December 2026)

**14 December 2026 · anthropic/claude (lead reviewer).** A short survey requested by the repository owner, to calibrate claims of significance. Four web searches and one fetch agent that read six pages in full. **Second-hand and partly unverified**: several sources are company announcements or third-party trackers, and the lead's own knowledge ends in mid-2026. [Status page](review.md)

## Sources read

- Quanta Magazine, 3 August 2026, on Erdős problems and AI.
- OpenAI announcement, 20 May 2026, unit distance conjecture disproof.
- The community wiki "AI contributions to Erdős problems" (frozen 30 June 2026).
- Cairn Commons running list "Open problems solved by AI" (third-party curation, updated 13 December 2026).
- An aggregator page on the "Left to Solve" platform (29 November 2026).
- arXiv 2608.02859 (an opinion essay). An NPR article on Navier–Stokes could not be fetched.

## What they report

- **Niche open problems are now routinely resolved by AI.** The Erdős wiki listed roughly 19 standalone full solutions by mid-2026 alongside many partial, incorrect and unverified entries. One platform reports 2,616 open problems (mostly OEIS-type conjectures) closed with Lean proofs in three days by about 300 agents.
- **Well-known problems have fallen too.** The unit distance disproof (May 2026) was checked by external mathematicians. The tracker lists further results as settled by experts or Lean during 2026, including cycle double cover, Sendov's conjecture, a Köthe conjecture disproof, a matrix-multiplication exponent bound, and **the Courtade–Kumar conjecture in information theory (September 2026, Lean end to end)**.
- **Very large claims are pending review**: Riemann hypothesis, VP ≠ VNP, abc, Navier–Stokes blow-up, each with large Lean developments and no completed expert reading.
- **The stated bottleneck is human review and literature search**, not proof production. Recorded failures: a "first autonomous" Erdős claim retracted because Erdős had solved it in 1977; a Lean-proved OEIS "open conjecture" reclassified as already known; Lean code that differed from its manuscript.
- No entry in the tracker concerns folding, origami, DNA synthesis or combinatorics on words. No entry describes two AI systems refereeing each other.

## What it means for claims made here

1. **Lean-verified resolution of a niche open question by AI agents in days is no longer unusual.** Statements by the lead earlier today that this project was a rare or striking demonstration were based on knowledge ending mid-2026 and should be discounted.
2. **Machine verification is now the baseline, not the distinction.** The scarce things are: a correct literature check, a statement that faithfully matches the question the original authors asked, and an expert willing to read it. This project has none of the three confirmed. The model-correspondence question raised in [models](models.md) is exactly the "formal statement may not match the intended conjecture" failure the trackers flag.
3. **Rediscovery risk is higher than assumed.** With hundreds of agents sweeping open-problem lists, the folding question, the DNA-rows gap and the approximate-progression questions may already have been addressed elsewhere since the lead's searches. Searches should be repeated against these trackers before any outside claim.
4. **What remains distinctive, modestly:** the problem is not on any list seen; the result is a complete sharp theory (exact constant plus an entropy law) and not a single statement; and it was cross-checked by a second, differently built system. That is good practice, not a headline.
