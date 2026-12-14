#!/bin/sh
set -eu
kit=$(CDPATH='' cd "$(dirname "$0")" && pwd)
mathlib=$(CDPATH='' cd "${1:?Path to the built Mathlib v4.19.0 checkout}" && pwd)
dest=${2:?Provide a new directory to receive the replay reports}
test ! -e "$dest" || { echo 'Please use a fresh output directory.' >&2; exit 1; }
exec python3 -B "$kit/crease/entropy/verify.py" --mathlib "$mathlib" --output "$dest" \
    --require Crease.Entropy.source_law --require Crease.Entropy.block_entropy_limit \
    --require Crease.Entropy.entropy_rate --require Crease.Entropy.entropy_rate_bits \
    --require Crease.Entropy.almost_lower --require Crease.Entropy.almost_upper \
    --require Crease.Entropy.sliding --require Crease.Entropy.count_cheap \
    --require Crease.Entropy.Independent.primitive --require Crease.Entropy.turns_le_iff_legal \
    --require Crease.Entropy.Alternating.zero_limit --require Crease.Entropy.Alternating.stride_two \
    --require Crease.Entropy.strict_lower --require Crease.Entropy.fair_limit \
    --require Crease.Entropy.Referee.expanded
