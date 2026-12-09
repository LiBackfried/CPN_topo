# N=4 L66/L90/L120: 44-stream results, checked 2026-12-09

All three analyses are pulled with main and charge-export completion markers:
**24595654** (L66), **24595658** (L90), and **24595668** (L120).
Each combines old32 with the latest fresh12. Source beta=0.7, theta=0, N=4,
50 live points per stream, proposal counts and depths match the campaign.

| L | Proposals/update | Updates/stream | Reference beta | Full44 xi² | MCMC xi² | Difference / combined SE |
| --- | --- | --- | --- | --- | --- | --- |
| 66 | 26136 | 110000 | 0.90 | **28.97 ± 1.46** | 29.82 ± 0.81 | -0.51 |
| 90 | 48600 | 210000 | 0.95 | **51.04 ± 3.42** | 54.96 ± 1.55 | -1.04 |
| 120 | 172800 | 300000 | 1.00 | **99.34 ± 5.45** | 98.79 ± 2.96 | 0.09 |

The pooled action and conditional-correlator diagnostics do not flag a
discrepancy at 5%. The latest cohorts are more consistent with MCMC than
some earlier eight-stream groups, while L66 fresh12's integrated Gk and
L90 fresh12's borderline conditional Gk feature remain worth tracking.
The old anomalous subgroups remain included; these results do not establish
that constrained-chain mixing or every possible bias is resolved.

## L66

Output: `N4_L66_res/streams44_p26136_analysis_24595654/`.
Direct MCMC: **22587511**, beta=0.9.

| Observable | Full44 | MCMC | Difference / combined SE |
| --- | --- | --- | --- |
| Action density | 0.6169701 ± 0.0003477 | 0.6171197 ± 0.0000093 | -0.43 |
| xi_L_squared | 28.97 ± 1.46 | 29.82 ± 0.81 | -0.51 |
| chi_topological | 0.00134757 ± 0.00000984 | 0.00135403 ± 0.00000357 | -0.62 |
| G0 | 39.263 ± 0.417 | 38.894 ± 0.177 | 0.82 |
| Gk | 31.104 ± 0.221 | 30.623 ± 0.111 | **1.95** |

Fresh12 gives xi²=26.84 ± 2.94 and susceptibility
0.00135547 ± 0.00001271, both consistent with MCMC. This latest cohort does
not repeat the low susceptibility of the preceding fresh8. It does have
**Gk=31.690 ± 0.361**, versus MCMC 30.623 ± 0.111, a **2.83 marginal-SE**
residual. Its Gk differs from old32 by 1.78 independent NS SE; no other
integrated old32/fresh12 difference exceeds one independent SE.

Neither pooled nor fresh12 action/conditional joint diagnostics flags a
discrepancy. The integrated Gk residual and these conditional-bin diagnostics
are different comparisons; their behavior is not contradictory.

At beta=1, full44 xi²=**100.0673 ± 2.3067**. The 100k and 110k estimates
agree to exported precision for all six integrated statistics. The 80k xi²
shift from deepest is only -0.00182.

## L90

Output: `N4_L90_res/streams44_p48600_analysis_24595658/`.
Direct MCMC: **22635137**, beta=0.95.

| Observable | Full44 | MCMC | Difference / combined SE |
| --- | --- | --- | --- |
| Action density | 0.5770919 ± 0.0003019 | 0.5767311 ± 0.0000063 | 1.19 |
| xi_L_squared | 51.04 ± 3.42 | 54.96 ± 1.55 | -1.04 |
| chi_topological | 0.00086500 ± 0.00000870 | 0.00085854 ± 0.00000239 | 0.72 |
| G0 | 63.521 ± 0.833 | 64.023 ± 0.295 | -0.57 |
| Gk | 50.871 ± 0.371 | 50.501 ± 0.198 | 0.88 |

The latest fresh12 gives **xi²=56.46 ± 7.83**, consistent with MCMC; it
does not repeat the preceding fresh8's low xi². Its inclusion moves the
pooled point estimate from 48.87 to 51.04. All six integrated old32/fresh12
differences are at most 1.27 independent SE. The largest is susceptibility.

Fresh12's conditional joint p is **0.048**, near the 5% threshold. Its
strongest residual is **Gk bin 12**, delta=7.134 ± 2.208 (3.23 marginal SE).
The saved simultaneous 95% interval is [0.0405, 14.2271], only just excluding
zero. With 1000 bootstrap diagnostic draws, p values have resolution about
0.001 and Monte Carlo uncertainty near p=0.05 is roughly 0.007. Treat this
as a borderline diagnostic to track, not a sharp distinction from 0.05.

At beta=1, full44 xi²=**101.0877 ± 3.5310**. The 180k and 210k estimates
agree to exported precision. At 150k the xi² shift is only about -1.9e-8.

## L120

Output: `N4_L120_res/streams44_p172800_analysis_24595668/`.
Direct MCMC: **22780263**, beta=1.0. This is the high-proposal cohort;
86400-proposal streams remain separate.

