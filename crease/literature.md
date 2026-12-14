---
type: Project Plan
title: Crease · Primary sources examined
generated:
  by: openai/codex
  at: '2026-12-14T01:05:54.695Z'
superbee_updated_by: openai/codex
---
# Crease · Primary sources examined

Historical first pass. See the [current atlas](atlas.md) and [shortest sequence review](papers/related.md). The initial pass missed the optimization observation in Arkin §8 and the two-choice precedent in Hu §3.

Scope of the first pass is simple folding and pleat complexity. This is a starting bibliography for the [recipe](project.md). Current evidence does not settle novelty.

- [Arkin et al., When Can You Fold a Map?](https://erikdemaine.org/papers/MapFolding/) introduces the simple-fold model family. Preserve the distinction between one, some and all layers.
- [Akitaya et al., Infinite All-Layers Simple Foldability](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/) gives a deterministic linear decision algorithm in 1D. Time to answer yes/no cannot be fairly compared with time to certify a shortest sequence.
- [Akitaya et al., Complexity of Simple Folding of Mixed Orthogonal Crease Patterns](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf), section 3, explains the reflected assignment rule and why the shorter side can be discarded for fully assigned strips. Mixed assignments can change future constraints. The initial interval solver only accepts M and V.
- [Cardinal et al., Algorithmic Folding Complexity](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf), sections 1–2, optimizes precreasing with unfolding. It discusses layer limits and the logarithmic lower bound. Free unfolding changes the feasible set. Keep their results separate from [A1](experiments.md).
- [Simple Folding is Really Hard](https://erikdemaine.org/papers/SimpleFolds_JIP/) studies hardness for more general paper and crease patterns. Those hardness results do not transfer to our restricted objective.

## Still to establish

Search citing work for minimum all-layer folds without unfolding, optimal map folding, shortest paper folding sequences, string folding and reverse-complement interval algorithms. Check computational geometry proceedings, origami science proceedings, preprints, dissertations, author code and independent implementations. Identify which results cover equal spacing, arbitrary lengths and mixed signs. Track exact theorem statements and reproducibility separately. Do not label an older open problem current without checking later work. No matched external optimization implementation has yet been established.
