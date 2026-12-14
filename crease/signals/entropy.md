# Writing two signs for the price of one address

Research argument for review. Work in the strict model of [the all-words draft](all-words.tex). Integer hinges on the whole line reflect all layers on one side. Each turn bends a straight crossing, misses all earlier tips in its phase and bends nothing outside the requested interval. Reversed crossings receive the opposite sign. Complete resets are free and the last sign survives. All logs are base two.

Let T(w) be the minimum number of turns for n signs. Read w in **disjoint ordered pairs**, ignoring at most one terminal sign. Write H(p) for the entropy in bits of the four empirical pair frequencies. I obtain, uniformly over words,

    T(w) log n / n ≤ H(p)/2 + o(1).

One can start the pairing one site later by handling the boundary separately. A repeated fair bit, MM or VV with equal chances, gives leading coefficient 1/2. Every fixed single-site residue class still looks fair. For arbitrary independent draws of pairs with law p the coefficient converges almost surely to H(p)/2, even with random initial alignment. The usual description count thus gives a matching worst-case coefficient of one. This argument replaces the common Fourier smoothing in [the candidate sharp bound](referee.md). It uses the *localized binary extraction* in §§3–4 of [the draft](all-words.tex), reproduced below in the form needed. The geometry borrows the midpoint idea of the review.

[Study 018 at dc32e06](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06afb75c5fd62094e982d934165e880bd62/crease/referee/README.md) separately gives a hand argument for coefficient one by weighted averages of symmetric pairs of positions. Its coefficient and the worst-case consequence here address the same question. The additional result here is the price for a distribution of **adjacent ordered signs**. The proof below does not require the new estimates of Study 018.

A turn cannot itself write an adjacent pair. Every preimage of its hinge has the same parity. Instead each chosen address costs one turn to line up many copies of a neighborhood. Two final turns write the chosen pair in all those neighborhoods. We put the unwanted reflected copies in columns still to be solved. This also lets the density argument sample only the **positive** radii.

## 1. Selecting addresses on one side

Number a lane of N pairs from 0. Write S for active sites and R for reusable sites, disjoint, of densities u,v. The latter may include future types that are certain to be overwritten. Suppose

    u ≥ η,   1−v ≥ 1/4,   u/(1−v) ≤ 1/2.

Fix 0 < β < η/2, integer J ≥ 2, J ≤ j ≤ 2J. Put λ=u/(1−v)−β and K=ceil(64J/β). For large N there are j ≤ m ≤ K positive integer radii r₁,…,rₘ, successive ratios ≥ 7, and an interval B of length Ω(N) at most r₁/1000, such that a fraction ≥ λʲ/(2K) of b in B have all b+rᵢ in S∪R and exactly j of them in S. Constants may depend on η,β,J. B and all B+rᵢ are inside one interval I of length at most εN/8, distant at least εN from both ends of the lane, for ε=β/128.

**Density increment.** The score f=1_S−λ(1−1_R) has mean β(1−v) ≥ β/4 and lies in [−1,1]. Discard ceil(εN) sites per end and divide the rest into a fixed number of balanced intervals short enough for the stated length bound. One has mean at least β/5. With δ=1/(1000·8ᴷ), find a descendant I still of length Ω(N) on which *every* subinterval of length ≥ δ|I| has mean ≥ β/16. Indeed if one fails, split the current interval into M=ceil(256/(δβ)) balanced children. Removing the at most two partially covered children from the bad subinterval loses at most 4/M of the parent length, so some whole child has mean below β/8. Its weight is at least 1/(2M). A different child gains at least β/(32M) over the parent mean by averaging. Descend there. The number of descents is bounded independently of N since f ≤ 1. All size estimates therefore hold for large N.

Set D=floor(|I|/(4·8ᴷ)). Take B to be the first floor(D/1000) points of I. Draw independent integer radii uniformly in

    [8^(i−1) D, 8^(i−1) D + floor(D/100)],  1 ≤ i ≤ K.