| Observable | Full44 | MCMC | Difference / combined SE |
| --- | --- | --- | --- |
| Action density | 0.5422153 ± 0.0002305 | 0.5419982 ± 0.0000044 | 0.94 |
| xi_L_squared | 99.34 ± 5.45 | 98.79 ± 2.96 | 0.09 |
| chi_topological | 0.00051582 ± 0.00000475 | 0.00051145 ± 0.00000142 | 0.88 |
| G0 | 106.407 ± 1.042 | 105.628 ± 0.529 | 0.67 |
| Gk | 83.634 ± 0.580 | 83.121 ± 0.307 | 0.78 |

Fresh12 gives xi²=97.11 ± 9.45. All five directly compared canonical
observables in this cohort are within 0.65 combined SE of MCMC; all six
old32/fresh12 integrated differences are below 0.80 independent SE.
Neither action nor conditional diagnostic flags the latest fresh cohort.
The preceding fresh8's G0 feature remains part of old32, rather than being
removed from the ensemble.

The 270k and 300k full44 estimates agree to exported precision. At 240k,
xi²=99.135 ± 5.497, differing from deepest by -0.209. The final tenth's
target-weight fraction is 0.001195 at 270k and 8.81e-21 at 300k.

## Joint diagnostics

These are separate bootstrap families over 32 action probabilities or
64 conditional G0/Gk components, with fixed MCMC-derived action bins.

| L | Cohort | Action-bin joint p | Conditional G0/Gk joint p |
| --- | --- | --- | --- |
| 66 | Full44 | 0.516 | 0.672 |
| 66 | Old32 | 0.651 | 0.190 |
| 66 | Fresh12 | 0.951 | 0.277 |
| 90 | Full44 | 0.105 | 0.329 |
| 90 | Old32 | 0.213 | 0.072 |
| 90 | Fresh12 | 0.491 | **0.048** |
| 120 | Full44 | 0.414 | 0.484 |
| 120 | Old32 | 0.571 | 0.441 |
| 120 | Fresh12 | 0.521 | 0.219 |

These approximate centered-bootstrap diagnostics assume independent NS
streams and sufficiently long MCMC blocks. Marginal residuals and p values
are not corrected over all cohorts, volumes and observable families. Neither
pooled agreement nor a large p value proves absence of sampling bias.

## Precision and stream-count checks

| L | Recomputed old32 xi² SE | Full44 xi² SE | Matched error reduction |
| --- | --- | --- | --- |
| 66 | 1.7864 | 1.4586 | 18% |
| 90 | 3.5797 | 3.4246 | 4% |
| 120 | 7.1592 | 5.4497 | 24% |

Errors across the five directly compared observables decrease by about
15–28% for L66, 4–25% for L90, and 6–24% for L120. The preceding
reports used xi² SEs 1.68, 3.51 and 6.67; against those published numbers
the reductions are approximately 13%, 2.5% and 18%. The old32 point estimates
are unchanged. Finite 200-replicate bootstrap SE estimates themselves
fluctuate, so percentages are descriptive, not exact efficiency measurements.
The independent-stream reference sqrt(32/44) corresponds to a 14.7% reduction.

Four random nested orderings inspect 8/16/24/32/full44 streams. Median xi²
errors across those orderings decrease from 2.92 to 1.46 (L66), 7.52 to
3.42 (L90), and 15.57 to 5.45 (L120). Subsets overlap and only four orderings
are used; these are descriptive checks, not independent ensemble replications.
Old32 and full44 also overlap, so their point-estimate shifts must not be
assigned an independent-difference significance.

## Verification and interpretation

All main and charge-export completion markers are present. For each volume,
44 positive distinct seeds and the latest twelve seeds match the submitted
ranges. The eight old roots and three new final leaves match the manifest;
successful recoveries 24211897 and 24229114 are retained, and failed roots
24165974/24165980 are excluded. MCMC seeds are disjoint. All twelve saved
Python source hashes per analysis match current files.

All six old32 point estimates at the direct reference beta reproduce the
previous full32 results within 1e-8. Charge moments reproduce the exact
susceptibility identity (<Q_U²>-<Q_U>²)/L² at every target beta. All 24 L66
and 12-per-volume L90/L120 histograms normalize to one within 1e-10.
Charge selection-manifest hashes match the main inputs after normalizing
local CRLF line endings to LF. All sixteen subset selections per analysis
have valid distinct indices and expected sizes.

The outputs have 126 canonical rows for L66 and 54 each for L90/L120,
102 stream-count rows per analysis, and 48/24/24 charge-moment rows.
Uncertainties use 200 whole-stream bootstrap replicates, re-merging and
reweighting each replicate. Direct MCMC uses three chains, 98000 retained
measurements per chain, the existing 20000-cycle cut, and blocks of 512
saved measurements. No new MCMC error or thermalization audit was performed.

Raw scratch histories and remote accounting were not independently queried.
The depth scans support observed prefix stability, while their conservative
missing-fraction bounds remain uninformative; they do not prove mixing or
provide a rigorous tail guarantee. Keep the full44 estimates with cohort
diagnostics alongside them. There is no depth-scan indication that longer
runs are the next priority. The remaining specific features to inspect are
L66's integrated Gk and L90's borderline conditional Gk. Summary volume
figures have not been regenerated as part of this review.
