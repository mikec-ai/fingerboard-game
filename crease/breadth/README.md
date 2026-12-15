# When the same information costs twice as much

[Paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-breadth.pdf) · [Interactive solver](Layout.html) · [Manuscript](Price.tex) · [Research log and prior work](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/breadth.md)

Start by opening `Layout.html` offline. Each row requests a subset of four records. Relay input and client pins are both charged. With the default cap, two messages with the same data and adjacent-pair counts take 9 and 15 pins. Tap **Packed wins** to see the ordering reverse. In this demo the rectangles must be disjoint. The large-source argument also handles covers.

## What the argument says

This is a mathematical comparison with specified operations, not a benchmark on physical hardware. A lane is a contiguous segment supplied by its own stationary ergodic binary source. The lanes in the comparison are independent and equally long. A source with entropy rate h and one-density p has an exact-output price of max(h,p/c) in the restricted models below. Price is native cost times L/N, where N is the number of bits. The cap is floor(c L).

| Operation charged | Cap applies to | L | Multiple lanes |
| --- | --- | --- | --- |
| [Assembly joins](assembly.md) | Ones in any part that can be used more than once | log₂ N | Average of lane prices |
| [Relay pins](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/breadth/distributed.md) | Input records per relay in an m by m request matrix | log₂ m | Average of lane prices |
| [Reversible gates](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/breadth/reversible.md) | Addresses affected by omitting one readout toggle in a prepare, read, uncompute circuit | log₂ N | Larger of average information and average load |

See pages 4–7 for the conditional-law optimization when errors are allowed. The same counting and per-tile estimates hold in all three models. To decide which costs can be combined, we prove what work can be deleted on selected lanes or how addresses can be reassigned while paying for the permutation. The difference can approach the sharp factor two. Allowing output errors also exposes an unbounded ratio between joint optimization and optimizing two lower bounds separately. Limits use a fixed cap coefficient and distortion before any parameter sweep.

[Ordinary Boolean gates](circuits.md) and [carried folding](../entropy/README.md) enter without these caps. No resource law for strict folding, physical assembly, unrestricted reversible gates, or arbitrary channels follows. Part of the motivation comes from scheduling. This work makes no experimental or biological claims.

## Proof status

[The subsequent Lean campaign](law/README.md) verifies a common price for assembly and relays with a shared Hamming budget, the fair-source penalty, and a separate placement effect in constrained folding. [The final three-machine comparison](oracle/README.md) proves the pooled gate limit, sharp factor two and joint penalty on actual machine minima. The full success exponent and the growing-window layout comparison remain outside the audit. Try [the folding demonstration](law/Placement.html).

The original manuscript remains under internal review. Connections with existing local coding and rate-distortion theory are substantial. The paper and the separate track notes identify sources checked and gaps. Priority has not been established.

[Architecture.lean](Architecture.lean) proves two reusable lower-bound steps, `dictionary_lower` and `covering_lower`. These require no ability to prepend bits on the device. The [audit](audit.json) includes the prior folding work. Its 109 modules include 3,303 replayed safe declarations with 2,526 distinct theorem names and 858 omitted code-generation declarations. Only propext, Classical.choice and Quot.sound occur in the dependency report. The model-specific constructions do not follow from the Lean statements alone.

## Reproduce

From the repository or proof archive root use Python 3.10+ with assertions on. All seven Python checks use only the standard library. The package includes the required earlier Lean sources.

```sh
for file in crease/breadth/*.py; do python3 -B "$file" || exit 1; done
```

- `layout.py` checks the address permutation and exact window counts. `assembly_projection.py` checks the lane deletion step including the need to retain boundary pieces.
- `assembly.py`, `circuits.py`, `reversible.py` and `distributed.py` test the different outputs and several broken variants.
- `architecture_pairing.py` verifies the finite balanced-word inequalities on page 9. They concern an abstract list of possible reproductions.
- `check-layout.mjs` compares all 2,048 displayed optima with independent row partitions, checks each pin plan, and tests touch, keyboard, and layout in Chromium.

Browser verification uses Node 24 and an installed Chromium. The manuscript uses pdfLaTeX.

```sh
npm ci --ignore-scripts
CHROMIUM=/usr/bin/chromium node crease/breadth/check-layout.mjs
(cd crease/breadth && pdflatex -halt-on-error Price.tex && pdflatex -halt-on-error Price.tex)
```

For Lean use a clean Mathlib v4.19.0 checkout (commit c44e0c8ee63ca166450922a373c7409c5d26b00b), its package cache, and Lean and Lake 4.19.0 on PATH. The full repository uses the Study 019 pinned git object for AllPacket.lean. The ZIP includes that exact dependency under crease/signals. The output directory must be new.

```sh
git clone --depth 1 --branch v4.19.0 https://github.com/leanprover-community/mathlib4.git mathlib4
(cd mathlib4 && lake exe cache get)
sh crease/breadth/architecture.sh --mathlib "$PWD/mathlib4" --jobs 3 --output "$PWD/breadth-replay"
```