Each translated window at each b in B satisfies the subinterval guarantee. Hence a draw falls outside R with probability at least β/16 and, conditional on that event, lands in S with probability at least λ. Stop at the j-th draw outside R. The expected wait is at most 16j/β by summing geometric tails (extend by certain non-R draws after K). With probability ≥ 1/2 this happens by K. Conditional on the non-R indicators, the j selected draws independently land in S with probability at least λ each. Average over b and the radii, then take a best stopping index m. This proves the claim. No Fourier estimate, uniformity of the raw sets or restriction on the **negative** radii was used.

## 2. Localized binary extraction

Let L=floor(log n), s=floor(log L)+1, C=L⁴ and P*=L−floor(L/floor(√s)). Start with bases in an interval of length Ω(n), density ρ, and 1 ≤ d ≤ s satisfying 2ᵈ log(1/ρ) ≤ P*. For fixed parameters our lane size N is Θ(n). Obtain positive shifts h₁,…,h_d and a set A such that each a in A plus each subset sum of the shifts is a distinct starting base. At pairing i all resulting bases with later shifts lie in a common interval of width wᵢ ≤ ceil(N/C), and hᵢ ≥ 8wᵢ. Moreover log |A| ≥ L/(2√s).

Here are the estimates behind this use of the draft. For m' current bases in width M take the fullest width w=ceil(M/C) cell, with ≥m'/C members, allowing padding. If its 19-cell neighborhood contains more than m'/s members, retain the cell. This increases density by a factor ≥ C/(38s) and loses O(log s) bits of log count. Otherwise pair cell members with every base outside the neighborhood, grouping by **signed** difference. There are at most M+w differences. The most frequent gives the next shift in absolute value. Retain the lower endpoints in the translated cell of width w. Its density is at least the old density squared times (1−1/s)/((1+C/M)(1+w/M)). The separation and distinctness follow by nesting the translated cells.

Up to a hypothetical first drop below the log-count target, M dominates every fixed power of L. For a the negative log density, a pairing takes a to at most 2a+O(1/s) and costs ≤a+O(s) bits of log count. The potential 2^(d−i) a after i pairings starts at most P*, gains O(L/s) in total, and loses Ω(s) per concentration. Hence there are O(L/s) concentrations. If the initial negative log density is a₀, the initial log count is ≥ L−a₀−O(1). Summing the pre-pairing a values gives at most (2ᵈ−1)a₀+O(L/s) ≤ P*−a₀+O(L/s). The remaining log count is at least L−P*−O(L log s/s+s²), ruling out that first drop. Padding a clipped cell can place its bounding interval outside the original interval, but the retained points and their translated copies remain actual input bases.

Bisect the span of A, retaining the larger count and recording the discarded extreme until one base b remains. At least log |A| discarded points occur. Each recorded distance from b is at least half the then span, and spans at least six bisections later are at most 1/64 as large. Take every sixth recorded point on the more numerous side, in reverse order. This gives t ≥ s² points bₗ with positive distances from b increasing by factors ≥ 32. Here span means the distance between the two extreme points and the midpoint cut keeps a distance at most half that span. The pivot b itself is omitted.

## 3. Aligning the sites

All turns here send world coordinate x to p−|x−p| about axis p. After an initial turn at c, the material path has a peak at c. At positive depths below the top, its left branch is forward and its right branch reversed. A band of width W about several peak centers means that at every depth in (0,W] the points at center minus and plus depth are **all** the preimages, each straight and with the stated orientation. In particular no old tip lies on such a level. There is an unbounded band after the first turn.

**Midpoints.** In such a band take positive integer radii a₁,…,a_k of the same parity with successive ratios ≥4. Assume W ≥ a_k+a₁/10. Descend to the following depths measured from the current top, one turn each,

    (a₁+a₂)/2, …, (a_{k−1}+a_k)/2, a_k.

This replaces each peak by peaks shifted by ±aᵢ, with a band of width a₁/10. In fact write s₀=0, sᵢ=(aᵢ+aᵢ₊₁)/2. Each midpoint exceeds twice the previous one, so it lies beyond every previous landing and uses straight crossings. For depth a_k+u, |u| ≤ a₁/10, undo the midpoints backwards. Just before undoing sᵢ there is one level at each aⱼ±u for j ≥ i+1, with a particular sign per level. All are strictly above sᵢ in depth. The reflected copy of the nearest introduces aᵢ∓u. Every other reflected level is negative since aᵢ+aᵢ₊₁−aᵢ₊₂+|u|<0. This proves the inversion, including u=0 for the last hinge. Folding that hinge creates identical local peaks regardless of the incoming slopes. For k=1 the claim is immediate. Each inversion uses only the original band.

