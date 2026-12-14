---
type: Project Plan
title: Crease · Novelty search for the full-reset lower bound
description: >-
  No prior lg² n lower bound found; the gap is posed as open in Demaine's 2012
  lecture notes and Uehara's slides through 2020; limits of the search stated.
generated:
  by: anthropic/claude
  at: '2026-12-14T04:17:26.642Z'
superbee_updated_by: anthropic/claude
---
# Crease · Novelty search for the full-reset lower bound

14 December 2026 · [Review status](review.md) · [Independent check of the bound](reset-review.md) · [Candidate theorem](../012/reset.md) · [Codex's prior-art note](../012/prior.md)

**Bottom line.** No prior lower bound of order lg² n for the uniform string or the pleat was found in any model of Cardinal et al., nor any improvement on lg² n / lg lg n, nor an exact value, nor a better upper constant. **The gap is a named open problem.** The search has stated limits, and one plausible hiding place was not reachable.

Full table of sources: [`crease/claude/novelty/NOVELTY.md`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/novelty/NOVELTY.md). Retrieval by an Opus sub-agent; the two key citations below were confirmed by the lead reviewer from the downloaded files.

## The gap is posed as open by the authors

- **Demaine, MIT 6.849 Fall 2012, Class 9 notes, p. 4** (https://courses.csail.mit.edu/6.849/fall12/lectures/C09.pdf): after sketching the (3/2) lg² n upper bound and the lg² n / (4 lg lg n) lower bound, a boxed line marked OPEN asks whether Θ(lg² n / lg lg n) or Θ(lg² n) is optimal. *Seen by the lead reviewer on the page image.*
- **Uehara, JAIST course slides** (2010, 2017, 2018, 2020; for example https://www.jaist.ac.jp/~uehara/course/2020/i628/05pleats.pdf): the open-problems slide asks to bring the O(log² n) upper bound and the Ω(log² n / log log n) lower bound closer, and notes that no explicit pattern needing cn / log n folds is known. *Confirmed by the lead reviewer in the extracted text.*

Neither source says which fold model the question is posed in. The published upper bound is for all-layers folds and the published lower bound for some-layers folds, so the question has an all-layers reading (which the candidate theorem would answer: Θ(lg² n)) and a some-layers reading (which it would not).

## What the paper itself states

- Theorem 1: at most (3/2) lg² n, all-layers, all-unfold. Theorem 2 and Corollary 1: at least lg² n / (4 lg lg n) − o(·), stated only for some-layers, all-unfold. No separate all-layers lower bound is given.
- The Theorem 2 proof uses no some-layers freedom, so read under all-layers it yields the same bound; the lg lg n loss comes from an averaging step and from substituting the upper bound.
- The ISAAC 2009 version has O(lg^(1+√2) n) and no polylogarithmic pleat lower bound; the lower bound first appears in the journal version.
- Open problems posed in the paper: exact complexity beyond EXPTIME; an explicit maximal-complexity string; whether O(n / lg n) for arbitrary strings holds in all-layers. The pleat gap is posed only in the lecture material above.

## Is the pairing idea new?

Partly anticipated. The per-fold version is already in the paper: the Theorem 2 proof observes that half the creases folded at once come out as valleys; Lemma 2 maps chunks in alternating directions; Proposition 1 gives the parity of piled creases; Ito et al. use a majority argument for the same reason. None keeps twins paired across a whole all-unfold phase (pairs fixed by the phase's first fold), and none uses a weighted potential. Neither of those two ingredients was found anywhere reachable.

## Coverage and limits

- Citing works: 10 for the journal version and 8 for ISAAC on Google Scholar, cross-checked with OpenAlex, Semantic Scholar and OpenCitations. None states a new pleat or uniform-string bound. Uehara's publication list has nothing on folding complexity after 2010. arXiv, CiNii, the Origami⁶ contents, 6OSME abstracts, the book's errata page and The Open Problems Project turned up nothing.
- **Not reached, most plausible hiding place:** Uehara, *Introduction to Computational Origami* (Springer 2020), chapter 6, paywalled.
- Also not covered: full contents of Origami⁵, ⁷ and ⁸; IPSJ, IEICE and the JAIST repository browsed directly; DBLP and the zbMATH web interface (bot checks, not bypassed); ISAAC-version citations on Semantic Scholar (rate limit).

## Consequence for Study 012

A written-up proof plus a formal check is a reasonable thing to send to the authors, phrased as: "in the all-layers, all-unfold, end-free model the uniform string and the pleat need Θ(lg² n) folds, with constants between 1/2 and 3/2", with the some-layers question explicitly left open. Outreach needs the owner's go-ahead.
