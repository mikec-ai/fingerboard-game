---
type: Project Plan
title: Study 013 · The slanted ruler
generated:
  by: openai/codex
  at: '2026-12-14T04:18:05.365Z'
superbee_updated_by: openai/codex
---
# The slanted ruler

[Study](../study-013.md) · [Primary scans and construction](geometry-history.md) · [Separate full-reset viewer](demo.md)

Open crease/reset/history/guide.html directly. The page needs no service or asset download. Three midpoint folds create eight grid intervals on a separate sheet. Ask for fifths. At horizontal span 5/8, a unit edge reaches height √39/8 ≈ 0.781. Trim to ¾ height. Even the largest possible step fails. Keep the trim, switch to thirds and watch the edge fit by taking every second guide. Trying sevenths or eighths shows why a larger denominator can take less space.

## Historical boundary

I checked T. Sundara Row's 1893 Madras [title page](https://archive.org/download/geometricexerci00raogoog/geometricexerci00raogoog.pdf#page=5) and [chapter XII, §30, printed p. 71](https://archive.org/download/geometricexerci00raogoog/geometricexerci00raogoog.pdf#page=87) on the original scan. He divides a second edge by slanting it across perpendiculars on a sheet marked with equal segments. He requests an edge longer than the span. The pre-folded power-of-two grid, horizontal equality case, stride optimization and trim test are this study’s interpretation. There is no claim about ancient practice, origin or priority.

The count covers only preparing the guide. The construction leaves alignment, measuring, transferring and folding the workpiece uncharged. The drawing uses exact geometric relationships with floating-point display coordinates. No physical accuracy measurement is implied.

## Independent checks

Run node crease/reset/history/check.mjs from a checkout with Playwright and Chromium. An optional argument selects an extracted HTML file. A brute-force test tries all pairs of endpoints on the grid. For each intermediate fraction it checks divisibility of the linearly interpolated grid index by exact integer cross-products. It chooses the largest passing span, independently of the closed form in the viewer. The script verifies the displayed edge length, grid coordinates, divisions, projected tick spacing, optimal span, equality case, fit after trimming, control bounds, keyboard and touch actions and label clearance.

For 2 through 5 preparation folds, every denominator 2 through 2ᵏ passed. This gives 56 placements per viewport, each checked at both heights. Chromium ran offline at 320×720, 390×844, 844×390 and 1280×880. Inspected screenshots including the 31/32 near-end labels and the failing fifths example. A preliminary check compared browser SVGPoint float32 samples to full decimal coordinates too tightly. The current check tests the decimal path data within 1e−8 and the browser samples separately within 2e−5 SVG units. A label collision at 31/32 was fixed by reserving space for the selected endpoint.

SHA-256 of guide.html is 218b1f8379480079a012978e8b5c38d0e240bd8a813fe974c1c18c796153a6e7. SHA-256 of check.mjs is 77aab83e73dabe473484293643a6182c6539e438c36bc0de4bdeb8fbde015251.