**Binary step.** A descent by a splits each peak into two shifted by ±a with band W' whenever W'<a and a+W'≤W. Invert at depths a±u for 0<u≤W', and at a for the pivot. This is a convenient sharper version of the one-radius case.

Use an even period Q ≥ 24. In every complete Q-site row finish the adjacent pairs of columns q,q+1 for q=Q−1,Q−3,…,23, in this order. Solve the two row parities separately. Each lane has first sites X(i)=A₀+Pi, with P=2Q, A₀ equal to q or q+Q. Number columns from one. Omit any final incomplete row and solve it singly. The first 22 columns will be solved last.

Apply §2 to the good translations in B from §1. Make one phase as follows.

1. Start at c=X(b)−10+PΣhᵢ/2. Use the midpoint construction with radii Prᵢ+4.
2. Descend by Phᵢ/2 for i=1,…,d successively. These are step sizes.
3. From the new top apply the midpoint construction with radii Dₗ=|P(bₗ−b)+4|, in increasing order. No new initial turn is used.
4. Descend by 2 then by 1. Use the opposite of the first requested sign, then the opposite of the second. All setup senses may be M.

The first radii meet the ratio condition for large N. The second ones do too, as P≥48 and the unperturbed distances grow by factors ≥32. All axes are integral. For step 3 one needs band D_t+D₁/10, at most 1.1(P(wᵢ−1)+4) for every prior pairing i. Adding the cost in depth of the later binary steps adds at most P(wᵢ−1)/2. This sum is below Phᵢ/2, as required for step 2. All binary depths together plus the band for step 3 are at most 1.6P|B|+5, less than (Pr₁+4)/10. At the end D₁/10 ≥ (P−4)/10 > 3.

The final peak centers are exactly

    X(b)−10 + P·(subset sum of hᵢ) ± (Prᵢ+4) ± Dₗ.

Using the positive first radius and the sign yielding P(bₗ−b)+4 gives X(bₗ+rᵢ+subset sum)−2. The other choices have residues q−10 or q−18 mod Q. The setup hits only residues q−18 through q−2. This follows directly at each midpoint and binary step since P/2=Q and the two radii defining each midpoint have the same offset mod P (all bₗ are on one side). At depth 2 the crossings are at center ±2. At depth 3 the old levels 1 and 3 both contribute, giving center ±1 and ±3 with no old tip. The sites at +2,+3 are reversed, so the desired pair is written. Every other write lies in q−21 through q−1. The only writes to either current column are those exact pairs, in the selected row parity. The selected pairs are distinct by §2 and the separation of the radii. All other columns hit are still unfinished.

Exterior safety is separate from the residue check. The anchor b lies in I. In lane units, even the largest displacement from X(b) of any crossing is bounded by rₘ+Σhᵢ+max|bₗ−b|+1 ≤ 3|I|+1. The initial margin in §1 suffices. The band proofs account for both unbounded rays.

## 4. Price of the four types

In a lane order the pair frequencies p₁,…,p₄ from largest to smallest. Initialize all positions to type 1 cheaply. For each power-of-two block in the binary expansion of N, starting at a, use initial apex X(a)−2+PΣhᵢ/2 with shifts half the block size, then half again down to 1. Use only step 2 and step 4 above. The binary band inequalities hold because P/2 > 3. All crossings lie between the first target minus five and the last target plus one. This costs O(log² n) turns.

For type i ≥ 2 let F=p₁+…+pᵢ₋₁. Treat all previous types as forbidden. Take S to be the remaining requests of type i, and R the already completed requests of that type **plus every later type**. Later types will each be written anew. Thus 1−v=F+u and u≤F. Initially u=pᵢ. A batch in §3 completes exactly tj2ᵈ fresh requests, since the identities of the j fresh radii may vary with the translation.

