---
type: Research Note
title: Unique sums · What the proof graph added to review
generated:
  by: openai/codex
  at: '2026-12-15T15:47:17.160Z'
superbee_updated_by: openai/codex
---
# Can the next reviewer find the failed proof?

15 December 2026 · [Study question](../../../research-questions/unique-sums.md) · [First trial](../../proof-research.md) · [Public study](https://github.com/mikec-ai/math-research/tree/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e)

**Both predeclared retrieval checks passed.** The graph let me trace a rejected proof to a test I could rerun and identify exactly three downstream claims to recheck after changing one assumption. The original notes already contained the key counterexample. The benefit here was in reviewing the argument and locating the evidence. We did not measure discovery speed.

## What ordinary notes supplied

The [original study](../weights.md) records the collision 00 + 11 = 01 + 10. My enumeration of four binary words gave ten unordered pairs with repeats and just nine column totals. Appending respective digits 0, 1, 3 and 7 to 00, 01, 10 and 11 separated all ten totals. A later digit can therefore matter. An infinite construction needs enough information to separate paths through arbitrarily long prefixes.

The [referee](../weights/referee.md) also flagged a failed high-dimensional decay estimate and Cruz’s earlier real-line lower claim. [Study 026](../../study-026.md) has a formal Sidon example at d = 1 and h = 2. Its [fresh-index argument](../../026/referee.md) and the earlier [encoded-symbol proof](https://github.com/mikec-ai/math-research/blob/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/unique-sums/earlier/Sidon.tex) need different independence checks. The archived manuscript matches the earlier revisions 86c6cb6 and dbef5ab byte for byte.

Before integration, `superbee link show crease/signals/weights --limit 0` returned 18 outbound links and 22 backlinks. Neither direction used the labels `tests claim` or `depends on claim`. I fixed the following checks before reading the new graph.

## 1. Find a rejected approach, a repair and the primary evidence

**Pass.** Starting at [rigidity](../../../research-claims/us-rigid.md), both [individual letters](../../../proof-attempts/us-columns.md) and [prefix checks](../../../proof-attempts/us-checks.md) came back under `tests claim`. The checked attempt points to the rejected one via `revises attempt`. Retrying single-letter questions requires a domain that rules out crossed continuations. The repair lets one bit depend on several positions.

Following `observed result` and `drawn from` from the [failure](../../../research-observations/us-swap.md) and the [menu test](../../../research-observations/us-prefix.md) led to the same [checker](../../../research-sources/us-cells.md) and [transcript](../../../research-sources/us-log.md). I counted one experiment. No claim used the failure as positive support.

I reran `adversary.py`, `bridge.py` and `moments.py` in [the pinned tests](https://github.com/mikec-ai/math-research/tree/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/unique-sums/tests). Single-letter questions left 27 of 36 pair sums and 64 of 120 triple sums distinct. Of 256 menus of prefix questions, 159 distinguished all pairs and 151 distinguished all triples. Asking about 011, 101 and 110 passed every pair but gave only 119 triple sums. Adding 111 gave all 120. This menu test checks prefix questions. The faster parity construction has its own [argument](https://github.com/mikec-ai/math-research/blob/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/unique-sums/bridge.md) and finite replay.

## 2. Withdraw table independence and find the affected claims

**Pass.** Starting at the [table assumption](../../../research-claims/us-tables.md), I followed incoming `depends on claim` links recursively. The result was [decay](../../../research-claims/us-decay.md), then [existence](../../../research-claims/us-exist.md), then the [maximum](../../../research-claims/us-maximum.md). Incoming `tries using` identified the [product experiment](../../../proof-attempts/us-product.md). Rigidity and the [upper bound](../../../research-claims/us-upper.md) stayed outside this list. This was a hypothetical change. The list says what to review. It leaves prior proofs intact.

For an independent check, give the binary word xy phase A[x] B[y] for fair signs. Of 256 ordered quadruples, 192 have a singleton in some column. I averaged each product over every sign table, varying the other coefficients separately.

| Model | Singleton products with nonzero mean | Fourth moment of the uniform average |
| --- | ---: | ---: |
| Four independent signs | 0 | 1/4 |
| B = A | 64 | 1/2 |
| Independent signs and each coefficient equal to its own phase | 192 | 1 |

Independent signs require both column counts of ones to be even. Sharing a table lets all 8 × 8 pairs of odd columns survive too. Reading the phase in the coefficient squares each sign to one. Check both the joint table law and which factors stay fixed when the table changes. The finite calculation cannot establish Fourier decay.

## What changed in practice

The [field record](https://github.com/mikec-ai/math-research/blob/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/METHOD.md) shows why an exact step ID matters. A merged proof already covered the neighboring H1 step of Erdős 241, and a public review had challenged a step for Erdős 30. Checking those records redirected work to H2. The team shared a finite inequality and an obstruction to averaging, then released H2 unsolved. Ordinary source searches supplied those decisions. The graph helped distinguish which route failed and which results survive.

Keep the attempt, revision and dependency links for proof handoffs. Check evidence scope by reading the sources. Five claims point to the same [review observation](../../../research-observations/us-review.md). Counting those links as independent confirmations would inflate the evidence. The full Fourier conclusion remains provisional. A comparison of discovery rates still needs fresh targets, isolated sessions, equal budgets and time charged for recording and reviewing attempts.
