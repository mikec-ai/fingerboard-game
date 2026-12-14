---
type: Research Note
title: 'Crease · Manuscripts, referee checks and open problems'
generated:
  by: openai/codex
  at: '2026-12-14T20:30:40.088Z'
superbee_updated_by: openai/codex
---
# One selection argument connects three extremal questions

14 December 2026 · Internal review complete. [Signals](../signals.md) · [Source at ac0a347](https://github.com/mikec-ai/fingerboard-game/tree/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation) · [Review archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-review-ac0a347.zip)

**Start with the [progression paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-salem-ac0a347.pdf).** The proposed theorem answers [Fraser, Shmerkin and Yavicoli, Question 4.2](https://arxiv.org/pdf/1910.10074#page=12). Among sets avoiding approximate arithmetic progressions, a compact Salem set attains the largest permitted Hausdorff dimension. This says that the Fourier decay constraint costs no dimension at the optimum. For any finite pattern on the line the same argument applies with the conventions in Section 1.

Keep representatives with neighbors on both sides. This protects avoidance when a finite set is rounded and randomly translated. Repeating the protected sets at suitable scales gives the Fourier result via [Shmerkin’s Theorem 2.1](https://arxiv.org/pdf/1510.07596#page=5). Counting how many representatives survive also gives sharp bounds up to fixed factors for the [integer extremal question](https://arxiv.org/pdf/1705.03335#page=8) for fixed tolerance below half a gap. The discrete exponent equals the geometric dimension.

For three terms, a separate gap calculation evaluates that dimension on an interval. At tolerance 1/6 it is exactly 1/2. The largest avoiding subset has order √N and the coloring threshold has order c² in the number of colors. A residue partition removes a logarithmic loss in the coloring argument. See the [proof, parameter ranges and challenges](validation/problem.md). The three results have distinct final steps. The new proof grew out of asking which constraints survive perturbations. It does not use the folding theorem as an assumption.

## Folding papers

* [Study 019](../study-019.md) · [Strict paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-strict-ac0a347.pdf) · [Replay and new error term](validation/strict.md). The strict worst-case coefficient is one. The new relative error bound in Section 8 is analytic.
* [Study 020](../study-020.md) · [Entropy paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-entropy-ac0a347.pdf) · [Proof boundaries and examples](validation/entropy.md). For a stationary ergodic source the typical coefficient equals entropy rate in the carried-tip model. Two computable normal sequences have opposite limiting coefficients. The hard example can require exhaustive search.

The lab and [earlier handoff](../../context-notes/crease-after-020.md) keep the strict source law separate. Both main folding results passed fresh Lean checks. The second full 020 replay matched the first, including all 15 required checkpoints. The extended hand results need outside scrutiny.

## Exact constraints

The [earlier context](../../context-notes/crease-common-midpoints.md) and [reflection paper](midpoint.md) were challenged independently. [Referee report](validation/referee.md) records a sharp obstruction to weakening the single-scale test and the shorter proof via shared faces. It addresses the [cube handoff](midpoint/cube-constraints.md) with exact parallelogram faces and approximate edges. A final reduction using dependent generators yields a common cube statement for the reflection and affine problems. Exact lengths and compulsory centers remain different demands.

## Handoff

The internal checks include seven new geometric Lean statements, finite disproof attempts, a fresh build of both folding proofs and the repository checks. They do not formalize the complete Salem or cube results. The anonymous drafts and archive carry no claim of historical priority. AI agents assisted throughout. Before any submission obtain independent specialist review, settle attribution, permissions and venue disclosure requirements. No external outreach or submissions. Sibling branches were left untouched.
