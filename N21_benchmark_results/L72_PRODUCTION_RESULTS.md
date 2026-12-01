# N=21 L=72 24-stream results

Reviewed on 1 December 2026. Analysis job 24161890 has a completion
marker and 24 distinct seeds across all six simulation jobs. The runs
used β₀=0.60, θ=0, 50 live points, 20,000 warmup cycles and 2,048 cycles
between initial live points. Each stream ran 5,000 NS updates with
31,000 proposals per update. The review uses the pulled timing and
observable aggregates and charge plots. [Campaign outputs](production_24161890/)

## Depth for β=0.61

| NS updates per stream | Common depth, −log X | Target weight in last tenth | Largest paired 95th-percentile shift in units of full-depth SE |
| ---: | ---: | ---: | ---: |
| 2,000 | 38.61 | 0.730% | 0.34 |
| 3,500 | 67.62 | 1.42 × 10⁻⁵% | 1.34 × 10⁻⁶ |
| 5,000 | 96.49 | 1.09 × 10⁻¹¹% | Reference |

The paired shifts use 500 whole-stream bootstrap replicates and cover
energy, ξ_L², mean charge and susceptibility. The central 99.8% of
β=0.61 weight lies at −log X≈5.15–41.02. The full-depth weight is
evenly distributed across streams, with a weight-based stream ESS of
23.99 out of 24 and a largest stream share of 4.44%. The depth
comparison supports using the existing 5,000-update streams for
β=0.61. The exported conservative bound on missing target weight is
uninformative here. [Depth and bootstrap diagnostics](production_24161890/depth.csv)

## Direct MCMC comparisons

NS uncertainties use the 24-stream bootstrap. MCMC uncertainties use
8,192-cycle blocks at β=0.60 and 10,240-cycle blocks at β=0.61, with
a 20,000-cycle burn-in cut for both. Both analyses use Q_U after
25 cooling sweeps. The residual is NS minus direct MCMC divided by
their combined standard error. The comparisons are marginal and the
observables are correlated.

| β | Observable | NS with longer initialization | Direct MCMC | Residual |
| ---: | --- | ---: | ---: | ---: |
| 0.60 | ⟨E⟩/(NV) | 1.7166765 ± 0.0001097 | 1.7167130 ± 0.0000144 | −0.33 |
| 0.60 | ξ_L² | 6.06 ± 3.65 | 8.42 ± 0.18 | −0.65 |
| 0.60 | ⟨Q_U⟩ | 0.080 ± 0.071 | 0.008 ± 0.058 | +0.78 |
| 0.60 | Vχ_t | 5.008 ± 0.300 | 4.616 ± 0.125 | +1.21 |
| 0.61 | ⟨E⟩/(NV) | 1.687470 ± 0.000147 | 1.687628 ± 0.000024 | −1.06 |
| 0.61 | ξ_L² | 9.51 ± 1.22 | 9.77 ± 0.65 | −0.19 |
| 0.61 | ⟨Q_U⟩ | −0.223 ± 0.307 | −0.102 ± 0.069 | −0.38 |
| 0.61 | Vχ_t | 5.009 ± 0.721 | 4.476 ± 0.199 | +0.71 |

The β=0.60 MCMC susceptibility still has substantial chain-to-chain
spread. All four β=0.61 observables agree with the previous
20-stream 31,000-proposal cohort within 1.43 combined standard errors.
Compared with that cohort, the β=0.61 standard errors are smaller by
25% for energy, 11% for ξ_L², 33% for mean charge and 9% for
susceptibility. At β=0.60 the mean charge and susceptibility errors are
smaller by 82% and 63%, respectively. The comparison combines new seeds,
more streams, and a longer warmup and spacing.
[β=0.60 MCMC review](MCMC_PRIOR_200K_RESULTS.md) · [β=0.61 MCMC review](MCMC_VALIDATION_RESULTS.md#l72-direct-mcmc-comparison) · [Previous NS cohort](near_source_23365849/p31000_combined_5000.csv)

## Charge versus depth

All three cooled charge definitions give visually similar bands. In
the reweighting window the pooled occupancy reaches sectors from
Q_U = −6 to +6, with both signs represented across the window. Some
individual streams remain concentrated in a few sectors over much of
the window. These plots describe the dead points as the energy
constraint changes. Testing charge decorrelation in the constrained
updates requires runs at fixed cutoffs.
[Occupancy heatmap](production_24161890/charge_depth/charge_occupancy_full.png) ·
[β=0.61 window and quadrature weight](production_24161890/charge_depth/charge_evolution_target_window.png) ·
[Per-stream charge](production_24161890/charge_depth/stream_Q_U_target_window.png) ·
[Fixed-cutoff pilot](L72_FIXED_CUTOFF.md)

## Runtime

| CPU | Streams | Median loop wall s/update | Median initialization CPU min | Median process wall min |
| --- | ---: | ---: | ---: | ---: |
| AMD EPYC 7742 | 16 | 0.1864 | 43.2 | 59.0 |
| AMD EPYC 9654 | 8 | 0.1883 | 31.8 | 47.5 |

Each simulation job ran four streams concurrently. The maximum measured
process time was 59.5 minutes. The earlier 31,000-proposal benchmark
measured 0.2305 loop wall s/update on the 7742 with ten concurrent
streams. The saved runs differ in allocation and initialization.
[Per-stream timings](production_24161890/timings.csv) · [Earlier timing](README.md#measured-ubelix-runtimes)
