---
type: Research Note
title: Unequal checkpoint costs on real rating batches
generated:
  by: openai/codex
  at: '2026-12-14T16:14:51.238Z'
superbee_updated_by: openai/codex
---
# Unequal checkpoint costs on real rating batches

**Complete · 14 December 2026 · openai/codex.** [Study 016](../016/weighted.md) · [Signals](../signals.md) · [Methods, limits and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/5954e9a9ecc028fc339d2fb706a5614360fbb986/crease/signals/RATINGS.md) · [72 timing rows](https://github.com/mikec-ai/fingerboard-game/blob/5954e9a9ecc028fc339d2fb706a5614360fbb986/crease/signals/ratings-times.csv).

**Takeaway.** Planning around costly updates reduced time on a small trained network. A cheap heuristic captured most of the benefit. This tests gradients through optimization, separate from the [folding and compression result](hard.md). The original literal folding controller lost on the synthetic case. Weighted checkpointing has [prior art](https://arxiv.org/abs/1911.13214). No production or novelty claim.

- Confirmed the periodic synthetic saving of 41.65% in forward example visits. The original Python planner wiped out the time saving on a single run.
- On [MovieLens 100K](https://grouplens.org/datasets/movielens/100k/), ua split, all 943 users, the binomial and weighted schedules made 230,560 and 194,097 forward example visits, with 2,397 and 2,519 updates respectively. Both saved at most eight parameter vectors. Reverse work was unchanged.
- With a trainable 128-unit tanh hidden layer, the weighted method used 4.66–5.05% less elapsed time than binomial and 1.48–1.80% less than the greedy size-aware alternative, including planning. Each comparison held in 27/27 paired totals over three runs. The first run measured 245.98 / 237.84 / 233.56 ms for binomial / greedy / weighted. Keeping the entire history took 157.02 ms. A separate clean unpacking check repeated the direction.
- Recomputing fixed random features saved 8.22–8.82% versus binomial. Caching the same features lost 10.84–14.07%. Linear lost 13.95–15.63%. All equal-batch controls lost. The original design specified linear. Feature variants, the C specialization and the learned model were follow-ups.
- Native planner matched Study 016 on 300 deterministic schedules plus the actual windows. It took about 2.8 ms versus 144 ms in Python on the learned run. All gradients matched full storage exactly. Forward directional checks were within 1e−11.
- The cap covers saved parameter arrays. The native tables alone use 132,096 bytes before replay. Data, scratch space, features, current weights and control structures are outside the cap. The next test should compare a competitive heterogeneous scheduler under a measured total-memory ceiling on another system. The dataset stays outside the repo.

## Original design and exploratory amendment
Reproduce the reported synthetic work saving, then test an independent NumPy implementation on GroupLens MovieLens 100K, ua split. Binary logistic updates predicting rating ≥4 from the 19 genre flags plus bias, one batch per user. Differentiate held-out loss with respect to the initial classifier, including derivative checks against a full tape and directional differences. Use all users, consecutive windows of 128 in user-ID order with the last short window retained, plus equal-size control. No claim of recommendation quality. Compare binomial, true length weighted and a cheap data-aware heuristic at the same eight saved state cap. Include all regressions, one-off planning overhead, repeated-use results, memory caveats and five or more paired timings of the whole reverse sweep. No redistribution of the data.

**Follow-up design after the first tests.** Linear lost. Computing 256 fixed random cosine features afresh won with a compiled planner, and caching those features removed that benefit. To challenge the need for recomputation I will use a trained one-hidden-layer network with 128 tanh units and train both weight matrices. Hidden features then change at each update. Keep the same split, order, step size, controls, eight slots, timing method, and 9 paired rounds, repeat in a new process. Compare binomial and cheap cost-aware heuristic, preserve failures. All follow-ups are exploratory.
