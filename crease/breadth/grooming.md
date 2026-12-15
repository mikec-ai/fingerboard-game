---
type: Research Note
title: What finite-state tests can miss
generated:
  by: openai/codex
  at: '2026-12-15T01:46:36.186Z'
superbee_updated_by: openai/codex
---
# What finite-state tests can miss

**15 December 2026 · Internal review.** [Breadth investigation](../breadth.md) · [Recipe](../project.md) · [Earlier address test](../source-layout.md) · [Source theorem](../study-020.md)

A writer can retain the cost of every fixed finite-state Markov test eventually almost surely, keep its sharp worst-case price and counting bound, and still fail the entropy law on an ergodic source of positive entropy. The following is a written counterexample for abstract costs. It makes no claim of priority. It is a way to challenge a proposed principle before applying it to a real device.

## A counterexample with a continuous penalty

Let Wₙ(x) be any cost for producing an n-bit word x. Suppose its worst cost is at most (1+o(1))n/log₂ n. For n≥2 set α=√2−1, z=exp(2πiα) and

    Rₙ(x) = |Σ_{j=0}^{n−1} (2xⱼ−1) zʲ|
    c = 4/π − 1 > 0
    Pₙ(x) = max(0, 2 Rₙ(x) − c n)
    Vₙ(x) = max(Wₙ(x), ⌈Pₙ(x)/log₂ n⌉).

One interpretation requires enough elapsed steps to include this final check, with idle steps allowed for padding. This is an artificial rule on completed words. It does not express a mechanism of the original writer. It can equally be read as a construction of a second cost functional.

Every upper bound on the number of cheap outputs persists because prices only rise. The added score P is subadditive under concatenation by the triangle inequality and |z|=1. One changed bit alters P by at most four, and adding or removing a last letter alters it by at most 2+c. This regularity applies to P. No regularity of W is presumed.

For any word Rₙ is at most the maximum over phases θ of Σⱼ |cos(θ+2παj)|. Its ratio to n converges in this upper bound to 2/π. For fixed phase this is equidistribution of irrational rotations. A finite phase net and the Lipschitz bound for cosine make it uniform. Therefore Pₙ≤(1+o(1))n uniformly. The leading worst price cannot increase above one.

## Why every finite-state Markov test passes

Let Sⱼ be a time-homogeneous Markov chain on any fixed finite set with transition matrix A and output f(Sⱼ)∈{−1,1}. Enlarge the state to include a finite random emission if necessary. This includes finite-order binary Markov chains and arbitrary initial states.

There is a bounded solution of (I−zA)g=f. Otherwise Av=z⁻¹v for a nonzero v. At a state maximizing |v|, equality in the triangle inequality forces all positive-probability successors to have value z⁻¹ times the state's value. They are maximizers too. Following edges yields a directed cycle, impossible because no positive power of z equals one.

    Σ_{j<n} zʲ f(Sⱼ)
      = g(S₀) − zⁿ g(Sₙ)
        + Σ_{j<n} zʲ⁺¹ (g(Sⱼ₊₁) − (Ag)(Sⱼ)).

The final sum consists of bounded martingale differences and has second moment O(n) by orthogonality. Chebyshev and Borel–Cantelli on n=m² show Rₙ/n→0 almost surely along squares. The unscaled sum gains at most 2m+1 in magnitude between successive squares, so convergence holds at all lengths. Eventually Pₙ vanishes and the new cost exactly equals the old one. The almost-sure qualification is per law. This does not assert that their finite-n distributions are equal.

Even a prescribed countable collection of extra test laws can be accommodated by choosing another irrational α. For each deterministic word, integrating Rₙ² over uniform α gives n by orthogonality. Again use squares, then Fubini for each test law, then a countable intersection. Almost every α works for all those laws, and every irrational α works for the finite-state tests above. This extra choice need not be computable.

## A source that fails

Take a uniform phase U on the unit circle measured in turns, set Bⱼ=1 when U+jα modulo one is in [0,1/2), and otherwise set it to zero. Flip Bⱼ with independent probability p≤1/2 to get Xⱼ. The stationary process is ergodic. An irrational rotation is ergodic and the independent Bernoulli shift is mixing, so their product and the output factor are ergodic.

At most 2n clean words occur because the cuts partition the circle into at most 2n intervals. Conditioning on the clean word gives nH₂(p) bits of entropy. Forgetting it adds at most log₂(2n) bits. Thus X has entropy rate H₂(p).

