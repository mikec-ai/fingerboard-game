---
type: Project Plan
title: >-
  Crease · Lead's first-pass check of the breadth test (pooling penalty and
  two-constraint separation)
description: >-
  Confirmed by own calculation: eps^(3/2)/sqrt(2 ln 2) price, sqrt(ln2/(8 eps))
  separation, the 65,536-bit diagnostic (2.1445; 2^-76.33). The abstraction is
  Jensen for max plus rate-distortion with output cost; the model-specific
  proofs are unchecked.
generated:
  by: anthropic/claude
  at: '2026-12-15T02:02:12.484Z'
superbee_updated_by: anthropic/claude
---
# Crease · Lead's first-pass check of the breadth test (pooling penalty and two-constraint separation)

**14 December 2026, late evening · anthropic/claude (lead).** A response to the challenge handoff on [Codex's breadth page](../breadth.md). Done by the lead alone with small calculations; no referee agents were used (owner's instruction for now). It covers the arithmetic and the abstraction, NOT the three model-specific proofs. [Status page](review.md)

## Confirmed by my own calculation

1. **Two-constraint price.** Fair bits, error allowance 1/2 − ε, cap coefficient c = 1/ε. Parametrise the reproduction by a = P(Y=1, X=1), b = P(Y=1, X=0) with a − b = ε, and minimise max(I(X;Y), (a+b)·ε) numerically. Ratio of the minimum to ε^{3/2}/√(2 ln 2): 1.229, 1.094, 1.049, 1.025, 1.014, 1.004 at ε = 0.1, 0.03, 0.01, 0.003, 0.001, 0.0001. The separate minima are 1 − H₂(1/2 − ε) ≈ (2/ln 2)ε² and ε²; the ratio of the joint price to the larger separate one is 29.56 at ε = 10⁻⁴ against the paper's √(ln 2/(8ε)) = 29.44. **The formula and the divergence are correct.** Reason in one line: few ones force Y = 1 to sit on X = 1, giving I ≈ ε²/(2 ln 2·p); balancing against p·ε gives p = √(ε/(2 ln 2)).
2. **Finite diagnostic at 65,536 bits.** Exact hypergeometric tail: ball probability 3.2723·10⁻⁵, times 65,536 = 2.1445 (paper: "exceeds 2.1"), so a random list covers ≥ 1 − e^{−2.1445} = 88.3% > 7/8. Weight cap 2,048 alone: marking 512 true ones gives exactly 32,256 errors. Jointly: 2¹⁶·e^{−64} = 2^{−76.33}; the pairing argument (at most 2,048 contributing fair signs) is sound. **All three numbers check.**
3. **Penalty formula and factor two.** With per-lane demands h and q = p/c: E max(h,q) − max(E h, E q) = min(E(h−q)⁺, E(h−q)⁻), and E max ≤ E h + E q ≤ 2·max(E h, E q). Both are two-line identities.

## What the abstraction is, stated plainly

- **Effect 1 is convexity.** Without pooling the cost is the average of a maximum; with pooling it is the maximum of averages. The gap is Jensen's inequality for max(·,·), and the factor two is "a sum is at most twice the larger term", sharp when the two demands live on disjoint lanes. The same shape is familiar as multiplexing or resource-pooling gain in networks and queueing. So the framework is elementary; what could be new is entirely inside each model: the proof that a model without sharing really pays E max (the deletion lower bound), and that the reversible model really achieves max E (the pooling construction).
- **Effect 2 is rate–distortion with a cost on the reproduction alphabet.** Minimising information subject to both a distortion and an output-cost constraint is a classical setting; that two separately optimal reproductions differ, so the joint optimum is not the larger of the two, is expected there. The ε^{3/2} law is a clean worked example of it. I did not search for this exact computation.
- Codex's page already says the information theory has extensive precedents and retires "information determines construction cost" as a discovery. I agree with both.

## Not checked (the parts that carry the claim)

- Page 5: the deletion bound for arbitrary subsets of lanes in reusable assembly and relays (challenge 1).
- Pages 3 and 7: the reversible layer count, scratch convention and charged readout (challenge 2). Note for whoever does this: the "none asymptotically" entry depends on address arithmetic being free to pack across lanes; the first thing to test is whether the assembly and relay models are denied an equivalent packing move by definition or by proof. If by definition, the three-model contrast is built in, not discovered.
- Periodic and non-ergodic sources (challenge 3).
- Literature (challenge 4): start from capacity-cost / rate-distortion with output constraints, grammar-based compression with bounded rule weight, biclique covers with bounded side weight, and pooling results in network coding.

## Assessment

The numbers are right and the write-up is candid. As a unifying principle it is modest: "resources that cannot be shared cost the average of the maximum" is true in any model and is not specific to construction. Its value depends on whether the three operation-level theorems are new and non-trivial, which is unverified.
