#!/bin/sh
# Build from pinned source, check an extracted copy, publish files locally.
set -eu
cd "$(dirname "$0")/../.."
root=$PWD
dest=${1:-/workspace}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
name=Crease-018
kit=$tmp/$name
mkdir -p "$kit" "$tmp/tex"
export PYTHONDONTWRITEBYTECODE=1
git rev-parse HEAD >"$kit/REVISION"
git rev-parse 345f0e377b729ca39ffd2ac99aefe4f2331d1237 >>"$kit/REVISION"
git rev-parse f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd >>"$kit/REVISION"
git archive HEAD -- crease/referee >"$tmp/src.tar"
tar -C "$kit" -xf "$tmp/src.tar"
git archive 345f0e377b729ca39ffd2ac99aefe4f2331d1237 -- crease/signals >"$tmp/base.tar"
tar -C "$kit" -xf "$tmp/base.tar"
git show f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd:crease/signals/referee.md >"$kit/Signals-sharp.md"
cd "$kit/crease/referee"
for run in 1 2; do
  pdflatex -halt-on-error -output-directory "$tmp/tex" proof.tex > "$tmp/build.log"
done
if grep -E 'Overfull|undefined references|multiply defined' "$tmp/build.log"; then exit 1; fi
cp "$tmp/tex/proof.pdf" "$kit/Proof.pdf"
pdfinfo "$kit/Proof.pdf" | grep -E '^Pages: +8$'
python3 -B viewer.py "$kit/Folds.html"
cd "$kit"
printf '%s\n' 'Open Folds.html offline, then see Proof.pdf and crease/referee/README.md.' \
  'Reproduce with sh crease/referee/verify.sh using Python 3.11+ and Lean 4.19.0.' \
  'REVISION lists the review, frozen original code and later sharp proposal, in order.' >START.txt
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >SHA256SUMS
cd "$tmp"
zip -q -r "$name-bundle.zip" "$name"
unzip -q "$name-bundle.zip" -d check
cd "check/$name"
sha256sum --quiet -c SHA256SUMS
cmp crease/referee/browser.mjs "$root/crease/referee/browser.mjs"
node "$root/crease/referee/browser.mjs" Folds.html
python3 -B crease/referee/viewer.py "$tmp/replayed.html"
cmp Folds.html "$tmp/replayed.html"
sh crease/referee/verify.sh
sha256sum --quiet -c SHA256SUMS
mkdir -p "$dest/$name"
cp Proof.pdf Folds.html "$dest/$name/"
cp "$tmp/$name-bundle.zip" "$dest/"
cat REVISION
sha256sum "$dest/$name-bundle.zip"
