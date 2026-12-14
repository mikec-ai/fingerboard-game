---
type: Research Note
title: Study 021 · Fourier phases at child endpoints
generated:
  by: openai/codex
  at: '2026-12-14T21:51:34.028Z'
superbee_updated_by: openai/codex
---
# Exact Fourier phases at child endpoints

14 December 2026 · [Study 021](../study-021.md) · [Cyclic averages](cyclic.md) · [Earlier hand proof](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex)

At level n, suppose P is the cumulative number of grid cells and M is the number of new subdivisions. Put Q = PM. The child with local digit a in parent cell p has left endpoint (pM+a)/Q. The parent list may contain duplicates. No distinctness assumption enters the estimates for a single probe.

## What Lean checked

In `crease/balance/Wave.lean` the namespace is `Crease.Balance`. For the frequency variable x and the endpoint u above, `wave_character` identifies the complex exponential exp(−2πiux) exactly as a cosine probe plus i times a sine probe. The Bool selectors are false and true respectively. The following facts apply to each component.

* `wave_bound` bounds its absolute value by one.
* `wave_period` gives period Q. Adding Q to x subtracts pM+a complete turns from the argument.
* `wave_lip` gives Lipschitz constant 2π because 0 ≤ u < 1. Taking the difference of the two endpoint averages therefore gives 4π. This is a frequency estimate before the uniform-cell smoothing factor.
* `chord` proves ‖exp(it)−1‖ ≤ |t| for every real t, via the squared norm and half-angle identity. Both analytic bounds use a short proof of |sin t| ≤ |t| from the Taylor remainder available with the basic trigonometry imports.

All five statements compiled with Lean 4.19.0 and Mathlib c44e0c8. Each reported only propext, Classical.choice and Quot.sound. The lead owns the fresh integrated replay. These facts cover finite-grid probes and the chord inequality. They do not assert a limiting Fourier decay rate or a Salem dimension.

## Independent sign and period control

For P=1, M=4 and child 1, the endpoint is 1/4. At frequency 1 the complex character is −i, and at 5 the imaginary part is again −1. Period 1 would force the values at 0 and 1 to agree. The following separate check against the compiled public interface passed and explicitly rejects that shorter period.

```lean
import Wave
namespace Crease.Balance
open Real
private def labels : Fin 1 → Fin 1 := fun _ => 0
theorem quarter : wave labels 0 (1:Fin 4) true 1 = -1 ∧
    wave labels 0 (1:Fin 4) false 1 = 0 ∧
    wave labels 0 (1:Fin 4) true 5 = -1 ∧
    ¬Function.Periodic (wave labels 0 (1:Fin 4) true) 1 := by
  have h : wave labels 0 (1:Fin 4) true 1 = -1 ∧
      wave labels 0 (1:Fin 4) false 1 = 0 := by
    have one := wave_character labels 0 (1:Fin 4) 1
    have r := congrArg Complex.re one
    have i := congrArg Complex.im one
    rw [Complex.exp_ofReal_mul_I_im] at i
    rw [Complex.exp_ofReal_mul_I_re] at r
    have l : (labels 0).val = 0 := rfl
    norm_num [l] at i r
    rw [show 2 * π * (1 / 4) = π/2 by ring] at i r
    constructor
    · simpa using i.symm
    · simpa using r.symm
  refine ⟨h.1,h.2,?_,?_⟩
  · have h5 := wave_period labels 0 (1:Fin 4) true 1
    norm_num at h5
    exact h5.trans h.1
  · intro hp
    have fail := hp 0
    rw [zero_add, h.1] at fail
    have h0 : wave labels 0 (1:Fin 4) true 0 = 0 := by simp [wave]
    rw [h0] at fail
    norm_num at fail
#print axioms quarter
end Crease.Balance

```
