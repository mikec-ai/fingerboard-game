# Study 015 · One sign changes the price

[One bad byte](demo/strides.html) · [Heat in reverse](demo/adjoint.html) · [Paper source](note.tex) · [Study 014](../construction/README.md) · [Protocol, proofs and audit notes](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-015.md)

Repeat MMVV down an infinite strip, then try MMMV. Splitting the word into even and odd positions reveals why a single change matters. We count whole-side integer folds, with free complete resets and the last written sign retained at each site. No exterior bend is allowed. In the carried rule an old folded tip on the hinge receives no sign. In the stricter rule even contact is forbidden.

For a fixed periodic word fill sites 1…n, starting at the first letter. Write a = max(2,⌈log₂ n⌉) and D = a²/log₂ a. Inspect both parities of the infinite repetition. Double an odd-length motif first.

| Parities containing both signs | Example | Carried | No contact |
| --- | --- | --- | --- |
| Both | MMVV, MMV | Θ(D) | Θ(D) |
| One | MMMV | Θ(a²) | Θ(a²) |
| Neither | M, MV | Θ(a²) | Ω(a²), O(a²(1+log* a)) |

These are proposed mathematical results under the stated rules. See pages 3–5 of the paper for the lower bound and constructions. The iterated logarithm counts repeated binary logarithms to reach at most one. Our recursive method actually incurs this extra factor in its unrestricted-size extension. We leave the optimum open in that case. Selective layers, arbitrary rewinds, finite thickness and priority in the literature are separate questions.

## Answers to the Grid review

[Independent review requests](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/grid-review.md) · [Order check](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/015/tips.md) · [Claim audit](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/015/review.md)

1. The default transcript is a certificate for its input. For all positive n, the written proof uses guaranteed spacing, or an adaptive attempt that falls back to that spacing. The growth rate does not follow from a fit to the observed counts.
2. Pages 6–7 give explicit upper bounds with leading terms 40a² for the guaranteed width and 52a² for adaptive Grid. The remaining terms are O(a^(8/5)) with large coefficients. Choosing between Pebble and Grid gives a separate 269a² bound for all n with carried tips. At 2²⁰−1, 2²¹−1 and 2²²−1 the forced runs cost 1,394,005, 2,244,030 and 3,081,736. Each exercised actual long sweeps. Only the last beats one turn per site.
3. The first default contact is at 116 sites, phase 27, turn 4, hinge 74. A cyclic-order argument covers whole-side motion. Through 2²⁰ sites the checked stacks stay nested. Requiring visibility on the swing face already rejects the 116-site transcript. That rule and a total contact ban differ.
4. The [revised 014 table](../construction/README.md) separates the shared discrete model, transfers of a lower bound, and extra exposure assumptions. The published interpretation is still open to review.

## Running a plan

Use Node 24, Python 3.12 and Lean 4.19.0 with its standard library. Run from this directory with sibling construction and reset folders intact. Set LEAN to the executable if necessary. The core suite is offline.

    sh verify.sh
    node bench.mjs
    node envelope.mjs 20 50 100000000000
    python3 -B adjoint_bench.py --repeats 5

    node --input-type=module <<'JS'
    import {periodic, byResidue} from './periodic.mjs'
    import {checkPattern} from './periodic-audit.mjs'
    import {auditTips} from './tips.mjs'
    for (const motif of ['MMVV','MMMV','M','MV']) {
      const n = 65535
      const plan = periodic(n,motif)
      const result = auditTips(n,plan,{strict:true})
      console.log(motif,result.cost,result.word.slice(0,16))
      console.log(checkPattern(n,byResidue(n,motif),motif))
    }
    JS

