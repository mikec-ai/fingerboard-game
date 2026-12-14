---
type: Project Plan
title: Study 015 · Refining a stationary grid once per chunk
generated:
  by: openai/codex
  at: '2026-12-14T05:43:55.702Z'
superbee_updated_by: openai/codex
---
# Study 015 · Refining a stationary grid once per chunk

[Study](../study-015.md) · [Strict packets](packet.md) · [Grid and separated aliases](../014/grid.md) · [Slot traversal](../014/slots.md) · [Source](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/transfer/packet-chunks.mjs)

**Claim.** On an infinite integer strip, complete resets, entire world sides, no exterior marks and no hinge at a preexisting tip, a uniform or alternating word of length n has a program of cost

    O(m² log* m), where m = max(2,⌈log₂ n⌉).

Here log* counts iterated base-two logarithms until the argument is at most two, with an additive constant for small inputs. This improves the no-contact order from O(m² log m). The factor beyond quadratic remains unbounded. This proof is a written mathematical argument, not a claim of priority, optimality or complete formal verification. The constants are large. [Packet](packet.md) is the shorter generator on the tested large inputs.

## Why hold the grid still?

Study 014 used one background grid to make many powers of two distinguishable. Its transfer of that entire grid used consecutive equal gaps, which puts an old tip on the next hinge. Here the period shrinks several times while the grid remains fixed. A separate, smaller folding problem refines the grid once at the end of the group. The smaller problem needs the old grid and two signed representatives of the new spacing. The same construction solves it recursively.

## Operations and bookkeeping

Build the program backwards. A residue known modulo P means that the planned suffix writes the correct last sign throughout that class in 1,…,n. Require every mark touched by the suffix to end correct, including marks in forgotten classes. The objective for now is M everywhere.

As in [the geometric construction](../014/grid.md), given an axis c and source x, both known modulo P, gain 2c−x. Choose d = (c−x) mod P. A zero distance needs no work. Otherwise fold about centers c+kP, packing the two index parities separately with radius P. The terminal address d writes M at c+kP+d and V at c+kP−d. All the V sites are known. All earlier preparation bends are congruent to c. This is why the prior knowledge of the axis is essential. An arithmetic gain here always denotes an entire physical preparation and terminal program, even in the inner calculation below.

A list of distances 0<d₁<…<dₜ<P may share that preparation if the gaps from zero are strictly increasing and all c−dᵢ are known. [The proof for Packet](packet.md) gives the exact motion. Each block uses a power of two centers, so the setup offsets halve and meet no old tip. All earlier address tips remain short of the next address by the strict gap inequality.

For clarity, this implementation uses the original full-cell clipping. Normalize c to [0,P), take centers 1≤k≤H=floor((n+1−P−c)/P) and cover either parity of k by at most two overlapping dyadic blocks of the largest length fitting that parity. All bends lie strictly inside the material window. The only possible missing targets in 1,…,n have k in {−1,0,H+1}. Indeed k≤−2 gives c+kP+d<0, and k≥H+2 gives c+kP+d>n. Save any missing sites for individual repairs at the very end. No setup needs more than m+1 turns. Counting all repetitions and clipped sites gives O(m+t) paid turns per list. If P>n, at most one representative of a target occurs and the entire gain can instead be implemented by one individual repair.

## Schedule and invariant

For a call of size m let b = max(2,⌊(log₂ m)/12⌋), C=⌈m/b⌉ and M=bC. Within that call use local integer coordinates. On a recursive call every coordinate and period is multiplied by a fixed positive integer unit before physical sweeps are issued. The top-level unit is 1. Use [the slot traversal](../014/slots.md) with C leaves, depth 12 and branching p=⌈C^(1/12)⌉. At each node split its consecutive exponent indices into at most p subranges, create all their starting checkpoints from left to right and recursively consume them right to left. At depth j each subrange has size at most ⌈C/p^j⌉. The number of live slots is at most K=1+12(p−1). At one depth the distances traversed in creating the child starts sum to at most C. The slot indices increase along the live stack and slot 1 holds exponent 0 initially.

Choose L the least power of three ≥2K+1 and R the least power of three ≥2^26 K^5·2^b. Put J=4LR and a=log₃(LR). A slot i storing exponent e represents both signs of

    Xᵢ(e) = Tᵢ + 2^e,      Tᵢ = iR·2^(M+1).

At chunk entry, S is a power of two, P=J·2^b·S. The suffix knows every multiple of S and both slot representatives modulo P. At the root S=2^M≥n, so the grid and ±X₁(0) cost at most three individual repairs. A recursive call starts with its grid and signed seed already covered, even if the physical unit happens to be 1. The chunks consume the indices C−1,…,0 in order. At index j, S=2^((j+1)b), the top slot has exponent jb, and every retained exponent is smaller. Thus the largest perturbation of any live slot is u=S/2^b.

