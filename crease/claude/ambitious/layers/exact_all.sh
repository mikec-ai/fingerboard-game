#!/bin/sh
# Exhaustive K-capped tables (item 3).  usage: sh exact_all.sh MAXN [threads] [--fresh]
# Appends one JSON line per table to data/exactK.log and writes data/F*_<n>.bin (one byte per word).
# A table whose .bin already exists is skipped unless --fresh is given.
# Sizes: n = 16 needs 43 MB and well under a minute per table on 8 idle cores; n = 17 about 3x that.
cd "$(dirname "$0")"; MAXN=${1:-14}; TH=${2:-8}
cc -O2 -o exactK exactK.c -lpthread
mkdir -p data
[ "$3" = "--fresh" ] && rm -f data/F*_*.bin data/exactK.log
one() { # n variant K T file
  [ -f "$5" ] || ./exactK $1 $2 $3 $4 "$5" $TH >> data/exactK.log
}
n=1
while [ $n -le $MAXN ]; do
  for K in 2 4 6 8 99; do
    one $n carried $K 0 data/FK_carried_K${K}_$n.bin
    one $n strict  $K 0 data/FK_strict_K${K}_$n.bin
  done
  for T in 4 6 8 12 16; do   # thickness caps (crease cap off)
    one $n carried 99 $T data/FT_carried_T${T}_$n.bin
  done
  n=$((n+1))
done
