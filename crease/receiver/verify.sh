#!/bin/sh
# Check Study 025 alongside all previously verified results.
set -eu
for theorem in \
  reading_span paired_step paired_limit paired_strict paired_tower \
  pad_receiver schedule_masks tower_density scheduled_dimension receiver_rate \
  projected_alphabet independent_codes receiver_of_codes independent_receiver \
  sqrt_integer_injective sqrt_alphabet quadratic_receiver irrational_record \
  irrational_alphabet rational_alphabet rational_count slope_receiver slope_exponent \
  frequent_pad eventual_codes code_limit independent_exponent code_transfer \
  sampled_power_summable receiver_power_tail receiver_peak receiver_average \
  no_compact_reading compact_receiver_cap fejer_domination compact_powers \
  restricted_fejer restrict_powers borel_receiver_cap independent_sharp \
  slope_sharp sqrt_counterexample
do
  set -- "$@" --require "Crease.Balance.$theorem"
done
exec sh crease/tradeoff/verify.sh "$@"
