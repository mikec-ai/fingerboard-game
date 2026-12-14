#!/bin/sh
# Call from anywhere, using absolute paths for data and output.
set -eu
unset PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
cd "$(dirname "$0")"
src=${1:?Supply the path to the UCI ZIP}
out=${2:?Supply a new output directory}
mode=${3:-train}
device=${DEVICE:-cpu}
mkdir -p "$out"
if [ -e "$out/levels.csv" ] || [ -e "$out/frames.npz" ]; then
    echo 'Choose an empty results directory.' >&2
    exit 2
fi
if [ "$mode" = train ]; then
    net="$out/model"
    python3 -B train.py "$net" --device "$device"
else
    net="$mode"
fi
python3 -B dataset.py "$src" "$out"
python3 -B evaluate.py "$out" "$net" --device "$device"
python3 -B results.py "$out" "$out"
python3 -B exploratory.py "$out"
python3 -B holdout.py "$src" "$out"
