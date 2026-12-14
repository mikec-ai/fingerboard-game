# How much folding cost can short patterns hide?

**Research note · 14 December 2026.** Let a word of length n prescribe mountain and valley creases. We sought a deterministic polynomial-time algorithm printing a word that always requires Ω(n/log n) folds. **That problem remains open here.** We prove a separation, give a reduction for selecting a hard word, and show which restriction on resets allows a direct construction.

## An exact example

| Word | Minimum paid turns under the strict rule |
| --- | ---: |
| MMMMMVVVMMVVMVV | 5 |
| MMMVVMMMMVVVMVV | 9 |

These 15-letter words have the same counts of every overlapping single, pair and triple, and the same first and last two letters. They are indices 1 and 4 of an eight-member family. Two independent exact optimizers agree. After the fourth turn in the displayed optimal plans the first needs one more site corrected, the second eight. Generate the interactive comparison using the commands below.

## Main result

For every sufficiently large n there is a polynomial-time computable word W with a strict O(log⁴ n) program writing every site exactly once. It has two seemingly conflicting properties.

1. All its windows of length L = log n + O(log n / log log n) are distinct. Any straight-line grammar building it by binary concatenation needs Ω(n/log n) concatenations.
2. There is a polynomial-time index and inverse for a set of 2^(n−o(n)) words matching **every** linear substring count of W through length (1−o(1))log n. Fix 0 ≤ ρ < 1/2 and ε > 0. Except for an exponentially small fraction, every indexed word requires more than (1−H₂(ρ)−ε)n/log n turns even if up to floor(ρn) final signs may be wrong. H₂ is binary entropy, with H₂(0)=0. All logs are base two.

Thus these local counts alone cannot distinguish a polylogarithmic program from words requiring Ω(n/log n) turns. The two window lengths approach log n from opposite sides. They need not be equal. The lower bound allows arbitrary overwrites and arbitrarily many phases.

**Rules.** Begin flat and blank on an infinite line. A turn reflects a whole side with every layer about one integer hinge. At least one straight crossing must bend. Reversed material receives the opposite sign. Only sites 1 through n may bend. A complete reset is free, preserves ink and starts a new phase. Last sign wins. Strict programs forbid an earlier tip on a later hinge of the same phase. The lower bounds here even allow carrying such tips without a new write. The cost is the number of paid turns. The claims concern idealized mathematical motion.

## 1. An easy word that identifies positions

Use primes p=2,3,5,… in order. In row x, starting at zero, put the marker 0 followed by r+3 ones and 0, then one field for each p. A field consists of 01 followed by the k(p)=ceil(log p) binary digits of x mod p, most significant first. Here r is the largest k(p). Stop at the first prime Q for which KP≥n, with P the product of the primes and K=r+5+Σ(2+k(p)) the row width. Truncate to n bits. Interpret zero as M. Allow independently complementing each whole field and marker per row. We choose these flips by the program below.

Every length L=K+r+5 window contains a complete marker. Its central run of r+3 equal bits is unambiguous since even a run joining a field to its successor has length at most r+2. This gives the starting column. A full occurrence of every field fits, in the starting row or the next. The pilot bit lets us undo the complement. Subtract one modulo p for fields read in the next row. The Chinese remainder theorem recovers the starting row uniquely since it lies below P. This proves uniqueness even with a clipped end.

For integer X≥2 the product of primes through X is at least 2^X/((X+1) X^√X). Indeed the largest binomial coefficient of order X is at least 2^X/(X+1). The exponent of each prime p in it is at most floor(log X / log p) by factorial valuations. Only primes up to √X can contribute extra powers, each contributing at most X. Apply this to Q−1 and use minimality to obtain Q=O(log n), log P≤log n+O(log log n). There are O(log n/log log n) primes in use by splitting at √(log n) and considering log P for the larger ones. Thus K≤log n+O(log n/log log n). Conversely n≤KP≤K·2^K.

On 2^m−1 sites fold right to left at 2^(m−1),…,2,1 with all senses M. The midpoint sends both exterior rays to nonpositive coordinates. Each next fold sends the only positive tip to zero. Induction by reflected halves gives one write per site and the bit immediately above the lowest set bit of the one-based index as its sign. Negating the senses complements the result. Greedily tile any count by these lengths, at most twice per exponent, for O(log² n) turns. Translating and scaling to an arithmetic progression preserves legality. Integer reflections on its lattice cannot bring an off-lattice point to a hinge.

For each field p, row residue y mod p, and column of that field, the positions in complete rows form such a progression of stride Kp. Apply the same chunk lengths to all columns of that field and residue. Choose the senses for each column according to the bit encoding y. This gives precisely a common flip of the field on each selected row. Use period one for the marker and singletons for the clipped tail. There are at most KQ progressions and their writes are disjoint. This proves the cost bound. A binary grammar, in contrast, introduces at most L−1 new length-L strings across each concatenation boundary. Every such factor must cross some boundary. Hence it needs at least (n−L+1)/(L−1) concatenations.

