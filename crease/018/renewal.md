---
type: Research Note
title: Study 018 · Two colors by first passage
generated:
  by: openai/codex
  at: '2026-12-14T17:11:15.215Z'
superbee_updated_by: openai/codex
---
# Two colors by first passage

[Surviving mass and triangular radii](density.md) · [Signals candidate at f19af7a](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/referee.md) · [Original draft](../signals/all.md)

The Study 018 lead proposed a weighted Cauchy argument in place of the spectral step. The calculation below uses the triangular draws from our separate radius experiment. The radii it gives have large successive ratios. To use it in a folding proof one must use the corresponding separated-radius geometry. It does not establish the square-pattern conclusion in Section 2 of f19af7a.

## The weighted mean

In a lane of N sites let S be active minority requests and R disjoint reusable minority requests, with densities u and v. Assume u≥η, u+v≤1/2, 0<β<η/4. Let λ=u/(1−v)−β. Then 3η/4≤λ≤1/2. Fix J≥4 and j between J and 2J. Set K=ceil(16J/β).

For each center b use the polynomial

    P_b(z) = E[(1_R+z 1_S)(b−r) · (1_R+z 1_S)(b+r)].

All indicators vanish off the lane. Draw a uniform scale ℓ from 1 to t and let r be the absolute difference of two independent uniform integers from 1 to Wℓ, with Wℓ=floor(N/t^(2ℓ)) and t=floor(s^(3/4)) as in the density note. Here s is the bit length of the binary logarithm rounded down. Write Q_b=P_b(1/λ). The same Cauchy estimate in that note works for the weighted function 1_R+1_S/λ. Hence

    average Q_b ≥ (v+u/λ)²/(1+2/t²) ≥ 1+3β/2

for 2/t²≤β/4, since v+u/λ=1+β(1−v)/λ≥1+β. Also Q_b≤λ⁻². At least a fraction βλ²/2≥βη²/4 of centers have Q_b≥1+β.

## At a good center

Normalize P_b(z/λ)/Q_b as the generating function of one jump taking values 0,1,2. Independent jumps need not represent legal radii yet. Since the constant coefficient of P_b is at most one, the probability of a positive jump is at least β/(1+β). The time to reach or exceed j is bounded by the time to see j positive jumps. Its expectation is at most j(1+β)/β, so by Markov the probability of missing the threshold through K jumps is below 1/4.

**Exactly j.** Suppress zeros. If p is the conditional probability of jumping by two, the eventual probability h_j of hitting j satisfies h₀=1, h₁=1−p, h_j=(1−p)h_{j−1}+p h_{j−2}. Thus h_j=(1+p(−p)^j)/(1+p). For even j this is at least 1/2. The chance of hitting j by K is at least 1/4. A path that hits j contributes to at least one of the times k between 1 and K. Undoing normalization multiplies the probability at each k by λ^j Q_b^k≥λ^j. Therefore

    sum over 1≤k≤K of [z^j] P_b(z)^k ≥ λ^j/4.

**At least j.** For arbitrary j including odd, the first crossing lands at j or j+1 with probability exceeding 1/2 by time K. Thus the analogous sum of the two coefficients is at least λ^(j+1)/2. This proves a slightly weaker constant with a simpler argument and no parity restriction. If j is only a lower target, charge the actual fresh count. The resulting cost per fresh site can only decrease.

Exact odd j can fail with P_b(z)=z². As an algebraic control, P(z)=z and P(z)=z² require different k for the same exact even j. The former need not be realized under the triangular law. Selecting k after averaging avoids assuming a common value in advance.

## Obtaining one legal tuple

For exact even j, average over centers. Some k≤K has expected fraction of good translations at least βη²λ^j/(16K) for k independent draws. A good translation has both endpoints of every chosen radius in S∪R and exactly j active endpoints counted with multiplicity. For at least j the analogous lower bound is βη²λ^(j+1)/(8K).

After i choices at a still-valid b let a_b count its active endpoints. Score its continuation by the coefficient of degree j−a_b in P_b(z)^(k−i), zero if the degree is invalid. With a lower target use the sum of all coefficients of at least that degree. Invalid centers contribute zero. Averaged over the original draw, the next score equals the current score. The same exclusion argument as for one color loses at most (K²+3K)/t in global mean when forbidding reused scales and r<Wℓ/t. This is eventually smaller than half either lower bound, uniformly for fixed η, β and J. Choose an allowed draw maximizing the next score. The final tuple has distinct radii, and separation removes multiplicities after localizing translations to a narrow enough cell. For the exact variant the density obtained is at least βη²λ^j/(32K).

All coefficients used by the selector before evaluation at 1/λ are rational, with powers of the common denominator t·∏Wℓ² sufficient. The search can try every integer j,k≤s and optimize actual cost, avoiding λ, η and β in the executable. The density loss in logarithmic units beyond j lg(1/λ) is O(log J) at fixed η, β, absorbed by taking J large. This calculation addresses the two-color selection step. Geometry, survival, recursion and the final price sum are separate obligations.

## Independent numerical controls

Run `python3 -B crease/referee/density.py`. A direct integer recurrence for P+P²+…+P^K compared the even-target and threshold inequalities on all polynomials (a+bz+cz²)/8 with nonnegative integer a+b+c≤8, λ in {1/2,1/3,1/5} and P(1/λ)≥1+β. Here β=1/16, J=4, K=1,024. All 2,145 eligible polynomial, λ and j combinations passed. For P=z² the degree-five sum was zero and degree six gave one, as required. This is a coefficient test independent of the first-passage derivation. The finite univariate trial separately matched all six center sets and chosen tuples of the independent moments implementation at lengths 193 and 1,601. No test of the full limiting algorithm is implied.
