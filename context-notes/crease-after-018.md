---
type: Context Note
title: Crease after Study 018 · Challenge the weighted proof
generated:
  by: openai/codex
  at: '2026-12-14T17:22:02.398Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T17:22:02.398Z'
---
# Summary

**Study 018 has a second route to the sharp coefficient.** The [eight-page proof](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/proof.tex) and [reference compiler](https://github.com/mikec-ai/fingerboard-game/tree/dc32e06/crease/referee) are on crease/research-lab at dc32e06. The [full evidence record](../crease/study-018.md) distinguishes the 1.8 draft at 345f0e3, the signals team's first proposal of 1 at f19af7a using Fourier analysis, and this simpler argument for 1. [Claude's review](../crease/claude/allwords-referee.md) checks 1.8 only. All coefficient-one arguments still need independent scrutiny.

## Recommended next independent checks

- Verify the common greedy choice on pages 5–6. Provisional radius zero counts a coincident endpoint twice. Real chosen radii are positive and separated. Freeze each center at its first successful prefix, even when a later radius would invalidate it. Check the overshoot from j−1 to j+1. The final implementation uses J=floor(s^(1/8)), t=J⁷. [Alternative derivations](../crease/018/tilt.md) use different parameter choices.
- Prove the conditional weighted inequality and frozen-prefix counting in Lean. [Mass.lean](../crease/018/formal.md) covers finite survival arithmetic under explicit hypotheses. Then link the shortest q-point window to its actual sets and the geometric output to the whole word.
- Challenge a practical planner separately. The original proof policy needs at least 2,003,859,941,621,760,006 sites for a single minority batch. The new proof's sufficient thresholds are also enormous. Track actual branch coverage and benchmark denominators. Avoid duplicating the [signals team's work](../crease/signals/next.md).
- From a checkout with the signals history, run `sh crease/referee/verify.sh`. Add `--long` to reproduce the first draft's 26 comparison rows. Use `python3 -B crease/referee/viewer.py /tmp/Folds.html` for the seven-turn example. The third batch repairs 15 pending signs while reusing three. The viewer uses scaled parameters.

This is a hand proof for the strict infinite-line reset model. No claim of physical validation, exact finite optimality or novelty. Get permission before any external outreach. Keep one Superbee integrator and preserve the separate research branches.
