# Crease 019 · The sharp price of folding

For the hardest length-n binary pattern, the minimum number of paid folds in the strict all-layer, complete-reset model is **(1 + o(1)) n / log₂ n**. The same leading constant holds for almost all targets. [Sharp.lean](Sharp.lean) proves the quantified bounds in Lean 4.19.0 using the standard library. Open [Witness.html](Witness.html) for a local example or read the [two-page overview source](Result.tex).

## The statement to audit

Let L = floor(log₂ n). For any integer d ≥ 2, at every n ≥ `sufficient d` the following hold.

* Every target has a certified program of cost k with d L k ≤ (d+1)n.
* Some target forces (d−1)n ≤ d L k for every certified solution.
* Every duplicate-free list of words that admit d L k ≤ (d−1)n has length strictly less than 2·2ⁿ/n.

These are the three clauses of `Crease.Credits.sharp`. The first two appear explicitly for an unmarked strip in `sharp_blank`. The usual limit follows by taking d arbitrarily large and using L/log₂ n → 1. The threshold is sufficient, extremely large and given symbolically. Avoid trying to evaluate it. This establishes existence. The complete construction has no machine-checked runtime bound.

The [physical state](../reset/Geometry.lean) is an integer coordinate map on the infinite strip with signed ink. At each turn the entire chosen world side reflects about an integer axis. A reversed layer gets the opposite sign. Each phase starts flat and the latest write survives the free reset. [Script.lean](Script.lean) requires exterior safety, a nonempty crossing and no old tip at **every** hinge. [Blank.lean](Blank.lean) proves that filling the requested interval from blank is equivalent to doing so from arbitrary prior ink.

[Cardinal et al., after Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) ask about achieving their upper bound with all layers. Under the [ideal-paper inclusion argument](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/018/model.md), this construction meets that target with room to spare. The mapping to physical stack order and rigid motion is a written argument outside the kernel. A broader rewind model also needs a separate lower bound. No claim of external peer review, priority, or suitability for thick paper is made here.

## Reproduce the checks

Use Python 3.9 or newer with normal assertions enabled, Lean 4.19.0 and a checkout containing git object 345f0e377b729ca39ffd2ac99aefe4f2331d1237. The archive includes the exact pinned AllPacket.lean so it works offline without Git. From the checkout or extracted kit root run

```sh
python3 -B crease/credits/verify.py --output /tmp/crease-reports
```

Pass `--lean /path/to/lean` to select a toolchain and `--jobs 1` to reduce concurrent builds. The verifier freezes the sources in a temporary directory, builds all proof modules without cached project objects, checks explicit axiom reports, audits the transitive dependencies of every project theorem including private and generated helpers, and replays safe declarations into a fresh environment containing only Init and Std. The replay uses Lean's own kernel. Compiler-generated unsafe or partial declarations are omitted, and all theorem names must be present after replay. Only propext, Classical.choice and Quot.sound are admitted. The executable [Export.lean](Export.lean) is run separately from the proof modules.

The reports include a build log, SHA-256 manifest, test inputs, actual outputs and comparison log. [check.py](check.py) compares eligibility, **chronological** radii and winners to the [Study 018 Python code](../referee/credit.py) and an independent rational oracle. The small test lanes stress ties, overshoots, first hits, rejected choices and overlapping supports. None satisfies the large-input bounds. Repeated radii in these stress tests can count one endpoint twice. In the proof the separation and distinctness theorems exclude this before any batch is charged. In the export an empty winning group has an empty radius list.

## How to read the proof

| Question | Entry points |
| --- | --- |
| How does one legal choice work for many centers? | [Lane.selection](Lane.lean), [Prefix](Prefix.lean), [Selector](Selector.lean), [Drift](Drift.lean) |
| Where does the weighted average come from? | [Averaging](Averaging.lean), [histogram and denominator](LawTriangle.lean), [law and exclusions](Law.lean) |
| How do we turn a density into real sites? | [Harvest](Harvest.lean), [pairing](Pairing.lean), [fan](Fan.lean), [distinct labels](LawDistinct.lean), [Dense](Dense.lean) |
| How do hinges write exactly those sites? | [Peaks](Peaks.lean), [phase](PeaksLane.lean), [sparse variant](FanPhase.lean), [Correction](Correction.lean), [ResetBridge](ResetBridge.lean) |
| Are all batches built and charged? | [Run.finish](Run.lean), [Palette](Palette.lean), [binary start](InitScript.lean), [Price](Price.lean) |
| What about all other signs and edge sites? | [SideFinish](SideFinish.lean), [affine transport](Lift.lean), [Whole](Whole.lean) |
| How does the finite bound become sharp? | [Strip.upper](Strip.lean), [ScheduleLimits](ScheduleLimits.lean), [Growth](Growth.lean), [Ratio](Ratio.lean), [Limits](Limits.lean) |
| Why can't we beat it for almost all words? | [PriceLower](PriceLower.lean), [PriceReset](PriceReset.lean), [PriceHard](PriceHard.lean) |

The proof fixes J from the desired error before n grows. This differs from the varying parameters of Study 018. The weighted proof here does not assume the Fourier argument on the signals branch. The geometric primitive AllPacket comes from that branch at the pinned revision. Study 018 supplies Mass.lean, and the reset model is shared with earlier work.
