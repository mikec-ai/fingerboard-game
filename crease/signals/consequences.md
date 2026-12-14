# Two consequences of the folding arguments

Internal results for review, 14 December 2026. Work in the strict model of [the original draft](all-words.tex). Logs are base two. The first consequence needs the [two-color lemma](referee.md). The second needs only the elementary geometry from that review, the localized extraction in the original draft, and the [cap results](CAPS.md).

## How much do predictable positions save?

Write T(w) for the minimum paid turns. If the fraction of V signs in a word of length n is x, the proposed proof gives the uniform bound

    T(w) ≤ (H₂(x) + o(1)) n / lg n,
    H₂(x) = −x lg x − (1−x) lg(1−x).

The error is additive in the coefficient. In particular this statement gives no sharp small-density rate when x tends to zero.

**Derivation.** In lane i let Nᵢ be its full size after clipping and xᵢ its V fraction. The interior minority density pᵢ in the review is at most min(xᵢ,1−xᵢ). The integrated price there is H₂(pᵢ), hence at most H₂(xᵢ). More precisely, for fixed slack and truncation parameters, the multiplier tends to one as slack vanishes and the uniform additive tail is at most twice the integral of lg(1/u) from 0 to η. All other costs are lower order. Each site belongs to at most one completed lane. Add clipped and terminal sites as singleton groups with zero entropy and retain their already charged overhead. Concavity gives Σ Nᵢ H₂(xᵢ) ≤ n H₂(x). The parameter limits are uniform over words.

**Position classes.** Take a period q with lg q = o(lg n). Split the word into its q residue subsequences, of sizes nᵣ and V fractions xᵣ. Solve each independently with a full reopening, scaling the integer hinges by q and translating to that residue. Reflection preserves membership and nonmembership in that lattice, so off-lattice material never crosses a hinge at its own coordinate or acquires a tip. Preimages outside the marked region are excluded by the same local guards as in the draft. Since lg nᵣ is uniformly (1+o(1)) lg n,

    T(w) ≤ (Σ (nᵣ/n) H₂(xᵣ) + o(1)) n / lg n.

For most words with these **exact column counts**, this leading coefficient is also necessary, up to an additive o(1). Indeed the type class has size Π binom(nᵣ,nᵣ xᵣ). Its logarithm differs from Σ nᵣ H₂(xᵣ) by at most q lg(n+1) = o(n). For each binomial factor, evaluate the binomial distribution at its mode with success probability xᵣ. The mode probability lies between 1/(nᵣ+1) and 1. Meanwhile ≤t turns describe at most Σ_{i≤t} (8n)^i words. For every fixed positive shortfall in the coefficient, the exceptional fraction is exponentially small. When the claimed lower threshold is negative the event is empty.

**Example.** For a fixed repeating binary template corrupted by independent flips of probability e in (0,1/2), the position fractions converge in probability to e or 1−e. Conditional on the column counts every compatible arrangement is equally likely. Thus T(w) lg n/n converges in probability to H₂(e). For e = 1/32 this is approximately 0.20062. This is an asymptotic statement about turns on such sources. It does not estimate the archive size, neural loss, or optimum for any particular 8,192-bit file. The matched twin generator does not sample uniformly from a type class.

## Sharp hinge cost throughout the sublogarithmic range

For every sequence of integers K ≥ 2 with K = o(lg n), the proposed worst-case minimum under the hinge cap satisfies

    H(K,n) = (1+o(1)) n / floor(K/2).

The fixed-K argument in [CAPS.md](CAPS.md) covers bounded subsequences. It remains to show the claim along every subsequence tending to infinity. This proof avoids the Fourier step. It uses a finite progression count of the kind described in [Szemerédi's theorem](https://www.scholarpedia.org/article/Szemer%C3%A9di%27s_Theorem).

Fix η in (0,1/4) and even J ≥ 8. While one sign has at least ηN uncompleted interior requests in a lane of length N, set

    d = floor(lg(K/(2J))),    j = 2 floor(K/2^(d+2)).

For sufficiently large n, 1 ≤ d ≤ s, J ≤ j ≤ 2J and (1−2/J)K/2 ≤ j 2^d ≤ K/2. We need j centers and a positive density of common translations. Put k=j/2.

**Counting translated shapes.** Fix ℓ=2k²+1. Choose B sufficiently large that density η/2 on B consecutive indices ensures an arithmetic progression of length ℓ, by finite Szemerédi. Consider every length-B progression of step h in [ηN/(16B),ηN/(8B)], entirely within the lane. For each such h, each site away from the two boundary strips of width (B−1)h occurs in B progressions. At most ηN/4 sites are lost there. Therefore the average fraction of requests in these progressions is at least 3η/4, and at least an η/4 fraction have density ≥η/2. There are Ω(N²) qualifying progressions for fixed η,B. Each contains a request progression of length ℓ. Any one such shorter progression occurs in at most B² windows, by specifying the positions of its first two terms. Its step D is at least ηN/(16B). Pigeonholing among at most N steps gives one D with Ω(N) distinct central indices b. In particular b ± i²D are requests for every 1 ≤ i ≤ k. The constants are uniform over the finite menu of j.

**Completion.** Localize these translations in a cell of width between D/200 and D/100 as in the review. Its density ρ is bounded below by a positive constant depending only on η,J. Thus 2^d lg(1/ρ) = O(K) = o(lg n), leaving the required slack for exactly d binary refinements and r ≥ s² increasing-jump tails. The midpoint setup has loads one, two at each midpoint, and j at the final common top. Each binary refinement doubles that last load. Each tail hits exactly 2j 2^d ≤ K sites and completes j 2^d fresh requests. The setup takes k+1+d turns. Across both signs, the cost on dense parts is therefore at most (1+o(1)) 2n/((1−2/J)K).

Below η switch to the capped dyadic price from CAPS.md. Integrating that price down to L⁻² costs O(ηn/K + n/lg n) in total, including both signs. Margins, terminal leaves and residuals remain o(n/lg n). Let J grow and η tend to zero. The all-M lower bound closes the estimate. Neither this argument nor the uniform order resolves the leading constant at K comparable to lg n.

An alternative proof replaces the progression count by the review's two-color lemma with no reusable positions, thinning the request set to at most half the lane. It then forces m=j. Both proofs permit unlimited stack height away from the hinge.
