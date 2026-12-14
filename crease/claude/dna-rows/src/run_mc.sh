#!/bin/sh
# usage: run_mc.sh OUTFILE NPROC "q L nsamples_per_job njobs" ...   (appends raw lines: q L n seed sumT sumT2)
here=$(cd "$(dirname "$0")/.." && pwd); out=$1; np=$2; shift 2
for spec in "$@"; do set -- $spec; q=$1; L=$2; n=$3; jobs=$4; s=1
  while [ $s -le $jobs ]; do echo "$q $L $n $s"; s=$((s+1)); done
done | xargs -P $np -L 1 "$here/bin/mc" >> "$out"
