---
type: Research Note
title: Study 021 · Verifying the one-level Fourier estimate
generated:
  by: openai/codex
  at: '2026-12-14T21:50:11.760Z'
superbee_updated_by: openai/codex
---
# A clean check of the Fourier selection proof

14 December 2026 · [Study 021](../study-021.md) · [Quantifier review](review.md) · [Prior replay controls](../020/architecture.md)

The finite Fourier proof can use the pinned Mathlib environment directly. It needs none of the 95-module finite folding graph from Study 020. The check therefore reads only the flat Lean modules in `crease/balance`, using ordinary one-line imports to choose build order. The lead owns the final theorem names and release run.

From the research-lab root, use Lean 4.19.0 and a built Mathlib checkout at `c44e0c8ee63ca166450922a373c7409c5d26b00b`. Run

```sh
python3 -B crease/balance/verify.py --mathlib /path/to/mathlib4 \
  --require Crease.Balance.select --require Crease.Balance.delta_zero
```

Repeat `--require` for the final assembly and any other named checkpoints. These two checks alone do not certify the final quantifier order. All safe local declarations are checked whether or not explicitly named.

## What the verifier establishes

1. Resolve the pinned checkout's compiler and dependency paths after removing inherited Lean path overrides. Copy the source snapshot into a new temporary directory and rebuild the local files. The earlier compiled study modules stay outside that search path.
2. Read the compiled module headers. Require local theorem declarations at the requested names. Reject local axioms. Collect dependencies even for unprinted local declarations, allowing only propext, Classical.choice and Quot.sound. Identically named generated equation lemmas must agree on type, universe parameters and proof term.
3. Load a fresh kernel environment from the actual external Mathlib and standard imports. Reject any local module in that base. Replay the safe declarations and check that the original inventory appears there and was absent before replay.

External builds, the compiler and its kernel are trusted. The verifier excludes generated unsafe and partial helpers and does not serve as a sandbox for arbitrary Lean code. Checking an exact theorem still requires reading its hypotheses. The full infinite Fourier decay and dimension conclusions remain separate from this bounded task.

## Rehearsal and failure controls

An isolated copy of `Cyclic.lean` with SHA-256 `f944515d3be3ae585d30531dc29256bb05f2337baa52d434741d1884272bd65a` passed at the `Crease.Balance.delta_zero` checkpoint. The kernel replayed seven safe declarations including six theorem names. Only the three standard axioms appeared. Four explicit axiom reports alone would have missed generated or unprinted declarations.

A separate two-module arithmetic example passed with two named theorems and no axioms. Four changes in scratch each caused a rejection. Asking for the defining function as a theorem failed. An unprinted proof via sorryAx triggered a compiler warning and rejection. An unused local axiom failed the header walk. Finally a modified verifier omitted one theorem from the map sent to kernel replay but retained it in the inventory and axiom walk. The presence check rejected it despite clean axioms. This is why the inventory and replay map remain separate.