The signed square wave has first Fourier coefficient of magnitude 2/π by direct integration. Irrational equidistribution therefore gives Rₙ(B)/n→2/π. Independent flips multiply that limit by 1−2p, since the centered complex sum has conditional variance O(n) and the same squares argument applies. Consequently

    liminf Vₙ(X) log₂ n / n ≥ max(0, 1 − 8p/π)    almost surely.

For p=0 this lower bound is one at entropy zero. For p=0.01 it is about 0.9745 at entropy about 0.0808. Take W to be the carried-tip turn cost in [Study 020](../study-020.md). That result supplies the actual entropy limit of W. The modified V then has limit exactly the larger of H₂(p) and the displayed bound. Counting, a sharp worst case and even eventual agreement on all fixed finite-state tests leave this gap.

## Check on the claimed return from signals to folding

I reviewed the separate one-page deduction *What does the average cost to fold?* against [the digit construction](https://github.com/mikec-ai/fingerboard-game/blob/084b26328f52ff8ccfa9f5fc6fc80dbb65e41a56/crease/unified/History.tex#L83-L113), [Sidon transfer](https://github.com/mikec-ai/fingerboard-game/blob/084b26328f52ff8ccfa9f5fc6fc80dbb65e41a56/crease/unified/SidonTransfer.lean#L46), [the count](https://github.com/mikec-ai/fingerboard-game/blob/084b26328f52ff8ccfa9f5fc6fc80dbb65e41a56/crease/credits/PriceReset.lean#L79-L103) and [the strict upper theorem](https://github.com/mikec-ai/fingerboard-game/blob/084b26328f52ff8ccfa9f5fc6fc80dbb65e41a56/crease/credits/Sharp.lean#L50). I found no gap in this written deduction. It uses the particular digit construction with independent uniform paths. The existential Sidon conclusion alone would not justify the finite-precision bound.

At depth k with Qₖ≤2ⁿ<Qₖ₊₁, each scaled comparison of two pairs in the same average bin has error at most two from the bin and two from the tails. Equal earlier unordered symbols force equal sums of their shifts. The integer alphabet and padding five force matching symbol sums, then the digit Sidon property identifies each unordered pair. There are at most 2ᵏ possible ordered path pairs. Their mass is at most 2ᵏ/Pₖ²=2^(−n+o(n)). Each input interval meets at most 2+2ⁿ/Qₖ=2^o(n) bins. These facts give the stated list size. The cheap words at relative cost 1−ε are at most 2^((1−ε)n+o(n)), so the total probability is summable and the strict upper theorem completes the argument.

**Removal test.** Set every shift in equation (2) to zero. The path argument, finite list and sharp folding conclusion survive. They do not need the analytic Fourier estimate. The count actually works for every input law whose largest prefix mass is 2^(−n+o(n)). No efficient decoder or deterministic hard pattern follows.

## Which comparisons count

* [Study 020](../study-020.md) and [Claude's separate build](../claude/lean-020-audit.md) establish an entropy law for carried tips. The strict rule inherits the lower side. [Study 019](../study-019.md) still provides its worst-case upper side.
* [General synthesis](../signals/synthesis.md) includes a law with fixed free decoding. Storing four bits for a seven-site Hamming codeword leaves the [direct writing charge](../signals/synthesis/code.md) to establish. Even an arbitrary-prefix writer with a constant suffix and sharp worst-case cost must pay for at least n−1 sites of a length-n alternating word. A random phase of that word has entropy rate zero.
* [The transfer survey](../claude/transfer-search.md) found mismatches in overwrite, pairing or growth. It explicitly labels most citations as leads. [The classifier control](../signals/synthesis/review.md) reports a known general ReLU bound and a narrower scalar-chain result. The [shape transfer](../signals/midpoint.md) has distinct finite and geometric proof scopes. These are different sorts of evidence.
* To support breadth, name the part of the proof shared by the native constructions after removing the ordinary counting lower bound, a free decoder and standard source coding. For each proposed new consequence state what the closest prior theorem supplies and what remains. If the only common statement follows from assuming the desired device-specific price, record a useful comparison rather than an independent discovery.

## Two checks on distortion

The penalty survives errors. Within Dn changed bits, Pₙ(y)≥Pₙ(x)−4Dn. At p=0.01 and D=0.05 this gives a normalized lower bound about 0.7745 on every allowed output, even though the source has marginal density 1/2. It challenges transfer from finite-state tests to other sources. It does not refute a native construction.

An independent test for joint lower bounds uses a different source. For binary input probability 1/2, distortion 1/4 and a unit cap, suppose normalized price must cover both I(X,Y) and q=Pr(Y=1). Minimizing each separately would give max(1−H₂(1/4),1/4)=1/4. The information minimum follows from H(X|Y)≤H₂(1/4) with equality for an independent symmetric error. Any feasible q is at least 1/4. At q=1/4 there are no false positives and I(X,Y)=1−(3/4)H₂(1/3)=3/2−(3/4)log₂3>1/4. The last inequality is 27<32. Compactness and continuity force a strict gap for the joint minimization. This proves a distinction between two optimizations. Each model still owes the two lower bounds and a matching construction.

## Integration review of the two layouts

This is a written check of the lead's proposed layout argument, separate from the previous finite-state challenge. The targets here form families of length-dependent distributions. Stationarity of a common infinite process is not assumed. Let N=m² for dyadic m, d a fixed power of two at least two, r a power of two comparable to √log₂ m, and g=⌊√r⌋. There are N/(dr) independent fair data chunks of r bits. In both layouts place g ones before the first chunk. In the fine layout follow each chunk by (d−1)r ones, subtracting g in the last gap. In the packed layout separate successive chunks by g ones and put the entire residue of ones at the end.

1. **Windows.** For large m each margin and gap has at least g ones. A consecutive window of length at most g+1 intersects at most one chunk. Every window meeting a particular chunk has a counterpart at exactly the same offset from that chunk. The unmatched windows are all ones and there are equally many of them. This counts overlapping linear windows with multiplicities for each paired sample.
2. **Fine upper.** Use c=d−1/2 and L=log₂ m for a relay, log₂ N for assembly. Take ⌊(1−η)L/r⌋ whole periods at a time. The fair bits give fewer than 2^((1−η)L+1) possible groups. Their expected number of ones is at most (1−η)cL. For fixed η>0, the chance of exceeding ⌊cL⌋ is exponentially small in L by Hoeffding. Even multiplying by L for literal repairs gives a summable bound along the dyadic sequence. The expected price estimate alone would not justify an almost-sure conclusion. Markov's inequality and Borel–Cantelli do. Rows cut only O(m) periods or groups and their repairs take O(mL) operations. Charge all dictionary joins or record lists at each possible start column. These overheads are negligible for fixed η, then take η↓0. The prefix count over 2^(N/d) equally likely samples supplies lower coefficient 1/d.
3. **Packed lower.** The packed suffix has length (1−1/d)N+o(N). For [relays](distributed.md), delete clients in rows fully contained in that suffix. Their subscriptions alone cost at least the lost ones divided by ⌊cL⌋. The remaining pins specify the entire data portion. For unrestricted-depth assembly, unfold the parse at the maximal parts within cap. All joins above this frontier are overweight and occur only once. Keep the frontier part crossing the cut, if present. It hides at most ⌊cL⌋ suffix ones. Deleting t whole pure-suffix frontier parts removes t distinct higher joins after contracting unary vertices. The prefix has known length and can be read from the retained output even when it extends into the suffix. This avoids cutting a shared subtree. In each model the count applied to the remaining resources gives lower coefficient 1/d in addition to (1−1/d)/c. To attain it, group the data portion as before with gaps of g, then supply the constant suffix in cap-sized pieces. This layout estimate imposes no depth restriction on the assembly program.
4. **Reversible readout.** In the [three-stage model](reversible.md), map a position to its data rank or constant-slot rank. The rank is obtained from its quotient and remainder by the period, with exceptions for margins and the tail. This bijection rearranges the two layouts with polynomially many gates in log N. Keep the old address, compute a new clean address into scratch, apply the readout construction to the new address and undo all preparation. The bijection preserves the number of addresses affected by each readout omission. Weight alone gives the matching lower bound 1/d almost surely. These claims do not concern faults throughout an arbitrary circuit.

## Integration review of small excess accuracy

For fair input, Hamming allowance 1/2−ε and c=1/ε, fix 0<ε<1/2 and let the output density be q. Feasibility requires ε≤q≤1−ε. Independence would give error 1/2. Moving toward independence at fixed marginals reduces mutual information by convexity, so the minimum uses the full allowance. Write g(t)=1−H₂((1+t)/2). The minimum information at q is

    I(q)=q g(ε/q)+(1−q)g(ε/(1−q)).

Since g(0)=g′(0)=0 and g″(t)=1/((1−t²)ln 2), I(q)≥ε²/(2q ln 2). Thus max(I(q),εq)≥ε^(3/2)/√(2 ln 2). At q=√(ε/(2 ln 2)), the expansion g(t)=t²/(2 ln 2)+O(t⁴) gives a matching upper estimate with relative error O(√ε). This is the value to leading order after taking the target-length limit first. The separately optimized maximum is asymptotic to 2ε²/ln 2. The extra final OR-tree charge in the separate circuit model changes the leading constant there. The optimization alone proves no model's achievability and establishes no priority.
