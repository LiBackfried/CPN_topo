# L120 recovery from final-stage node failure

On 2026-12-01 the user supplied accounting showing that **24165980**, the
first new batch's final 100k stage, ended in NODE_FAIL after 05:46:02.
Its first two stages **24165978/24165979** completed at 100k/200k. All
stages of batch 2 **24165981/24165983/24165984** completed, reaching 300k.
Original analysis **24165985** could not satisfy its `afterok` dependency.
See [the status record](../N4_L120_res/reported_stream_expansion_status_20261201.tsv).

The user reported successful recovery submissions on **2026-12-01**
(recorded locally 2026-12-02):

| Role | Job | Inputs / scheduler dependency |
| --- | --- | --- |
| Repeat failed final 100k stage | **24229114** | Four inherited streams, parent **24165979** at 200k |
| Replacement 32-stream analysis | **24229115** | Replacement **24229114**, completed **24165984**, old24; **afterok:24229114** |

MCMC reference is **22780263**. Analysis output is now pulled under
`N4_L120_res/streams32_p172800_analysis_24229115/`, with main and charge-export
completion markers checked on **2026-12-02**. See
[the results review](../N4_L120_res/RESULTS_32_STREAMS_REVIEW_20261202.md).
The copied recovery record also confirms cancellation of obsolete 24165985.
Raw scratch histories and remote accounting were not independently queried. The
[recovery manifest](../N4_L120_res/reported_recovery_jobs_20261201.tsv)
records the accepted IDs, inherited seeds, depth, inputs, dependency and paths.
The user-reported records path is:

```text
/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N4_volume_benchmark/stream_expansion.tNmGFo/L120_nodefail_24165980_recovery/jobs.tsv
```

The command used was the following; do not rerun it to monitor this campaign:

```bash
bash N4_volume_benchmark/recover_L120_nodefail_24165980_ubelix.sh
```

This submits one **four-stream continuation**, repeating only the last
100000 updates from completed parent **24165979**. It reaches 300000 total
updates per stream with the same seeds **364179709–364179712**, N=4,
source beta=0.7, 50 live points, and **172800 proposals/update**. The earlier
200k updates and completed batch 2 are reused. Failed job 24165980 is
preserved and excluded from analysis; its partial checkpoints are not used.
The final pooled ensemble still has **32 independent streams**, not 36.

The helper checks current accounting, expected completed batch markers,
each parent chain's 200k ancestry, configurations and N=4 logs, and all 50
live configurations plus live energies and RNG state. The standard worker
copies these into a new job directory, inherits settings and RNG state,
and records `parent_run`. Parent files remain unchanged. The loader joins
the three 100k segments and removes repeated checkpoint measurements.

The simulation requests four CPUs and 12 h. A new analysis requests one CPU,
8 GiB and 12 h, combining the replacement leaf with completed **24165984**,
the existing 24 high-proposal streams, and MCMC **22780263**. It runs the
same canonical, old/fresh/full, depth, stream-count, action/correlator and
charge analyses described in [the campaign guide](N4_STREAM_EXPANSION_20261130.md).
Only an active replacement job is placed in its scheduler dependency; old
completed jobs are checked through saved completion markers. After the new
analysis is accepted and recorded, the helper cancels only obsolete pending
analysis **24165985**. An already-cancelled old analysis is accepted too.

Records, inherited seeds, accounting, executable hash and logs go under:

```text
N4_volume_benchmark/stream_expansion.tNmGFo/L120_nodefail_24165980_recovery/
```

The helper refuses another recovery attempt if this directory exists.
Each accepted job is recorded immediately in `jobs.tsv`. Expected output:
`N4_L120_res/streams32_p172800_analysis_24229115/` for this submission.

If the simulation is accepted but analysis submission fails, run **analysis
only**, without submitting the continuation again:

```bash
bash N4_volume_benchmark/retry_L120_recovery_analysis_ubelix.sh
```

That helper reads the replacement ID from `jobs.tsv`, checks completed
24165984, and uses `afterok` only for an active replacement. If the replacement
already has valid completion markers, no scheduler dependency is needed.
It refuses a duplicate analysis submission once an analysis row is recorded.
The recovery's `retry_analysis.txt` invokes this guarded helper. If the first
analysis submission fails, obsolete pending job 24165985 is left in place;
cancel it separately after the retry succeeds. The original campaign's
`retry_L120_analysis.txt` still names failed 24165980 and should not be used.

Local validation used Bash syntax checks and
`bash tests/test_L120_nodefail_recovery.sh`. The test exercises missing
checkpoints, settings and seed inheritance, the actual continuation worker
with a simulation stand-in, parent/RNG immutability, dependency retention,
analysis-only retries, completed replacements, and duplicate/partial
submission guards. It performs no real Slurm submissions.