- **Programs** are arrays of phases in the fixed-world format of Study 014. A turn contains h, left and sense. Planners accept 0 through 2⁵⁰ marks. The asymptotic arguments use arbitrary integers. Periodic dispatches to the faster growing-period construction for two mixed parities, a final reserved class for one, and Packet for neither. The independent byResidue strategy solves local uniform or alternating subsequences before lifting them.
- **Packet and Chunks** solve the same strict task. Packet won on all seven development lengths, with a median 2.342× turn-count ratio against the cheapest eligible prior candidate. The split was tuned on this suite. Chunks has the stronger written asymptotic bound. At 2⁵⁰−1 the costs were 11,287 and 108,232 respectively. Forced chunkBits arrays exercise recursion that the normal supported input range never reaches.
- **Oracles** use independent mechanisms. The inverse panel checker reconstructs actual incident stacks and stores a dense output. The progression checker decodes left-moving dyadic preparations and convex sweeps. It rejects other formats. After accounting for the target period, nonsingleton strides must form a divisibility chain. Refining the period can be expensive and checkPattern caps it at one million by default.
- **Formal scope** includes the exact clearance criterion for this template, affine lifts, assembly, conditional periodic reduction and a complete mixed block. The 53 + 50 + 35 dependency checks do not machine-check the global schedulers, window counting, asymptotics, JavaScript or physical interpretation.
- **Applications** use the same ordered-write auditor for hinges and stereo WAVE, and the same traversal callbacks for Grid and a nonlinear heat adjoint. Saved payload counts primal arrays only. The 15-state binomial controller beats the transferred traversal by 713 forward calls at 1,024 steps. Its substitution into Grid increases turns at the largest measured size.

## Extended checks and distribution

    TIPS_LONG=1 node --test tips.test.mjs
    node --max-old-space-size=4096 wide-audit.mjs
    node chunks-audit.mjs

The last command checks all final signs at 2⁵⁰−1 by partitioning into 27 residue classes, saving memory at the expense of time. The forced-width test checks every address at three smaller lengths. An optional separate comparison needs the external review branch. The adapter pins the source digest, widens the cell encoding and sign masks in memory, and restricts enumeration to the requested turn in larger cases. It preserves legality checks. At 116 both full enumeration and focused replay pass. Focused replay extends to 4,095. This is our use of the review code.

    git show ec4e82c597ac55d6680eb29e87deaac3681fef4b:crease/claude/some-layers/sim.mjs > /tmp/crease-015-independent.mjs
    node tips-cross.mjs /tmp/crease-015-independent.mjs

With Playwright and Chromium installed, run the following checks. CHROMIUM can override the executable. These emulate phone and desktop widths. Physical devices remain untested.

    node demo/pack.mjs
    node demo/check.mjs

Both HTML experiments run offline. The survey buffer is synthetic. The heat experiment uses solver traces and recomputes heater changes locally. The actual PCM file is created and decoded in strides.test.mjs. In a committed Git checkout with pdfLaTeX, Palatino, Helvetica, TikZ, microtype, pdfinfo, zip and the dependencies above, run `sh release.sh /path/to/output`. It archives HEAD, rebuilds both papers and tables, extracts and verifies the ZIP, replays the extended tests, checks both saved pages and verifies checksums again. Heat.json contains one timing sample per case for reproducibility of work counts. Use repeated runs for timings.

## Addendum on partial rewinds

[Claude’s model table](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/models.md) prompted a separate comparison. In rewind.mjs the stem is paid once, each leaf is folded and immediately undone, then the stem is undone. Marks persist. At 2^m−1 sites a shift by one third leaves at most one bad edge cell in the entire plan. Page 13 gives a no-contact upper bound of (3m²+m)/2+1. Overlapping two such windows covers every length at cost ≤3log₂² n+O(log n). This agrees in order with the separate fold-tree lower bound. At 32,767 the direct simulation charges 346 turns compared with the 439 in the independent window algorithm.

The final column of Counts.csv uses this different rule. Keep it out of the full-reset score. The tests compare the genuine undo stack with an expansion into full-reset phases. A repeated stem cannot change a leaf sign since no leaf bends a stem site. Only the unexpanded program receives the rewind price.

Run sh review.sh in a Git checkout containing revision 232f869 to compile the independent lower bounds and compare all 26 saved runs through exponent 15. These sources are on the separate review branch. Their Reset module uses doubled coordinates and its definitions share names with different local definitions. We keep a pinned isolated build so neither kernel check depends on replacing any of the other's geometry.
