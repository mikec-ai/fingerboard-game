# Study 018 · Paying only for new creases

[Eight-page proof](proof.tex) · [Board and reviews](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-018.md) · [Earlier sharp proposal](https://github.com/mikec-ai/fingerboard-game/blob/f19af7a/crease/signals/referee.md)

The proposed worst-case minimum is (1+o(1)) n/log₂ n paid turns. This is an internal hand proof in a mathematical model. The program folds an entire side of an infinite line, never bends outside the target and forbids old tips at the axis. Only complete resets are free. New writes replace old signs. Neither a particular hard input nor exact finite optimality follows.

The [published question after Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) asks for an all-layer analogue of the some-layers upper bound. The signals team first proposed coefficient 1 within this project at f19af7a. Our derivation avoids the Fourier argument. It gives an independent route to that rate through a weighted average of symmetric pairs. We have not established publication priority.

## What to read

1. [Original universal draft](https://github.com/mikec-ai/fingerboard-game/blob/345f0e3/crease/signals/all-words.tex). We found no fatal error. Its binary construction can be priced below 1.781494149 in the leading term. The direction of a shift, the number of surviving bases and the number of useful final turns all matter.
2. [Alternate proof](proof.tex), pages 2–4. Choosing the shortest interval holding a fixed number of points eliminates a separate concentration case. One multiplicative reserve controls repeated pairings.
3. Pages 5–7. A weighted average over pairs supplies candidate centers. The greedy rule freezes a center when it has enough fresh endpoints. Later choices cannot destroy that earlier success. The cost charged to distinct descending ranks telescopes to the logarithm of a binomial coefficient.
4. Page 8 and [the audit](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/018/model.md). Lean checks the arithmetic reserve given explicit transition hypotheses. Other parts, including the existence of the shifts, the weighted argument and correspondence to the program, rely on mathematical review. The proof has no material thickness or machine guarantee.

## Reproduction

Use Python 3.11+ with its standard library and Lean 4.19.0. Put lean on PATH or set LEAN to its executable. From the repository root the script extracts the pinned original 345f0e3 using Git. Fetch the crease/signals branch first in a shallow clone. In the release bundle the same files are already included.

```sh
sh crease/referee/verify.sh
sh crease/referee/verify.sh --long
python3 -B crease/referee/viewer.py /tmp/Folds.html
```

The long option additionally recomputes 26 original corpus rows with four policies each, including signed replay. It can take several minutes. The viewer runs offline. Select batch 3, step through the seven axes and change the final jump. From a full checkout with Playwright and Chromium, check it with `node crease/referee/browser.mjs /tmp/Folds.html`. Set CHROMIUM for a different executable.

To build a fresh archive from committed HEAD, use `sh crease/referee/release.sh /tmp/output` in the checkout. It needs the two signals revisions, Node 24 with Playwright, Chromium, pdflatex with Palatino, microtype and TikZ, pdfinfo, Git, sha256sum, zip and unzip. The script checks the extracted files, viewer, Python checks and Lean before copying the output.

## Using the reference compiler

In `crease/referee`, run Python and import `compile_word` from `compiler`. For example, `compile_word("MMVM")` returns a list of phases. Every turn is a triple of integer world axis, moving side (L or R) and the sign on a forward crossing (M or V). Start flat and unfold completely between phases.

This compiler follows the proof and is deliberately impractical. The dense schedule requires extremely large parameters. A failure to qualify for a batch results in singleton repairs. An implementation of the existence proof has different goals from a planner for everyday sizes.

| Check | Scope |
| --- | --- |
| `Mass.lean` | Twelve dependency reports, including separate bounds on count and density. |
| `density.py`, `price.py` | Concentration, shortest windows, dyadic rounding, exact threshold ranks and renewal checks. |
| `geometry.py`, `radii.py` | Independent material and inverse checks, contact and orientation controls. |
| `implementation.py` | Pinned original compiler. The first possible proof-policy minority batch requires 2,003,859,941,621,760,006 sites under ideal memory. A run-encoded witness tests the first packet. It never allocates that strip. |
| `credit.py`, `compiler.py` | Reference production of the new witnesses using exact integer comparisons. |
| `moments.py`, `tilted.py` | Alternative experimental selectors and literal checks. The main theorem uses the first-success rule in credit.py. |
| `test_compiler.py` | All 2,047 words through length ten including empty, adverse changes, forced schedule boundaries, and whole words at 12,288 and 73,728 using scaled choices. The larger example combines three radii with a binary split. |

The original and new proof schedules are distinct. The compressed threshold applies only to the original policy. The scaled traces demonstrate working parts of the new construction, without measuring the asymptotic coefficient.
