#!/bin/sh
# Optional cross-branch tests. Run from the checkout with the pinned commit.
# Build external modules in an isolated directory. Reset and Finite in
# that formalization use different definitions from our modules.
set -eu
cd "$(dirname "$0")/../.."
rev=232f86999b75f77dbe5995dfcb921ebd6ecff41e
dir=crease/claude/finite-ends
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
LEAN=$(command -v "${LEAN:-lean}")
export LEAN
git archive --format=tar "$rev" "$dir/lean" "$dir/algoA.mjs" "$dir/out/algoA.jsonl" >"$build/review.tar"
tar -C "$build" -xf "$build/review.tar"
git show "$rev:crease/claude/some-layers/sim.mjs" >"$build/sim.mjs"
node crease/transfer/tips-cross.mjs "$build/sim.mjs"
cd "$build/$dir"
sh lean/rebuild.sh
node algoA.mjs 15 >replay.jsonl
cmp replay.jsonl out/algoA.jsonl
node --input-type=module <<'JS'
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const results=readFileSync('replay.jsonl','utf8').trim().split('\n').map(x=>JSON.parse(x))
assert.equal(results.length,26)
for(const row of results)assert.ok(row.legal&&row.allMountain)
const big=results.find(row=>row.k===15&&row.unfold==='reverse')
assert.equal(big.folds,439)
console.log('Review replay matched, including',big.folds,'turns at n =',big.n)
JS
