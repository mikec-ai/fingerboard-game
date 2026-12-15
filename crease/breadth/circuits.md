# Local coding with ordinary gates

This is a written argument. The common input is a word of length N = 2ⁿ in lexicographic order. Its bits form the truth table of one Boolean output on n inputs. A gate is any two-input Boolean function. Constants, inputs and fanout are free. Count the gates of a nonuniform acyclic circuit, including address decoding. All logs are binary. Normalize a gate count S to nS/N.

## Local codes give a deterministic bound

Take a fixed finite collection of dictionaries, each with finitely many nonempty binary tiles of length at most K. Give each tile a positive integer code length ℓ satisfying Kraft's inequality within its dictionary. The same tile can have different prices in different dictionaries. Suppose some proposed output word is a concatenation of tiles in B intervals, using one dictionary per interval. End fragments of at most K arbitrary bits are allowed at either end of every interval. Write L for the sum of the chosen tile prices and b for the largest. Dictionary choices, alignment and cuts may depend on the word. For fixed dictionaries the ordinary circuit size satisfies

    S ≤ L / (m − b) + O_K(N/n² + B),       m = floor(n − 12 log n).

The implicit constant can depend on the fixed collection. Take n sufficiently large that m > b. This gives nS/N ≤ L/N + o(1) when B = o(N/n). In particular the estimate applies to a prefix and suffix with different codebooks, and to any chosen block alignment.

**Construction.** Let T be the first power of two at least n³. Split addresses into R = N/T high-bit rows of T low-bit positions each. Compute all row indicators and low-position equalities by conjunctions of literals for O(nR + T log T) gates overall. Split the B intervals at row boundaries. Handle the at most O(K(R+B)) end bits and bits in tiles cut by a row boundary individually using singleton low-position indicators. Within each remaining run pack consecutive tiles greedily, keeping each group's total price at most m. Every nonfinal group costs more than m−b, so there are at most L/(m−b) + O(R+B) groups.

For each dictionary choose any prefix code of the stated lengths. Distinct tile sequences costing at most m have distinct concatenated codes, with fewer than 2^(m+1) possibilities. For each group and each possible start within a row, build its low-address truth table with zeroes off its span. Every table takes at most T ORs of the precomputed low-position indicators. At most O(T² 2^m) gates suffice for all these tables, even if every candidate is built. This is O(N/n⁶). The dictionary serves only to count precomputed gates. No decoder is supplied for free.

Within each row OR its group wires and any needed singleton wires. AND that result with its row indicator. Finally OR the row outputs. The first ORs cost at most one gate per group or singleton, all remaining gates cost O(R). All trees can be balanced for total depth at most n + O(log n). The proof also permits noninteger packing charges λ ≥ ℓ bounded independently of n, replacing L and b by the total and maximum charges.

**Sliding form.** For a k-block dictionary, average the k possible aligned tilings of a given word. Each length-k window is counted once. Some tiling costs at most the sum of prices of all overlapping windows divided by k. This avoids assuming ergodicity along a stride k.

## Converse and entropy

For t gates, at most

    (n+t+2) [16(n+t+2)²]^t / t!

distinct outputs need be counted when t is minimal. Choose labeled gates with ordered predecessors and the designated output, even allowing bad graphs in this count. A minimum circuit cannot have two gates computing the same Boolean function. Redirect the later gate to the earlier one in a topological order. Consequently each chosen minimum witness has t! different labelings, since any automorphism fixing inputs preserves the function at every gate. For s = O(N/n), summing over t ≤ s gives at most 2^(ns+o(N)) outputs, uniformly. For t ≥ n use log(t!) ≥ t log t − O(t) and log t ≤ n eventually. For t < n the log count is O(n log n).