## 2. Many different words with the same observations

The term for equal substring counts through length k is *k-abelian equivalence*. See [Karhumäki, Puzynina, Rao and Whiteland, section 4](https://arxiv.org/pdf/1605.03319#page=6) for the Euler path formulation. We use a subset with a particularly simple index.

For context length h, start at the first h letters of W. At each h-letter context list the next bits in order of occurrence, excluding occurrences without a next bit. Keep the final departure from each nonempty list fixed and permute its other bits. To decode, take the next listed bit at the current context, append it, and shift the context by one.

This walk uses every edge. Degree balance forces it to stop at the original terminal context. Remaining unused edges would then be balanced. At any vertex with unused departures the fixed last exit is unused. Following such exits must reach the terminal vertex, since in the original walk final departure times increase strictly until then. This would force an unused exit where the walk stopped. The proof also covers coincident endpoints and h=0. The word recovers its lists, so with d_v free exits including a_v zeros there are exactly

    A = ∏_v binom(d_v, a_v)

distinct words in this subset. All (h+1)-letter counts agree by construction. Contracting these counts one letter at a time and including the shared terminal suffix gives all shorter counts. Lexicographic binary ranking within each list and mixed-radix ranking across contexts give an index and inverse in polynomial time.

**Why nearly n bits survive.** Let H_j be the entropy of the cyclic j-window at a uniform starting index in W, with H_0=0. Its increments Δ_j are nonincreasing by stationarity and conditioning, and at most one. Conditioning on whether a window wraps, uniqueness gives H_L≥(n−L+1)log(n−L+1)/n=log n−o(1). Hence

    1−Δ_(h+1) ≤ (L−H_L)/(L−h).

This tends to zero for h≤α log n for fixed α<1. It also tends to zero with b=floor(log n), u=max(1,floor(√floor(log b))) and h=b−ceil(b/u). This latter choice satisfies h=(1−o(1))log n and 2^h log n=o(n).

For cyclic lists, the product of the binomial counts is at least 2^(n Δ_(h+1))/(n+1)^(2^h), since the binomial probability at its mean for a list's empirical bit frequency is at least 1/(list length + 1). Remove h wrapping edges and reserve at most 2^h exits. Each removal loses a factor at most n, from the ratio of successive binomial counts. Thus log A≥n Δ_(h+1)−2^h log(n+1)−(h+2^h)log n=n−o(n). This estimate concerns the original linear words.

## 3. Selecting a hard member

Set B=floor(log A) and use the first 2^B indices. A turn takes w=ceil(log n)+3 bits to describe. Name any material site bending at its axis, the moving side, world sense and whether to reset first. Simulating the previous turns gives the world hinge. A shorter complete solution can be padded to k turns by prepending isolated singletons, since every target site is later written. For radius R≤n/2 describe the error mask by its weight and rank, using

    e = ceil(log(R+1)) + ceil(log binom(n,R))

bits. This also covers an interpretation charging blanks as errors if we fill them with M. For partially specified ink, padding cannot introduce an error at any site that was correct. Taking the union over every program of cost at most k, the fraction of retained indices within R errors of at least one such program is at most 2^(kw+e−B). Here e≤n H₂(R/n)+O(log n). This proves the main result.

**Beyond existence.** Given n in unary and integer radius R (or a fixed rational ρ), for k=floor((B−1−e)/w)≥0 build a uniform polynomial-size Boolean circuit taking B−1 input bits and outputting B bits. Ignore spare bits. Evaluate the encoded material moves on n sites and two neighboring vertices, fill blanks, apply the mask and compute the index. Return zero on malformed input or if outside the retained subset. Allowing extra illegal histories only enlarges the range. The integer coordinates have polynomial bit length even under repeated reflections. All binomial and rank operations are polynomial in n. This is the function in hard.py, evaluated on individual inputs. Every index missing from its range has the desired lower bound.

[Li, Theorems 1.1 and 1.5](https://arxiv.org/pdf/2310.17762#page=2) give a single-valued symmetric second-level selector (FS₂P) and separately a pseudodeterministic zero-error randomized polynomial-time selector with an NP oracle for this one-bit stretch. Composing with unranking gives the same guarantees for a hard word. This is an application of Li's theorem. The implementation evaluates the circuit function and does not implement either selector. No ordinary deterministic polynomial-time missing-index algorithm follows. Enumerating all programs would defeat our explicitness criterion.

## 4. What a deterministic generator achieves directly

A second target in hard-cross.py is a tailored de Bruijn cycle. Take j=max(1,ceil(log₄ n)) and ℓ=2j. Traverse all nonzero j-bit edges of the binary de Bruijn graph in Euler order from the zero vertex. Interleave zero after each recorded first bit. Cyclic ℓ-windows traverse precisely those ℓ-bit words with ones on just one parity. Insert the all-zero loop immediately before the last edge, which goes from the all-zero vertex back to the initial vertex 0^(ℓ−2)1. At this initial vertex splice the tour of edges with a one on each parity. Both subgraphs are balanced by cyclic rotation, and shifting in successive ones connects every active vertex to the all-ones state. Take the first n output bits. All ordinary ℓ-windows are distinct.

For one k-turn phase, count length-ℓ windows of its ternary ink (including blanks) up to reversal with sign exchange. Delete the first turn. On the stationary open side its suffix from flat gives the same ink, and the moving side is the reflected complement. At most ℓ windows contain the first hinge. Induction gives at most 1+2kℓ ordinary windows. Overlays of different phases multiply these bounds. If at most p≥1 phases exceed t turns, all shorter phases together hit at most C(2^t−1)/t sites for total cost C, since turn i can hit at most 2^(i−1) sites. Dropping them changes at most ℓ times as many windows. By the arithmetic-geometric mean inequality,

    n−ℓ+1 ≤ (1+2ℓC/p)^p + ℓC(2^t−1)/t.

In particular the target requires Ω(n/log n) for p=1 and fixed t. Short phases may occur anywhere and overwrite earlier ink. Increasing p weakens the bound. Even the easy CRT word above shows why adding single-phase window counts would fail.

With unrestricted phases the initial 2^j−1 even positions all request M for j≥3. Look backwards through phases. If later turns cover Y of these sites, a preceding k-turn phase adds d≤Y+k sites. Indeed at each hinge crossings alternate sign in material order and have the same parity. Those in this interval form a consecutive segment. All newly covered sites must get M, and any V needs later repair. Also d≤2^(k−1) by summing the maximum correct crossings per turn. Shift all coverage counts by C. For d>0 the increase in the sum of weights (1+floor(log i))/2^floor(log i) through the shifted count is at most the sum from d through 2d−1, since Y+C≥d. For d=2^s+r this sum is s+1+r/2^s≤k. Telescoping gives C≥j(j+1)/2−O(log² j) when C<j², proving Ω(log² n) in either case. The full unrestricted n/log n target remains open.

## 5. Evidence and scope

[Cardinal et al., Algorithmic Folding Complexity](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=4) explicitly discuss deterministic hard strings and compression. Their Theorem 3 already supplies a counting argument, and their Theorem 4 permits layer selection and partial rewinds. [Ito et al.](https://www.kurims.kyoto-u.ac.jp/~kyodo/kokyuroku/contents/pdf/1649-10.pdf#page=2) give earlier model definitions and a general linear upper bound. Our contribution here is the separation inside one prescribed set of local counts, the robust indexing reduction and the restricted construction. This draft claims no publication priority, physical validation, or matching general upper bound in the strict model.

For comparison, the counting step in Cardinal et al., Theorem 3, bounds outputs in their some-layers reverse-unfold convention by (8n)^k. Taking that published bound as given, the same exceptional-fraction argument applies to this family there as well. Their Theorem 4 would supply the matching order for exact words there. The material decoder above handles only our whole-side complete-reset model.

At n=1,048,576, h=10 the easy word took 9,155 turns in two strict replays and has 1,048,530 distinct 47-windows. Its class has B=833,516 usable bits. With w=23, at most 2^−19 of the retained indices can cost ≤36,239. With R=65,536 and e=353,682, at most 2^−8 can be achieved with ≤20,862 turns within that radius. The two exceptional fractions sum to less than one, so **one member simultaneously needs at least 36,240 exact turns and 20,863 approximate turns**. No individual index is certified by this argument.

The saved index is one draw using Python secrets.randbits. All eleven inventories were compared directly. The two words differ at 524,268 sites. For an ideally uniform draw, the probability of failing either weaker bound of 36,234 exact turns or 20,857 approximate turns is at most 2^−157+2^−146 < 2^−145. This probability concerns the sampling rule. Replaying a saved index does not prove its cost. Rank zero and deterministic probe ranks receive no such guarantee.

### Reproduce from the root

Use Node 24.2+ and Python 3.10+ with standard libraries.

```sh
sh crease/signals/check-hard.sh Five-or-Nine.html
python3 -B crease/signals/hard-sample.py --out example
python3 -B crease/signals/hard.py 1048576 10
```

The first command runs the constructive, exact, and negative tests. The second exports easy.txt and sample.txt from the saved index. To take a fresh draw use --draw with a new file. The small oracle minimizes over every compatible final phase and the smaller set of sites required before it. It checked 131,068 optima for lengths 1–15 under two tip rules, with independent exact comparisons through nine. The two selected 15-site words were additionally checked by a separate backward optimizer. No large optimum is inferred from a replay.

[Superbee integration and detailed challenges](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/hard.md)
