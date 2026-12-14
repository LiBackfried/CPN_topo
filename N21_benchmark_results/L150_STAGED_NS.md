# N=21 L=150 reweighting from β₀=0.60

All NS streams start in the β₀=0.60, θ=0 prior. The campaign tests
whether those streams reach β=0.70–0.75 at a practical depth.

## Stages

| Stage | Cumulative NS updates per stream | New updates | Purpose |
| --- | ---: | ---: | --- |
| Pilot | 500 | 500 | Measure live-point initialization and NS loop times |
| First continuation | 10,000 | 9,500 | Check early depth and stream weight diagnostics |
| Second continuation | 20,000 | 10,000 | Revisit stability and target weight concentration |
| Third continuation | 50,000 | 30,000 | Assess the reach of β₀=0.60 at greater depth |

The four independent hot starts each use 50 live points, 20,000 cycles of
warmup, spacing 4,096 cycles, four overrelaxation sweeps, and 67,500
proposals per NS update. Each initial live set costs 224,800 MC cycles
with the current initializer. The pilot records its exact wall time and
measures the initial live-point energy and Q_U after 25 cooling sweeps.
[MCMC spacing evidence](MCMC_PRIOR_200K_RESULTS.md) · [Local loop timing](../N21_volume_benchmark_20261124/REPORT.md)

The listed continuation depths are planning checkpoints. Use the
measured cost and depth diagnostics to choose whether to submit the
next stage. The launcher accepts other cumulative depths if needed.

## UBELIX job record

| Stage | Simulation job | Dependent analysis job | Cumulative updates per stream | Recorded status |
| --- | ---: | ---: | ---: | --- |
| Timing pilot | 24595691 | 24595692 | 500 | Analysis complete |
| First continuation | 24732621 | 24732622 | 10,000 | Analysis complete |
| Second continuation | 24881442 | 24881443 | 20,000 | Analysis complete |
| Third continuation | 24995405 | 24995406 | 50,000 | Analysis complete |

- Scratch campaign `/scratch/network/users/lb25v444/out_data/ns_N21_L150_b060.XNlKjLhM`
- Pilot analysis output `/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N21_benchmark_results/L150_stage_24595692`
- First continuation uses the checkpoints from simulation `24595691`. The launcher resolved the scratch path to `/rs_scratch/users/lb25v444/out_data/ns_N21_L150_b060.XNlKjLhM`.
- First continuation analysis output `/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N21_benchmark_results/L150_stage_24732622`
- Second continuation resumes simulation `24732621` in the same scratch campaign and adds 10,000 updates per stream.
- Second continuation analysis output `/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N21_benchmark_results/L150_stage_24881443`
- Third continuation resumes simulation `24881442` in the same scratch campaign and adds 30,000 updates per stream. The submission requested 16 hours of wall time.
- Third continuation analysis output `/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N21_benchmark_results/L150_stage_24995406`

```bash
sacct -j 24595691,24595692 --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS
sacct -j 24732621,24732622 --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS
sacct -j 24881442,24881443 --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS
sacct -j 24995405,24995406 --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS
```

## Pilot results

All four streams completed. On AMD EPYC 7742, median live-point
initialization took 6.09 h (5.96–6.22 h), and median NS loop time was
0.997 s/update (0.808–1.195 s/update). The longest process took 6.39 h.
The loop ran 2.09 times slower than the 0.4765 s/update local smoke
benchmark, measured on a different machine. The earlier 35 h
initializer projection used the timing of a regular MCMC run that
measured and cooled configurations every cycle. The measured NS
initializer has a different workload.
[Pilot timings](L150_stage_24595692/timing.csv) · [Local benchmark](../N21_volume_benchmark_20261124/REPORT.md)

At the source β=0.60, the pilot gives ⟨E⟩/(NV) = 1.716930(180) and
10⁴χₜ = 9.30(62), consistent with the direct MCMC values 1.7167245(76)
and 9.312(256). Across the 200 initial live points, mean Q_U was 0.21
and mean Q_U² was 22.17. These checks use the charge at 25 cooling sweeps.
[Initial live sets](L150_stage_24595692/initial_live_summary.csv) · [Direct MCMC](MCMC_PRIOR_200K_RESULTS.md)

