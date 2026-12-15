#!/bin/sh
# Reuse the checked Study 020 builder in isolation. Its dictionary theorem
# needs Mathlib. Supply --mathlib /path/to/mathlib4 at v4.19.0.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
src=$(dirname "$(dirname "$here")")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work"/entropy/mathlib "$work"/reset "$work"/referee "$work"/credits "$work"/signals
cp "$src"/reset/*.lean "$work"/reset/
cp "$src"/referee/Mass.lean "$work"/referee/
cp "$src"/credits/*.lean "$src"/credits/verify.py "$work"/credits/
cp "$src"/entropy/*.lean "$src"/entropy/verify.py "$work"/entropy/
cp "$src"/entropy/mathlib/*.lean "$here"/../Architecture.lean "$here"/*.lean "$work"/entropy/mathlib/
packet=signals/AllPacket.lean
if [ -f "$src/$packet" ]; then
    cp "$src/$packet" "$work/$packet"
else
    git -C "$src" show "345f0e377b729ca39ffd2ac99aefe4f2331d1237:crease/$packet" > "$work/$packet"
fi
python3 -B "$work"/entropy/verify.py \
    --require Crease.Entropy.Breadth.FairTape.both \
    --require Crease.Entropy.Breadth.FairTape.sharp \
    --require Crease.Entropy.Breadth.FairTape.mixed \
    --require Crease.Entropy.Breadth.fair_ergodic \
    --require Crease.Entropy.Breadth.common_lossy_price \
    --require Crease.Entropy.Breadth.native_penalty \
    --require Crease.Entropy.Breadth.fair_join_penalty_path \
    --require Crease.Entropy.Breadth.Cover.fixed_composition \
    --require Crease.Law.Relay.relay_lossy_limit \
    --require Crease.Law.Relay.native_limit \
    --require Crease.Law.Gate.lossy_lower \
    --require Crease.Law.Gate.information \
    --require Crease.Law.Gate.lower \
    --require Crease.Law.Gate.Version.fair \
    --require Crease.Law.Strip.low.bound \
    --require Crease.Entropy.Breadth.assembly_lossy_limit \
    --require Crease.Law.Strip.same_windows \
    --require Crease.Law.Strip.placement \
    --require Crease.Law.Strip.quarter \
    --require Crease.Law.Strip.low_exact \
    --require Crease.Law.Strip.late_exact \
    --require Crease.Law.Strip.seam_price \
    --require Crease.Law.Fair.rates \
    --require Crease.Law.Fair.block_penalty \
    --require Crease.Law.Pool.rate_factor \
    --require Crease.Law.Gate.Scale.realizable \
    --require Crease.Law.Gate.Scale.lower \
    --require Crease.Law.Gate.Scale.upper \
    --require Crease.Law.Relay.relay_rate \
    --require Crease.Law.Relay.lanes_rate \
    --require Crease.Entropy.Breadth.assembly_limit \
    --require Crease.Entropy.Breadth.assembly_lanes_limit \
    --require Crease.Entropy.Breadth.assembly_lossy_lower \
    --require Crease.Entropy.Breadth.relay_lossy_lower \
    --require Crease.Entropy.Breadth.shared_limit \
    --require Crease.Entropy.Breadth.paired_bills \
    --require Crease.Entropy.Breadth.exact_gap \
    --require Crease.Entropy.Breadth.Cover.optimizer_codebook \
    --require Crease.Law.Fair.unbounded_penalty \
    --require Crease.Law.Pool.sharp \
    --require Crease.Law.Strip.height_iff \
    --require Crease.Law.Strip.prefix_lower \
    --require Crease.Entropy.Breadth.dictionary_lower \
    --require Crease.Entropy.Breadth.covering_lower "$@"
