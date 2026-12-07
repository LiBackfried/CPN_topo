# L66 and L90 32-stream results, checked 2026-12-04

Both new analyses are pulled and complete, including charge exports:

| L | Analysis | Streams | Proposals/update | Updates/stream | Direct MCMC beta |
| --- | --- | --- | --- | --- | --- |
| 66 | **24393419** | 32 = old24 + fresh8 | 26136 | 110000 | 0.90 |
| 90 | **24393422** | 32 = old24 + fresh8 | 48600 | 210000 | 0.95 |

The pooled estimates remain broadly consistent with MCMC, but the new
cohorts show unresolved variation: low susceptibility in L66 fresh8, and
low xi² plus conditional-correlator structure in L90 fresh8. Adding streams
does not by itself establish constrained-chain mixing or eliminate bias.

## L66

Results are in `N4_L66_res/streams32_p26136_analysis_24393419/`.
At beta=0.90, the direct reference is MCMC **22587511**.

| Observable | Old24, recomputed | Full32 | MCMC | Full32 minus MC / combined SE |
| --- | --- | --- | --- | --- |
| Action density | 0.6173199 ± 0.0004313 | 0.6169974 ± 0.0003955 | 0.6171197 ± 0.0000093 | -0.31 |
| xi_L_squared | 29.50 ± 1.88 | **29.78 ± 1.68** | **29.82 ± 0.81** | -0.02 |
| chi_topological | 0.00135783 ± 0.00001456 | **0.00134416 ± 0.00001167** | 0.00135403 ± 0.00000357 | -0.81 |
| G0 | 39.261 ± 0.625 | 39.207 ± 0.505 | 38.894 ± 0.177 | 0.59 |
| Gk | 30.984 ± 0.268 | 30.879 ± 0.252 | 30.623 ± 0.111 | 0.93 |

All five pooled observables are within one combined SE of MCMC. Against
old24 recomputed here, errors decrease about 11% for xi², 20% for
susceptibility, 8% for action, 19% for G0 and 6% for Gk. The previously
published old24 xi² error was 2.13, versus 1.88 in this rerun; finite
200-replicate bootstrap errors fluctuate with the draws. The old24 point
estimates are unchanged. The 24-to32 comparisons overlap and should not be
assigned an independent-difference significance.

Fresh8 gives xi²=31.14 ± 3.87, consistent with MCMC. Its susceptibility is
**0.00130946 ± 0.00000990**, however: **4.23 combined SE below MCMC** and
**2.75 independent SE below old24**. These are marginal residuals using the
reported errors, not a globally corrected test over all observables/cohorts.

| Cohort | Action-bin joint p | Conditional G0/Gk joint p |
| --- | --- | --- |
| Full32 | 0.714 | 0.214 |
| Old24 | 0.335 | 0.283 |
| Fresh8 | **0.024** | 0.112 |

The fresh cohort also flags action-bin shape variation in this diagnostic.
The pooled action and conditional-correlator families do not flag a
discrepancy at 5%. This does not resolve the fresh susceptibility feature.

At beta=1, full32 xi² is **99.7574 ± 2.9554**. The 100k and 110k
integrated estimates agree to exported precision; 80k differs in xi² by
only 0.00275. This supports observed prefix stability at the tested depths.
Median reference-beta xi² bootstrap errors over four overlapping stream
orderings are 3.39, 2.29, 1.92 and 1.68 for 8/16/24/32 streams.

## L90

Results are in `N4_L90_res/streams32_p48600_analysis_24393422/`.
At beta=0.95, the direct reference is MCMC **22635137**.

| Observable | Old24, recomputed | Full32 | MCMC | Full32 minus MC / combined SE |
| --- | --- | --- | --- | --- |
| Action density | 0.5771546 ± 0.0004205 | 0.5771449 ± 0.0003786 | 0.5767311 ± 0.0000063 | 1.09 |
| xi_L_squared | 53.10 ± 3.85 | **48.87 ± 3.51** | **54.96 ± 1.55** | -1.59 |
| chi_topological | 0.00086968 ± 0.00001273 | 0.00087022 ± 0.00001026 | 0.00085854 ± 0.00000239 | 1.11 |
| G0 | 63.635 ± 1.110 | 63.062 ± 1.075 | 64.023 ± 0.295 | -0.86 |
| Gk | 50.556 ± 0.497 | 50.934 ± 0.482 | 50.501 ± 0.198 | 0.83 |