At the common energy cutoff ε ≈ 0.853789 (−log X = 9.055), the final
tenth of retained points carries 85.1% of the weight at β=0.61 and
essentially all of it at β=0.70–0.75. In the target range, the largest
stream contributes 46.4–54.7% of the weight and the quadrature ESS
falls from 13.9 to 8.9. The 500-update pilot leaves the target range
unresolved and provides a timing basis for the 10,000-update checkpoint.
The extra 9,500 updates project to 2.63 h at the median pilot rate or
3.15 h at the slowest pilot rate, excluding checkpoint loading and
assuming a comparable loop rate at greater depth.
[Analysis report](L150_stage_24595692/REPORT.md) · [Coverage diagnostics](L150_stage_24595692/depth.csv)

## Results at 10,000 updates per stream

All four streams completed the extra 9,500 updates. Median checkpoint
loading took 0.18 s. The median NS loop time rose from 0.997 to
1.264 s/update on AMD EPYC 7742, about 27% above the pilot rate. The
four rates ranged from 0.978 to 1.330 s/update. The longest process
took 3 h 31 min. Another 10,000 updates to reach the 20,000 checkpoint
would take about 3.5–3.7 h at the observed median and slowest rates,
assuming comparable loop timings.
[Continuation timings](L150_stage_24732622/timing.csv)

The common cutoff moved from ε = 0.853789 at −log X = 9.055 to
ε = 0.833981 at −log X = 198.32. At β=0.61, the final tenth of
the retained ranks now carries about 5 × 10⁻¹³ of the sampled target
weight. This puts the sampled weight well inside the available range.
The 500-update prefix was cutoff dominated, so the next depth is
needed for a stability comparison. The four-stream estimate
ξ_L² = 9 ± 27 is still unresolved.

At β=0.62, the final tenth still carries 98.9% of the target weight.
At β=0.70–0.75, it carries essentially all of it. All four streams
contribute at those targets, with the largest stream carrying
28.1–30.1%, so the main issue seen here is the common energy cutoff.
The 20,000-update checkpoint is the next test of depth at β₀=0.60.
[Continuation report](L150_stage_24732622/REPORT.md) · [Depth comparison](L150_stage_24732622/depth.csv)

## Results at 20,000 updates per stream

All four streams completed the extra 10,000 updates. On AMD EPYC 7742,
the median NS loop rate was 0.979 s/update (0.857–1.026 across streams).
The longest process took 2 h 51 min. The 30,000 additional updates to
reach 50,000 project to 8.2–8.5 h at this stage's median and slowest
rates, or 11.1 h at the slowest rate from the previous continuation.
[Continuation timings](L150_stage_24881443/timing.csv)

The common cutoff fell from ε = 0.833981 to 0.823812, and −log X
increased from 198.32 to 397.755. The final-tenth weight is the
fraction of the sampled target weight carried by the deepest
10% of retained points.

| Target β | Final-tenth weight at 10,000 | Final-tenth weight at 20,000 | Depth comparison |
| ---: | ---: | ---: | --- |
| 0.61 | Negligible | Negligible | Action density, ξ_L² and χₜ agree to numerical precision across the two prefixes. ξ_L² = 9 ± 27 remains imprecise. |
| 0.62 | 98.9% | 0.038% | The sampled weight has moved into the interior. The action density shifted from 0.834284 to 0.829987, so stability needs a deeper comparison. |
| 0.64–0.75 | Essentially 100% | Essentially 100% | The target weight remains concentrated at the common cutoff. |

At β=0.70–0.75 the largest stream contributes 29.5–31.0% of the
target weight. The common cutoff still limits reweighting to that
range. The 50,000-update stage is the next planned depth test from
the same β₀=0.60 checkpoints.
[Continuation report](L150_stage_24881443/REPORT.md) · [Depth comparison](L150_stage_24881443/depth.csv)

## Results at 50,000 updates per stream

