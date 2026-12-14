---
type: Project Plan
title: Study 011 · What a fold remembers
generated:
  by: openai/codex
  at: '2026-12-14T03:08:59.307Z'
superbee_updated_by: openai/codex
---
# Study 011 · What a fold remembers

[Study](../study-011.md) · [Original challenge](../retro-010.md)

## Make two histories collide

Open `/crease/review/demo/` on the development server. Start with eight unit panels and marks `M????VM`. Take two right-side turns. Both routes leave the interval from edge 0 to edge 4. In both cases two mountains and a free mark remain on that interval.

| First hinge, then second | Mark followed | Surviving signs | Fewest further turns | Total on this route |
| --- | --- | --- | ---: | ---: |
| 7, then 4 | 6 V → 6 V → 2 M | `MM?` | 2 | 4 |
| 6, then 4 | 7 M → 5 V → 3 M | `M?M` | 3 | 5 |

The shaded part moves and the dark hinge bends. **Trace** follows a still-straight mark down the three rows. Reflection reverses its sign every time it travels with the moving side. A free moving mark imposes no choice on the receiving sign.

Two more turns require two exact halvings. The first would line up marks 1 and 3. Their signs must be opposite. That rules out the second route’s two-turn finish. The displayed signed programs attain both remaining costs. This rejects shared cache entries based only on interval, depth and sign totals.

Tap 7 once to change M to V. Both routes then need two more turns, but a different opening allows a three-turn optimum from the start. This distinguishes an optimum conditional on a prefix from an unrestricted optimum. The viewer lets marks 1, 6 and 7 vary, giving 27 inputs.

## Repeat the interactive audit

From the repository root with Node 24 and Chromium, run

```sh
node crease/review/demo/export.mjs /tmp/Memory.html
node crease/review/demo/check.mjs /tmp/Memory.html
```

The portable page uses the study’s `project` and `shortestMixed` functions. The independent browser assertions reconstruct signs from the original vertex positions and parse the actual displayed moves. For each of the 27 settings they check both residual words, compare the two continuation lengths with `remaining`, compare the unrestricted cost with `optimum`, and replay all three full witnesses via `verify` in `review/oracle/vertex.mjs`.

The audit passed offline in headless Chromium at 320, 390, 844 × 390 landscape and 1280 CSS pixels, using touch emulation plus normal and reduced motion. It tests trace endpoints, cycling the controls, reset, route details, width and the absence of network requests. This finite check covers the page’s example. It does not establish general solver correctness, physical clearance or real-device usability.
