#!/bin/sh
# Direct (explicit-strip, C) simulation versus the symbolic checker on forced-wide transcripts.
cd "$(dirname "$0")"
T=${TMPDIR:-/tmp}/grid-referee-$$.bin
cc -O3 -o direct direct.c -lpthread || exit 1
run() { node --max-old-space-size=20000 dump.mjs $1 $2 $3 $4 "$T" $5; ./direct "$T" ${THREADS:-12}; }
run 1048575 wide M uniform
run 1048575 wide M uniform hinge
if [ "$LONG" = 1 ]; then
  run 1048575 wide V pleat; run 1048575 wide M uniform drop; run 1048575 wide M uniform sense
  run 1500000 wide M uniform; run 2097151 wide M uniform; run 4194303 wide M pleat; run 3000001 default V uniform
fi
rm -f "$T"
