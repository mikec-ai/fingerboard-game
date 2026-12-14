# Study 012 · Follow-up at seven turns

A ratio above one favors rollback. Each comparison uses the median total time for one solve and original-vertex replay. The aggregate is the geometric mean of ratios across the complete named group. A missing pair suppresses its aggregate. Only the primary group versus previous tests the 100× target.

| Group | Reference | Completed | Wins | Losses | Ties | Ratio |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| extended | previous | 6/6 | 6 | 0 | 0 | 348.47× |
| extended | plain | 6/6 | 4 | 2 | 0 | 1.09× |

## Which probes settled the problem?

Every method now pays for both power-of-two probes first. Neither that test nor the previous common probes settle any of these six cases. The rows were declared after seeing the first benchmark.

| Case | Panels | Pins | Turns | Timed probe | Power probe | Previous / rollback | Plain / rollback |
| --- | ---: | ---: | ---: | --- | --- | ---: | ---: |
| extended-122-36 | 122 | 44 | 7 | — | — | 308.97× | 0.71× |
| extended-122-43 | 122 | 52 | 7 | — | — | 401.27× | 1.27× |
| extended-118-36 | 118 | 42 | 7 | — | — | 588.03× | 1.08× |
| extended-118-43 | 118 | 50 | 7 | — | — | 170.23× | 1.34× |
| extended-110-36 | 110 | 39 | 7 | — | — | 425.13× | 0.88× |
| extended-110-43 | 110 | 47 | 7 | — | — | 339.40× | 1.43× |

## Total milliseconds per request

Timing cells show lower quartile / median / upper quartile. The last column shows peak process MiB in method order, including warmup.

| Case | Previous | Plain | Rollback | Peak MiB |
| --- | ---: | ---: | ---: | ---: |
| extended-122-36 | 22.40247 / 24.22922 / 38.37535 | 0.04744 / 0.05583 / 0.06584 | 0.05997 / 0.07842 / 0.08503 | 81.3 / 59.9 / 58.8 |
| extended-122-43 | 20.19923 / 22.61832 / 23.05690 | 0.06092 / 0.07181 / 0.09182 | 0.05217 / 0.05637 / 0.06321 | 71.0 / 61.6 / 57.0 |
| extended-118-36 | 32.64623 / 34.33155 / 44.38556 | 0.05029 / 0.06294 / 0.09387 | 0.05226 / 0.05838 / 0.06745 | 82.5 / 59.4 / 58.5 |
| extended-118-43 | 9.38654 / 9.89639 / 11.29164 | 0.04969 / 0.07798 / 0.09506 | 0.05311 / 0.05814 / 0.06847 | 68.0 / 60.6 / 58.2 |
| extended-110-36 | 27.03133 / 29.33339 / 41.38543 | 0.05369 / 0.06094 / 0.08639 | 0.06584 / 0.06900 / 0.09436 | 82.4 / 59.5 / 61.9 |
| extended-110-43 | 15.55347 / 19.27426 / 21.42547 | 0.07141 / 0.08132 / 0.14962 | 0.05313 / 0.05679 / 0.09551 | 68.1 / 59.4 / 61.6 |
