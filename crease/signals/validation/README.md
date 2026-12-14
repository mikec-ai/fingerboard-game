# Three manuscripts and an independent reflection review

14 December 2026 · Internal research record

Start with [the progression paper](problem/StudyFSY.tex). Its central claim is that a compact set avoiding approximate arithmetic progressions can attain the largest permitted Hausdorff dimension and have equal Fourier dimension. A single finite selection argument also controls the size of avoiding subsets of the integers. At three terms and tolerance one sixth, the proposed dimension is exactly one half, the maximum size has order $\sqrt N$ and the threshold for $c$ colors has order $c^2$.

The common step is to keep representatives that have neighbors on both sides. That gives each finite construction enough room to tolerate rounding and random shifts without introducing a progression. For triples, a separate gap calculation evaluates the exponent. A partition by residue classes gives the sharp coloring order. The argument uses [Shmerkin's random-measure theorem](https://arxiv.org/pdf/1510.07596#page=5). The earlier strip-folding and reflection work suggested looking for stable finite configurations. Neither of those results is assumed in the progression proof.

| Manuscript or result | What was checked | What remains a written argument |
|---|---|---|
| [The sharp cost of all-layer folding](strict/Study019.tex) | Lean proves the sharp finite upper, lower and exceptional-set bounds for strict turns with complete resets. [Scope and reproduction](strict/README.md) | Ideal-fold interpretation, partial-rewind count, probability tilt and the quantitative error term in Theorem 6 |
| [Entropy and the cost of folding a binary word](entropy/Study020.tex) | Lean proves the almost-sure source law for stationary ergodic binary processes when tips may touch without new marks. [Scope and reproduction](entropy/README.md) | Empirical entropy inequality, mixtures, dimension comparisons and two computable normal sequences with opposite asymptotic costs |
| [Extremal Salem sets](problem/StudyFSY.tex) | Lean proves the geometric implications given explicit first-split hypotheses and the open triple criterion. [Controls and prior art](problem/README.md) | Digit selection, extremal dimension, probability, Fourier argument, counting, coloring and cutoff asymptotics |
| [Exact reflection review](referee/README.md) | Independent internal audit of the [earlier paper](../midpoint/Patterns.tex) and new finite checks. Lean proves the face-vector inequality | [Quantitative obstruction](referee/Barrier.md) and [exact affine cubes](referee/Cubes.md), including the simpler common proof for reflection |

The difficult generalization to a stationary ergodic source with strict tip exclusion remains separate. Computing the hard normal sequence can require exhaustive search. No physical folding experiment is reported.

## Research questions

* [Fraser, Shmerkin and Yavicoli, Question 4.2](https://arxiv.org/pdf/1910.10074#page=12) asks for equality of two extremal dimensions. The proposed proof gives attainment.
* [Fraser, Saito and Yu, §6](https://arxiv.org/pdf/1705.03335#page=8) asks, between Questions 6.1 and 6.2, for the precise exponent or sharp bounds for the discrete extremal function. We give bounds up to fixed factors at each fixed positive tolerance below half a gap. The exponent has a variational description and a computable approximation for rational inputs. We give a closed formula for triples on part of this interval.
* [Cardinal et al., after Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) ask about upper bounds with all layers. Study 019 gives a stronger coefficient under the ideal-fold inclusion explained in Section 1. The inclusion is separate from the Lean result.

## Reproduce

The review archive contains three PDFs, the earlier reflection PDF, these source directories, the two folding proof snapshots, commands and audit records. See START.md in the archive. In Git, the TeX files are standalone. Use a full TeX Live installation and run pdfLaTeX three times per file. [Formal scope](transfer/README.md) explains the seven new Lean checks. The additional Python controls have no third-party dependencies and must run with assertions enabled.

Each paper is an anonymous submission candidate for technical review. This work used AI agents for research, proof construction, implementation, drafting and review. Historical priority is unresolved. Independent expert evaluation, human responsibility for each claim, attribution and publication permissions require attention before submission. The archive includes internal links and is unsuitable for blind distribution as is. No submission or external outreach was undertaken.