Fix 0<η,ξ<1/10, β=η(1−2^(−ξ/8))/2, and J sufficiently large depending on them. While u ≥ η put

    a = log((F+u)/u),   d = floor(log((1−ξ)L/(Ja))),
    j = floor((1−ξ)L/(a·2ᵈ)).

Here 1≤a≤log(1/η), 1≤d≤s eventually, J≤j≤2J, and j2ᵈ ≥ (1−1/J)(1−ξ)L/a. By §1 the starting negative log density in B is at most j(a+ξ/8)+log(2K) ≤ (1+ξ/4)ja for J large. This meets §2 with fixed slack. The cost is 1+m+d+t+2 turns, hence at most

    (1+o(1)) a / ((1−1/J)(1−ξ)L)

per fresh request. All constants here are fixed before n grows.

**Sparse finish.** Once below η, fix requests in the first and last 4 ceil(N/C) positions singly. Down to density L⁻² apply §2 directly to S in the full lane with d=floor(log(P*/log(1/u))). Skip the first midpoint list, use apex X(b)−6+PΣhᵢ/2, and keep steps 2–4. The desired residue is again q−2 at the peaks, and the other residue is q−10. The only possible reach beyond a selected extreme comes from reflecting bₗ about b, or from the fixed offsets. This is at most 2 ceil(N/C)+1 lane units since all bₗ lie with b in the first pairing cell. Setup centers lie between these extremes up to those same offsets. Thus the margins suffice. Cost per fresh request is ≤ (2+o(1)) log(1/u)/L. Finish any remainder singly. The margin and residual cost is O(N/C+N/L²+1).

Both prices increase as u decreases, including across the switch at η for J large. Thus each batch can be charged to the integral over its actual density drop, including one crossing η. Ignoring the constant multiplier, the dense prices telescope in bits since

    ∫₀ᵖ log((F+u)/u) du = (F+p)log(F+p) − F log F − p log p.

Their sum over later types is H(p). Sparse parts add at most (6+o(1))∫₀^η log(1/u) du to the coefficient per pair. Solve each remaining column by the 1.8 upper bound of the original draft on its arithmetic progression. Integer reflection about that progression preserves its complement. The total cost of these 22 columns contributes O(1/Q) to the coefficient per site. Concavity of entropy averages the lane estimates up to the global H(p), including omitted pairs as singleton groups. Send J to infinity, then ξ,η to zero and Q to infinity. This gives the uniform additive error claimed.

**Effectivity.** For fixed constants even enumerating all radius tuples is polynomial. A single polynomial search can also avoid the unknown constants. Try even Q≤s with Q≥24, j≤m≤s and d≤s, all integer starts and widths of B and all D≤N with the specified radius windows inside the lane after translation. Reject windows without enough exterior margin for both signs. For fixed m,j maximize the expected number of successful b by fixing each independent radius in turn to a value with greatest conditional expectation. At each b use the coefficient of zʲ in the product of the m probabilities Pr(R)+z Pr(S), interpreting fixed choices as point masses. These rational computations have polynomial bit length. The stopping proof guarantees some fixed m works before this optimization. Try the binary extraction with every d and the sparse version whenever applicable. Skip failed trials, check actual phases, and take the cheapest cost per *new* request, always allowing singletons. For effectivity, run the search at each possible integer switch threshold for the size of S independently within each lane and type. In dense mode try all legal dense batches. In sparse mode first do the margin singletons and then use the sparse trials. One threshold matches floor(ηN) up to a tie, which can be assigned either way at equality. A cheaper earlier choice of batch only changes the sets to which the same uniform proof applies. The fixed-parameter choices eventually appear. This is a theoretical search, with no practical runtime bound beyond polynomial time.

## 5. What a random source costs

For any aligned pair histogram on m pairs the class size is m!/∏(mpᵢ)!, with log equal to mH(p)+O(log n) uniformly. This follows from successive binomial choices, each within a factor m+1 of its exponential entropy estimate by evaluating a binomial mass at its mode. Fix boundary bits independently of this count. At most $\sum_{i=0}^k (8n)^i$ words take at most k turns. The material site bent, moving side, sense and reset bit determine each turn from the earlier instructions. Thus a uniform draw from the class has probability at most 2^(−εn+o(n)) of undershooting the pair coefficient by fixed ε>0. This lower bound permits carrying tips. It is a statement about the fraction in a class, with no pointwise hardness conclusion.

