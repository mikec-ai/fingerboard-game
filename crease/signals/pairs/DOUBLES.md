# Follow-up intervention · 14 December 2026

Exploratory hypothesis from the period breakdown of the completed six-family study. The apparent interpolation advantage comes from lengths 20 and 28. Only their doubles (40, 56) were in training. Test whether changing which doubles occur moves the advantage. Freeze the following follow-up before any new training or scoring. Leave the main study unchanged.

Reuse the two trained rotary models. For each seed 41 and 73 rerun the same training, changing only the list of periods to (16, 24, 32, 72, 48, 88, 64), in this order. The two changed slots expose the doubles of 36 and 44, dropping both previous doubles. Same number of slots and same fair component. This changes the distribution of lag lengths as well as which lengths have doubles.

Test all four models on the same new 128 pairs per period at 20, 28, 36, 44, 52 and 60. Use the main generator with fresh seed domains doubles-v1-p, the same noise and matched excursion procedure. Verify local counts and no whole training frames from either regime among test frames. Score every bit with standard resets only. No training on follow-up results.

Primary statistic in bits per bit is the change in source loss (new minus original) averaged over 20 and 28 minus that change averaged over 36 and 44. Expect a positive interaction, with 20/28 worse and 36/44 better, and report 52/60 as unchanged-exposure controls. Average across seeds before a 2,000-draw paired bootstrap stratified by period. Also show every period and seed, source and twin, and the corresponding gap. With only two seeds this tests the fixed model intervention on fresh draws. It cannot identify a particular attention circuit or distinguish every side effect of changing lag lengths.
