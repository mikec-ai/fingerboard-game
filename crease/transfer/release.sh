#!/bin/sh
# Build from committed source and verify the extracted archive.
set -eu
cd "$(dirname "$0")/../.."
root=$PWD
out=${1:-/workspace}
mkdir -p "$out"
out=$(cd "$out" && pwd)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
name=Crease-015
kit="$temp/$name"
mkdir -p "$kit" "$temp/tex" "$temp/check"
git rev-parse HEAD >"$kit/REVISION"
git archive --format=tar HEAD -- crease/transfer crease/construction 'crease/reset/*.lean' >"$temp/snapshot.tar"
tar -C "$kit" -xf "$temp/snapshot.tar"
export PYTHONDONTWRITEBYTECODE=1
for study in construction transfer; do
  cd "$kit/crease/$study"
  mkdir "$temp/tex/$study"
  for run in 1 2; do
    pdflatex -halt-on-error -output-directory "$temp/tex/$study" note.tex >"$temp/pdf.log" ||
      { cat "$temp/pdf.log"; exit 1; }
  done
  grep 'Output written' "$temp/pdf.log"
  if grep -E 'Overfull|undefined references' "$temp/pdf.log"; then exit 1; fi
done
cp "$temp/tex/construction/note.pdf" "$kit/Study-014.pdf"
cp "$temp/tex/transfer/note.pdf" "$kit/Proof.pdf"
test "$(pdfinfo "$kit/Proof.pdf" | awk '/^Pages:/ {print $2}')" = 13
cp demo/strides.html "$kit/One-bad-byte.html"
cp demo/adjoint.html "$kit/Heat-in-reverse.html"
node bench.mjs >"$kit/Counts.csv"
node envelope.mjs >"$kit/Bounds.csv"
python3 -B adjoint_bench.py --repeats 1 >"$kit/Heat.json"
printf '%s\n' 'Read Proof.pdf first. Study-014.pdf supplies the earlier Grid construction.' \
  'Open either HTML file offline. Reproduction guide in crease/transfer/README.md.' \
  'Run the core suite with sh crease/transfer/verify.sh.' >"$kit/START.txt"
cd "$kit"
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >SHA256SUMS
cd "$temp"
zip -q -r "$name-bundle.zip" "$name"
unzip -q "$name-bundle.zip" -d check
cd "check/$name"
sha256sum -c SHA256SUMS --quiet
cd crease/transfer
TIPS_LONG=1 sh verify.sh
node --max-old-space-size=4096 wide-audit.mjs
node chunks-audit.mjs
node bench.mjs >"$temp/counts"
cmp "$temp/counts" ../../Counts.csv
node envelope.mjs >"$temp/bounds"
cmp "$temp/bounds" ../../Bounds.csv
node demo/pack.mjs
cmp demo/strides.html ../../One-bad-byte.html
cmp demo/adjoint.html ../../Heat-in-reverse.html
# Node resolves Playwright in the checkout. Test the offline extracted copies.
cmp demo/check.mjs "$root/crease/transfer/demo/check.mjs"
node "$root/crease/transfer/demo/check.mjs" "$PWD/../../One-bad-byte.html" "$PWD/../../Heat-in-reverse.html"
cd ../..
sha256sum -c SHA256SUMS --quiet
mkdir -p "$out/$name"
cp Proof.pdf Study-014.pdf One-bad-byte.html Heat-in-reverse.html Counts.csv Bounds.csv Heat.json "$out/$name/"
cp "$temp/$name-bundle.zip" "$out/"
echo "Verified $(cat REVISION)"
sha256sum "$out/$name-bundle.zip"
