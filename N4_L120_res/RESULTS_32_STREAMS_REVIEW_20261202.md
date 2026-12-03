# N=4 L=120 32-stream results

The pulled analysis **24229115** has a completion marker and 32 distinct
seeds. It combines the previous 24 high-proposal streams with eight added
streams ending in jobs **24229114** and **24165984**. All use source
β=0.70, θ=0, 172,800 proposals per update, and 300,000 NS updates per
stream. The direct MCMC reference is **22780263** at β=1.00.
[Analysis inputs](streams32_p172800_analysis_24229115/inputs.json) · [Stream inventory](streams32_p172800_analysis_24229115/streams.csv)

## β=1.00 comparison with direct MCMC

| Observable | 32-stream NS | Direct MCMC | NS minus MCMC in combined SE |
| --- | ---: | ---: | ---: |
| Action density | 0.542230 ± 0.000232 | 0.5419982 ± 0.0000044 | +1.00 |
| ξ_L² | 100.40 ± 6.67 | 98.79 ± 2.96 | +0.22 |
| χ_t | 0.00051634 ± 0.00000530 | 0.00051145 ± 0.00000142 | +0.89 |
| G₀ | 106.43 ± 1.26 | 105.63 ± 0.53 | +0.59 |
| Gₖ | 83.46 ± 0.81 | 83.12 ± 0.31 | +0.40 |

Across these five observables, NS standard errors fell by 12–21%
relative to the old 24-stream subset of the same analysis. The
largest old-versus-fresh marginal difference is 1.94 combined SE
for Gₖ. The pooled charge moment ⟨Q_U⟩ is 0.0372 ± 0.0319, versus
0.0022 ± 0.0058 for MCMC. [Direct comparisons](streams32_p172800_analysis_24229115/reference_observables.csv) · [Old versus fresh](streams32_p172800_analysis_24229115/old_fresh_differences.csv) · [Charge moments](streams32_p172800_analysis_24229115/charge_moments.csv)

## Conditional correlators and action bins

| NS subset | Correlator max absolute z | Correlator joint p | Action-bin joint p |
| --- | ---: | ---: | ---: |
| Pooled 32 | 2.46 | 0.523 | 0.530 |
| Previous 24 | 2.99 | 0.131 | 0.805 |
| Fresh 8 | 4.39 | 0.0010 | 0.167 |

The pooled conditional correlators are below the simultaneous 95%
threshold of 3.33. In the fresh eight, the largest discrepancy is
G₀ in the action-density bin 0.542358–0.542542. The conditional mean
is 145.03 for NS and 103.72 for MCMC. Their difference is 41.31 ± 9.41,
with simultaneous 95% interval [11.18, 71.44]. The bin carries about
3% of the weight in each ensemble. The fresh-eight p value is at the
resolution of the 1,000-draw centered bootstrap. With eight independent
NS streams, treat this as a localized discrepancy to investigate.
Leave-one-stream-out and other eight-stream subsets would show how
sensitive it is to individual streams and subgroup size.
[Pooled correlator test](streams32_p172800_analysis_24229115/full32/joint.json) · [Fresh-eight intervals](streams32_p172800_analysis_24229115/fresh8/simultaneous_intervals.csv) · [Fresh-eight bins](streams32_p172800_analysis_24229115/fresh8/bins.csv)

## Reweighting depth and charge distributions

At β=1.00, the last tenth of the retained ranks carries 99.98% of
the quadrature weight at 240,000 updates, 0.0797% at 270,000, and
6.09 × 10⁻¹⁹% at 300,000. The 270,000- and 300,000-update
estimates agree to exported precision. The maximum stream share is
3.17% at full depth. This is a depth check on the sampled histories.

Charge histograms for Q_U, Q_z and Q_plaquette were exported at β=0.90,
0.95 and 1.00. All 12 NS and MCMC distributions sum to one within
numerical roundoff. The direct MCMC overlay is available at β=1.00.
[Depth scan](streams32_p172800_analysis_24229115/depth.csv) · [β=1.00 charge plot](streams32_p172800_analysis_24229115/charge_distributions/charge_distributions_beta1_linear.png)

## Additional provenance checks, 2026-12-02

Both main and charge-export completion markers are present. All twelve
recorded Python source hashes match the current local files. The eight
fresh seeds match the submitted campaign plan; all 32 NS seeds are positive,
distinct, and disjoint from the MCMC seeds. The copied recovery records
identify 24229114 as the replacement of the failed final stage, and record
cancellation of obsolete pending analysis 24165985.

All six old24 canonical point estimates at β=1 reproduce the previous
high-proposal `control24` result within 1e-8. Exact charge moments reproduce
χ_t=(⟨Q_U²⟩−⟨Q_U⟩²)/L² at every target beta. All twelve stream-count
selections have valid, distinct indices and the requested sizes. The charge
selection-manifest hash matches the main inputs after normalizing local
CRLF endings to LF. Raw scratch histories and remote accounting were not
independently queried.

The matched xi² bootstrap error changes from **8.44 to 6.67**, about a 21%
reduction. The earlier published old24 error was **7.65**, using different
bootstrap draws; compared with that number the reduction is about 13%.
The point estimate is unchanged. Finite 200-replicate bootstrap estimates
also fluctuate, so these reductions are not exact scaling laws.