For independent identically distributed pairs, conditional on the empirical counts the arrangement is uniform. The bound is summable over n. Almost surely only finitely many shortfalls occur for each rational ε>0. The strong law gives convergence of the frequencies. This proves the almost sure limit, including zero probabilities. The proof works for either initial offset and hence for a random offset. For a two-sided independent pair stream with a uniform random offset this is a stationary ergodic **bit** source. A shift-invariant event is invariant under two shifts, so has probability zero or one on each offset by ergodicity of the independent pairs. One shift exchanges the offsets, forcing those probabilities to agree.

For example choose fair X and independent Bernoulli(e) noise Z per pair. Output (X, X xor Z). The optimal coefficient converges almost surely to

    (1+H₂(e))/2.

For every fixed arithmetic progression the empirical bit frequencies converge almost surely to 1/2. Indeed stride ≥2 takes bits of disjoint pairs at a fixed alignment, and stride one follows by the strong law on pairs. A countable intersection covers all fixed progressions. The single-site position estimate gives 1. At e=0 the pair estimate gives 1/2. At e=1/2 they tie. This is one way a dependence between adjacent signs escapes a periodic-template calculation.

The construction also applies after splitting into q arithmetic progressions with log q=o(log n). Use disjoint pairs **along each progression** and scale the hinges back to that lattice. Weight the coefficients by the fractions of sites in each progression. All progression lengths tend uniformly to infinity with log length asymptotic to log n. The same matching typical lower bound holds for uniform words given these exact counts and the leftover single bits, since the class losses total O(q log n)=o(n). This handles distant correlated pairs when pairing can be aligned by such a split.

**General stationary ergodic binary input.** If h is its entropy rate, and Cₙ=T(X₁…Xₙ) log n/n, then almost surely

    h ≤ liminf Cₙ ≤ limsup Cₙ ≤ H(X₁,X₂)/2.

For the lower bound [Shannon–McMillan–Breiman, Theorem 7.1](https://www.dpmms.cam.ac.uk/~lg560/IT_notes.pdf#page=34) eventually gives probability at most 2^(−n(h−ε)) to the sampled prefix. Intersect this low-probability set with the class of words costing less than (h−2ε)n/log n. The counting bound makes the intersection probabilities summable. For the upper bound take the better of the two offsets. The weighted mean of their empirical pair laws is the overlapping pair law. Use concavity and [Birkhoff's theorem, Theorem 7.3](https://www.dpmms.cam.ac.uk/~lg560/IT_notes.pdf#page=34) on indicators of each ordered pair. The argument avoids assuming ergodicity under the two-step shift.

For a stationary symmetric Markov chain with switch probability e in (0,1), these bounds are H₂(e) and (1+H₂(e))/2. The pair theorem improves the marginal upper bound except at e=1/2, but leaves an interval whenever e differs from 1/2. A compiler for the switch indicators alone would still need to turn them into prefix parities on the original material. The argument here does not supply that operation.

## 6. Try to break the proof

From the repository root run `python3 -B crease/signals/entropy-test.py`. The fixed probes exercise both sides of the extreme choice, both alignments, sparse phases, both signs at each tail and binary depth zero through three. The existing [two-ray interpreter](referee.py) checked 768 forced phases with 20,160 requested signs and 298,752 total crossings. A smaller mixed phase also matched literal vertex simulation and a complete signed replay by [the original audit](all-audit.py). Its two translations use different fresh radii and one padded pair changes sign later. That test uses singletons for other sites. It tests the geometry, with no performance claim.

Removing the displacement 4 from the second alignment sends a false copy into the current pair columns. Appending one further unit descent to the two-turn ending hits an earlier tip. A contiguous three-sign result would need a different ending. The script also checks 1,024 exact small stopping laws with non-identical draws and the price identity for 6,560 count vectors. These are finite challenge tests. They do not exhaust all possible batch choices, implement the asymptotic search, machine-check the proof, or establish publication priority.
