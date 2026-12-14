#!/bin/sh
# Run at the repository root. Arguments pass through to the audited verifier.
set -eu
for theorem in \
  decay_tower measure_tower coeff_limit full_support fixed_density fixed_cover \
  delayed_avoids four_avoids four_margin fixed_salem half_salem referee \
  decide_universal decide_failure decide_gap gapSafe_iff delayed_only_iff fixed_margin \
  sharp_uniform delayed_threshold gain_salem gain_threshold cluster_safe large_seed \
  roth_seed beyond_one_cut \
  pair_points triple_points fit_bound fit_iff uniform_lt_half branch row_cost \
  rating_of_gap gap_of_rating threshold budget_iff decide_threshold eighteen_threshold \
  doubling circular_seven crossing beat_half growth better_half near_critical \
  plain_iff line_power pad linearize small_mask cyclic_sup plain_sup decay_sup \
  geometry split two_widths four_widths cover_rule measure_of_step globalize \
  universal_upper glue attain sharp_fourteenth
do
  set -- "$@" --require "Crease.Balance.$theorem"
done
exec python3 -B crease/balance/verify.py "$@"