For a stationary ergodic binary source of entropy rate h, almost surely the normalized minimum converges to h along N = 2ⁿ. Apply the sliding bound to each fixed k with lengths min(k+1, 1 + ceil(−log P(w))) using k+1 for zero probabilities. These satisfy Kraft and have mean at most H(X₁,…,Xₖ)+2. The pointwise ergodic theorem and then k → ∞ give the upper bound. The Shannon–McMillan–Breiman theorem eventually bounds the probability of the realized word by 2^(−N(h−δ)). The probability of a word satisfying that bound and having normalized cost ≤ h−2δ is summable in n by the count. Borel–Cantelli and a countable choice of δ suffice. No positive entropy is needed for the upper bound.

## A constraint where the output operation matters

Consider a separate two-stage model. The first stage has t ordinary gates. Select b distinct available wires whose truth tables each have at most cn ones over the N addresses, with c > 0 fixed. Pay for a final binary OR tree on those wires, with b−1 additional gates if b ≥ 1. An empty tree gives zero. There is no restriction on internal first-stage gates. The cap applies to each complete selected function, after its row address is tested. This is an explicit restriction on the output interface.

If the output has relative weight q, then b ≥ qN/(cn). Moreover b ≤ t+n+2. To count stage-one descriptions with their output choices, replace the single output factor in the counting proof by 2^(n+t+2). This is subexponential in N when t = O(N/n). Duplicated first-stage functions can again be merged and any repeated leaves deleted. The OR order conveys no information. Thus the entropy price already applies to the core, before paying for the OR tree.

For a stationary ergodic source with mean p and entropy rate h the resulting almost-sure bounds on the normalized total price are

    max(h,p/c) + p/c  ≤  liminf  ≤  limsup  ≤  2 max(h,p/c).

The lower bound follows from the core count, b ≤ t+n+2 and q → p. For the upper bound, use packing charge λ(w) = max(ℓ(w), weight(w)/c) for the k-block lengths above. Each group has at most cm ≤ cn ones. For each group AND its wire with its row indicator and feed this individual result into the final OR tree. Handle singleton ones the same way. This costs at most two gates per group plus the same lower-order terms. For fixed k choose an alignment by averaging λ. Then send k to infinity. The bounded variables ℓ(X₁…Xₖ)/k and weight(X₁…Xₖ)/k converge almost surely to h and p respectively, giving the desired limit of mean charges by bounded convergence.

Whenever p/c ≥ h this proves the exact leading coefficient 2p/c. For example, at p = 1/2 and c = 1/2, even a periodic alternating source with random phase and an independent fair source both cost 2 in this model. Without the cap their coefficients are 0 and 1. The theorem requires charging the final tree and measuring support after addressing.

## Lossy fair bits near distortion one half

Take independent fair source bits, permitted Hamming fraction D = 1/2−ε for 0 < ε < 1/2, and set c = 1/ε. First take n → ∞ at fixed ε. For any joint binary law of X,Y with X fair, q = P(Y=1), write I for the mutual information in bits. Let V be the infimum of max(I, εq) subject to P(X ≠ Y) ≤ D. Put A = ε^(3/2)/sqrt(2 ln 2).

For the charged output tree, the limiting lower and upper prices almost surely lie between

    inf [max(I, εq) + εq]   and   2V,

with the same feasible laws. Both ends are (2 + o(1))A as ε decreases to zero. Ordinary circuits have no such tree requirement.

**Lower.** Almost surely, every sufficiently cheap core eventually has nt/N ≥ I(empirical X,Y) − δ, simultaneously over output subsets. For fixed outputs Y and empirical joint type, at most 2^(N H(X|Y)) inputs have that type by the two binomial counts. Multiply by 2^(nt+o(N)) for core size t and subsets, divide by 2^N, and sum over t = O(N/n) and polynomially many types. If nt/N < I−δ, the probability is exponentially small since H(X|Y)+I = H(X) ≤ 1. The core must also pay at least εq−o(1) by the leaf count. Apply Borel–Cantelli, use empirical fairness and compactness, and add the output cost.

