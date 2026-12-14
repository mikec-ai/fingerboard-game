#!/bin/sh
# One-command rerun (about 2-3 minutes on 16 cores).  `sh run.sh long` also
# recomputes n=13,14 (about 10 more minutes).
cd "$(dirname "$0")" || exit 1
set -e
node validate.mjs
node table.mjs 1 12
[ "$1" = long ] && node table.mjs 13 14
node analyze.mjs
node lb.mjs
node onechange.mjs
node extremal.mjs
node replay.mjs
node ratio.mjs
node fam3.mjs
node spacing.mjs
node loop.mjs
node hardness_attempt.mjs
