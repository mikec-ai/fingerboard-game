#!/bin/sh
# Stage the immutable law driver in a temporary tree. No writes to earlier
# studies. Every oracle module is checked in the same replay as its inputs.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
python3 -B "$here/check_audit.py" --stage "$work"

# Keep one new theorem per line. The inherited script supplies all 44
# earlier endpoints first. check_audit.py validates both lists in order.
sh "$work/breadth/law/verify.sh" \
    --require Crease.Law.Gate.oracle_scale \
    --require Crease.Law.Oracle.lane_number \
    --require Crease.Law.Oracle.Address.wire \
    --require Crease.Law.Oracle.Address.join_bijective \
    --require Crease.Law.Oracle.lane_compiler \
    --require Crease.Law.Oracle.lane_packed \
    --require Crease.Law.Oracle.packed \
    --require Crease.Law.Oracle.reconstruct \
    --require Crease.Law.Oracle.pooled_allowances \
    --require Crease.Law.Oracle.combine_books \
    --require Crease.Entropy.Breadth.Cover.exact_disjoint \
    --require Crease.Entropy.Breadth.Cover.supply \
    --require Crease.Law.Oracle.pooled_book \
    --require Crease.Law.Oracle.miss_count \
    --require Crease.Law.Oracle.slide_fee \
    --require Crease.Law.Oracle.tariff \
    --require Crease.Law.Oracle.compile \
    --require Crease.Law.Oracle.floor_price \
    --require Crease.Law.Oracle.upper \
    --require Crease.Law.Oracle.native_limit \
    --require Crease.Law.Oracle.joint_limits \
    --require Crease.Law.Oracle.factor \
    --require Crease.Entropy.Breadth.FairTape.oracle_dims \
    --require Crease.Law.Oracle.mixed_ratio \
    --require Crease.Law.Oracle.sharp_factor \
    --require Crease.Law.Oracle.joint_penalty \
    --require Crease.Law.Oracle.joint_path \
    --require Crease.Law.Oracle.joint_sharp "$@"
