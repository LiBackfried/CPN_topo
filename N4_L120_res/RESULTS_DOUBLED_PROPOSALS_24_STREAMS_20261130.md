# L120: doubled proposals with 24 streams, checked 2026-11-30

The completed analysis **23615831** is pulled under
`proposals172800_24streams_analysis_23615831/`. The expansion adds sixteen
fresh 172800-proposal streams to the original eight, all at 300k updates.
The 86400-proposal baseline remains a separate 24-stream ensemble.

**The expanded high-proposal ensemble is substantially more consistent with
MCMC than the original eight-stream control.** Its action distribution and
conditional G0/Gk comparison no longer exceed their joint 95% thresholds,
and all five canonical observables with MC references agree within 1.40
combined SE. This supports independent-stream variation/limited realized
coverage as an explanation for the original control's behavior. It does
not prove that every phase-space region has been sampled or eliminate all
possible bias.

## Completeness and provenance

The parent, proposal-comparison and charge-export completion markers are
present, including both charge-cohort markers. All twelve recorded analysis
source hashes match this checkout. Revision:
`44d4c7b79a9e0da831930c5308f2a9801e88fcc4`.

The inputs identify the six expected baseline roots and six high-proposal
roots: old **23502237/23502240** followed by fresh **23615821/23615824/
23615827/23615830**. All 48 NS seeds are positive and distinct; the sixteen
fresh seeds match the submitted plan exactly. MC seeds are disjoint.
Raw simulation histories and remote accounting were not independently read;
completion is established from the copied analysis artifacts and their
validated inputs/provenance.

Checked table sizes: 24 observable rows, 70 proposal-difference rows,
70 old8/fresh16-difference rows, three depth rows, 78 stream-count rows and
24 scaling-summary rows. All twelve nested subset selections have the
requested sizes and contain no repeated streams. Charge histogram hashes
match the plotted inputs. The charge selection-manifest hash matches the
proposal inputs after normalizing local CRLF line endings to LF.

## Canonical observables at beta=1

The table uses this analysis's 200 whole-stream bootstrap draws. Recomputed
errors differ modestly from earlier reports with different bootstrap seeds;
the unchanged cohorts reproduce their earlier point estimates.

| Observable | Baseline24, 86400 | Old8, 172800 | Expanded24, 172800 | MCMC |
| --- | ---: | ---: | ---: | ---: |
| Action density | 0.5420055 ± 0.0002599 | 0.5426145 ± 0.0003901 | 0.5422350 ± 0.0003066 | 0.5419982 ± 0.0000044 |
| xi² | 83.22 ± 9.97 | 82.61 ± 8.70 | **99.29 ± 7.65** | **98.79 ± 2.96** |
| 10000 chi_t | 5.2004 ± 0.0914 | 5.1550 ± 0.0888 | 5.1574 ± 0.0592 | 5.1145 ± 0.0142 |
| G0 | 102.45 ± 1.81 | 106.41 ± 2.67 | 107.33 ± 1.38 | 105.63 ± 0.53 |
| Gk | 83.42 ± 0.86 | 86.76 ± 1.52 | 84.37 ± 0.84 | 83.12 ± 0.31 |

For expanded24, the MC residuals in combined-SE units are 0.77 for action,
0.06 for xi², 0.70 for susceptibility, 1.15 for G0 and 1.39 for Gk.
Baseline24 versus expanded24 differs by 2.15 independent NS SE in G0;
the other integrated differences are at most 1.28 SE. These are marginal
comparisons, not a joint claim of proposal-count dependence. Keep proposal
settings separate.

## Action and conditional-correlator distributions

The two joint diagnostics are distinct families: 32 action probabilities,
or all 64 G0/Gk conditional components. They use fixed MC-derived bin edges
and 1000 approximate centered joint bootstrap draws.

| Ensemble | Action max abs z | Action joint p | G0/Gk max abs z | G0/Gk joint p |
| --- | ---: | ---: | ---: | ---: |
| Baseline24, 86400 | 1.289 | 0.855 | 3.844 | 0.0050 |
| Old8, 172800 | 4.295 | 0.0030 | 3.691 | 0.0030 |
| Fresh16, 172800 | 1.926 | 0.422 | 2.758 | 0.230 |
| Expanded24, 172800 | **1.319** | **0.804** | **3.019** | **0.106** |

The old low-action deficit is not statistically resolved in expanded24.
Its residual curve still has a visible shape, but each action-bin difference
is within 1.32 marginal SE. The largest conditional residual is below the
expanded cohort's simultaneous 95% critical value of 3.245.

