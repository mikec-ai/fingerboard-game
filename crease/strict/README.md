# Study 017 · Folding by the golden ratio

[Proof](note.tex) · [Additional results](supplement.tex) · [Research log and review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-017.md)

Starting from blank paper on the integer line, fold a whole side at a time. A complete return to flat is free and leaves the latest sign at each mark. Keep all bends inside 1 through n. Even if old folded tips are forbidden at subsequent hinges within a phase, the optimal number of paid turns for a uniform or alternating target is Θ(log²(n+1)). The draft proves this for all lengths. The exact optimum and the leading constant remain open.

The construction reserves sites for later repairs according to a golden-ratio rotation. Two endings of a sequence of Fibonacci gaps together reach every needed neighborhood. Their final folds put unwanted signs only at reserved sites. In Golden.html try changing the final gap from 3 to 4. Backwards.html explores the cost of working back from a finished strip.

## Using the compiler

From the repository root or the root of the extracted bundle, use Node 24 in module mode.

```js
import {compile} from './crease/strict/compile.mjs'
for (const phase of compile(5001, 'MV', {policy: 'order'})) {
  // Return to flat before each array of world turns.
  console.log(phase)
}
```

Use 0 ≤ n ≤ 2^50 and a nonempty motif of M and V repeated from site 1. With the default policy, if both the odd and even subsequences contain both signs, Study 016's Anchor compiler gives Θ(log² n / log log n) turns for a fixed motif. Otherwise the new construction gives Θ(log² n), directly or after lifting separate residue classes. The order statements refer to turns as n grows, with fixed motif, regardless of the implementation limit.

For smaller counts at tested sizes, use `policy: 'practical'`. Uniform and alternating targets take the cheaper of Packet and Coupled. Other motifs use the prior practical Anchor route. There is no shortest-program guarantee. Counts.csv keeps all measured wins and losses, including the large overhead of the asymptotic construction.

## Reproduction

For the core checks use Node 24, Python 3 and the standard Lean 4.19.0 distribution. Put lean on PATH or set LEAN to the executable. No npm install is needed for these commands.

```sh
sh crease/strict/verify.sh
node crease/strict/bench.mjs > Counts.csv
node crease/strict/support-bench.mjs > Support.csv
node crease/strict/golden/build.mjs /tmp/Golden.html
node crease/strict/demo/build.mjs /tmp/Backwards.html
```

Lean verifies the geometric core including the two endings, strictness, signs, exterior bounds and density, plus a separate growth obstruction. The rotation windows, all-length schedule and asymptotic accounting are written proofs. The proof is for a mathematical reset model. It gives no physical layer-order or thickness guarantee.

- `fib.audit.mjs` compares actual Lean exports against independent JS replay after the Lean build.
- `referee-fibonacci.test.mjs` challenges coverage, translations and tip contacts point by point on finite instances.
- `window-audit.mjs` checks the emitted large programs using integer floor sums and the geometric lemmas. It does not expand every material site.
- `verify.sh` also runs the inherited proof and replay checks. The new files use the existing turn representation.

From a full checkout with the project's Playwright and Chromium installed, verify the standalone viewers.

```sh
node crease/strict/golden/check.mjs /tmp/Golden.html
node crease/strict/demo/check.mjs /tmp/Backwards.html
```

To regenerate the entire bundle from committed HEAD, run `sh crease/strict/release.sh /tmp/out` in the checkout. This additionally needs Git, zip, unzip, sha256sum, pdfinfo and a pdfLaTeX installation with the fonts and packages used in the three papers (including TikZ, Palatino and microtype). It rebuilds and checks the extracted archive before copying results into the output directory.
