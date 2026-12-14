---
type: Project Plan
title: Crease · Study 010 archive and query contracts
generated:
  by: openai/codex
  at: '2026-12-14T02:30:38.370Z'
superbee_updated_by: openai/codex
---
# Study 010 · Keeping the cut query and release contracts stable

[Study](../study-010.md) · [Architecture](../architecture.md) · [Previous release](../009/architecture.md)

## What transfers

Use original panel boundaries `0 ≤ l < r ≤ n`. A slice keeps panels `[l,r)` and the marks strictly between those boundaries. Keep the Study 009 query conventions for feasibility, a contained blocker and exact counts. A blocker is inclusion-minimal. When several qualify, prefer the largest left boundary. A single panel is always feasible.

Use `mixed/model.ts` to validate positive widths and a homogeneous number or bigint representation. Geometry can reuse `radii` and `fits` from `mixed/linear.ts`. For fully assigned strips, compare results with `lab/cuts.mjs`. For partial assignments, test fresh decisions from `mixed/ordinal.ts` and keep a coordinate oracle independent of these shared helpers.

**Rejected shortcut.** Restricting the whole strip’s parity forest to retained marks gives a wrong answer. With gaps `[2,1,1,1,1,2]` and signs `?M?M?`, original marks 2 and 4 share a root and need opposite signs. Cut at boundaries 1 and 5. Both pins survive, yet the four equal panels support both completions of `M?M`. A fresh coordinate search returns 0 and 2 completions respectively. The old relation depended on the removed panels.

Reproduce the small check from the project root. Bit zero is the first mark and a set bit denotes M.

```sh
node --input-type=module <<'JS'
import { vertexMasks } from './crease/lab/vertex-masks.mjs'
for (const [gaps,pins] of [[[2,1,1,1,1,2],10],[[1,1,1,1],5]]) {
  const words = vertexMasks(gaps.length)(gaps)
  console.log(words.filter((ok,w)=>ok && (w & pins)===pins).length)
}
JS
```

## Archive boundary

Run `node --test crease/lab/release.test.mjs` during edits. On a trusted committed revision use the release tools documented in [Study 009](../009/architecture.md). Choose a new destination outside the checkout.

```sh
npm run crease:release -- --out /tmp/Crease-010 --commit HEAD
(cd /tmp/Crease-010 && sha256sum -c SHA256SUMS)
```

The driver inspects the actual exported zip after extraction. A frontier directory, a Frontier Lean source or a package command pointing into the directory activates the Study 010 requirements. Missing or empty study checks, viewer exporters, viewer checks or manuscripts abort before package installation. A genuine Study 009 archive retains its original targets. The release report records the selected checks and artifact plan, the source commit and the driver digest.

Study 010 adds `node crease/frontier/check.mjs` after the lab check, an offline `Crease-010.html` exercised by its own Chromium check, and a six-page `Crease-010.pdf`. Each paper gets a separate output directory for both TeX passes. Studies 008 and 010 both use `paper.tex`. Shared auxiliary or PDF files would contaminate the result.

A small future extraction could share the Vite inline-script bundling code among the three older viewers. Keep UI behavior checks local to each viewer. Before changing the exporters, verify a complete standalone build with external requests blocked and resolve the earlier mixed-only archive’s dependency on any shared files.

## Verification on 14 December 2026

Five release tests passed. The fixture deletes and empties each new entry point in turn. It also tests absence of the entire directory when just the script or proof remains. The old revision `c09dea01f238369f4dd8813867cb55ed4196b249` completed a separate clean release. All nine checksum entries verified, three viewers passed, and PDF page counts were 3, 8 and 8. The earlier underfull line on source line 258 of Study 008 remains advisory. After tightening validation for empty files and a leftover Lean source, the exported zip was extracted again and the selected plan still matched that successful run exactly. The integrated Study 010 release must use its own committed archive.

## Study 010 benchmark preflight

The sliding comparator runs `ordinal` on the parent first. This validates inputs once and settles every slice immediately on a feasible parent. On failure, advance the right boundary and move the left one only while the current slice fails. A removed panel cannot invalidate a feasible solution, so neither cursor retreats. Reuse the parent failure at the last boundary and accept one or two panels without search. Fewer than twice the number of panels in calls suffices, each doing linear work on its own slice. Gross panel count sums widths of the probed intervals **in panels**, including repeated visits. It does not estimate CPU instructions or compare directly to the candidate's join counts.

Shared code in `lab/windows.mjs` turns each boundary array into the same public query interface. The timed comparison includes preprocessing, validation, slicing, allocation and that interface. The mixed build uses its default setting, so it omits the optional completion-count structure. Outside the clock, hash every prefix's blocker, including null results. The last failing start and its first failing end determine every answer for that right boundary. Challenge the transition with queries immediately to each side and verify the total independently. The direct coordinate tests remain necessary because the shared interface could hide a common error.

The development harness used five paired families at 256, 1,024 and 4,096 panels. Equal and repaired inputs reward the parent shortcut. Nested heights extend 3,1,1,2,2,1,1,3 recursively. Pins at 1 and n/2+1 have the same required sign through mark n−1. The conflicting version fails only at the full strip. The blocked family places tall panels around a long odd interval. Alternating heights create short obstructions and bound the sliding total below six visits per panel on this family. Input SHA-256 was `380c15cc3241d067e9dc60834bd5f588d5bdaea3a57bd89c3fcd7ad579cb1227`.

Each method, family and size runs in a fresh Node process with warmup. Record all five raw elapsed times, their median and the process peak resident set, including warmup and verification. Three tests in `crease/frontier/baseline.test.mjs` passed. Preflight recomputed the deterministic fields for 15 paired rows and rejected a changed median. The parent shortcut beat the candidate on both equal and repaired inputs during development. A conflict only at the full parent can make a unit-step cursor do excessive work. The lead is testing exponential search as a stronger comparator. Use the final archived measurements and method description in [Study 010](../study-010.md) for any performance claim.
