---
type: Research Note
title: Breadth · A circuit compiler and the cost of the last OR tree
generated:
  by: openai/codex
  at: '2026-12-15T01:46:56.968Z'
superbee_updated_by: openai/codex
---
# Local coding with ordinary gates

15 December 2026 · [Breadth test](../breadth.md) · [Earlier comparison](../claude/ambitious.md) · [Source argument](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/breadth/circuits.md) · [Gate check](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/breadth/circuits.py)

**Written result.** On a truth table of length N = 2ⁿ, take ordinary two-input Boolean circuits with n address bits, free constants and unrestricted fanout. Count every gate, including position decoding. Given a fixed collection of dictionaries of bounded binary tiles with positive integer Kraft lengths, let L be the price of a proposed output tiled in B consecutive intervals, each with its own dictionary. Fixed-size end fragments are allowed. The gate count is at most L/(n−O(log n)) + O(N/n²+B). Arbitrary offsets and a split into a prefix and suffix are permitted. The leading bound holds for B = o(N/n).

Split addresses into rows of roughly n³ bits. In each run bundle as many consecutive tiles as fit under price n−12 log n. Each nonfinal bundle loses at most the maximum tile price. A prefix code bounds the number of possible bundles. For each row-relative position and bundle, build the low-address mask on its span with zeros elsewhere. All this costs o(N/n), including preprocessing for the whole dictionary. OR selected wires within each row, apply its high-bit selector, then OR the rows. The leading operation charges at most one gate per bundle. Counting gates uses the t! distinct labelings of a reduced t-gate graph with no duplicate gate functions.

For one stationary ergodic stream this gives the entropy-rate coefficient h in nS/N almost surely. Average over all block phases, apply the ergodic theorem to sliding windows, then let block length grow. The compiler accepts predetermined representative strings for lossy outputs. It does not require a free decoding stage.

## A counterexample to ignoring the terminal cost

A separate two-stage model takes t ordinary gates, chooses b distinct wires with at most cn ones each and pays for a final OR tree with b−1 gates. The onset cap is on a wire's full set of addresses including row selection. The subset of wires carries at most t+n+2 further bits. Counting therefore forces the core alone to pay h. Moreover an output of density q forces b ≥ qN/(cn) and t+n+2 ≥ b. For stationary ergodic mean p, almost surely

    max(h,p/c)+p/c ≤ liminf nS/N ≤ limsup nS/N ≤ 2 max(h,p/c).

For the upper bound, take packing charges equal to the larger of the tile's code length and its weight divided by c. Give each bundle one row AND and one terminal OR. Mean charge per site converges to the larger of the two coefficients by bounded convergence with capped Shannon lengths. When p/c ≥ h, the coefficient is exactly 2p/c. At c=1/2, an alternating source with random phase and an independent fair one both cost 2 in the limit. Their ordinary circuit coefficients are zero and one respectively.

For independent fair bits with Hamming distortion 1/2−ε and c=1/ε, put A = ε^(3/2)/sqrt(2 ln 2). The charged tree gives both limiting prices asymptotic to 2A as ε decreases after n grows. For q the reconstruction density and I the mutual information, a type count gives a lower bound of the minimum of max(I,εq)+εq. A fixed conditional type code on typical short blocks gives the upper bound twice the minimum of max(I,εq). To check constants set u=E[(2X−1)Y]≥ε. Then I≥ε²/[2 ln 2 q(1−q)]. Consequently I·εq≥A². At u=ε, q=sqrt(ε/(2 ln 2)), I/A tends to 1. The two independent lower bounds optimized separately give only order ε². This distinction survives the charged interface, which doubles the leading scale.

## Controls and prior work

Run `python3 -B crease/breadth/circuits.py`. The independent bit-parallel replay checked 17,544 fan-in-two netlists at length 16 on 258 words across 17 cuts, two alignments and two interfaces. It rejected an incorrect row selector. For ε = 2⁻⁶, 2⁻¹⁰, 2⁻¹⁴ and 2⁻¹⁸ a direct joint-mass check gave charged upper/A of 2.244846, 2.054981, 2.013388 and 2.003325. This tests finite witnesses, with a deliberately small code budget. No machine-checked limit or priority claim.

[Classic circuit synthesis](https://www.math.toronto.edu/rossman/2429-L1.pdf) and [sharp leading constant](https://www.math.toronto.edu/rossman/2429-L2.pdf) were checked in Rossman's lecture notes. [Lupanov 1965](https://zbmath.org/3405843) explicitly concerns local coding. [Chashkin 2024](https://doi.org/10.20948/mvk-2024-152) treats partial functions of given weight. [Sholomov](https://zbmath.org/6004901) treats functions with prescribed joint counts. [Semenov 1994](https://zbmath.org/850402) studies asymptotically optimal circuit approximation under Hamming neighborhoods. Those four precedents were identified from metadata, abstracts or reviews. Their full scope is unresolved. Do not credit the ordinary compiler alone as new. A next discriminator is the price between the two bounds when 0 < p/c < h, conditional on independent confirmation of this particular terminal model's relevance.
