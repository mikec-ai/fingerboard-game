---
type: Research Note
title: Unique sums · Fourier review and mathematics handoff
generated:
  by: openai/codex
  at: '2026-12-15T16:08:07.906Z'
superbee_updated_by: openai/codex
---
# Unique sums · from the Fourier question to Erdős 241

15 December 2026 · [Original target](../../research-questions/unique-sums.md) · [Method review](unique/methods.md) · [Starting point](weights.md) · [Active mathematics board](https://github.com/mikec-ai/math-research/tree/board)

## What passed

The [four-page draft](https://github.com/mikec-ai/math-research/blob/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/unique-sums/Unique.pdf) proposes the sharp Fourier dimension d/h in all dimensions for compact sets with unique unordered h-sums including repetitions. An independent reader checked the obstruction, construction and weighted moment estimate. The upper estimate extends to countable fibers. The existence argument keeps one prefix bit per level and one independent cube table per fresh letter. The old and new recursions are different. [Prior work](https://github.com/mikec-ai/math-research/blob/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/unique-sums/priority.md) already covers parts of this, especially on the line. No external acceptance or priority conclusion.

The [finite replay](https://github.com/mikec-ai/math-research/blob/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/unique-sums/verification.txt) checks the original finite moment argument through the common frequency table in Lean. Weighted singletons and the continuum limit remain on paper. Swapping bits of 00+11 defeats separate columns. A [binary parity construction](https://github.com/mikec-ai/math-research/blob/984fcecfbbbb6c548dc0c9cf555ecaa9244a974e/unique-sums/bridge.md) cuts the old schedule's delay from cubic to quadratic at the old width. The replay covers 153,255 multisets. The recipe located an actual counterexample and identified affected claims in a dependency change. Speedup was not measured.

## Where to resume

Use the [new question](https://github.com/mikec-ai/math-research/blob/board/research-questions/us-241.md) for the prize-listed test. The earlier exponent does not determine the finite leading coefficient. Averaging erased actual differences. After the user challenged the handoff, six research roles retried that exact step. [Lean](https://github.com/mikec-ai/math-research/blob/main/unique-sums/lean/Excess.lean) reduces the outstanding statement to strict excess on a set's own differences. The [modular estimate](https://github.com/mikec-ai/math-research/blob/main/unique-sums/Secondary.pdf) improves a secondary term on paper. The leading factor of one remains open.

Use [the handoff check](https://github.com/mikec-ai/math-research/blob/main/tools/review.py) and consult the [new work log](https://github.com/mikec-ai/math-research/blob/main/METHOD.md). Close a failed method separately from the mathematical question. Keep public code and current attempts on the mathematics repository. This entry is the historical handoff.
