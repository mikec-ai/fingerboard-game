# A fixed logarithmic cap charges for backgrounds

14 December 2026 · Written proof for review · [Earlier tight uncapped result](../../height/paper/README.md) · [Logarithmic-height result](../../height/README.md) · [Upper estimate with extra height](upper.md)

Write L = log₂ n. In the strict all-layer model with free complete resets, the sharp uncapped price is (1+o(1)) n/L in the worst case and for almost all words. Global height R counts layers on every open unit interval after every turn. The recent two-child tree has the correct **order** at R = Θ(L). The question here is whether the coefficient one survives for some fixed R/L.

**Conclusion.** A whole family of strategies cannot attain it. Suppose R ≤ C L for a fixed C > 0. If a program spends dedicated phases painting compactly described backgrounds on at least (θ−o(1))n sites, almost every length-n word requires at least

    (1 + 2θ/C − o(1)) n/L    turns.

When each charged turn paints only one of the background signs on the sites credited to it, the lower coefficient rises to **1 + 4θ/C**. In particular, copying the strategy of Study 019 with new, stack-efficient initialization and then doing arbitrarily good repairs cannot achieve one. This is a necessary condition for a class of programs. An algorithm that combines the jobs or conveys substantial information through its initial phases can evade it.

## Exact hypotheses

A phase starts with flat geometry. Mark some *entire* phases as background. Keep all other phases as a list of ordinary turns with reset boundaries. Require both properties below, uniformly over the candidate programs.

1. At least m = (θ−o(1))n distinct sites can be credited to turns in background phases, each to one turn writing it. No repeated credit. For the stronger bound, among the sites credited to each turn the written sign is constant, except for o(n) sites in total. The sign can vary between turns.
2. A fixed decoder reconstructs the final word from the retained list and one of at most 2^b possible annotations, where b = o(n). The annotation accounts for all auxiliary information such as chosen subsets, signs, timestamps, any schedule options, side effects that survive and any exceptions. It can depend on the word. A different decoder per target is excluded. The retained turns are ordinary legal turns following the original reset boundaries, with no dependence on deleted geometry.

For example, paint a set of θn sites to prescribed signs before touching anything else, using a whole number of phases. Send the resulting mask and memory, including any collateral effects. If their joint description takes o(n) bits, the hypotheses hold even if the painting method depends on the word. One may instead send a cheap mask of staged sites, each site's sign and its initialization time among the retained turns, with collateral changes permitted wherever they will certainly be overwritten. Always decode the *final* memory. Merely naming the sites' first signs is insufficient.

## Proof, including finite information cost

After a turn with k straight crossings, at least 2k layers occupy an adjacent interval, so k ≤ R/2. After the first turn in a phase both exterior rays point the same way. Crossings of any later strict hinge alternate increasing and decreasing along material order, since no tip is on the axis and the two rays end on the same side of it. Exactly half are of each sign. The first turn has a single crossing. For R ≥ 4 each turn can therefore earn at most R/4 homogeneous credits, or R/2 arbitrary credits. Smaller R may use max(1,R/4) in that argument. We can always enlarge R to C L for the lower estimate. Thus the deleted phases cost at least 2m/(C L) turns or 4(m−o(n))/(C L) under the sign hypothesis.

A retained turn can be encoded by a material crossing, a side, a sign and an initial-reset bit. The current geometry determines the hinge. Deleting whole phases leaves each retained phase's geometry unchanged. For t ≥ 0, at most

    2^b Σ_{i=0}^t (8n)^i ≤ 2^(b+1) (8n)^t

different final words admit a witness with at most t retained turns. For any s tending to infinity with s=o(n), fewer than 2^(n−s) words have fewer than (n−b−s−1)/(L+3) retained turns. In particular the retained turns alone cost (1−o(1))n/L for almost every word, even if there are many witnesses for each word. Adding the deleted price proves both bounds. With b ≤ βn + o(n), replace 1 by 1−β.

## The Study 019 architecture

In [the manuscript](../../height/paper/Study019.tex), each node completes one residue class before descending into its two other classes. The class is split into two lanes. Each lane is first initialized to a constant sign. Charges go to those initializations, even when the sign differs between lanes. Each initialization may use any number of separately reset phases. To apply the bound to a replacement initialization, require that it respect completed lanes and that surviving side effects be cheaply specified. In the original layout, auxiliary marks are outside the active class and get overwritten later. Subsequent repair phases in that class can write both new and reused minority sites. Child phases act entirely within the respective child progression.

There are only polylogarithmically many lanes. Their initializations cover n−o(n) sites. Give the decoder the lane signs, order and ending indices of the initializations among the retained turns, and the clipped endpoints. Histories costing more than n turns need no lower estimate. All this takes polylog(n) bits, since the lane embeddings are prescribed. The decoder starts each initialized lane with its indicated sign at the specified time, replays the retained turns on it thereafter, and uses the ordinary final writes for sites handled singly. If more than one lane ends initialization at the same index, the supplied order breaks ties. Nothing depends on unknown geometry of a deleted phase.

Thus θ=1 and the stronger coefficient is **1+4/C**. For instance, at height 100 log₂ n, almost every word in this architecture costs at least (1.04−o(1)) n/log₂ n. This lower bound requires neither an inefficient repair routine nor the particular density estimate in Study 019.

## Control and open direction

Run `python3 -B barrier.py` here. It uses literal finite material positions plus the two exterior rays, and an [independent inverse replay](../../inverse.py). Tests include every small strict phase in the stated range, arbitrary choices of retained repairs and a collision if the last surviving effect of a deleted phase is omitted. These are controls on the decoder and geometry, separate from the asymptotic counting argument.

At fixed C, a sharp program must avoid paying for a positive fraction of sites through such low-information phases. Equivalently, a decoder using a homogeneous charged fraction θ would need at least (4θ/C−o(1))n annotation bits on almost all words at the sharp price. The obstruction leaves integrated writing open. It does not turn the background hypothesis into a property of all strict programs.
