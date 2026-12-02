# L90 24-stream analysis review, 2026-12-01

The pulled `streams24_p48600_analysis_24212058/` has the main and charge
distribution completion markers. Its inputs identify 24 distinct NS seeds:
old leaves 22810844/22810845/22810846, and fresh leaves
24211897/24165975/24165976. Failed job 24165974 is excluded. All streams
have 48600 proposals/update and 210000 cumulative updates, N=4, source
beta=0.7. All twelve recorded Python source hashes match the current local
files. The copied recovery manifest confirms the accepted replacement and
analysis IDs. Raw scratch histories and remote accounting were not queried.

## Canonical comparison at beta=0.95

NS errors use 200 whole-stream bootstrap replicates. Direct MCMC job 22635137
uses the existing 20000-cycle cut and blocks of 512 saved measurements, with
98000 retained measurements in each of three chains.

| Observable | NS full24 | Direct MCMC | Difference / combined SE |
| --- | --- | --- | --- |
| Action density | 0.577155 ± 0.000352 | 0.5767311 ± 0.0000063 | 1.20 |
| xi_L_squared | 53.10 ± 3.72 | 54.96 ± 1.55 | -0.46 |
| chi_topological | 0.0008697 ± 0.0000109 | 0.0008585 ± 0.0000024 | 1.00 |
| G0 | 63.635 ± 1.032 | 64.023 ± 0.295 | -0.36 |
| Gk | 50.556 ± 0.513 | 50.501 ± 0.198 | 0.10 |

The xi² error decreased about **28.5%** relative to old12 in this matched
analysis (51.63 ± 5.20). Reductions for action density, susceptibility, G0
and Gk are approximately 49%, 48%, 37% and 32%, respectively. Fresh12 gives
xi²=53.50 ± 6.02; its difference from old12 is only 0.24 independent SE.
Among the six integrated statistics, the largest old/fresh difference is
1.29 independent SE, for action density.

## Pooled agreement and remaining cohort structure

| Cohort | Action-bin joint p | Conditional G0/Gk joint p |
| --- | --- | --- |
| full24 | 0.425 | 0.168 |
| old12 | 0.833 | 0.001 |
| fresh12 | 0.001 | 0.193 |

These are separate bootstrap diagnostic families over 32 fixed MCMC-derived
action bins, with 1000 joint draws. Values near 0.001 are at the saved
resolution floor, not exact probabilities. The combined ensemble does not
flag either family at 5%, but the old conditional-correlator feature persists
and fresh12 has an action-distribution feature. Fresh12's integrated action
mean is 2.23 combined SE above MCMC. These results support keeping old and
fresh cohorts visible: pooled agreement alone does not establish that the
sampling issue is resolved or demonstrate constrained-chain mixing. The
different diagnostics and overlapping stream-count subsets are not independent
replications.

## Depth and other outputs

The full24 beta=1 estimate is xi²=95.6243 ± 6.1818. The 180k and 210k
integrated estimates agree to the saved numerical precision. At 150k the
xi² shift from deepest is only -2.6e-8, negligible relative to its error.
This is observed prefix stability, not a proof of mixing or a rigorous tail
bound; the conservative saved missing-fraction bound is uninformative.

The output includes four-ordering stream-count scans at 8/12/16/full24,
exact charge moments and canonically weighted charge histograms at
beta=0.90/0.95/1.00. MCMC comparisons apply only at beta=0.95. The completed
charge export was checked for presence; no new claim about histogram shapes
is inferred in this review.

## L120 campaign status

The user supplied accounting showing final-stage job **24165980 NODE_FAIL**,
while its 200k parent **24165979 COMPLETED** and the other batch's 300k leaf
**24165984 COMPLETED**. Original analysis **24165985** could not satisfy its
dependency. The user subsequently reported replacement **24229114**, repeating
only the final 100k from completed parent **24165979**, and analysis
**24229115**, depending only on **24229114**. The analysis reuses 24165984,
totals 32 streams, and reuses MCMC 22780263. Completion has not been checked.
See [the recovery guide](../N4_volume_benchmark/L120_FINAL_STAGE_RECOVERY_20261201.md).
