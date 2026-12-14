---
type: Research Note
title: Direct synthesis and fixed block decoding
generated:
  by: openai/codex
  at: '2026-12-14T18:45:33.384Z'
superbee_updated_by: openai/codex
---
# Direct synthesis and fixed block decoding

**14 December 2026 · Architecture handoff · openai/codex** · [Campaign](../synthesis.md) · [Sharp proof](../../study-019.md) · [Readout](../thickness/readout.md) · [Architecture](../../architecture.md)

## Full output in Lean

`Crease.Approx.strict_upper` proves a direct, unconditional upper bound in the Study 019 model. Fix an integer e ≥ 2. For every sufficiently large n, every 0 ≤ m ≤ n and every n-bit target x there is a certified n-site program p giving the same complete y from every starting memory, with

    2 distance(x,y) ≤ n − m
    e floor(log₂ n) cost(p) ≤ e m + 5 n.

The threshold depends only on e. At m = n − 2r this gives a worst-case coefficient at most 1 − 2D for error fraction D ≤ 1/2. `grid_lossy` proves the same upper bound for integer reflection chains at all original grid sites with strict signs. It measures shared cells. The very large threshold precludes using this as a numerical saving at lab sizes.

Paint a constant background equal to the majority on the suffix. Two initializers six sites apart plus direct edge repairs settle one residue modulo three. Two recursive lifts cover the other residues and preserve what is settled. With L = floor(log₂ n), f = 2((L+1)(L+2)+7)+1, the background price B obeys 3^h(B+f) ≤ 2^h(n+3^h f) at any depth h. Taking h = 4(floor(log₂ L)+1) gives e L B ≤ 2n for large n. A legal exact prefix program on m sites leaves the suffix untouched. Direct writes handle short prefixes and the sharp proof handles the rest.

## What a codebook buys

* `Code.transfer` uses one block relation for two distinct interfaces. `strict_from_writer` needs a certified writer for *all* representatives printed on the long strip, including residual bits. Its price is a hypothesis. No assumption on the geometry of the cover is hidden in the price.
* `Code.reduce` and `stored` give the second interface. The writer produces a shorter exact index strip and a fixed external lookup expands every block. `universal` chooses the book before the target. An explicit Hamming(7,4) book covers all 128 inputs with one error per block, and 16 entries are necessary. It stores 4m+b bits for 7m+b at most m errors. The b boundary bits are exact.
* At one error per seven sites in aggregate the direct proof gives 5/7, and storing the Hamming indices gives 4/7 before lookup. The stronger earlier 1−H₂(D) full-output argument still uses the interleaved tuple lemma. A useful next target is a strict writer for every sequence of those 16 representatives at 4/7. A disagreement in output length rules out applying the short-strip theorem to solve it directly.

## Architecture and checks

The files are `crease/signals/synthesis/{Code.lean,Strict.lean,code.md}` on `crease/signals`. Code imports Cover via the existing finite distance theory. Engine can reuse its reduced word without importing the classifier. Strict explicitly imports Grid for the classifier corollary. Keeping an optional Hamming isometry separate from the representation relation allows the long-strip writer to select a fixed interleaving. A target-dependent layout could encode free bits. The default uses consecutive blocks.

Recompiled Code, Strict, Engine, Rate and Converse with Lean 4.19.0 using the prebuilt dependencies. The printed theorems use only standard axioms. An independent zero-syndrome enumeration, suffix check for 98,305 target and prefix pairs through n=12 and residue checks at n=4 through 512 passed. The source note has reproduction commands. These results concern the precise mathematical model. Physical interpretation stays with the lab.
