---
type: Project Plan
title: Study 015 · Two experiments in transfer
generated:
  by: openai/codex
  at: '2026-12-14T05:16:38.447Z'
superbee_updated_by: openai/codex
---
# Two experiments in transfer

[Study 015](../study-015.md) · [Earlier visual tests](../014/demo.md) · [Recipe](../project.md) · [Heat solver](adjoint.md) · [Stride checker](strides.md)

## Protocol

Starting at source df9d6f7. Test exact last-writer auditing and reverse replay in two offline scientific examples. Use the real stride solver and schedules from the adjacent tracks. Keep the example data and interface separate from independent checks.

1. Three interleaved channels. At small sizes materialize the array and compare to the compressed answer. At 2^50 frames, show a single missing channel sample, an overwrite or an exterior address. Include a repair and a clean control.
2. Heated strip. On 32 time steps and 24 cells, compare restart, full history, the Study 014 traversal and binomial checkpointing. Show cumulative work as well as peak storage. A checkpoint tradeoff should preserve the physical computation.
3. Check both saved pages offline at phone, landscape and desktop widths. Reject any disagreement with a directly computed witness, a schedule count or a numerical state. Record assumptions, scope and a portable command before handoff.

## One bad byte

Open crease/transfer/demo/strides.html. A simulated spectral survey stores one provenance byte per band. The tag sequence A1 B2 C3 repeats every three bytes. Four workers divide the frames by frame number modulo four, so twelve regular writes of stride 12 cover the file. The 7-frame neighborhood inspects the instructions directly around the witness returned by the embedded checker. All addresses are exact integers and start at zero.

- Keep the initial 2^60 frames. Byte 3,458,764,513,820,540,911 had B2 from instruction 8 before instruction 13 replaced it with 00. Repair adds a final singleton. The same audit now verifies 3,458,764,513,820,540,928 virtual bytes.
- Switch to Skip and enter a different frame or use the boundary controls. Its responsible progression is split on either side of the omitted address. In Past end the extra write falls outside the target. It must be removed. Painting over it cannot restore validity.
- The file is synthetic and the checker receives a list of writes. No physical multi-exabyte file exists. A successful check establishes coverage and final tag values under this representation. It says nothing about measurements in a real survey or the time needed to read such a file.

## Heat in reverse

Open crease/transfer/demo/adjoint.html. The displayed heat map shows the 32 input states on the forward path. Play moves the cursor backward through those inputs. Green ticks mark retained checkpoints. The counters report cumulative forward work at each reverse step. Storage counts retained primal states, including time zero when saved. One checkpoint is 24 double precision temperatures, 192 bytes. Working buffers and teaching traces are excluded.

| Schedule | Peak saves | Total forward calls | Recomputed calls |
|---|---|---|---|
| Full history | 31 | 32 | 0 |
| Study 014 slots | 5 | 81 | 49 |
| Binomial | 5 | 69 | 37 |
| Restart | 1 | 497 | 465 |

Select the 5-save binomial schedule. It beats the folding traversal by 12 forward calls at matched storage on this problem. At 2, 3, 4 and 8 allowed saves it uses 141, 94, 76 and 55 calls. All runs have the same baseline loss and gradient. These are work counts, independent of browser performance. Temperature, time and heater values are dimensionless.

Select **Try the strongest gradient**. The largest absolute derivative points to heater 11, indexed from zero. Lower it by 0.10. The first-order estimate is 0.00360314 and a fresh solve gives 0.00360612 from a baseline of 0.00372408. That change ranked first among the 48 single-heater changes of ±0.10 in this case. The ranking is an additional diagnostic and carries no claim of optimality among other changes. It runs fresh forward solves outside the counters. The baseline reverse traces come from the Python solver using the actual schedule callbacks.

## Verification

From the repository root with Node, Python 3, Playwright and Chromium available, run the following. The first command rebuilds the two embedded experiments. The second checks the existing pages without rebuilding them. To test extracted copies, pass the stride HTML path and adjoint HTML path in that order after check.mjs. CHROMIUM overrides /usr/bin/chromium.

~~~sh
node crease/transfer/demo/pack.mjs
node crease/transfer/demo/check.mjs
~~~

On 14 December 2026 the original pages and renamed saved copies passed in offline Chromium using setContent. The checks covered 320×720, 390×844, 844×390 and 1280×880. Inspected screenshots on phone, landscape and desktop layouts. No network requests. No physical devices.

- Each width exercised 660 byte-audit states. On 32 frames the harness observed the actual calls to the embedded library, explicitly applied all writes to a 96-byte array with three extra guards and checked all 390 damaged and repaired cases. Larger cases at 2^24, 2^50 and 2^60 frames included both ends and neighboring midpoint addresses. Every case compared the whole 21-byte visible window and the exact witness and writer.
- Each width exercised 256 reverse views across eight schedule settings and 72 numerical trials. The test compared the payload to fresh CLI output and checked active time, held checkpoints, work, storage, numerical states, heater loss changes, autonomous playback and prediction ranking. A separate stencil and central difference with step 10^−5 checked all 24 gradient entries to absolute error below 10^−11.
- The checker also requires that the embedded library text and shared styles match the corresponding source. Regenerate after editing either solver. Retain the earlier schedules as controls if adding another planner.

SHA-256 at handoff.

~~~
3e7967634bd47d21d783bc66bb161f048458be3ff3a5bb1dfab3248cf2ae3aaa  crease/transfer/demo/adjoint.html
71ffef60fb6d84977333a927f96af0d9ca4f1caf408519934b411e71dbccefc4  crease/transfer/demo/check.mjs
9cce174bc0ac3eaad057e55756923ca957d673d32c5be6d7074cb765a4ef1c65  crease/transfer/demo/pack.mjs
cb2840d901fae8ff0edb1f709be671e003ed9d931f9cef3621fa2b4ab45c838c  crease/transfer/demo/strides.html
c782bd5bc6ec268c9af274191d6ac2f3aef2a6511ca0a47d4153d7b209491f36  crease/transfer/demo/theme.css
~~~