All four streams completed the extra 30,000 updates. Median loop time
was 0.833 s/update (0.795–0.840 s/update across streams), and the
longest process took 7 h. The common energy cutoff fell from
ε = 0.823812 at 20,000 updates to ε = 0.803896 at 50,000 updates
(−log X = 996.32).
[Continuation timings](L150_stage_24995406/timing.csv)

| Target β | Final-tenth weight at 50,000 | Depth comparison |
| ---: | ---: | --- |
| 0.61 | Negligible | The estimates are stable from 10,000 through 50,000 updates. |
| 0.62 | Negligible | The estimates are stable from 20,000 to 50,000. The action density stays at 0.829987(178), and ξ_L² = 10.0 ± 14.7 remains imprecise. |
| 0.64 | 99.71% | The action density shifts from 0.823876 to 0.804491 and stays near the cutoff. |
| 0.66–0.75 | Essentially 100% | The sampled weight remains concentrated at the cutoff. |

The direct β=0.75 MCMC run gives a median ε of 0.681471 and a
5th–95th percentile interval of 0.679869–0.683160. All 1,600
post-burn-in MCMC measurements lie below the common NS cutoff.
The highest observed MCMC energy density, ε = 0.684632, is still
0.119264 below it. At this depth, the β₀=0.60 NS run misses the
energy range sampled directly at β=0.75.
[Depth comparison](L150_stage_24995406/depth.csv) · [Direct MCMC energy range](mcmc_L150-b075_24995422/energy_range.csv)

## Submit on UBELIX

Sync the L150 launchers, the updated N=21 build helper, and the updated
`src/cpn_ns.c` to the UBELIX checkout. Build and submit the pilot:

```bash
cd /storage/homefs/lb25v444/cpn_nestsampl/CPN_topo
bash N21_L72_ubelix_benchmark/build_N21_ubelix.sh l150
bash N21_L150_ubelix_benchmark/submit_ubelix.sh pilot
```

The helper builds `cpn_ns_L150_N21` privately. The campaign snapshots
this executable and the analysis. Each submission uses four one-core
simulation tasks and one dependent analysis. A fresh pilot requests 40 hours.
The continuation default is 12 hours, and `NS_WALLTIME` overrides it.
The driver prints the simulation job ID, dependent analysis ID and
the scratch campaign path.

For each continuation, set `campaign` to the printed scratch campaign
path, `parent_job` to the most recent completed simulation job ID, and
`depth` to the next cumulative total:

```bash
depth=10000
bash N21_L150_ubelix_benchmark/submit_ubelix.sh continue "$campaign" "$parent_job" "$depth"
```

Use the returned simulation ID as the parent for a later 20,000- or
50,000-update stage. The worker copies the parent live configurations,
live energies and RNG state into a fresh job directory. It records the
parent for each stream. The analysis joins each lineage and removes the
repeated checkpoint measurement. Failed jobs can be retried from the
last completed parent.

If only the analysis needs a retry, set `simulation_job` to the completed
simulation ID:

```bash
bash N21_L150_ubelix_benchmark/submit_ubelix.sh analyze "$campaign" "$simulation_job"
```

## Interpret each stage

The analysis writes aggregate outputs to
`N21_benchmark_results/L150_stage_<analysis_job_id>/`. The scratch
campaign holds the configurations and raw streams.

- `timing.csv` reports initialization, loop and process wall time
  separately. `initial_live_summary.csv` gives the original live-point
  estimates for energy and charge by stream.
- `depth.csv` reweights to β=0.60, 0.61, 0.62, 0.64, 0.66, 0.68, and
  0.70 through 0.75 in 0.01 steps. It uses the stage prefixes with common
  energy support across all four streams and 200 paired whole-stream
  bootstrap replicates. If none have common support, the analysis still
  saves the timings and reports the coverage gap.
- `REPORT.md` shows the deepest prefix's target weight in the last
  tenth of retained ranks and its weight concentration across streams.

Look for target weight away from the deepest sampled edge, contribution
from several streams, and stable estimates of energy, ξ_L² and
susceptibility across consecutive depths. These are empirical coverage
checks. The four-stream uncertainty estimates are exploratory. Direct
MCMC at a target coupling can check the reweighted observables after
the coverage diagnostics stabilize.