At the original G0 bin 9, epsilon 0.540418465–0.540642218:

- Baseline24: NS-minus-MC **-25.445 ± 6.619**.
- Old8: **-12.405 ± 12.258**.
- Fresh16: **-1.182 ± 10.086**.
- Expanded24: **-4.927 ± 7.744** (0.64 SE).

Thus improvement in the expanded control includes central-value changes,
not merely wider error bars. The baseline's conditional feature remains.
Failing to reject the expanded cohort is not proof of perfect mixing;
the approximation and finite-stream bootstrap limitations still apply.
Finite action bins also do not constitute an exact fixed-action test.

## Old eight versus fresh sixteen

The fresh16 estimates include action 0.5420059 ± 0.0003931,
xi² 106.41 ± 10.45, G0 107.68 ± 1.69 and Gk 83.37 ± 0.99.
All six integrated old8/fresh16 differences, including log Z ratio, are
within 1.88 independent NS SE: the largest are Gk (1.87) and xi² (1.75).
Their different action-shape diagnostics show why a mean-only comparison
was insufficient for the original eight. The cohorts are independent;
both overlap the pooled expanded24, so differences from pooled24 must not
be treated as independent significance tests.

## Depth and stream-count scaling

Control24 point estimates and paired depth shifts are unchanged at displayed
precision from **270k to 300k** updates. Target-weight q99 is about 238671
points per stream. Last-tenth target mass is 9.13e-4 at 270k and 1.21e-20
at 300k. The 240k prefix is still near the target-support edge and is not
the production-depth choice. As before, the analytic missing-fraction bound
is uninformative; stability is an empirical screen, not a rigorous tail bound.

Four nested random orderings give subsets of 8/12/16 streams, plus the
single full24 result. Relative to the median random eight-stream subset,
the full24 errors decrease by:

| Observable | Median subset8 SE | Full24 SE | Reduction |
| --- | ---: | ---: | ---: |
| Action density | 0.0004935 | 0.0003066 | 38% |
| xi² | 12.59 | 7.65 | 39% |
| chi_t | 9.04e-6 | 5.92e-6 | 35% |
| G0 | 2.12 | 1.38 | 35% |
| Gk | 1.82 | 0.84 | 54% |

These broadly follow the 42% reference reduction from 1/sqrt(K). The
original eight are not a typical variance baseline for every observable:
their xi² SE was 8.70, so comparing only that cohort with full24 gives a
much smaller reduction. Overlapping subset orderings are descriptive,
not independent repetitions or a precise validation of error coverage.

## Charge distributions

All twelve exported histograms (NS/MC, three charge definitions, two proposal
cohorts) pass normalization/bin-consistency validation. The Q_U binned means
are 0.03145 for baseline24, **0.04028 for expanded24** and 0.00222 for MC;
the earlier control8 mean was 0.16442. Q_U variances are 7.48865, 7.42662
and 7.36489 respectively, consistent with the susceptibility summaries.
The central distributions overlap closely and the earlier control's positive
asymmetry is reduced. Bin-center statistics are descriptive; no uncertainty
on a mean or global histogram test can be reconstructed from marginal bin
errors alone. MC retains cut 20000 and blocks of 512 measurements.

## Use of the results

The expanded 24-stream, 172800-proposal ensemble is the strongest current
L120 NS comparison with the beta=1 MC reference. Use it as the main
high-proposal result while retaining the 86400-proposal cohort as a
separate robustness comparison. The original eight-stream control was
insufficient to characterize the expanded ensemble's behavior. This supports
the user's choice to add independent streams, without establishing the
specific phase-space mechanism behind the improvement.

There is no depth-driven reason in these outputs for another continuation.
Residual proposal sensitivity, finite-stream uncertainty and the separate
source-warmup caveat should remain documented. The fixed-constraint mixing
experiment discussed earlier remains an optional diagnostic, not a campaign
submitted or required by this review.

## Plots

- [Expanded24 action distribution with errors](proposals172800_24streams_analysis_23615831/proposal_comparison/control24/action_comparison.png)
- [Expanded24 conditional G0/Gk](proposals172800_24streams_analysis_23615831/proposal_comparison/control24/comparison.png)
- [Stream-count error scaling](proposals172800_24streams_analysis_23615831/proposal_comparison/stream_count_errors.png)
- [Q_U distributions](proposals172800_24streams_analysis_23615831/charge_distributions/comparison/L120_Q_U_proposal_comparison.png)
