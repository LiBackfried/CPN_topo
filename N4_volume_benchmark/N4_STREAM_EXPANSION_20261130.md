# L66/L90 to 24 streams and L120 to 32 streams

The user reported submission on 2026-11-30 using the command below.
On 2026-12-01 the L66 analysis **24165971** is pulled with completion markers;
see [the results review](../N4_L66_res/RESULTS_24_STREAMS_REVIEW_20261201.md).
User-provided L90 accounting reports batch 1 **NODE_FAIL** and batches 2/3
**COMPLETED**. Replacement **24211897** was used in analysis **24212058**,
which is now pulled and complete; see [the L90 review](../N4_L90_res/RESULTS_24_STREAMS_REVIEW_20261201.md).
Obsolete analysis 24165977 was cancelled by the user. For L120, final stage
**24165980 NODE_FAIL** blocked **24165985**. The user reported submission of
replacement **24229114**, repeating only the final 100k from completed 200k
parent **24165979**, and analysis **24229115**, with **afterok:24229114**.
That analysis reuses completed **24165984**, totals 32 streams, and reuses
MCMC **22780263**. It is now pulled with completion markers checked on
2026-12-02; see [the 32-stream review](../N4_L120_res/RESULTS_32_STREAMS_REVIEW_20261202.md)
and [the final-stage recovery](L120_FINAL_STAGE_RECOVERY_20261201.md).
Remote accounting has not been
independently checked. This campaign is already
submitted; do not rerun the submission command to monitor it.

```bash
bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh
```

Campaign records, seeds, logs and analysis retry commands on UBELIX:

```text
/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N4_volume_benchmark/stream_expansion.tNmGFo
```

| L | Batch | Simulation jobs in stage order | Seed base (four consecutive seeds) |
| --- | --- | --- | --- |
| 66 | 1 | 24165967 | 939747230 |
| 66 | 2 | 24165969 | 850358525 |
| 66 | 3 | 24165970 | 992770505 |
| 90 | 1 | 24165974 | 955605182 |
| 90 | 2 | 24165975 | 1022896695 |
| 90 | 3 | 24165976 | 1958791518 |
| 120 | 1 | 24165978 → 24165979 → 24165980 | 364179709 |
| 120 | 2 | 24165981 → 24165983 → 24165984 | 866339358 |

L120 stages resume the same four streams per batch at 100k, 200k and 300k
cumulative updates; stage jobs do not represent additional independent streams.

| L | Queued analysis | `afterok` input leaves | Total streams | Reused MCMC |
| --- | --- | --- | --- | --- |
| 66 | 24165971 | 24165967, 24165969, 24165970 | 24 | 22587511 |
| 90 | 24165977 | 24165974, 24165975, 24165976 | 24 | 22635137 |
| 120 | 24165985 | 24165980, 24165984 | 32 | 22780263 |

The [submission manifest](reported_stream_expansion_jobs_20261130.tsv) records
all 15 jobs, seed ranges, dependencies, parameters, old leaves and expected
output paths. Expected analysis directories are
`N4_L66_res/streams24_p26136_analysis_24165971/`,
`N4_L90_res/streams24_p48600_analysis_24165977/`, and
`N4_L120_res/streams32_p172800_analysis_24165985/`; these are planned paths,
not evidence of completed output.

The helper submits the batch scripts with `sbatch`. It creates **32 fresh
independent streams**, in four-stream batches, and queues one analysis per
volume with `afterok` dependencies on that volume's new leaves.

| L | Existing + fresh = total | Proposals/update | Updates/stream | New batches and stages | Time per simulation job |
| --- | --- | --- | --- | --- | --- |
| 66 | 12 + 12 = 24 | 26136 (6 L²) | 110000 | Three batches, one 110k stage each | 4 h |
| 90 | 12 + 12 = 24 | 48600 (6 L²) | 210000 | Three batches, one 210k stage each | 12 h |
| 120 | 24 + 8 = 32 | 172800 (12 L²) | 300000 | Two batches, three 100k stages each | 12 h |

This submits **12 simulation jobs and three analysis jobs**. Simulation jobs
request four single-threaded tasks. Analyses request one CPU and 8 GiB, with
8 h for L66/L90 and 12 h for L120. These are allocation limits, not measured
runtimes. Each volume can reach analysis independently of the others.

All streams use N=4, source beta=0.7, theta=0, 50 live points, 20 initialization
cycles, eight cycles between initial live points, four microcanonical updates,
normalization every cycle, and 50 cooling steps measured every five cooling
steps. The proposal counts and depths match the existing cohorts. This expands
statistics at fixed settings; it does not lengthen the old streams. L120's
separate 86400-proposal cohort remains separate.

## Inputs and safeguards

The default scratch root is `/scratch/network/users/lb25v444/out_data`; an
absolute `NS_SCRATCH` overrides it for both submission and analysis.
Existing NS leaves are below
`ns_N4_beta0p7_volume_benchmark/L<L>/job_<ID>/`:

| L | Existing four-stream NS leaves | Reused three-chain MCMC | Direct MCMC beta |
| --- | --- | --- | --- |
| 66 | 22587433, 22587434, 22587435 | 22587511 | 0.9 |
| 90 | 22810844, 22810845, 22810846 | 22635137 | 0.95 |
| 120 | 23502237, 23502240, 23615821, 23615824, 23615827, 23615830 | 22780263 | 1.0 |

MCMC groups are `mcmc_66_N4_beta0p9_3x100k`,
`mcmc_90_N4_beta0p95_3x100k`, and `mcmc_120_N4_beta1p0_3x100k`.
Despite their historical directory names, the expected references have one
million MC cycles per chain, measurements every ten cycles.

Before any submission, the helper checks completion markers, counts,
configurations, N=4 logs, and cumulative NS depth through every `parent_run`
link. Older MCMC outputs may omit `lattice` and `tasks` marker files; their
three saved chain configurations and N=4 logs validate the reference instead.
If either optional marker exists, it must agree with the expected value.
It checks the saved N=4 executable in the first old NS leaf of each
volume and reuses it: **no rebuild is needed**. Each new job gets its own
scratch directory and each task its own working directory.

The seed plan excludes the old NS and MCMC seeds, the separate lower-proposal
L120 cohort, the four source-pilot seeds, and seeds recorded in prior expansion
plans. All 32 new seeds are distinct positive integers. For L120, stages two
and three inherit the first stage's seed and copy checkpoints into new job
directories; the parents remain untouched. The worker validates checkpoint
files before resuming. Analysis follows ancestry and drops duplicated initial
checkpoint measurements when joining segments.

## Records and recovery

Records and Slurm logs are saved in a new repository directory:

```text
N4_volume_benchmark/stream_expansion.<random>/
```

It contains `jobs.tsv`, `settings.tsv`, `existing_streams.tsv`,
`planned_seeds.tsv`, `excluded_seeds.tsv`, executable/source hashes, the Git
revision, and `retry_L66_analysis.txt`, `retry_L90_analysis.txt`, and
`retry_L120_analysis.txt`. Successful submissions are recorded immediately.

After submission, inspect `jobs.tsv` and check allocations with `sacct` or
`scontrol`: simulations should have four CPUs and analyses one. If submission
stops partway through, inspect these records before taking further action.
Rerunning the main helper creates another fresh campaign; it is not a retry
mechanism. To rerun only an analysis after its input jobs complete, execute
the command saved in its `retry_L<L>_analysis.txt` file. Each analysis uses its
new Slurm job ID for a new output directory and refuses to overwrite an
existing directory.

## L90 node-failure recovery

Recovery submissions are now user-reported (2026-12-01):

| Role | Job | Dependency / reused inputs |
| --- | --- | --- |
| Replacement of failed batch 24165974 | **24211897** | Four streams; original seeds 955605182–955605185 |
| New analysis | **24212058** | **afterok:24211897**; also reuses completed 24165975/24165976 |

The analysis combines old leaves 22810844/22810845/22810846 and fresh leaves
24211897/24165975/24165976, totaling **24 streams**, with MCMC **22635137**.
Expected output is `N4_L90_res/streams24_p48600_analysis_24212058/`.
The user cancelled obsolete analysis 24165977. The
[recovery manifest](../N4_L90_res/reported_recovery_jobs_20261201.tsv) records
the accepted job IDs, seed range and paths. Analysis 24212058 is now pulled
with main and charge-distribution completion markers; see the L90 review.
Do not rerun the submission or retry helpers to monitor these jobs.

User-provided accounting on 2026-12-01 reports:

| Job | State | Elapsed | Exit code |
| --- | --- | --- | --- |
| 24165974, batch 1 | NODE_FAIL | 03:28:33 | 1:0 |
| 24165975, batch 2 | COMPLETED | 05:23:55 | 0:0 |
| 24165976, batch 3 | COMPLETED | 05:28:06 | 0:0 |
| 24165977, analysis | PENDING | 00:00:00 | 0:0 |

The original analysis's `afterok` dependency cannot be satisfied by the failed
batch. The recovery command used on UBELIX was:

```bash
bash N4_volume_benchmark/recover_L90_nodefail_24165974_ubelix.sh
```

This helper was used for the reported replacement submission. It checks current
accounting and the two completed batch markers before submitting anything.
It restarts **only four replacement streams**, with original seeds
955605182–955605185, at 48600 proposals/update and 210000 updates per stream,
with the same N=4 executable and initialization. The failed output is retained
and excluded from analysis. This is a fresh restart, not a checkpoint resume;
the final combined ensemble still has 24 independent streams.

The replacement requests four CPUs and 12 h. A new one-CPU, 8 GiB, 8 h analysis
uses the replacement plus completed jobs 24165975/24165976 and reuses MCMC
22635137. Only the active replacement is a scheduler dependency; completed
batches are validated through their saved markers and the analysis preflight.
After recording both new submissions, the helper cancels only
the obsolete pending analysis 24165977. It does not resubmit completed batches
or change any L66/L120 jobs. Job IDs, seed ranges, logs and an analysis retry
command are written under
`N4_volume_benchmark/stream_expansion.tNmGFo/L90_nodefail_24165974_recovery/`.

