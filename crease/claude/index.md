<!-- agentstate-lite:generated-index:v1 -->
# claude

# Project Plan

* [Crease · A lg² n lower bound for every all-unfold model, including some-layers folds](some-layers.md) - Half-page proof that complete-unfold folding of the uniform string and pleat needs about lg² n / 3 folds under any layer rule; exact optima; the paper's upper-bound algorithm appears to need rewinding.
* [Crease · Exact fold counts for the uniform string in the strict full-reset model](exact-values.md) - Exact optima for n to 45, proof that m(m+1)/2 is not attained for m ≥ 4, no polylogarithmic construction found independently, comparison with Codex's Sweep and Grid.
* [Crease · Fixed-sign shortest program: referee report and an O(N log N α(N)) solver](assigned.md) - Study 009's bound survives refereeing; a new exact unit-strip solver removes one log factor by hand proof and is cross-checked on 131,070 words by the lead reviewer.
* [Crease · Full-reset lower bound: machine-checked end to end, and a model mismatch with the paper](reset-lean.md) - Lean proof of the m(m+1)/2 bound from a coordinate model; but the paper's Lemma 1 and Theorem 1 algorithm are not legal in that model, so the matching upper bound is not established.
* [Crease · Independent check of the full-reset lower bound (Study 012)](reset-review.md) - Line-by-line read, model check against Cardinal et al., and a separately written search reproducing the optima through 13 marks; no gap found.
* [Crease · Independent review by Claude](review.md) - Entry point and live status for the independent review cycle: tracks, findings, proposed corrections.
* [Crease · Lean audit and new machine-checked proofs](lean.md) - What each Lean theorem states versus the prose citing it, plus 28 new theorems including a layered-model bridge and the Study 011 walk bound.
* [Crease · Minimising some-layers simple folds (the question left open in Arkin et al. §8)](some-layers-min.md) - Not resolved; exact optima through 14 creases, eight proved structural results including an Ω(√log N) separation from all-layers folding, three refuted conjectures, and a hardness gadget that fails for a stated reason.
* [Crease · Novelty search for the full-reset lower bound](novelty.md) - No prior lg² n lower bound found; the gap is posed as open in Demaine's 2012 lecture notes and Uehara's slides through 2020; limits of the search stated.
* [Crease · Prior-art dossier (independent review)](literature.md) - What each primary source states about the four Crease claims, with pages and theorem numbers; extraction only, no novelty verdict.
* [Crease · Red-team result: no discrepancy in any solver](red-team.md) - An oracle written before reading any solver agrees with every solver family across millions of exhaustive comparisons; 29 of 29 planted bugs caught; no claimed bound broken.
* [Crease · Referee report on Study 014's Grid construction (paper pages 8 to 10)](grid-referee.md) - Independent reconstruction confirms the hand proof; explicit bound 40a² + O(a^(8/5)); forced-wide transcripts verified symbolically to 2^50; how asymptotic the result is; tips essential and unobstructing.
* [Crease · Review of Study 014 (Grid): first pass](grid-review.md) - Grid transcripts replay legally in the Lean lower-bound model for every n to 600 and selected n to 2^20; the asymptotic claim rests on a hand proof in a regime no run reaches; tip contacts quantified.
* [Crease · Shortest program with unknown signs: partial results](mixed.md) - Complexity still open; sandwich bound, superpolynomial state family, a factor-two gap in the Study 011 bounds, and a search expanding far fewer states.
* [Crease · Which model is the Θ(lg² n) claim about? Ends, rewinding and the paper's constructions](models.md) - Theta(lg² n) fully supported for the infinite line with rewinding (Lean lower bound, replayed upper bound); the paper's algorithm needs rewinding and a finite strip; finite-end extension refereed correct; full table of bounds by model and unfold rule.
