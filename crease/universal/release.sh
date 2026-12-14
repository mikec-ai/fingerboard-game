#!/bin/sh
# Seal a committed revision. All paper, compiler and replay checks run
# against a fresh checkout of that revision or the unpacked archive.
set -eu
cd "$(dirname "$0")/../.."
root=$PWD
out=${1:-/workspace}
mkdir -p "$out"
out=$(cd "$out" && pwd)
name=Crease-016
tmp=$(mktemp -d)
worker=
cleanup() {
  if [ -n "$worker" ]; then kill "$worker" 2>/dev/null || true; fi
  rm -rf "$tmp"
}
trap cleanup EXIT
kit="$tmp/$name"
mkdir -p "$kit" "$tmp/tex" "$tmp/check"
git rev-parse HEAD >"$kit/REVISION"
git archive --format=tar HEAD -- crease/universal crease/transfer crease/construction 'crease/reset/*.lean' >"$tmp/src.tar"
tar -C "$kit" -xf "$tmp/src.tar"
export PYTHONDONTWRITEBYTECODE=1
paper(){
  cd "$kit/crease/$1"
  mkdir "$tmp/tex/$3"
  for run in 1 2; do
    pdflatex -halt-on-error -output-directory "$tmp/tex/$3" "$2.tex" >"$tmp/pdf.log" ||
      { tail -50 "$tmp/pdf.log"; exit 1; }
  done
  grep 'Output written' "$tmp/pdf.log"
  if grep -E 'Overfull|undefined references|multiply defined' "$tmp/pdf.log"; then exit 1; fi
  cp "$tmp/tex/$3/$2.pdf" "$kit/$3.pdf"
  if [ -n "${4:-}" ]; then
    test "$(pdfinfo "$kit/$3.pdf" | awk '/^Pages:/ {print $2}')" = "$4"
  fi
}
paper construction note Study-014
paper transfer note Study-015 14
paper universal note Proof 25
paper universal weighted Checkpoints 7
node demo/build.mjs "$kit/Last-fold.html"
node bench.mjs >"$kit/Counts.csv"
node weighted-pebble.mjs >"$kit/Pebble.csv"
python3 -B weighted_bench.py --repeats 5 >"$kit/Gradients.json"
printf '%s\n' 'Open Last-fold.html offline. Try the highlighted repair, then flip mark 5.' \
  'Proof.pdf is the main paper. Checkpoints.pdf explores weighted reverse differentiation.' \
  'Reproduce with sh crease/universal/verify.sh --stress. See crease/universal/README.md.' \
  'The earlier papers are included for context. Fresh timings in Gradients.json vary by run.' >"$kit/START.txt"
cd "$kit"
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >SHA256SUMS
cd "$tmp"
zip -q -r "$name-bundle.zip" "$name"
unzip -q "$name-bundle.zip" -d check
cd "check/$name"
sha256sum -c SHA256SUMS --quiet
cd crease/universal
node --max-old-space-size=2048 ../construction/grid-large.mjs 20 22 44 50 >"$tmp/Grid.jsonl" &
worker=$!
sh verify.sh
wait "$worker"
worker=
cat "$tmp/Grid.jsonl"
node bench.mjs >"$tmp/counts"
cmp "$tmp/counts" ../../Counts.csv
node weighted-pebble.mjs >"$tmp/pebble"
cmp "$tmp/pebble" ../../Pebble.csv
node demo/build.mjs "$tmp/demo.html"
cmp "$tmp/demo.html" ../../Last-fold.html
# Resolve Playwright in the checkout, feed it only the extracted page.
cmp demo/check.mjs "$root/crease/universal/demo/check.mjs"
node "$root/crease/universal/demo/check.mjs" "$PWD/../../Last-fold.html"
cd ../..
sha256sum -c SHA256SUMS --quiet
mkdir -p "$out/$name"
cp Proof.pdf Checkpoints.pdf Last-fold.html Counts.csv Gradients.json Pebble.csv "$tmp/Grid.jsonl" "$out/$name/"
cp "$tmp/$name-bundle.zip" "$out/"
echo "Verified $(cat REVISION)"
sha256sum "$out/$name-bundle.zip"
