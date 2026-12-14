# The sharp cost of all-layer folding with complete resets

Internal review package · 14 December 2026 · [Manuscript source](Study019.tex) · [Scope and literature review](review.md)

For every assignment of mountains and valleys to n consecutive sites, strict all-layer folds with complete resets suffice in (1+o(1))n/log₂n turns. Almost all assignments require this many. The paper gives a short proof using conditional probabilities, including a separate count for last-in, first-out rewinds. The accompanying Lean proof reaches the strict complete-reset result by a different deterministic selection argument. The proof does not address a bound on stack height.

## Reproduce

Run from this directory with Python 3.11 or later and Lean 4.19.0 on PATH.

~~~sh
python3 -B controls.py
python3 -B replay.py --output new-audit
~~~

Use an unused output path. Pass --lean /absolute/path/to/lean to choose a specific executable or --jobs 1 for less concurrent work. The archive contains every source needed by the verifier. No network, Lake project, Mathlib, cached project objects or external data are required after installing the tools. The PDF needs no special viewer. Rebuild the manuscript with a full TeX Live installation and two passes of pdflatex on Study019.tex.

The first control independently checks the seven-turn example and a failed variant. The second part of that script verifies likelihood ratios on 360 small adaptive trial trees and a deliberate overshoot. These check arithmetic and logic. They do not satisfy the enormous asymptotic size assumptions.

The main replay isolates 70 inputs and checks their manifest before executing the original verifier. It compiles the proof modules from source, audits theorem dependencies, replays safe declarations using Lean's kernel in a fresh standard-library environment, then runs the selector export and compares it with two Python implementations. The files in audit/ in the archive are a reference run. The included SOURCE_HASHES lists the 70 frozen inputs relative to sources/. SHA256SUMS covers the archive's other files.

| Reference result | Value |
|---|---:|
| Proof modules | 66 |
| Explicit axiom reports | 228 |
| Safe declarations replayed | 2,281 |
| Theorems checked, including dependencies | 1,700 |
| Code-generation declarations omitted | 677 |
| Selector comparisons | 327 |

Only propext, Classical.choice and Quot.sound were reported. The archive run and the Git-source run produced identical audit.json files on the same Mac with Lean 4.19.0. Lean version strings, build logs and their hashes may differ across platforms. A one-line comment added in a disposable copy of Sharp.lean made the snapshot check reject it before launching Lean.

## Inputs and proof boundaries

* [Study 019](https://github.com/mikec-ai/fingerboard-game/tree/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/credits) provides the theorem and existing verifier. Geometry, Mass and the independent Python scorer also come from the same lab commit. [AllPacket.lean](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/AllPacket.lean) is the separately pinned geometric input.
* From Git, replay.py invokes the existing source_tree loader in crease/signals/stack/readout/check.py. Both pinned commits must already be available locally. From the offline archive the same runner reads sources/ directly. The expected SHA-256 of the sorted source manifest is 1e0852aff0c9fbed8141fa9e78612ba8e9bce5e80d6d82fcb0d166a249c5a2bc.
* Begin with credits/Sharp.lean in the sources directory. Inspect credits/Script.lean, reset/Geometry.lean and the strict predicate in signals/AllPacket.lean for the exact model. The formula sufficient is an explicit mathematical threshold. Do not attempt to evaluate it.
* [The earlier weighted proof](https://github.com/mikec-ai/fingerboard-game/blob/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/referee/proof.tex) supplies the main construction. The manuscript replaces the credit-drift argument with a stopped probability tilt and treats its two parameters as fixed before the input length increases. Section 8 specifies what is proved by the kernel.

No authorship or publication priority is asserted by this package. Check the ideal-paper inclusion, later publications, contributor attribution, applicable venue rules for machine-assisted research and permissions for source redistribution before any external submission.