The pooled xi² moved down from 53.10 to 48.87, remaining 1.59 combined SE
below MCMC. Error reductions versus recomputed old24 are approximately 9%
for xi², 19% for susceptibility, 10% for action and 3% for G0/Gk. These
gains are modest for the correlators. The previous published old24 xi² error
was 3.72, versus 3.85 in this rerun; the point estimate is unchanged.

Fresh8 gives **xi²=35.09 ± 6.52**, **2.97 combined SE below MCMC** and
**2.38 independent SE below old24**. Its action mean is close to old24
(0.032 independent SE), while the old/fresh log_Z_ratio difference is
**3.07 independent SE**. Agreement of the action means alone therefore
does not summarize the cohort differences. No mechanism is identified by
these residuals.

| Cohort | Action-bin joint p | Conditional G0/Gk joint p |
| --- | --- | --- |
| Full32 | 0.305 | 0.218 |
| Old24 | 0.383 | 0.207 |
| Fresh8 | 0.290 | **0.015** |

Fresh8 retains a conditional-correlator discrepancy. Its maximum marginal
residual is 3.43 SE. The simultaneous 95% intervals exclude zero for
G0 bin 15 and Gk bins 13/30. These are finite-width conditional action
bins, not exact fixed-action tests. Full32 does not flag either pooled
diagnostic family at 5%.

At beta=1, full32 xi² is **99.4010 ± 5.0071**. The 180k and 210k estimates
agree to exported precision; 150k differs in xi² by only about 2e-8.
Median reference-beta xi² bootstrap errors across the four overlapping
orderings are 7.90, 4.84, 4.04 and 3.51 for 8/16/24/32 streams.

## Verification and scope

Both analyses have main and charge-export completion markers, 32 distinct
NS seeds, and eight fresh seeds matching the submitted ranges. MCMC seeds
are disjoint. Both sets of twelve recorded Python source hashes match
current local files. All six old24 point estimates at the direct reference
beta reproduce the previous full24 results within 1e-8.

The inputs select the expected six old roots per volume and the submitted
fresh roots 24393417/24393418 for L66 and 24393420/24393421 for L90. L90
correctly includes successful replacement **24211897** and excludes failed
24165974. Raw histories and remote Slurm accounting were not independently
queried; this review verifies the copied analysis artifacts and provenance.

Each analysis uses 200 whole-stream bootstrap replicates, re-merging and
reweighting every replicate, and 1000 approximate centered joint diagnostic
draws. Action and correlator p values are separate families and are not
corrected over all cohorts or volumes. Small fresh cohorts and a finite
bootstrap limit how strongly their residuals can be interpreted.

Direct MCMC comparisons use only the reference beta, the existing
20000-cycle cut and blocks of 512 saved measurements. Each reference has
three chains with 98000 retained measurements per chain. No new MCMC
error or thermalization audit was performed.

Checked table sizes are 126 canonical rows and 48 charge-moment rows for
L66, and 54 canonical rows and 24 charge-moment rows for L90. Both have
three depth rows and 70 old/fresh-difference rows. All twelve subset plans
per analysis have valid, distinct indices and expected sizes. The subsets
overlap and are descriptive, not independent replications.

Exact charge moments reproduce chi_t=(<Q_U²>-<Q_U>²)/L² at all target
betas. All 24 L66 and 12 L90 charge histograms normalize to one within
1e-10. Charge selection-manifest hashes match the main inputs after
normalizing local CRLF endings to LF. Histogram overlap does not replace
the conditional diagnostics.

The depth scans support observed prefix stability; their conservative
missing-fraction bounds remain uninformative and do not prove mixing or
absence of bias. Keep full32 as the pooled estimate with old24/fresh8
shown alongside it. The most informative next checks would be individual
stream/four-stream-batch contributions to L66 fresh susceptibility and
L90 fresh correlators before automatically adding more streams or depth.
