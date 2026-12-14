---
type: Project Plan
title: Crease · Study 009 release from clean archive
generated:
  by: openai/codex
  at: '2026-12-14T02:14:21.191Z'
superbee_updated_by: openai/codex
---
# Study 009 · Release from a clean source archive

[Study](../study-009.md) · [Architecture](../architecture.md) · [Reproduction kit](../008/architecture.md)

Keep fast feedback separate from release evidence. Use `node crease/lab/check.mjs` during iteration. At a release boundary, run the following from the repository root on Linux with Node 24, npm, Git, unzip, Lean 4.19.0, Chromium, pdflatex and pdfinfo installed. Use a trusted committed revision containing the Study 009 runner. The destination's parent must exist and the destination itself must be new.

```sh
LEAN=/tmp/crease-lean/lean-4.19.0-linux/bin/lean node crease/lab/release.mjs --out /workspace/Crease-009 --commit HEAD
(cd /workspace/Crease-009 && sha256sum -c SHA256SUMS)
```

Omit `--commit` for HEAD. Set `LEAN` to the local executable or omit it when lean is on PATH. `CHROMIUM` defaults to /usr/bin/chromium. All commands run locally. This driver does not publish.

## Release contract

- Resolve the revision to a commit. Record its hash and the driver hash separately. Pack all of `crease/`, both package manifests and the root TypeScript config into `Crease-source.zip`. Extract that actual archive for testing. This includes dependencies outside the mixed directory such as the common pattern generator.
- Install from the lockfile offline, retrying with normal npm access only on a cache miss. Run A1 tests, census and Lean checks, the mixed reproduction kit including Lean, then the new study check. Export the three self-contained pages and exercise those exact files in Chromium. Route screenshots to scratch space.
- Build all three TeX documents twice. On the final pass, reject warnings, missing glyphs, overfull boxes or unexpected lengths. The Study 007 note has three pages and the Study 008 and 009 papers each have eight. Record underfull spacing separately for review.
- Inspect `report.json` for the source identity, statuses, timings and page checks. `release.log` contains command output. A failed check exits nonzero and no checksum list is issued. Keep the failed directory for diagnosis. A successful build includes SHA-256 checksums of its archive, three pages, three PDFs, log and report. Different run times and paths can change the report and log.

## Preflight evidence

On 14 December 2026 `node --test crease/lab/release.test.mjs` rejected unsafe destinations, existing outputs, symlinked paths into the checkout, wrong page counts, warnings, missing characters and horizontal or vertical overflow. An actual pre-009 commit (2686b6f) exited 1 after extraction, correctly reporting the absent study check. The old source cannot silently stand in for a release.

A separate rehearsal with that source plus the temporary screenshot destination change passed 21 A1 tests, 23 mixed tests, the frozen censuses, the 15 benchmark rows, all three earlier Lean checks and both standalone Chromium checks. Both PDFs passed the two-pass audit. A pre-existing underfull line at paper.tex line 258 was recorded as advisory. This rehearsal does not establish the integrated Study 009 result. The lead owns that run after the new checks and source are committed.

## Counterexamples while editing a planner

A candidate is a synchronous function of one nonempty M/V word. Return its complete world-space moves as an array or in a `moves` field. Call `falsify(solve, {small, trials, max, seed, pattern})` from `crease/lab/falsify.mjs`, or run a trusted local module directly.

```sh
node crease/lab/falsify.mjs
node crease/lab/falsify.mjs --solver ./crease/lab/dyadic.mjs#dyadic --small 8 --trials 384 --max 512 --seed 1234
node crease/lab/falsify.mjs --solver greedy --pattern MMMMMVVM
node --test crease/lab/falsify.test.mjs
```

The default run tests sparse on 510 inputs of length 1–8 by geometric breadth-first search and 96 seeded larger inputs through 256 by quadratic comparison. The larger inputs include reversed, punctured and reverse-complement runs. Validate each candidate trace independently before accepting its cost. The seed defaults to 817223. Use `--trials 0` for exhaustive cases only or `--small 0` for quadratic checks only. Raising the exhaustive cutoff is expensive.

Exit 0 records agreement on the sample. Exit 1 reports the first exception, invalid witness or wrong cost and reduces the word by deleting blocks, ending with every single deletion tested. The minimum is local to that failure class. Replay the JSON `pattern` with the same solver and cutoff. Exit 2 signals a harness or configuration error.

During development both sparse and dyadic passed 894 cases at seed 1234 with the settings above. The greedy control failed at case 133 on `MMMMVVM`, using five legal moves where four suffice. Starting with `MMMMMVVM` shrank to the same trap. Seven harness tests passed, including a forged trace of optimal length. These trials do not establish a theorem. Preserve the independent oracle and replay logic when extending the planners.