To create a higher slot from a lower one, traverse exponent units one at a time. For a current positive x and desired next y, the expression 2x−y is a grid multiple because the two powers cancel and both tags are multiples of S. Gain y by reflecting this source in x. At the last step gain −y by reflecting y in zero. Powers in successive slots can use different tags. The total number of doublings is at most 12bC and there are fewer than C separate slot creations.

## A chunk

Perform b halvings of P with **unchanged S**. Before each, P is a multiple of 4S. The axis c=P/4 is already on the grid. For every live signed representative x, require a stop d=(c−x) mod P. The gained value 2c−x=P/2−x supplies the missing lift of −x. Since both signs are stored, this supplies all aliases modulo P/2. We keep the grid because P/2 is still divisible by S. Extra stops at positive multiples of S have grid sources and are harmless. The interpolation below turns these stops into one no-contact sweep per halving.

Now P=JS. Retain the signed lower slots at precisely this period for the next chunk. The top alias is T+u, with T divisible by 2S. Reflect −T−u in the known grid axis −T/2 to obtain u. Reflect u in zero to obtain −u. These two classes suffice for the next operation.

## Inner refinement on the same paper

Here P=4·3^a·2^b·u. The goal is to know every multiple of u. This inner computation uses its own period variable Q initialized to P. Each smaller period requires every lift of each retained residue at the previous period. A coarse residue is never promoted without those lifts. The outer period P stays fixed during this calculation, and the external slot residues remain known modulo P thanks to the suffix invariant.

Use repeated gains G(Q,c,x)=2c−x modulo Q. Each G is realized with the same protected opposite arm and dyadic preparation as above. No assumption that an arbitrary folded subprogram can be copied without sign reversal is needed.

1. **Remove the odd factors without generating another power list.** While Q>4S, put c=Q/3. Both c and −c are multiples of S, hence known. The classes 0,c,−c supply all three lifts of zero. Issue the four gains G(Q,±c,±u), choosing signs independently. Since 2c≡−c and −2c≡c modulo Q, the gains give u±c and −u±c. Together with ±u these supply every lift of the two desired classes. Set Q←Q/3, preserving ±u modulo the smaller Q. The grid remains known. Repeat a times.
2. At Q=4S the axis S belongs to the grid. Issue G(Q,S,u) and G(Q,S,−u), supplying 2S∓u. Now ±u are known modulo 2S.
3. **Recurse at positive integer unit u.** If b>2 invoke the same algorithm with size b. Its rounded exponent M′ is at least b. In the present coordinates its initial grid S′ = 2^M′·u is a multiple of S = 2^b·u. Its initial period P′ is a multiple of 2S. Its first tag T′₁ = R′·2^(M′+1)·u is also a multiple of 2S. Thus ±(T′₁+u) modulo P′ are covered by the two known classes ±u modulo 2S. No new initial repair is paid. The induction yields every multiple of u, precisely the refined grid required. All physical turns still act on the same entire strip and the same clipped interval. Neither a truncated paper end nor a virtual reset state enters the recursion.
4. For b=2 the remaining period is 2S=8u. The old grid supplies 0 and 4u, and the preceding step gives ±u. Gain ±2u from ±u and 0 at period 8u. Then reflect u and −u in 2u to obtain 3u and 5u. These four gains complete all eight classes, hence the whole u-grid. Two further gains for 4u and the class 2u modulo 4u would repeat existing coverage and were removed after review.

Finally set S←u. The unchanged outer period is now J·2^b·S. Pop the consumed top slot, leaving the chunk invariant for the next index. After the last chunk S=1 in local coordinates, which covers the entire desired lattice. Integer reflections preserve parity, so reversing the sense on the even world hinges gives the alternating word. Reversing every sense gives the other leading sign.

## Strict interpolation

Measure distances in grid units S. Write B=J·2^b and G=⌈√B⌉. At every halving, the ideal signed tags ±Tᵢ/S, the axis c/S and period P/S are multiples of R. The axis and period vanish modulo LR. The signed tags have distinct nonzero ranks modulo L after dividing by R, since 2^(M+1)/S is invertible modulo the odd L and L>2K. Thus the ideal required stops have separation at least R including the first gap from zero. The perturbations are at most 1/4 in grid units. Actual gaps are ≥R−1.

Since L≤9K, G≤7√(KR·2^b). The chosen R implies R−1≥1000K²G and G≥4. Suppose the gap on arriving at the previous required stop is g, initially zero. For each of at most 2K stops we increase it by less than 5G. Thus we may assume g≤10KG. Proceed to the first integer strictly more than g beyond the last stop. Call the new gap h, with g<h≤g+1. Let D be the floor of the remaining distance to the next required stop. Then D≥900K²G. Let s=⌊h⌋+1 and take the largest q for which

    qs + q(q−1)/2 ≤ D.