**Upper.** Fix a feasible law with strict distortion slack and a small η > 0. For each large fixed k, cover every k-bit input whose type is sufficiently close to fair by a dictionary with at most 2^(k(I+η)) outputs. All outputs have relative weight ≤ q+η and Hamming distortion at most D minus a fixed positive margin on the covered inputs. Indeed, for each nearby input type round the chosen conditional probabilities in each input class to counts with that exact input type. Continuity gives mutual information ≤ I+η/2 and preserves strict distortion slack. A uniform random output of the resulting marginal type forms this joint type with any given input with probability at least 2^(−k(I+η/2))/(k+1)² by binomial counting. A polynomial times 2^(k(I+η/2)) trials covers all inputs by the union bound. Taking a union over k+1 input types absorbs only a polynomial. Add a zero output for the exceptional blocks and use a common fixed-length index. Independent k-blocks have an almost-sure limiting exceptional fraction tending to zero as k grows, so the slack absorbs even unit error there. Apply the packing theorem with these output tiles and the maximum of their index length and weight/c. Limits in n, k and η give 2 max(I, εq). Mixing any boundary law slightly with perfect reproduction justifies taking the infimum.

**Constants.** Put u = E[(2X−1)Y] ≥ ε and f(z) = 1 − H₂((1+z)/2). Then u ≤ min(q,1−q) and

    I = q f(u/q) + (1−q) f(u/(1−q)) ≥ ε² / [2 ln 2 · q(1−q)].

This follows by conditioning on Y and using f''(z) = 1/[(1−z²) ln 2]. Hence I · εq ≥ A², which gives V ≥ A and the tree lower bound at least 2A. Choose u=ε and q=sqrt(ε/(2 ln 2)), feasible for small ε. Taylor expansion gives I=(1+O(sqrt ε)) A and εq=A. Thus V/A → 1. Optimizing the two separate lower bounds first gives max(f(2ε), ε²) by convexity of f and feasibility at q=ε. Its ratio to V tends to zero. The tree pays a further factor of two in this regime.

## Prior art and limits

* [Rossman, Lecture 1, Theorems 13–14](https://www.math.toronto.edu/rossman/2429-L1.pdf) gives the classic reuse and counting arguments. The [Lecture 2 opening summary](https://www.math.toronto.edu/rossman/2429-L2.pdf) notes the sharpened upper constant. Both lecture files were read. [Lupanov's 1965 local coding paper](https://zbmath.org/3405843) and [Korshunov's survey](https://zbmath.org/6047155) are important precedents. For these two, bibliographic metadata and the survey review were available. The circuit construction above is a form of local coding.
* [Chashkin 2024](https://doi.org/10.20948/mvk-2024-152) treats arbitrary partial domains with prescribed weight. [Sholomov](https://zbmath.org/6004901) treats sequential partial functions with joint counts. Only abstracts or summaries were checked. [Semenov 1994, pp. 262–279](https://zbmath.org/850402) already studies asymptotically optimal Hamming approximation by circuits according to Gorlov's review. The full texts and precise comparisons with their results remain unresolved.
* The lossy upper argument is the classical type covering method. The extra OR-tree cost concerns a particular charged interface. We have not established prior-art priority, universal optimality in the intermediate regime, or any lower bound for an explicit hard function in ordinary circuits. No gate counts here are Lean-verified.

## Replay

Run `python3 -B crease/breadth/circuits.py` at the repository root. Using finite row width 8 and budget 5 independently of the asymptotic parameter choice, 17,544 exact gate replays passed. The test uses 258 length-16 words, every cut between two dictionaries, both alignments, and both circuit models. It verifies a leaf cap of two when enabled and rejects the corrupted row selection. A direct sum over the four joint masses at the proposed q gave charged upper bound divided by A of 2.244846, 2.054981, 2.013388 and 2.003325 for ε = 2⁻⁶, 2⁻¹⁰, 2⁻¹⁴ and 2⁻¹⁸. These are checks of witnesses and arithmetic. Optimality and limits rely on the written arguments.
