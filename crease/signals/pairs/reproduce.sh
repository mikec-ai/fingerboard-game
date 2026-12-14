#!/bin/sh
set -eu
unset PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
cd "$(dirname "$0")"
mode=${1:-check}
case "$mode" in
  check|rescore|train) ;;
  *) echo "Usage: sh reproduce.sh [check|rescore|train] [new-directory]" >&2; exit 2 ;;
esac
out=${2:-$(mktemp -d)}
mkdir -p "$out"
out=$(cd "$out" && pwd)
run="$out/run"
mkdir "$run"
echo "Results in $run"
device=${DEVICE:-cpu}
python3 -B make_pairs.py "$run"
if [ "$mode" = train ]; then
  net="$out/nets"
  alt="$out/alt"
  python3 -B models.py "$net" --arch rotary --device "$device"
  python3 -B models.py "$net" --arch gru --device cpu
else
  net=reference/nets
  alt=reference/alt
  python3 -B - <<'PY'
from pathlib import Path
from hashlib import sha256
import torch
from models import load
torch.set_num_threads(2)
for line in Path("sha256.txt").read_text().splitlines():
    digest, name = line.split()
    assert sha256(Path(name).read_bytes()).hexdigest()==digest, name
for dirname,arch in [("nets","gru"),("nets","rotary"),("alt","rotary")]:
    for seed in (41,73):
        load(Path("reference")/dirname,arch,seed)
print("Reference files and six CPU prefix checks passed")
PY
fi
if [ "$mode" = check ]; then
  cp reference/run/* "$run"
  python3 -B doubles.py "$run" "$net" "$alt" --summarize
else
  python3 -B archives.py "$run" "${WORKERS:-3}"
  python3 -B predict.py "$run"
  python3 -B predict.py "$run" --arch rotary --device "$device" --weights "$net"
  python3 -B predict.py "$run" --arch gru --device cpu --weights "$net"
  if [ "$mode" = train ]; then
    python3 -B doubles.py "$run" "$net" "$alt" --device "$device"
  else
    python3 -B doubles.py "$run" "$net" "$alt" --device "$device" --reuse
  fi
fi
python3 -B analyze.py "$run" "$net"
python3 -B check_pairs.py "$run" "$net"
if [ "$mode" = check ]; then
  for file in summary.csv sensitivity.csv doubles.csv interaction.json; do
    cmp "$run/$file" "$file"
  done
  echo "Reconstructed all four published tables"
fi