The bounds s≤10KG+2 and D≤B imply 8K≤q≤2G. For the lower bound substitute 8K, whose cost is at most 8K(10KG+2+4K)<900K²G. Begin with the consecutive gaps s,…,s+q−1. Distribute the unused integer E=D−qs−q(q−1)/2 evenly, adding one extra unit to each of the last E mod q gaps. Put the remaining fraction of the required distance into the last gap. All intermediate stops are integers and all gaps strictly increase. Maximality gives E<s+q. The last gap is less than s+q+2+s/q≤g+5G. This proves the induction. Every interpolated sweep has O(B) stops.

The implementation tries smaller powers of three for R, discarding an entire candidate when a path fails. Each recursive size caps R at its own proof width so an oversized ancestor never inflates its odd factor. At any width the routine checks strictness. When every call uses its proof width it cannot fail. If the physical period exceeds n there is no need to build an interpolating path because each intended target can be repaired individually.

## Total cost

Write t for the local problem size and m for the root size. Locally K=O(t^(1/12)), 2^b=O(t^(1/12)), L=O(K) and R=O(K^5·2^b). Therefore B=O(K^6·2^(2b))=O(t^(2/3)) and a=O(log t)=O(b). The outer slot schedule has O(t) doublings, O(t) other gains and O(t) halving sweeps. Removing the odd factors uses 4a gains per chunk, hence O(t) total. Each gain or sweep costs O(m+B)=O(m) physical turns including any individual repairs. These statements hold at all local sizes, with constants independent of recursion depth.

Count sweeps and gains first. For b>2 the recurrence is

    F(t) ≤ A·t + ceil(t/b) F(b)

for a constant A. The b=2 case is linear. At sizes t₀=m, t₁=b(t₀), …, the total size of all calls at a given depth is bounded by m times a product of factors ceil(tᵢ/tᵢ₊₁)·tᵢ₊₁/tᵢ ≤ 1+tᵢ₊₁/tᵢ. Rounding does not create a growing hidden multiplicative factor. For every recursive transition tᵢ₊₁≤√tᵢ and tᵢ₊₁≤tᵢ/2. Hence the sum of tᵢ₊₁/tᵢ is bounded by the sum of 1/√tᵢ, a bounded geometric series when read backwards. The product is bounded by the exponential of that sum. Each depth therefore costs O(m) gains and sweeps across all calls. There are O(1+log* m) depths. Multiplying by the O(m) physical cost gives O(m²(1+log* m)).

The first design ran a binary checkpoint tree for each residual b-bit problem. This yielded O(m² log log m). The improvement comes from recognizing the two initial conditions already supplied to the smaller instance. The former ternary cache is also unnecessary, since the old S-grid already supplies all its axes.

For m≤50 the default uses b=2 and reaches the base directly. At n=2^50−1 the default path emits 108,232 paid turns, compared with 11,287 for Packet. The earlier implementation with redundant ternary power creation used 230,601. These numbers reflect a reduction in finite overhead. They do not demonstrate the iterated logarithm asymptotic.

## Reproduce

Run `node --test crease/transfer/packet-chunks.test.mjs`. The suite exercises an actual proof-width interpolation through 34,090 strictly increasing stops, an impossible tight-spacing case, and the no-contact material stack on both uniform and alternating signs. It checks selected lengths through 262,143 sites by inverse panel replay, including the forced conservative R at 131,071. An independent progression check of the alternating result runs through 32,767 sites. At 2^50−1 the 199,844 emitted progressions are checked for no-tip transcript shape and absence of exterior writes. That last shape test alone does not prove full sign coverage. The mathematical proof is independent of those runs.


To exercise the recursive claim on a tractable strip, the tests supply explicit decreasing chunk widths. With n=262,143 and `chunks(n,{chunkBits:[8,4,2]})`, the independent inverse panel replay produced the correct uniform word in 6,304 turns and 1,211,312 fresh crossings. The [9,5,3,2] schedule also passes and exercises rounding at multiple sizes. These overrides test the mechanism. The asymptotic estimate above uses the prescribed widths.

## Integrated full-sign check

Run node crease/transfer/chunks-audit.mjs. The integrated version additionally partitions by 27 material residues, projects each write without reordering, checks all final values, and verifies the projected counts sum to the original load. At 2^50−1 all 199,844 progressions and 4,833,718,548,589,236 writes passed. This is for the actual default b=2 program. The reverse unfolding results use different moves.
