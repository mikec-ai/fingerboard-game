#!/bin/sh
# Use Study 025's actual verifier and its independent kernel environment.
# The scratch directory isolates this import graph from the earlier studies.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$here"/../balance/verify.py "$here"/../balance/Wave.lean "$here"/*.lean "$work/"
for name in balanced_iff integer_gap_iff OnlyBalanced.collapse ordered_iff unordered_iff \
    one_bit_tags one_bit_schedule sparse_balance balance_step translation_zero \
    tagged_recovery radix_cylinder one_bit_transfer bit_compact bit_dimension \
    signed_match_count row_moment_expansion finite_row_moment finite_row_grid_bound \
    select_all_rows valuation_reading valuation_alphabet valuation_gap valuation_transfer \
    valuation_count valuation_bounds valuation_exponent rational_spectrum order_iff \
    bit_injective deterministic_transfer bit_exact_dimension exists_index_law bit_full_support \
    frequency_schedule matched_power grid_angle_decay scheduled_grid_cost subcritical_grid_budget \
    grid_table_selection grid_bit_row grid_fourier_continuous mesh_decay summable_grid mesh_table \
    subcritical_table fourier_lip fourier_bound alphabet_sequence alphabet_transfer \
    real_systems integer_systems sidon_alphabet sidon_sequence sidon_transfer
do
    set -- "$@" --require "Crease.Transfer.$name"
done
python3 -B "$work/verify.py" "$@"
