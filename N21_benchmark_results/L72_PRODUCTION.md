# N=21 L=72 near-source nested sampling

This campaign uses 24 fresh hot-start streams at source β=0.60 and θ=0.
Each stream has 50 live points, 20,000 warmup cycles, 2,048 cycles between
initial live-point draws, 31,000 proposals per NS update and 5,000 NS
updates (`num_ns_meas 5001`). The initializer uses 122,400 MC cycles
per stream including warmup.

## Basis for the settings

- **Live-point spacing.** In the four 200,000-cycle direct MCMC chains,
  the largest absolute autocorrelation at lag 2,048 was about 0.068
  across both late cuts and both cooled charge observables. At lag eight
  it was about 0.97 for Q_U. Use 2,048 for this test and retain the
  20,000-cycle warmup from the late prior diagnostic. The susceptibility
  still varies across the L=72 MCMC chains. Agreement of the new NS
  ensemble with direct MCMC and the charge-versus-depth plots are
  checks on the new settings. [Prior diagnostics](MCMC_PRIOR_200K_RESULTS.md)
- **Reweighting depth.** In the previous 31,000-proposal arm, the tested
  2,000-update prefix put 0.47% of the β=0.61 quadrature weight in the
  last tenth of the retained ranks. The 5,000- and 20,000-update
  estimates agreed to the recorded precision. Keep 5,000 and check
  prefixes of 2,000, 3,500 and 5,000 with the new initialization.
  [Depth scan](L72_NEAR_SOURCE_RESULTS.md)
- **Stream count.** The 31,000-proposal arm was within one combined
  standard error of direct MCMC on all four reported observables at
  β=0.60 and β=0.61. This campaign estimates errors from the 24 new
  streams with a whole-stream bootstrap. The old streams provide a
  separate comparison. [Direct MCMC comparisons](MCMC_PRIOR_200K_RESULTS.md)

## Submit on UBELIX

Sync the launchers and analysis sources to the UBELIX checkout.
The existing timed `cpn_ns_N21` can be reused. If it needs to be built,
run the isolated N=21 build helper first.

```bash
cd /storage/homefs/lb25v444/cpn_nestsampl/CPN_topo
# Run the build only if the timed NS executable is missing.
bash N21_L72_ubelix_benchmark/build_N21_ubelix.sh ns
bash N21_L72_ubelix_benchmark/submit_production_ubelix.sh
```

The driver snapshots the executable and analysis files under
`/scratch/network/users/lb25v444/out_data/ns_N21_L72_production.*/`.
It submits six four-stream jobs with a six-hour request each and a
dependent analysis after all six succeed. Each stream uses its own
working directory and a seed derived from its Slurm job ID and task
index. The driver prints the campaign path, job IDs, results directory
and `sacct` command. The job files request completion and failure email.

## Expand the completed 24 streams to 32

Sync the updated production launcher, analysis worker and summarizer to
UBELIX. From the checkout, run:

```bash
cd /storage/homefs/lb25v444/cpn_nestsampl/CPN_topo
bash N21_L72_ubelix_benchmark/submit_production_ubelix.sh expand
```

This reads the original production campaign on scratch and verifies
its snapshot checksums and the six completed job directories. The
expansion uses that snapshot's executable, simulation worker, and
input template. Slurm starts two fresh four-stream jobs using the same
20,000-cycle warmup, 2,048-cycle spacing, four overrelaxation sweeps,
31,000 proposals per update, and 5,000 updates per stream. Seeds derive
from the new Slurm job IDs and task indices.

The dependent analysis reads all 32 streams from their two scratch
campaigns. It writes the pooled depth scan, whole-stream bootstrap
errors, and charge-versus-depth plots to a new
`production_<analysis_job_id>/` directory. It also writes
`fresh8_depth.csv` for a separate comparison with the archived
24-stream estimates and saves the original and new job manifests.
The launcher accepts the original scratch campaign path as an
optional argument after `expand`. Raw streams stay on scratch.

## Reported UBELIX submission

The submission output records six simulation jobs with four streams each.
Analysis job `24161890` depends on all six simulations succeeding.
The completed analysis is reviewed in the [24-stream results](L72_PRODUCTION_RESULTS.md).

| Batch | Simulation job |
| ---: | ---: |
| 1 | 24161884 |
| 2 | 24161885 |
| 3 | 24161886 |
| 4 | 24161887 |
| 5 | 24161888 |
| 6 | 24161889 |

Scratch campaign `/scratch/network/users/lb25v444/out_data/ns_N21_L72_production.FxkyaWbN`.

Worktree results `/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N21_benchmark_results/production_24161890`.

```bash
sacct -j 24161884,24161885,24161886,24161887,24161888,24161889,24161890 \
  --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS
```

## Analysis in the worktree

The dependent job writes aggregate results to
`N21_benchmark_results/production_<analysis_job_id>/`.

- `depth.csv` gives normalized quadrature estimates and 500 whole-stream
  bootstrap errors at β=0.60 and 0.61, with paired shifts across prefixes
  and diagnostics for late weight and stream weight concentration.
- `timings.csv` and `timing_summary.csv` separate NS loop wall time,
  initialization CPU time and total process wall time.
- `charge_depth/` contains PNG and PDF plots of Q_U, Q_z and Q_plaquette
  versus expected source-prior depth −log X, including a zoom on the
  central 99.8% of the β=0.61 weight. The occupancy heatmap counts
  every retained dead point in its depth slice. A separate curve gives
  normalized β-dependent quadrature weight versus depth. Charges are
  evaluated after 25 cooling sweeps. The raw histories and the compact
  replot cache stay on scratch.

If only the analysis needs a retry, use the same campaign snapshot
from the UBELIX checkout. Set `campaign` to the printed absolute scratch
path first.

```bash
sbatch --chdir="$campaign" "$campaign/snapshot/analyze_production_ubelix.sh" "$campaign"
```
