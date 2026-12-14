# CP³ volume and reweighting benchmark on UBELIX

The user reported submitting the [56-to-72-stream expansion](N4_72_STREAMS_20261211.md)
on 2026-12-11 under `streams72.9GBhYW`. The analysis jobs are **24881403**
(L66), **24881408** (L90), and **24994627** (L120, 172,800 proposals/update).
The L120 [batch 4 recovery](reported_N4_72_L120_recovery_jobs_20261213.tsv)
supersedes the original analysis `24881421`. The [submission manifest](reported_N4_72_stream_jobs_20261211.tsv)
records the original jobs, dependencies, and seeds. All three analyses are
pulled and complete. See the [L66/L90 results](N4_72_STREAMS_20261211.md#pulled-l66-and-l90-results-checked-2026-12-13)
and [L120 results](N4_72_STREAMS_20261211.md#pulled-l120-results-checked-2026-12-14).

The user reported submission of the L66/L90/L120 expansion from **44 to 56
streams each** on **2026-12-09**, under `streams56.BRN4Gw`. It adds twelve
independent streams per volume. Dependent old44/fresh12/full56 analyses are
**24732555** (L66), **24732559** (L90), and **24732569** (L120). See
[the 56-stream setup](N4_56_STREAMS_20261209.md) for parameters, resources,
records and guarded analysis retries and
[the submission manifest](reported_N4_56_stream_jobs_20261209.tsv) for jobs,
seeds and dependencies. The pulled analyses and charge exports have completion
markers for all three volumes. Do not rerun the submission helper to monitor
this campaign.

The user reported submission of the L66/L90/L120 expansion from **32 to 44
streams each** on **2026-12-07**, under `streams44.7xxO6u`. It adds 12
independent streams per volume. Dependent old32/fresh12/full44 analyses are
**24595654** (L66), **24595658** (L90), and **24595668** (L120). All three
are now pulled and complete (checked 2026-12-09); see
[the 44-stream results review](N4_44_STREAMS_REVIEW_20261209.md). See
[the 44-stream setup](N4_44_STREAMS_20261207.md) for parameters, records and
guarded analysis retries and [the submission manifest](reported_N4_44_stream_jobs_20261207.tsv)
for all jobs, seeds and dependencies. Raw scratch histories and remote
accounting were not queried; do not rerun the submission helper to monitor
this campaign.

The user reported submission of the L66/L90 expansion from **24 to 32 streams
each** on **2026-12-03**, under `streams32.GAkWqc`. Fresh jobs are
**24393417/24393418** for L66 and **24393420/24393421** for L90; dependent
analyses are **24393419/24393422**, respectively. Both are now pulled and
complete (checked 2026-12-04). See
[the results review](L66_L90_32_STREAMS_REVIEW_20261204.md),
[the 32-stream setup](L66_L90_32_STREAMS_20261202.md) for parameters, records
and guarded analysis retries, and [the submission manifest](reported_L66_L90_32_stream_jobs_20261203.tsv)
for seeds and dependencies. Raw scratch histories and remote accounting were
not queried; do not rerun the submission helper to monitor this campaign.

The [2026-12-14 summary figures](summary_figures_20261214/) use the pooled
72-stream results at L66, L90 and L120 (172800 proposals). They include
correlation lengths, susceptibilities, energies, charge moments and charge
distributions. The L120 baseline with 24 streams and 86400 proposals appears
as a separate series in the canonical figures and the beta=1 proposal
comparison. The [2026-12-11 figures](summary_figures_20261211/) preserve the
56-stream snapshot, and the [2026-12-04 figures](summary_figures_20261204/UPDATED_DATA_STATUS.md)
preserve the 32-stream snapshot.

The [fixed-beta volume figures](common_beta_comparison_20261214/) compare
all five volumes at beta 0.90, 0.95 and 1.00. See the
[common-beta reweighting guide](VOLUME_BETA_SCAN.md#common-beta-comparison-for-the-current-ensembles)
for the prepared jobs that fill the lower couplings at L90 and in both
L120 cohorts.

To regenerate the figures from the copied results, use `fpaction2` from the
repository root:

```powershell
python N4_volume_benchmark/plot_physics_summary.py
python N4_volume_benchmark/plot_energy_summary.py
python N4_volume_benchmark/plot_xi_vs_volume.py
python N4_volume_benchmark/plot_charge_moments.py
python N4_volume_benchmark/plot_charge_distributions.py plot
python N4_volume_benchmark/plot_L120_proposal_charges.py plot N4_L120_res/proposals172800_24streams_analysis_23615831/charge_distributions --control N4_L120_res/streams72_p172800_analysis_24994627/charge_distributions --output N4_volume_benchmark/summary_figures_20261214/charge_distributions/L120_proposal_comparison
```

The user reported submission of the L66/L90 expansion to **24 streams each**
and the L120 172800-proposal expansion to **32 streams** on 2026-11-30.
The campaign adds 32 fresh streams. The completed, pulled analyses are now
**24165971** (L66), **24212058** (L90 recovery) and **24229115** (L120 recovery).
The original L90/L120 analyses 24165977/24165985 are obsolete. See
[the campaign guide](N4_STREAM_EXPANSION_20261130.md) and
[submission manifest](reported_stream_expansion_jobs_20261130.tsv) for jobs,
seeds, dependencies and records in `stream_expansion.tNmGFo`. Main and charge
completion markers have been checked; remote accounting was not queried.
See [the latest L120 review](../N4_L120_res/RESULTS_32_STREAMS_REVIEW_20261202.md).
The submission helper should not be rerun to monitor this campaign.

To expand the L120 doubled-proposal cohort from eight to **24 streams**, run
`bash N4_volume_benchmark/add_L120_proposals_8to24_ubelix.sh`.
It adds sixteen fresh 172800-proposal streams at 300k updates and queues
matched proposal/stream-count/action/charge analyses. See
[the expansion setup](../N4_L120_res/EXPAND_DOUBLED_PROPOSALS_24_STREAMS.md).

For L120 source-prior initialization and a separate doubled-proposal control,
run `bash N4_volume_benchmark/submit_L120_sampling_validation_ubelix.sh`.
See [the sampling-validation setup](../N4_L120_res/SAMPLING_VALIDATION.md)
for the hot/cold pilots, eight 172800-proposal streams and earlier L38 results.

For the effect of stream count on the completed L120 ensemble, run
`bash N4_volume_benchmark/submit_L120_stream_count_ubelix.sh`.
See [the stream-count check](../N4_L120_res/STREAM_COUNT_CHECK.md).

To expand the completed L120 ensemble from twelve to **24 streams**, all
at 300k updates, run `bash N4_volume_benchmark/add_L120_12_to24_300k_ubelix.sh`.
See [the L120 expansion](../N4_L120_res/ADD_12_TO24_STREAMS_300K.md).

For the completed L90/L120 twelve-stream ensembles, run the bin/block
robustness and stream-group/leave-one-out checks with
`bash N4_volume_benchmark/submit_robustness_ubelix.sh`.
See [ROBUSTNESS_STEPS_1_2.md](ROBUSTNESS_STEPS_1_2.md) for the fixed input
jobs, output tables, joint diagnostics and interpretation.

For L90/L120 matched NS and target-beta MCMC timing pilots, start with
`bash N4_volume_benchmark/benchmark_L90_L120_ubelix.sh` (L90 by default).
See [L90_L120_BENCHMARK.md](L90_L120_BENCHMARK.md) for both-volume commands,
reporting and the L90 beta=0.95 three-chain MCMC production launcher.
For the completed L90 screening jobs, their analysis launcher and the
80k-to-140k continuation, see [N4_L90_res/README.md](../N4_L90_res/README.md).
The next L90 campaign extends those four streams and adds eight fresh
ones, all to 210k: `bash N4_volume_benchmark/extend_L90_12x210k_ubelix.sh`.
See [the twelve-stream setup](../N4_L90_res/EXTEND_210K_12_STREAMS.md).
To start L120 NS screening, its beta=1.0 MCMC reference and dependent
analysis alongside L90, run `bash N4_volume_benchmark/fresh_L120_screen_ubelix.sh`.
See [N4_L120_res/README.md](../N4_L120_res/README.md) for settings and outputs.
To add eight fresh L120 streams to the completed four, all at 300k, use
`bash N4_volume_benchmark/add_L120_8x300k_ubelix.sh`. See
[the twelve-stream addition](../N4_L120_res/ADD_8_STREAMS_300K.md) for the
two-stage jobs, dependent analysis and bookkeeping.

For the seven-point beta scan comparing L22 with the 8,664-proposal L38
ensemble and optional L66, including available direct MCMC references, see
[VOLUME_BETA_SCAN.md](VOLUME_BETA_SCAN.md). Submit from the repository with
`bash N4_volume_benchmark/submit_volume_beta_scan_ubelix.sh`.
Prefix with `INCLUDE_L66=1` to include the twelve completed L66 streams and
save the three-volume analysis under repository `N4_L66_res/`.

The prepared L66 campaign, runtime measurements, submission commands and
analysis-output convention are documented in [N4_L66_res/README.md](../N4_L66_res/README.md).
It uses 26,136 proposals per update and saves analysis in repository `N4_L66_res/`.

Run nested sampling at `N=4`, `beta=0.7`, `theta=0` and reweight each lattice
separately to `beta=0.8, 0.9, 1.0`. Start with a 100-update timing pilot at
`L=22, 38, 66, 90, 120`. Extend `L=38` first to measure reweighting depth on a
larger volume. Use those results and same-volume target MCMC to decide which
larger NS runs are worth scheduling.

## What the L=22 data say

The 25 local UBELIX runs `750–774` have 50 live points and 50,000 NS updates
each. Their simulation-loop wall time was 0.0388–0.0475 s/update, with median
0.0442 s/update, from the start/end times in `log.dat`. This is the cluster
baseline for the production kernel. The five-update WSL smoke test used a
different beta and stochastic-update count.

Scanning these 25 chains with `scan_depth.py` and comparing to the deepest
shared energy range gives the following. The 99% depths count energy-ranked
dead points divided by 25. The tested prefixes in the last column had less
than 1% of their observed target mass in the final tenth of the shared ranks.
Their point estimates for action density, `xi_L_squared`, and `chi_topological`
were close to the full-chain estimates. These are depth diagnostics. Accuracy
and sampling error still need a separate check, especially for topology.

| Target beta | Depth at 99% mass | Action density at 99% mass | First tested prefix with <1% edge mass |
| --- | ---: | ---: | ---: |
| 0.8 | 2,311 | 0.67774 | 3,000 |
| 0.9 | 5,883 | 0.57924 | 8,000 |
| 1.0 | 9,872 | 0.50889 | 12,500 |

At `beta=1.0`, a 10,000-update prefix still put about 14% of its observed
target mass in the final tenth of the common ranks. Reproduce the depth scan
from the repository root with the local data next to the checkout.

```bash
python N4_volume_benchmark/scan_depth.py ../data_N4_UBELIX \
    --updates 100 500 1000 2000 3000 5000 6000 8000 10000 12500 15000 > L22_depth.csv
```

## Slurm pilot and planning estimates

See [CP³ nested-sampling kernel timings](PERFORMANCE.md) for the optimized
kernel's measured wall time at all five volumes. Run
`bash N4_volume_benchmark/time_ubelix.sh` on UBELIX to submit matched timing
pilots and generate a report. The L⁴ model below describes the original kernel.

Keep `epyc2`, `gratis/job_gratis`, one task and one CPU per chain, and
`--mem-per-cpu=512M` for the pilot. Use four independent chains per volume
and preserve 50 live points, four microcanonical sweeps, `num_norm=1`, and
the L=22 cooling settings. Start with `3 L²` stochastic proposals per NS
update, keeping the rounded 1,500 at `L=22`. The pilot uses `num_ns_meas=101`.

The original stochastic-update loop recomputed the energy over all `L²`
sites after every proposal. With `3 L²` proposals, that work grows as `L⁴`.
The first timing estimate is `0.05 s × (L/22)^4` per NS update, rounded up
from the observed L=22 maximum. The first depth estimate scales the L=22
screening prefixes (3k, 8k, 12.5k) by `(L/22)^2` at fixed live-point count.
This assumes comparable energy large-deviation behavior per site. The
result is a screening budget whose adequacy may change with volume and beta.
Times in the last three columns are projected hours **per chain**.
At fixed depth, `updates / num_live_pts` sets the expected `-log X` per
stream. Adding independent chains helps precision at the sampled depth.
Increasing the live-point count per chain requires more updates to reach
the same expected depth.

| L | Stochastic proposals | Pilot `--time` | Model s/update | β 0.8 updates, hours | β 0.9 updates, hours | β 1.0 updates, hours |
| ---: | ---: | --- | ---: | ---: | ---: | ---: |
| 22 | 1,500 | `00:10:00` | 0.05 | 3k, 0.04 h | 8k, 0.11 h | 12.5k, 0.17 h |
| 38 | 4,332 | `00:10:00` | 0.45 | 9k, 1.1 h | 23.9k, 3.0 h | 37.3k, 4.6 h |
| 66 | 13,068 | `00:30:00` | 4.05 | 27k, 30 h | 72k, 81 h | 112.5k, 127 h |
| 90 | 24,300 | `01:00:00` | 14.0 | 50.3k, 196 h | 133.9k, 521 h | 209.2k, 814 h |
| 120 | 43,200 | `03:00:00` | 44.3 | 89.3k, 1,098 h | 238.1k, 2,927 h | 372k, 4,573 h |

For a 100-update pilot the model predicts roughly 7 CPU-hours across the
20 chains, excluding initialization and filesystem overhead. Use the
longest elapsed time among concurrent chains for wall-time sizing. UBELIX
documents a 96-hour limit for `job_gratis`. On this model `L=66, beta=1.0`
already crosses it, as does every `L=90` and `L=120` target. Multiple segments
can accommodate the wall-time limit while the total CPU cost stays the same.
[UBELIX accounts, partitions and QoS](https://hpc-unibe-ch.github.io/runjobs/partitions/)

From the UBELIX repository root, build the existing N=4 executable if needed,
then submit the pilots. Check the first jobs' timing and memory before
committing the larger allocations.

```bash
bash N4_L22_runs/ns_constraint_22_N4_beta0p7_10x50000_stoc1500/build_cpn_ns_N4_ubelix.sh
sbatch --time=00:10:00 N4_volume_benchmark/run_ubelix.sh 22
sbatch --time=00:10:00 N4_volume_benchmark/run_ubelix.sh 38
sbatch --time=00:30:00 N4_volume_benchmark/run_ubelix.sh 66
sbatch --time=01:00:00 N4_volume_benchmark/run_ubelix.sh 90
sbatch --time=03:00:00 N4_volume_benchmark/run_ubelix.sh 120

sacct -j JOB_ID --format=JobID,State,Elapsed,AllocCPUS,ReqMem,MaxRSS,MaxRSSTask,ExitCode
```

Each job writes to
`/scratch/network/users/lb25v444/out_data/ns_N4_beta0p7_volume_benchmark/L<L>/job_<ID>/`.
Each `run_*` has `timing.txt` (elapsed, CPU and max RSS), `node.txt` (host and
CPU model), `stdout.log` (initialization and simulation CPU time), and the
usual measurements and checkpoints. `NS_SCRATCH` can override the absolute
base directory. The launcher takes the update count as its second argument
and sets `num_ns_meas` to that count plus one. `--ntasks` overrides the chain
count. Fresh jobs can override `NS_STOC`, `NS_INIT_SWEEPS`, and
`NS_INIT_SPACING` for sensitivity runs.

For the next allocation, fit time per update from different-length segments
on comparable CPUs. Use the slowest observed segment rate near the desired
cutoff, add initialization/copy overhead and about 30% time headroom. For
example, choose `updates_per_segment` so that
`1.3 × (overhead + updates_per_segment × slow_rate)` fits the request and
the QoS limit. Size `--mem-per-cpu` from the largest per-chain RSS with
headroom. The 50 live configurations reside on disk. Measure their size and
the size of `topo.dat` when budgeting scratch across segments. On L=22 the
measurements and acceptance log total about 75 MB per 50,000 updates and the
checkpoint about 2.3 MB per chain.

## Measure depth before scaling production

For the independent L=38 comparison at β=1.0, run
`bash N4_volume_benchmark/fresh_L38_12_ubelix.sh` on UBELIX. It submits three
fresh four-chain jobs with 35,000 updates per chain and job-derived seeds.
It uses the saved executable from job `22120845` and prints two commands
with the actual job directories to produce `N4_L38_res/L38_depth_fresh12.csv`
and `N4_L38_res/L38_depth_combined16.csv`. The 16-chain scan follows the original job's
continuation history. Use `NS_SCRATCH` if the original job lives under a
different scratch base.

### L=38 correlation-length cross-check at β=1.0

`scan_depth.py` now includes `mean_G0` and `mean_Gk` with stream-bootstrap
errors. Both correlators are already stored in `dati.dat`. Reanalyze the
existing 16-chain sample and the direct MCMC job to get their separate
estimates. In the Bash block below, set `fresh_jobs` to the three job
directories printed for the original 12-chain campaign.

```bash
module load Python SciPy-bundle matplotlib
scratch="${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}"
base="$scratch/ns_N4_beta0p7_volume_benchmark/L38"
fresh_jobs=("$base/job_JOB1" "$base/job_JOB2" "$base/job_JOB3")
mkdir -p N4_L38_res
python N4_volume_benchmark/scan_depth.py "${fresh_jobs[@]}" "$base/job_22120845" \
    --updates 30000 --targets 1.0 --bootstrap 200 > N4_L38_res/L38_correlators_combined16.csv

mcmc="$scratch/mcmc_38_N4_beta1p0_3x100k/job_22121710"
python utils/plot_mcmc.py "$mcmc" --burn-in 20000 \
    --output N4_L38_res/mcmc_correlators_burn20000
awk -F, '$1=="pooled" && $2==128 && ($5=="mean_G0" || $5=="mean_Gk" || $5=="xi_L_squared")' \
    N4_L38_res/mcmc_correlators_burn20000/binning.csv
```

From the UBELIX repository root, submit the proposal-count sensitivity run:

```bash
bash N4_volume_benchmark/fresh_L38_2xstoc_ubelix.sh
```

This uses the saved executable from job `22120845` to start twelve
independent chains at source β=0.7 with 8,664 stochastic proposals per NS
update and 35,000 NS updates per chain. It requests 45 minutes for each of
three four-chain jobs. After completion, run the analysis block printed by
the script. It compares 30,000 and 35,000 updates at β=1.0 and writes
`N4_L38_res/L38_depth_2xstoc12.csv`. Compare the 35,000-update rows from
the two NS scans with the pooled MCMC row for each observable. The two NS
proposal counts define separate ensembles.

#### Compare correlators at matched action density

Use the files from both NS ensembles and MCMC job `22121710`. The three
doubled-proposal jobs are `22320950`, `22320951`, and `22320952`, as supplied
by the user on 2026-11-18. From the UBELIX repo root, submit the analysis:

```bash
sbatch N4_volume_benchmark/analyze_L38_action_bins_ubelix.sh 22320950 22320951 22320952
```

The batch analyzes the two NS settings separately against the same MCMC
reference. It uses 35,000 NS updates per chain, reweights to β=1.0, and
uses the 20,000-step MCMC burn-in cut with 128-measurement jackknife blocks.
The 16 bin intervals are set by MCMC quantiles over its central 99%
of sampled action density and are held fixed during resampling. Each NS
bootstrap draw remerges and reweights whole streams.

Pull `N4_L38_res/action_bins/` after the analysis finishes. Both `stoc4332/`
and `stoc8664/` contain `comparison.png`, `bins.csv` and `summary.csv`.
`bins.csv` reports the target mass and conditional correlator means for
each method and bin. In `summary.csv`, `within_bin` combines the conditional
differences using the average bin masses, while `bin_weight` combines the
mass differences using the average conditional means. These terms sum to
the NS-minus-MCMC difference over the common range after renormalizing
there. Add `outside_range_effect` to recover the difference over the full
sampled range. The three terms are correlated. Check the dependence on bin
width with `--bins` if steep variation inside a bin could explain a
conditional difference.

To repeat the comparison with 32 bins, submit:

```bash
sbatch N4_volume_benchmark/analyze_L38_action_bins_ubelix.sh 22320950 22320951 22320952 32
```

Pull `N4_L38_res/action_bins_32bins/` after completion. Its `stoc4332/` and
`stoc8664/` subdirectories each contain `comparison.png`, `bins.csv` and
`summary.csv`. Compare the `within_bin` and `bin_weight` terms with the
16-bin summaries in `N4_L38_res/action_bins/`. Omitting the final bin-count
argument uses the original 16-bin analysis and output paths.

#### Add twelve more 8,664-proposal chains and analyze all ensembles

From the repository root on UBELIX, run:

```bash
bash N4_volume_benchmark/fresh_L38_2xstoc_ubelix.sh --more
```

This submits three four-chain jobs with 35,000 NS updates per chain, source
β=0.7, and 8,664 proposals per update. It uses job-derived seeds and the
saved executable from job `22120845`. It also submits an analysis batch
with an `afterok` dependency on all three new jobs. The existing doubled
jobs are `22320950`, `22320951` and `22320952`.

The helper prints and records a unique output directory such as
`N4_L38_res/extra8664.ABCDEF/` inside the repository. The simulation files
go to `$NS_SCRATCH/ns_N4_beta0p7_volume_benchmark/L38/job_<ID>/` with the
usual scratch default. All CSVs, plots, and the analysis Slurm log go to
the repository output directory. It contains:

- `new_jobs.tsv`, `analysis_job_id.txt` and `analyze_command.txt` for the
  submitted job IDs, data locations and analysis retry command.
- `depth_fresh12.csv`, `depth_previous12.csv`, `depth_combined24.csv` and
  `depth_baseline16.csv`, each comparing 30,000 and 35,000 updates at
  target β=0.8, 0.9 and 1.0 with 200 stream-bootstrap replicates.
- `action_bins32/fresh12/`, `previous12/`, `combined24/` and `baseline16/`,
  each with `comparison.png`, `bins.csv` and `summary.csv` against the
  same direct MCMC sample at β=1.0.
- `mcmc_burn20000/` with the MCMC histories, histogram, and binning analysis
  including `mean_G0` and `mean_Gk`.
- `completed`, created after every analysis succeeds.

The first three NS analyses use 8,664 proposals. `baseline16` uses the
four original chains from leaf job `22120845` and the twelve from
`22133588`, `22133589` and `22133590`, each with 4,332 proposals. The
combined doubled-proposal estimate uses 24 independent chains. The
new batch is also analyzed alone to check its agreement with the previous
twelve chains. Each simulation job requests 45 minutes, and the dependent
analysis job requests two hours on one CPU.

#### Increase L=38 to 12,996 stochastic proposals per update

To test a further increase of 4,332 proposals per NS update, run:

```bash
bash N4_volume_benchmark/fresh_L38_2xstoc_ubelix.sh --stoc12996
```

The helper submits twelve independent fresh chains in three four-chain
jobs at source β=0.7, with 12,996 proposals per NS update and 35,000 NS
updates per chain. Each simulation job requests one hour. It uses the
saved executable from job `22120845` and independent job-derived seeds.
A dependent two-hour analysis job starts after all three simulations
finish successfully.

All analysis outputs and submission records go into a new directory
`N4_L38_res/stoc12996.XXXXXX/` in the repository. Simulation data goes to
the usual scratch base. The analysis produces:

- `depth_stoc12996_12.csv` for the new twelve chains.
- `depth_stoc8664_24.csv` for the existing doubled-proposal jobs `22320950`,
  `22320951`, `22320952`, `22583507`, `22583508` and `22583509`.
- `depth_baseline16.csv` for the sixteen 4,332-proposal chains.
- `action_bins32/` with the three corresponding comparisons against direct
  MCMC job `22121710`, and `mcmc_burn20000/` with its binning results.

Each depth scan compares 30,000 and 35,000 cumulative updates at target
β=0.8, 0.9 and 1.0 with 200 stream-bootstrap replicates. The 32-bin
comparisons use target β=1.0. The NS proposal settings remain separate
ensembles in all analyses. Pull the printed repository output directory
when its `completed` marker appears. Use the saved `analyze_command.txt`
to retry the analysis if needed.

### Volume and depth plan

1. **Extend L=38 first.** Inspect prefixes around 5k, 10k, 20k, and 35k–40k
   cumulative updates per chain, adapting the next segment length to actual
   timing and coverage. For example, after a successful 100-update L=38 job,
   add 4,900 updates. Use the same task count as the parent and point to the
   last successful segment for each further continuation.

   ```bash
   base=/scratch/network/users/lb25v444/out_data/ns_N4_beta0p7_volume_benchmark
   sbatch --time=01:15:00 N4_volume_benchmark/run_ubelix.sh 38 4900 "$base/L38/job_<pilot_ID>"
   ```

   Each continuation copies the completed parent's executable and all
   checkpoint files into its new job directory before `srun`. Parent outputs
   are read-only inputs. Failed or timed-out segments lack a `completed`
   marker and cannot serve as parents. Keep the ancestor directories while
   using the leaf. Preserve their relative layout if moving results to another
   filesystem. A branch shares its parent's seed and is part of the same stream
   for analysis.

2. **Scan prefixes at every target.** Use a single volume per command. Pass
   the latest job directory for each group of independent chains. The scanner
   follows `parent_run` links, drops the repeated measurement at each segment
   boundary, and merges streams only over the energy range they all cover.
   It compares each requested prefix with the deepest shared prefix.

   ```bash
   module load Python SciPy-bundle matplotlib
   python N4_volume_benchmark/scan_depth.py "$base/L38/job_<leaf_ID>" \
       --updates 100 1000 2500 --bootstrap 200 > L38_depth.csv
   ```

3. **Use coverage and stability together.** If the 99% target quantile hugs
   the common low-energy edge or the last tenth of ranks carries appreciable
   weight, extend the chains. Use 1% edge mass as an initial screening
   threshold. Require agreement across successive deeper prefixes in mean
   action density, `xi_L_squared`, `chi_topological` and `log_Z_ratio`. For
   a production depth decision, choose physics tolerances and use the 95th
   percentile of paired bootstrap shifts. One starting budget for truncation
   bias is 10% of the desired production statistical error, following the
   existing L=22 prefix study. The bootstrap resamples whole streams and
   uses the same draws at every depth. Four streams are for screening. Repeat
   with more independent seeds before estimating production precision.

   The CSV also reports `log_missing_target_fraction_bound`, based on the
   estimated remaining source mass `X` and the theta-zero action floor
   `H >= 0`. For these higher betas, the unseen contribution to `Z_target /
   Z_source` is at most `X` given the shrinkage estimate. A bound near zero
   in log space is uninformative. A small observed edge mass alone cannot
   exclude unseen weight. Look at concentration by stream, and check Q-sector
   coverage and both acceptance rates near the target band. Quadrature and
   stream-weight ESS measure weight concentration. Precision comes from
   agreement across independent streams and ensembles. Compare a fresh
   `NS_STOC=2 × baseline` run and longer source burn-in/live-point spacing
   at L=38 before transferring settings. A spacing or proposal-count change
   should be a separate ensemble in the scan.
   [Nested-sampling diagnostics](https://academic.oup.com/mnras/article/483/2/2044/5184484)

4. **Calibrate the energy range and compare volumes.** Run independent direct
   MCMC at `0.7, 0.8, 0.9, 1.0` on L=38, then on any larger volume under
   consideration. The [L=38, beta=1.0 MCMC setup](mcmc_38_N4_beta1p0_3x100k/README.md)
   is ready to submit. For the other ensembles, change the volume, beta and
   seeds, and keep theta and observable definitions fixed.
   Estimate equilibration and autocorrelation separately for energy and Q.
   Check that the NS common cutoff extends below the low-energy tail of the
   direct target histogram (start with its 1st percentile) and compare the
   reweighted action, correlation length and topology within errors. Inspect
   Q histories across seeds before interpreting a small susceptibility.
   Compare `xi_L/L`, `chi_topological`, and action density across volumes
   at fixed target beta only after passing these checks at each volume.

Use the measured `L=38` depth and runtime to re-budget `L=66`. For `L=90`
and `L=120`, prioritize direct target MCMC for the volume test if the pilots
confirm the projected cost of deep `beta=0.7` NS. If reweighting itself is
required at those volumes, benchmark closer source betas or a validated
faster constrained-update kernel before scheduling full chains. Changing the
source beta changes the prior and requires independent runs and analysis.
