#!/bin/sh
# Replays every number in the invent report. Needs python3 + numpy, xz (python lzma), zstd CLI.
# The exact tables are read from ../../fold-compress/data; APC1 baseline is read (not copied) from
# the fingerboard-game-signals checkout and is skipped if absent.
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
python3 encoder_exact.py                       # E1a exact n<=18, ~1 min
python3 layercap.py                            # E2 exact per-site cost under a layer cap
python3 dilation.py                            # E3 detector vs oracle strides, ~1 min
T=${TMPDIR:-/tmp}
for a in "1023 64" "1023 128" "1023 256" "4095 64" "4095 128" "4095 256"; do
  set -- $a; DUMP="$T/track_$1_$2.npy" python3 encoder_search.py $1 $2 6000 1 &
done
CAP=16 python3 encoder_search.py 1023 256 8000 1 &
CAP=16 python3 encoder_search.py 4095 512 8000 1 &
wait
python3 encoder_distance.py "$T/track_1023_128.npy"
python3 encoder_distance.py "$T/track_1023_256.npy"
# optional, slow (~15 min): python3 encoder_search.py 16383 512 8000 1
