#!/bin/bash
# One-command rerun (about 2-3 minutes).  ./run.sh long  adds n=13,14 (about 5 more minutes, ~6 GB).
cd "$(dirname "$0")"; mkdir -p out
{
echo "== controls on the paper's statements"; node controls.mjs
echo "== phase tables + lemma checks on every fold"
node tables.mjs some rays 10 10; node tables.mjs some finite 9 9; node tables.mjs all rays 15 15
echo "== abstract potential capacity"; node gk.mjs | tail -3
echo "== exact optima, all-unfold (columns n:opt)"
for cfg in "all rays uniform 1 15" "some rays uniform 1 12" "some rays pleat 1 12" "all finite uniform 1 11" "some finite uniform 1 11" "some finite pleat 1 11"; do
  set -- $cfg; node opt.mjs $1 $2 $3 $4 $5 > out/opt-$1-$2-$3.jsonl
  echo "$1-layers $2 $3: $(node -e 'console.log(require("fs").readFileSync(process.argv[1],"utf8").trim().split("\n").map(x=>JSON.parse(x)).map(l=>l.n+":"+l.opt).join(" "))' out/opt-$1-$2-$3.jsonl)"
done
echo "== reverse-unfold (exact) and general-unfold"
for cfg in "reverse some uniform 1 8" "reverse some pleat 1 8" "reverse all uniform 1 11" "unfold some uniform 1 10" "unfold some pleat 1 10" "unfold all uniform 1 11"; do
  set -- $cfg; echo "$1 $2-layers rays $3: $(node --max-old-space-size=8000 $1.mjs $2 rays $3 $4 $5 | node -e 'console.log(require("fs").readFileSync(0,"utf8").trim().split("\n").map(x=>JSON.parse(x)).map(l=>l.n+":"+l.opt).join(" "))')"
done
echo "== general-unfold witness, n=6"; node witness.mjs 6
if [ "$1" = long ]; then
  for cfg in "some rays uniform" "some rays pleat"; do set -- $cfg
    node --max-old-space-size=24000 opt.mjs $1 $2 $3 13 14 > out/big-$1-$2-$3.jsonl
    echo "$1-layers $2 $3: $(node -e 'console.log(require("fs").readFileSync(process.argv[1],"utf8").trim().split("\n").map(x=>JSON.parse(x)).map(l=>l.n+":"+l.opt).join(" "))' out/big-$1-$2-$3.jsonl)"; done
fi
} 2>&1 | tee out/run.log
