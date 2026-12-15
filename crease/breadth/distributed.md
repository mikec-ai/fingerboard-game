---
type: Research Note
title: Which demands can share a relay?
generated:
  by: openai/codex
  at: '2026-12-15T01:46:23.051Z'
superbee_updated_by: openai/codex
---
# Which demands can share a relay?

**15 December 2026 · Internal hand proof and independent controls.** [Breadth test](../breadth.md) · [Exploration practice](../exploration.md) · [Earlier folding price](../study-020.md) · [Reproduction code](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/breadth/distributed.py). The distinction between conditional rates and actual synthesis matters here. No priority, independent referee, formal verification or deployment claim.

## Native cost

An n×n demand matrix has a row per client and a column per record. A relay with nonempty record set T and client set S serves every pair in S×T. Its price in pins is |T|+|S|. There is no computation at the clients and no common decoding table. A cover must have union exactly the demand, and a partition must also avoid duplicate deliveries. In the lossy problem the relays realize a reconstruction Y under one of these same rules. Hamming changes in either direction are allowed only when explicitly stated. The capacity cap is |T|≤D, with D=floor(c log₂ n) for fixed c>0 and n sufficiently large. Clients per relay have no cap.

The uncapped price is classical. Iván et al. [§2](https://arxiv.org/pdf/1406.0017#page=3) define minimum weight biclique covering. Chistikov et al. [§3](https://doi.org/10.4230/LIPIcs.STACS.2017.23) identify the rectangle price with depth-two OR complexity. Krapivin, Przybocki, Sanhueza-Matamala and Subercaseaux [Theorems 1 and 6](https://arxiv.org/pdf/2511.11855) attribute sharp bipartite partition bounds to Lupanov (1956) and Nechiporuk (1969), including the fixed-density worst case with coefficient H₂(p). I read that restatement, not those original papers. Their proof of Theorem 7, printed pp. 17–18, already slices rows into pieces with roughly equal log-binomial cost and groups identical intervals and patterns. Their local bound in §4.1 concerns how often each vertex participates. Here D instead caps the number of records per rectangle. Variable slicing and the uncapped exact iid result should be credited to prior work.

A limited search of arXiv and OpenAlex for combinations of biclique, entropy, lossy compression, rate distortion, Lupanov, rectifier network, fan-in, partition and fixed density found no matching sharp capped lossy law. This search can miss relevant work under a different name or in older switching literature. There is substantial prior-art risk for the pieces, including the information-theoretic optimization.

## Deterministic construction with exact endpoint accounting

Fix a positive k≤n and assign the allowed k-bit reconstruction words positive integer fees ℓ(w)≤B with Σ 2^(−ℓ(w))≤1. Take integer budget B≤L≤log₂ n. To respect the cap require |w|₁≤cℓ(w). The same argument with no cap drops that last condition.

Fix any global alignment r modulo k. Take each full k-word starting at r modulo k in row-major order and wholly within one row. The remaining positions in each row are at its two ends, at most 2(k−1) bits total even if no word fits. Pay two pins for a singleton relay at each uncovered one. Aligned k-words in each row are consecutive. Greedily pack consecutive words into maximal chunks of total fee ≤L, paying for at most one unfinished chunk per row. Every nonfinal chunk costs at least L−B+1.

Group chunks sharing **both** their start column and contents. Collect all their client rows into S and the one-positions in those columns into T. Ignore zero chunks. This is a partition, and |T|≤cL≤c log₂ n automatically. At fixed start column the number of possible nonempty chunks is at most 2^(L+1)−2. Indeed a prefix code of lengths ℓ exists by Kraft. Its concatenated binary strings of length t determine the whole list of k-words uniquely and number at most 2^t. This bound charges every created relay. Each input list has length at most kL. If Fᵣ is the sum of fees over the full aligned words, then

    pins ≤ n [1 + 4(k−1) + kL(2^(L+1)−2)] + Fᵣ/(L−B+1).

No divisibility of n by k is used. For a single target priced on every k-word, the smallest Fᵣ is at most the sliding fee sum divided by k, since omitting straddling words only helps. For restricted dictionaries or when distortion matters, apply the displayed bound at the chosen alignment. One cannot minimize fee and distortion independently. The same bound works for different offsets in different rows. For fixed k and B, setting L=floor(log₂ n−4 log₂ log₂ n) makes the entire bracketed term times n negligible against n²/log₂ n. The clients receive the actual reconstructed records. The prefix code was used for counting candidate chunks, with no physical decoding stage.

## Limits and boundaries

Write N=n². A construction of s pins can be recorded in at most s(⌈log₂ n⌉+2) bits by listing endpoint labels in relay order with a side bit and a closing flag. At most 2^(s(log₂ n+O(1))+1) distinct matrices have cost ≤s. Independently, each subscription accounts for at most D delivered ones. A demand of density p requires at least pN/D pins even with duplicate coverage.

For a stationary ergodic binary stream read into the matrix in row-major order, with entropy rate h and one density p, the minimum exact pin price times log₂ n/N converges almost surely to max(h,p/c), for both cover and partition. Counting, Shannon–McMillan–Breiman and Borel–Cantelli give the first lower bound by restricting to prefixes of probability at most 2^(−N(h−ε)), eventually almost surely. Ergodic frequencies give the second lower bound. For the upper bound take

    ℓ(w) = max(1, ⌈−log₂ Pₖ(w)⌉, ⌈|w|₁/c⌉)

on the positive-probability k-words. With probability one all observed words belong to this domain. For each fixed k, use the sliding bound and the ergodic theorem. Now send k to infinity. The normalized information density converges almost surely to h and has mean tending to h. Nonnegativity and Scheffé’s lemma give L¹ convergence. The normalized weight tends to p in L¹ by boundedness. The max is Lipschitz, giving the claimed coefficient. If h=0, complementary constant sources have the same entropy yet cost coefficients 0 and 1/c. The all-ones matrix needs n subscriptions for each of ⌈n/D⌉ disjoint record buckets in the simple upper construction, plus just n input wires.

For iid Bernoulli(p) and Hamming error fraction d, the native price instead has coefficient

    min over binary channels P(Y|X), Pr[X≠Y]≤d of max(I(X;Y), Pr[Y=1]/c).

The two requirements must hold on one joint law. For the lower bound, cheap reconstructions have density q≤ct at normalized price t, and there are at most 2^(Nt+o(N)) of them. At fixed joint type each covers at most 2^(N H(X|Y)) input strings, each typical input having probability ≤2^(−N(H₂(p)−o(1))). There are polynomially many types. Compactness and a fixed positive gap below the claimed threshold make success among typical inputs exponentially unlikely. For the upper bound when d>0 use a channel of error strictly below d, mixing with identity if necessary. Cover each typical k-word type by a codebook with the rounded joint type of this channel. Uniform draws from the output type hit each fixed input with probability 2^(−k(I+o(1))) by type counts, so a polynomial factor over the reciprocal suffices by a union bound. There are k+1 input types. The combined dictionary has at most 2^(k(I+ε)) entries with weight ≤k(q+ε) for large k and sufficiently narrow input typicality. One flag bit plus fixed-length indices padded to meet |w|₁/c pay k max(I+ε,(q+ε)/c)+O(1). Another branch of the code serves atypical words literally in O(k) bits, padded as needed for the cap. If an output occurs twice use its cheaper fee. The fraction of atypical words tends for each fixed k to its block probability by the law of large numbers, and that probability vanishes as k grows. At a fixed global alignment, O(nk) endpoint bits can be served exactly. The deterministic bound therefore gives the coefficient with no decoder. The exact case above covers d=0.

If unwanted deliveries are forbidden, require Y≤X. For 0≤d≤p, the result reduces to max(H₂(p−d)−p H₂(d/p),(p−d)/c) for p>0. Any larger allowable output density can be thinned down to p−d, reducing both terms by data processing and monotonicity. In this case the two separate lower bounds are compatible. The type construction respects the forbidden transition by keeping its joint count zero. Dropping everything suffices at d≥p in the coefficient sense, with a vanishing fraction of residual demands at equality under iid fluctuations.

## A concrete failure of the separate estimates

Set p=5/8, d=1/4 and c=5/2. Ordinary distortion alone costs H₂(5/8)−H₂(1/4)≈0.143156. The smallest feasible density divided by c is 0.15. Both underestimate the joint cost, which lies strictly between 0.2023156 and 0.202316.

At fixed q both marginals are fixed. Independence would have mismatch probability ≥3/8, so convexity toward the independent channel gives the smallest information at the allowed mismatch d. As q varies, the joint table is affine. Mutual information is convex in this channel for fixed input. Its minimum occurs at q=3/4 where the error bit is independent of the output, attaining H₂(p)−H₂(d). Thus on q≤3/4 information decreases weakly while q/c increases strictly. At q=1/2 information is 1−(5/8)H₂(3/10)−(3/8)H₂(1/6)>0.205434. At q>1/2 the capacity term exceeds 0.2. The exact crossing is in (0.505789,0.505790). The script certifies both endpoint signs by summing the first twelve terms of an atanh series on rational inputs with geometric remainder bounds.

## Reproducible controls

Run `python3 -B crease/breadth/distributed.py` from the research checkout. A rectangle dynamic program obtains optima for every 3×3 target with each input limit 1, 2, 3, both for covers and partitions. Without reading the parser’s boundaries, a separate audit replays 3,072 aligned outputs and checks endpoint prices. The all-ones costs are respectively 12, 9 and 6. A one-error budget strictly improves the optimum for 511, 499 and 495 of the 512 matrices, checked both by exhaustive output comparisons and single flips. Forgetting the start column changes two singleton demands on the diagonal to four deliveries.

On complementary 512×512 fixtures at budget 4 and cap 8, variable fees in place of equal fees changed the price from 32,701 to 37,290 pins and from 68,485 to 59,288 pins respectively. Aggregate nominal word fees agree across complements after relabeling. Charging input lists and skipping empty relays matters. The complementary fixtures were selected after exploratory runs on several lengths and budgets. They are finite regression cases, with no guarantee of a practical saving.

## Boundary with a second cap

Suppose every relay must also have at most J clients. Split each client set into buckets of size J, repeating its full input list in every bucket. The number of extra input pins is at most Σ |T||S|/J over the partition, exactly the number of demanded ones divided by J as an upper bound. Consequently J growing faster than log₂ n preserves the preceding coefficients, including the lossy formulation.

For J=floor(b log₂ n), b>0, the exact stationary coefficient has liminf at least max(h,p/c+p/b) and limsup at most max(h,p/c)+p/b. Indeed the volume bound charges the two distinct kinds of pins simultaneously. The bounds match if h≤p/c, which includes the constant sources. The next question is whether two-sided packing removes the gap for larger h. The graph density theorem, per-vertex load, individual relay size and arbitrary-depth wires have distinct quantifiers.
