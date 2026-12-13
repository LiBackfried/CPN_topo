# L90 screening campaign

On 2026-12-11 the user reported four new four-stream batches
**24881404–24881407**. Analysis **24881408** is pulled and complete, with
all 72 seeds verified. At beta=0.95 the pooled xi² is **54.30 ± 2.26**,
versus MCMC **54.96 ± 1.55**. The fresh16 conditional test has p=0.220.
[72-stream campaign record](../N4_volume_benchmark/N4_72_STREAMS_20261211.md)

On 2026-12-09 the user reported submission of **24732556/24732557/24732558**:
12 fresh streams at 48600 proposals/update and 210000 updates, for an
eventual **56-stream** pool. Analysis **24732559** depends on all three,
compares old44/fresh12/full56 and reuses MCMC **22635137**. The old pool
retains recovery 24211897. Records/logs:
`N4_volume_benchmark/streams56.BRN4Gw/`; pulled output:
`N4_L90_res/streams56_p48600_analysis_24732559/`.
See [the submission manifest](../N4_volume_benchmark/reported_N4_56_stream_jobs_20261209.tsv).
See [the 56-stream setup](../N4_volume_benchmark/N4_56_STREAMS_20261209.md).
The main and charge-export completion markers are present locally.

The **44-stream analysis 24595658 is pulled and complete**, checked
2026-12-09. At beta=0.95, xi²=**51.04 ± 3.42**, versus MCMC **54.96 ± 1.55**
(1.04 combined SE). Pooled action/conditional joint p values are 0.105/0.329.
Fresh12's canonical observables agree, with a borderline conditional Gk
feature (joint p=0.048). Depth is stable from 180k to 210k. See
[the 44-stream review](../N4_volume_benchmark/N4_44_STREAMS_REVIEW_20261209.md#l90).

On 2026-12-07 the user reported submission of **24595655/24595656/24595657**:
12 fresh streams at 48600 proposals/update and 210000 updates, for an
eventual **44-stream** ensemble. Analysis **24595658** depends on all three,
compares old32/fresh12/full44 and reuses MCMC **22635137**. The old pool
retains successful replacement 24211897. Records/logs:
`N4_volume_benchmark/streams44.7xxO6u/`; pulled output:
`N4_L90_res/streams44_p48600_analysis_24595658/`.
See [the submission manifest](../N4_volume_benchmark/reported_N4_44_stream_jobs_20261207.tsv).
See [the 44-stream setup](../N4_volume_benchmark/N4_44_STREAMS_20261207.md).
Main and charge-export completion markers have now been checked locally;
raw scratch histories and remote accounting were not queried.

The **32-stream analysis 24393422 is pulled and complete**, checked
2026-12-04. At beta=0.95, xi²=**48.87 ± 3.51**, versus MCMC
**54.96 ± 1.55** (1.59 combined SE). Pooled diagnostics do not flag a
discrepancy, but fresh8 gives xi²=35.09 ± 6.52 and a conditional-correlator
joint p=0.015. Depth is stable from 180k to 210k. See
[the 32-stream review](../N4_volume_benchmark/L66_L90_32_STREAMS_REVIEW_20261204.md#l90).

On 2026-12-03 the user reported submission of jobs **24393420/24393421**,
adding eight fresh streams at 48600 proposals/update and 210000 updates,
bringing L90 to **32 streams**. Analysis **24393422** was queued with
`afterok:24393420:24393421`, comparing old24/fresh8/full32 and reusing
MCMC **22635137**. The old pool includes replacement **24211897** and excludes
failed 24165974. Campaign records/logs are in
`N4_volume_benchmark/streams32.GAkWqc/`; pulled output is
`N4_L90_res/streams32_p48600_analysis_24393422/`.
See [the submission manifest](../N4_volume_benchmark/reported_L66_L90_32_stream_jobs_20261203.tsv).
See [the 32-stream setup](../N4_volume_benchmark/L66_L90_32_STREAMS_20261202.md).
Main and charge-export completion markers have now been checked locally;
remote accounting was not queried.

The recovered **24-stream analysis 24212058 is pulled and complete**
(checked 2026-12-01). At beta=0.95, xi²=53.10 ± 3.72 agrees with MCMC
54.96 ± 1.55, with about 29% smaller NS error than old12. Full24 action
and conditional joint p values are 0.425/0.168, but the old conditional
and fresh action discrepancies remain visible separately. See
[the results review](RESULTS_24_STREAMS_REVIEW_20261201.md).

On 2026-12-01 the user reported successful recovery submissions:
**replacement 24211897** replaces the four-stream batch 24165974, which
ended in NODE_FAIL. **Analysis 24212058** uses replacement 24211897 and
completed batches **24165975/24165976**, with scheduler dependency
**afterok:24211897** only. It combines these with old leaves
22810844/22810845/22810846 for **24 streams**, at 48600 proposals/update and
210000 updates/stream, reusing MCMC **22635137**. Replacement seeds remain
955605182–955605185. The user cancelled obsolete analysis **24165977**.

The first recovery analysis submission was rejected with `Job dependency
problem`; the corrected analysis-only retry then queued 24212058. Recovery
records/logs are under
`N4_volume_benchmark/stream_expansion.tNmGFo/L90_nodefail_24165974_recovery/`.
Output is pulled under `N4_L90_res/streams24_p48600_analysis_24212058/`;
both main and charge-distribution completion markers have been checked. See the
[recovery submission manifest](reported_recovery_jobs_20261201.tsv),
[earlier accounting record](reported_stream_expansion_status_20261201.tsv), and
[the recovery instructions](../N4_volume_benchmark/N4_STREAM_EXPANSION_20261130.md#l90-node-failure-recovery).

On 2026-11-30 the user reported submission of the
[stream expansion](../N4_volume_benchmark/N4_STREAM_EXPANSION_20261130.md):
jobs **24165974, 24165975, 24165976** add twelve independent streams, bringing
L90 to **24 streams**, each with 48600 proposals/update and 210000 updates.
Analysis **24165977** depends on all three jobs, compares old/fresh/combined
cohorts, and reuses MCMC **22635137**. See the
[submission manifest](../N4_volume_benchmark/reported_stream_expansion_jobs_20261130.tsv)
for seeds, paths and dependencies. The accounting update above is user-reported.

On 2026-11-21 the user reported submission of robustness analysis
**22974797**, covering the bin/block grid, three four-stream groups and
twelve leave-one-out subsets of the completed 210k ensemble. Records/logs:
`/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N4_L90_res/robustness_submit.e9FfqB`.
The results were copied on 2026-11-23 to `robustness_steps12_22974797/`,
with analysis and record completion markers. The pooled Gk discrepancy
persists across bin/block choices and every single-stream omission. See
[the robustness review](../N4_volume_benchmark/ROBUSTNESS_REVIEW_20261123.md),
[the submission record](reported_robustness_jobs_20261121.tsv) and
[the analysis guide](../N4_volume_benchmark/ROBUSTNESS_STEPS_1_2.md).

On 2026-11-19 the user reported successful completion (`ExitCode=0:0`) of:

| Job | Role | CPUs | Reported elapsed |
| --- | --- | --- | --- |
| 22635137 | Three-chain direct MCMC, N=4, beta=0.95, 1M MC steps/chain | 3 | 04:33:29 |
| 22635195 | Four NS streams, N=4, source beta=0.7, 48,600 proposals/update, planned 80k updates/stream | 4 | 01:58:04 |

The user subsequently reported continuation job **22779059**, adding 60k
updates to job 22635195 for an expected cumulative 140k. On 2026-11-19
the user reported that **all L90 jobs are done**. The continuation's
completion is therefore user-reported. The original 80k analysis
**22779028** and 140k analysis **22803861** remain available locally.
On 2026-11-20 the user copied the completed twelve-stream analysis
**22810847**, through **210k updates per stream**, from jobs 22810844,
22810845 and 22810846. All three analysis directories have `completed`
markers and saved results.

The updated [review](RESULTS_REVIEW.md) finds that 210k passes observed
depth screens through beta=1.0; 160k is the first tested prefix passing
both screens at that target. At beta=0.95 all integrated NS/MCMC
observables agree within 0.6 combined SE. The 32-bin comparison still
has conditional Gk differences up to 4.77 reported SE, so rebinning and
mixing checks remain priorities. The earlier four-stream integrated
offsets of about two SE are absent in the twelve-stream comparison.

On 2026-11-19 the user reported submission of the **twelve-stream 210k
campaign**:

| Job ID | Role | Updates per stream | Seed base |
| --- | --- | --- | --- |
| 22810844 | Continue four streams from parent 22779059 | +70k, cumulative 210k | Inherited |
| 22810845 | Four fresh streams | 210k | 402339895 |
| 22810846 | Four fresh streams | 210k | 266811617 |
| 22810847 | Combined twelve-stream analysis | Common prefixes through 210k | — |

Analysis depends on `afterok:22810844:22810845:22810846` and reuses MCMC
**22635137**. The reported campaign records, seeds, logs and retry command
are under:

```text
/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N4_L90_res/extend210k.PaYuxc
```

See [reported_210k_jobs_20261119.tsv](reported_210k_jobs_20261119.tsv) and
[EXTEND_210K_12_STREAMS.md](EXTEND_210K_12_STREAMS.md) for seed ranges,
runtime requests and outputs. The completed combined analysis is now
copied locally at `combined210_ns22810844_analysis_22810847/`; current
remote Slurm states and raw run files have not been inspected. Repeating
the submission driver would create another campaign.

The original Slurm statuses are user-reported; copied analysis completion
markers have been checked locally, while raw simulation/checkpoint files
and remote Slurm state have not been inspected. The analysis launcher checks
completion markers, lattice, task counts and source/target settings on UBELIX.
The NS scanner additionally checks segment lengths, measurement alignment,
N=4 logs and independent seeds. The latest ensemble has twelve independent
streams; the earlier four-stream results remain screening analyses.

## Analyze the 80k run and the MCMC reference

Sync the new launcher to UBELIX, then submit from the repository root:

```bash
sbatch N4_volume_benchmark/analyze_L90_ubelix.sh 22635195 22635137
```

The job requests one CPU, 16 GB and four hours. It scans NS prefixes at
20k, 40k, 60k and the deepest shared depth (expected 80k), reweighting to
beta=0.9, 0.95 and 1.0 with 200 paired whole-stream bootstrap draws.
It also writes MCMC histories, action histograms and binned jackknife
estimates with no burn-in and with a provisional 20,000-step cut.

Results and input records go to a new repository directory
`N4_L90_res/screen_ns22635195_mc22635137_analysis_<ANALYSIS_JOB_ID>/`.
The `completed` marker refers to successful analysis, not demonstrated
equilibration, sufficient depth or agreement with MCMC.

At beta=0.95 inspect `last_tenth_target_mass`, `q99_points_per_stream`,
stream concentration and paired observable shifts. The L66-based estimate
put q99 near 107k for L90, so an 80k prefix may still be truncated.
A small observed edge mass is only a screen; inspect the missing-weight
bound and compare deeper prefixes. Choose MCMC burn-in and bin size from
histories, chain agreement, topology and the bin-error plateau.

## Continue to 140k while analyzing the existing data

The next segment adds 60,000 updates to the planned 80,000:

```bash
base="${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}"
unset NS_STOC NS_INIT_SWEEPS NS_INIT_SPACING NS_SEED_BASE NS_EXECUTABLE
sbatch --ntasks=4 --cpus-per-task=1 --time=04:00:00 \
    N4_volume_benchmark/run_ubelix.sh 90 60000 \
    "$base/ns_N4_beta0p7_volume_benchmark/L90/job_22635195"
```

The continuation inherits the executable, seeds/RNG state and proposal count.
It copies validated parent checkpoints into a fresh job directory, so the
original measurements remain available for concurrent analysis. Keep the
ancestor directories. The four descendant streams remain the same four
independent streams; they do not increase the independent-stream count.

At the measured 6L² pilot rate this segment projects to about 1.55 hours
per stream; the four-hour request provides headroom for depth and I/O.
The continuation writes `num_ns_meas=60001` for the segment.

After successful completion, analyze only the new leaf:

```bash
sbatch --dependency=afterok:22779059 N4_volume_benchmark/analyze_L90_ubelix.sh 22779059 22635137 \
    40000 80000 100000 120000
```

The deepest shared prefix (expected 140k) is added automatically. Compare
100k/120k/140k results at beta=0.95 before selecting depth or expanding
to twelve independent streams. Formal correlator-bin comparison can follow
once the NS common cutoff covers the direct MCMC action range.

## Reported timing pilots

L90 timing campaign:
`/scratch/network/users/lb25v444/out_data/cpn_N4_L90_L120_timing.vcKkCf/`.
Jobs 22630148–22630153 were reported completed. The four-pair 6L² median
was 0.092958333 s/NS update; target MCMC was 0.018226111 s/MC step.
Two 3L² pairs were excluded for CPU-model or seed mismatch, leaving a
two-pair median of 0.083100000 s/update.

The user also reported completed L120 pilot jobs 22630183, 22630184,
22630185, 22630187, 22630188 and 22630189 in campaign
`/scratch/network/users/lb25v444/out_data/cpn_N4_L90_L120_timing.r4itZM/`.
Their four-pair medians were 0.142633333 s/update at 3L²,
0.172797222 s/update at 6L² and 0.032889166 s/MC step at beta=1.0.
These reports establish timing. The subsequently submitted L120 screening
campaign jobs 22780262–22780264 are recorded separately in
[N4_L120_res/README.md](../N4_L120_res/README.md).
