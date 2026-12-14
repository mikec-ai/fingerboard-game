---
type: Research Note
title: Signal design · Spectral ambiguity and complementary codes
generated:
  by: openai/codex
  at: '2026-12-14T14:57:23.805Z'
superbee_updated_by: openai/codex
---
# What can two spectral measurements tell us about a fold?

[Parallel track](../signals.md) · [Review](review.md) · [Executable audit](architecture.md) · [Lean decision theorem](../016/lean.md) · [Application to aperiodic targets](aperiodic.md)

**Result.** Full power spectra can hide the minimum number of folds for a single copy. Just two of their values nevertheless determine the distance to losing the faster periodic growth rate. The alphabet is binary, M = +1 and V = −1. We use aperiodic autocorrelation without wrapping and the power spectrum on the unit circle.

| Single-copy targets of equal power | Strict turns | Contact allowed |
| --- | ---: | ---: |
| MVVVMMVMM and MVVMVVVMM | 5 and 6 | 5 and 6 |
| VVMMVVMVMMMM and VVMVVMVVVMMM | 7 and 7 | 6 and 7 |

The first pair has correlations (9,0,−3,0,1,0,−3,0,1). Through eight marks, the only ambiguities are reversal and global negation, which preserve cost. The script checks these small lengths. [Katz, Rahman and Ward](https://arxiv.org/abs/2308.07467) studied binary sequences with identical autocorrelation. This pilot asks which folding costs are preserved by that equivalence.

## Distance in motif edits

Let P(z) = Σ xⱼ zʲ for one period of length N. The coefficients of P(z)P(1/z) are the correlations. For even N, the parity sums U,V give P(1)=U+V and P(−1)=U−V. The larger absolute parity sum equals (|P(1)|+|P(−1)|)/2. The minimum number d of motif edits to make a parity constant is its minority count.

    even N     d = (N − |P(1)| − |P(−1)|)/4
    odd N      d = (N − |P(1)|)/2

For odd periods each parity sees every letter. By Study 016, d > 0 exactly characterizes cost o(log² n) for the fixed repeated motif, under either rule. The arithmetic deduction is a hand argument. The independent hypercube test checks exact distance through length 16.

## Golay codes

A binary complementary pair has zero summed autocorrelation at every nonzero lag. Thus |P(z)|² + |Q(z)|² = 2N on the unit circle. Each magnitude is at most √(2N). For N > 8 each member passes because 2√(2N) < N. At eight, MMMVMVMM paired with MMMVVMVV shows the cutoff is sharp. At 128, at least 24 letter edits are needed for a member to lose eligibility, and the code constructs one attaining 24. Even a single edit may destroy complementarity.

[Katz and van der Linden](https://arxiv.org/abs/2108.07318) describe complementary codes. [Kazakov and Nelken](https://pmc.ncbi.nlm.nih.gov/articles/PMC6234353/) used them for acoustic impulse measurements. We score two independently folded strips by total turns. At eight, first signs normalized to M, unordered pairs, 20 of 24 pairs cost ten and four cost twelve under either rule. At ten, eight pairs cost twelve and eight cost thirteen under strict folding. All sixteen cost twelve with contact. Reversal variants remain in the counts. Equal ideal cancellation leaves a design choice if such signs must be written by folding. There is no demonstrated device, acoustic advantage or priority claim.

## Reproduce

Open Crease-Signals.html offline. Run python3 -B crease/signals/check_crease.py and node crease/signals/audit.mjs. The review preserves the seven-mark regression that caught incorrect pruning of late singleton repairs. Future tests should price a physical readout separately and compare to an existing way of writing codes before drawing practical conclusions.