The helper refuses a second attempt when that recovery directory exists.
If analysis submission fails after the simulation was accepted, run the
analysis-only helper below instead of submitting the replacement again;
check or cancel obsolete pending analysis 24165977 separately in that case. The old
campaign's `retry_L90_analysis.txt` still references the failed job and must
not be used for this recovery.

On 2026-12-01, the user reported that the replacement simulation was accepted,
but analysis submission failed with `Job dependency problem`. Its replacement
ID was subsequently reported as **24211897**. The corrected analysis-only
retry queued **24212058**, depending only on that replacement. Remote
accounting has not been independently checked. The user had already cancelled 24165977.
The original helper incorrectly included old completed jobs in a new
`afterok` dependency. Slurm requires such dependencies to be submitted while
the target is active or within `MinJobAge` after it ends; expiration of those
old controller records is a likely explanation, although not independently
confirmed. See [the Slurm dependency documentation](https://slurm.schedmd.com/sbatch.html#OPT_dependency).

The command used successfully to recover **analysis only** was:

```bash
bash N4_volume_benchmark/retry_L90_recovery_analysis_ubelix.sh
```

It reads the already accepted replacement ID from `jobs.tsv`, validates
completed batches 24165975/24165976, and depends only on the replacement if
it is active. If its completion marker exists, it validates that batch and
submits without a scheduler dependency. Failed or unknown replacement states
without a completion marker are rejected. The analysis still validates all
input completion markers before reading data. The helper records the analysis
ID, refreshes `retry_analysis.txt`, and refuses another submission once an
analysis row exists. It never submits simulation jobs. The earlier remote
`retry_analysis.txt` contained the rejected dependency; the successful helper
refreshes it to invoke the corrected analysis-only retry.

## Dependent analysis

Outputs are written under the repository:

```text
N4_L66_res/streams24_p26136_analysis_<ANALYSIS_JOB_ID>/
N4_L90_res/streams24_p48600_analysis_<ANALYSIS_JOB_ID>/
N4_L120_res/streams32_p172800_analysis_<ANALYSIS_JOB_ID>/
```

The analysis uses 200 whole-stream bootstrap replicates, re-merging dead points
and recomputing canonical weights in every replicate. The existing MCMC
references use a 20000-cycle thermalization cut and blocks of 512 saved
measurements. MCMC comparisons are made only at each reference's own beta.
No new MCMC simulations or thermalization audit are included.

Each volume gets:

- Separate **old**, **fresh**, and **combined** canonical estimates and errors
  in `observables.csv`, plus `old_fresh_differences.csv`. Targets are
  beta=0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00 for L66 and
  beta=0.90, 0.95, 1.00 for L90/L120.
- Action-distribution and conditional G0/Gk comparisons for all three cohorts,
  using the same 32 MCMC action bins, bootstrap covariance, and 1000 joint
  diagnostic draws. Action and correlator diagnostics are reported separately.
- A beta=1 depth scan in `depth.csv`: 80k/100k/110k for L66,
  150k/180k/210k for L90, and 240k/270k/300k for L120. This tests prefix
  stability within the existing maximum depth.
- Stream-count checks with four random orderings: 8/12/16/full24 for L66/L90
  and 8/16/24/full32 for L120. These overlapping subsets describe ordering
  dependence and error scaling; they are not independent replications.
- Exact measured first and second moments of all three charge definitions in
  `ns_charge_moments.csv`, `mcmc_charge_moments.csv`, and `charge_moments.csv`.
  The NS moments use canonical weights and the full ensemble's bootstrap;
  they are not reconstructed from a Gaussian fit or histogram centers.
- Canonically weighted charge histograms for all target betas under
  `charge_distributions/`, including the direct MCMC overlay at the matching
  beta, bootstrap errors, and linear/logarithmic PNG/PDF plots. Charges use
  the saved 50-cooling-step measurements.

`inputs.json` records paths, seeds, parameters, analysis settings, and source
hashes; `streams.csv` identifies old versus fresh streams. `completed` is
written only after the entire analysis, including charge distributions,
finishes. The separate charge-versus-depth plotting workflow is not rerun by
this campaign.

## Local verification

The launcher integration test uses mocked Slurm and simulation executables;
it performs no real submissions. It exercises all 12 simulation stages, all
three dependent analyses, parameter inheritance, ancestry, seed collisions,
and partial submission failures. Numerical tests exercise canonical weights,
exact charge moments, cohort separation, and the complete analysis pipeline.

```bash
bash -n N4_volume_benchmark/n4_stream_expansion_plan.sh
bash -n N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh
bash -n N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh
bash tests/test_N4_stream_expansion_launchers.sh
python -m unittest discover -s tests -v
```
