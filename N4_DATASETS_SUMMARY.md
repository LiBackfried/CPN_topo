# N=4 dataset inventory

Updated: 2026-12-14. All lattice sizes below mean a two-dimensional `L x L`
lattice in the CP^3 model (`N=4`). This inventory combines saved local results,
launchers, and previous chats. It records historical production evidence;
current UBELIX file availability and Slurm state were not checked remotely.
Unknown job IDs are left explicit.

The latest completed analyses have **72 streams per volume**: **24881403**
(L66), **24881408** (L90), and **24994627** (L120, 172,800 proposals/update).
The main and charge-export completion markers are present, and the seed
inventories match the submitted campaign. L120 has a separate **24-stream
ensemble at 86,400 proposals/update**. Successful recovery jobs replace failed
stages and do not add independent streams.

See the [2026-12-14 summary figures for all three 72-stream analyses](N4_volume_benchmark/summary_figures_20261214/)
for [correlation lengths and susceptibility](N4_volume_benchmark/summary_figures_20261214/correlation_length_susceptibility.pdf),
[correlation length versus volume](N4_volume_benchmark/summary_figures_20261214/xi_L_vs_volume.pdf),
[energies](N4_volume_benchmark/summary_figures_20261214/energy_summary.pdf),
[charge moments](N4_volume_benchmark/summary_figures_20261214/charge_moments.pdf),
and [charge distributions](N4_volume_benchmark/summary_figures_20261214/charge_distributions/).
The L120 86,400-proposal ensemble has its own series in the canonical plots
and the [beta=1 charge comparison](N4_volume_benchmark/summary_figures_20261214/charge_distributions/L120_proposal_comparison/).
The [fixed-beta volume comparison](N4_volume_benchmark/common_beta_comparison_20261214/)
uses all five volumes at beta 0.90, 0.95 and 1.00. Analysis-only jobs are
[prepared](N4_volume_benchmark/VOLUME_BETA_SCAN.md#common-beta-comparison-for-the-current-ensembles)
to fill the lower target betas at L90 and in both L120 cohorts.

The user reported submitting the [72-stream expansion](N4_volume_benchmark/N4_72_STREAMS_20261211.md)
on 2026-12-11 under `streams72.9GBhYW`. Analysis IDs are **24881403** (L66),
**24881408** (L90), and **24994627** (L120, 172,800 proposals/update). The
L120 analysis replaces `24881421` after the batch 4 stage-2 launch failure.
See the [original job and seed manifest](N4_volume_benchmark/reported_N4_72_stream_jobs_20261211.tsv)
and the [L120 recovery manifest](N4_volume_benchmark/reported_N4_72_L120_recovery_jobs_20261213.tsv).
All three analyses are pulled and complete. See the
[72-stream results](N4_volume_benchmark/N4_72_STREAMS_20261211.md#pulled-l120-results-checked-2026-12-14).

## Overview

| Dataset | L | Simulation beta | Independent streams/chains | Length per stream/chain | UBELIX simulation job IDs | Evidence/status |
| --- | ---: | ---: | ---: | --- | --- | --- |
| Main NS production, grown from 10 to 800 streams | 22 | 0.7 | 800 | 50,000 NS updates | 32 jobs, listed below | Produced; saved analyses cover all 800 streams |
| NS, 4,332 proposals/update | 38 | 0.7 | 16 | 35,000 NS updates | Leaves `22120845`, `22133588`, `22133589`, `22133590` | Produced; original four + twelve fresh streams |
| NS, 8,664 proposals/update | 38 | 0.7 | 24 | 35,000 NS updates | `22320950`-`22320952`, `22583507`-`22583509` | Produced; two independent twelve-stream cohorts |
| NS, 12,996 proposals/update | 38 | 0.7 | 12 | 35,000 NS updates | `22587309`, `22587310`, `22587311` | Produced; completed analysis `22587312` |
| NS, 26,136 proposals/update | 66 | 0.7 | 72 | 110,000 NS updates | 18 leaves in L66 section | Completed analysis `24881403` |
| NS, 48,600 proposals/update | 90 | 0.7 | 72 | 210,000 NS updates | 18 leaves in L90 section | Completed analysis `24881408` |
| NS, 86,400 proposals/update | 120 | 0.7 | 24 | 300,000 NS updates | Leaves `22885157`, `22904262`, `22904264`, `23350703`, `23350705`, `23350707` | Produced; baseline ensemble, analysis `23350708` |
| NS, 172,800 proposals/update | 120 | 0.7 | 72 | 300,000 NS updates | 18 leaves in L120 high-proposal section | Completed recovery analysis `24994627` |
| Direct MCMC references | 22, 38, 66, 90, 120 | 0.7, 1.0, 0.9, 0.95, 1.0 respectively | 3 per L | L22: 1,000,000 measurements/chain; others: 100,000 | `21347214`, `22121710`, `22587511`, `22635137`, `22780263` | Produced; individual settings and paths below |
| Hot/cold source-initialization MC pilots | 120 | 0.7 | 4 | 10,000 MC cycles | `23502233` | Produced; completed pilot analysis `23502234` |
| NS timing campaign, original and optimized code | 22, 38 | 0.7 | 4 per job | 200 and 2,000 NS updates | Successful campaign IDs not recovered | Completed timing report available |
| NS timing campaign, optimized code | 66, 90, 120 | 0.7 | 4 per job | 200 and 2,000 NS updates | Successful campaign IDs not recovered | Produced; timing pilots are distinct from physics production |

NS production uses 50 live points per stream. The L=22 production has 1,500
stochastic proposals per NS update; the original and fresh L=38 streams have
4,332; the additional L38 ensembles have 8,664 and 12,996. Production families above
use theta=0. Reweighting target betas are analysis settings, not additional
independently generated datasets.

## L=22: 800-stream NS production

Common UBELIX base:

```text
/scratch/network/users/lb25v444/out_data/ns_constraint_22_N4_beta0p7_10x50000_stoc1500/
```

Each row lives at `job_<SIMULATION_JOB_ID>/run_<RUN_ID>/` below that base.
Some older saved JSON files use `/rs_scratch/users/lb25v444/out_data/` instead.
The job/run mapping is independently recorded in
`sh_files/analyze_N4_L22_ubelix.sh` and the saved analysis `results.json` files.

| L | Run IDs | Streams | UBELIX simulation job ID |
| ---: | --- | ---: | --- |
| 22 | 0-9 | 10 | `19135775` |
| 22 | 10-49 | 40 | `19678209` |
| 22 | 50-74 | 25 | `19692937` |
| 22 | 75-99 | 25 | `19692936` |
| 22 | 100-124 | 25 | `20008149` |
| 22 | 125-149 | 25 | `20008651` |
| 22 | 150-174 | 25 | `20010266` |
| 22 | 175-199 | 25 | `20008148` |
| 22 | 200-224 | 25 | `20388977` |
| 22 | 225-249 | 25 | `20388978` |
| 22 | 250-274 | 25 | `20389384` |
| 22 | 275-299 | 25 | `20388976` |
| 22 | 300-324 | 25 | `20525014` |
| 22 | 325-349 | 25 | `20525015` |
| 22 | 350-374 | 25 | `20525016` |
| 22 | 375-399 | 25 | `20525009` |
| 22 | 400-424 | 25 | `20684460` |
| 22 | 425-449 | 25 | `20684461` |
| 22 | 450-474 | 25 | `20684462` |
| 22 | 475-499 | 25 | `20686257` |
| 22 | 500-524 | 25 | `20687600` |
| 22 | 525-549 | 25 | `20687618` |
| 22 | 550-574 | 25 | `20687905` |
| 22 | 575-599 | 25 | `20688780` |
| 22 | 600-624 | 25 | `20689657` |
| 22 | 625-649 | 25 | `20690092` |
| 22 | 650-674 | 25 | `20690588` |
| 22 | 675-699 | 25 | `20691674` |
| 22 | 700-724 | 25 | `20691875` |
| 22 | 725-749 | 25 | `20692744` |
| 22 | 750-774 | 25 | `20692746` |
| 22 | 775-799 | 25 | `20684452` |

Total: 800 independently seeded streams, run IDs 0-799, with 40,000,000 NS
updates overall. The 10-, 50-, 100-, 200-, 300-, 400-, and 800-stream analysis
families are overlapping pools of this production, not separate simulations.

A local copy of runs 750-774 is in `../data_N4_UBELIX/`. These 25 streams
belong to simulation job `20692746`; the stream-length and reweighting studies
reuse them. Their local configs specify `size 22 22`, beta 0.7, 50 live points,
1,500 proposals, and `num_ns_meas 50001`.

### Saved L=22 analysis jobs

These IDs identify analysis allocations, distinct from the simulation IDs
above. Results are under
`analysis_results/ns_constraint_22_N4_beta0p7_<COUNT>x50000_stoc1500/job_<ANALYSIS_ID>/`.

| Streams | Target beta | UBELIX analysis job IDs |
| ---: | --- | --- |
| 10 | Source 0.7 | `19671986` |
| 50 | Source 0.7 | `19686350` |
| 100 | Source 0.7 | `20007180` |
| 200 | Source 0.7 | `20028915`, `20388359` |
| 300 | Source 0.7 | `20446648`, `20508089` |
| 400 | Source 0.7 | `20649450` |
| 800 | Source 0.7 | `20793993`, `21042450` |
| 800 | 0.68 | `21098598` |
| 800 | 0.69 | `21092808` (100 bootstraps), `21098603` (500 bootstraps) |
| 800 | 0.71 | `21098616` |
| 800 | 0.75 | `21098620` |

The local prefix study is in `analysis_results/N4_L22_stream_length_20261106/`
and reuses runs 750-774 at target betas 0.68, 0.69, 0.70, 0.71, and 0.75.
It has no separate UBELIX simulation job.

## L=38: NS depth study and additional ensembles

Common UBELIX base:

```text
/scratch/network/users/lb25v444/out_data/ns_N4_beta0p7_volume_benchmark/L38/
```

Each job has four streams, `run_0` through `run_3`. The original four were
extended through the following checkpoints:

| L | UBELIX simulation job ID | Cumulative NS updates per stream | Relationship |
| ---: | --- | ---: | --- |
| 38 | Earlier optimized timing-pilot ID unknown | 2,000 | Starting checkpoint for the original four streams |
| 38 | `22097065` | 5,000 | Continued the 2,000-update pilot |
| 38 | `22118868` | 10,000 | Continued `22097065` |
| 38 | `22119560` | 20,000 | Continued `22118868` |
| 38 | `22120845` | 35,000 | Continued `22119560`; final original four-stream dataset |

The four original depth exports are saved locally in the checkout root as
`L38_depth_22097065.csv`, `L38_depth_22118868.csv`,
`L38_depth_22119560.csv`, and `L38_depth_22120845.csv`. Later fresh and pooled
exports are present under `N4_L38_res/`; copies of `L38_depth_fresh12.csv`
and `L38_depth_combined16.csv` also remain in the checkout root.

| L | Additional ensemble | UBELIX simulation job IDs | Streams | Saved local analysis |
| ---: | --- | --- | ---: | --- |
| 38 | Fresh, 4,332 proposals/update | `22133588`, `22133589`, `22133590` | 12 | `N4_L38_res/L38_depth_fresh12.csv` |
| 38 | Original four + fresh twelve, 4,332 proposals/update | `22120845` plus the three IDs above | 16 total, overlapping the preceding datasets | `N4_L38_res/L38_depth_combined16.csv`, `L38_correlators_combined16.csv` |
| 38 | Fresh, 8,664 proposals/update | `22320950`, `22320951`, `22320952` | 12 | `N4_L38_res/L38_depth_2xstoc12.csv` |
| 38 | Additional fresh, 8,664 proposals/update | `22583507`, `22583508`, `22583509` | 12 | Completed analysis `22583510` in `N4_L38_res/extra8664.m3YXfE/` |
| 38 | Fresh, 12,996 proposals/update | `22587309`, `22587310`, `22587311` | 12 | Completed analysis `22587312` in `N4_L38_res/stoc12996.pXcxr0/` |

All produced streams reached 35,000 updates each. There are **52 independent
L38 NS streams** across three separate proposal settings: 16 at 4,332,
24 at 8,664, and 12 at 12,996 proposals/update. Continuations and pooled
analyses do not add independent streams. Each new job contains `run_0`-`run_3`.

`extra8664.m3YXfE/` has a completion marker and depth exports for the new12,
previous12, pooled24, and baseline16 ensembles. `stoc12996.pXcxr0/` also has a
completion marker, its three-job manifest, and separate depth exports for
12,996-proposal new12, 8,664-proposal pooled24, and baseline16. These scans
cover targets 0.8, 0.9, and 1.0. The seven-beta export for all 24 streams at
8,664 proposals is in `N4_L66_res/volume_scan.T1n611/L38/`.

The saved action-bin comparisons under `N4_L38_res/` reuse these streams and
MCMC job `22121710`; different bin counts do not define new simulations.

## L=66: 72-stream production

All streams use source beta=0.7, 50 live points, 26,136 proposals/update,
and 110,000 NS updates. Each job has four streams.

| L | Cohort | UBELIX simulation job IDs | Streams | Completed analysis |
| ---: | --- | --- | ---: | --- |
| 66 | Original | `22587433`, `22587434`, `22587435` | 12 | `22587436`; copied `N4_L66_res/campaign.HP4pX0/` and `comparison_22587511/` |
| 66 | Additional | `24165967`, `24165969`, `24165970` | 12 | `24165971`, including original12 and combined24 |
| 66 | 24 → 32 | `24393417`, `24393418` | 8 | `24393419` |
| 66 | 32 → 44 | `24595651`, `24595652`, `24595653` | 12 | `24595654` |
| 66 | 44 → 56 | `24732552`, `24732553`, `24732554` | 12 | `24732555` |
| 66 | 56 → 72 | `24881399`, `24881400`, `24881401`, `24881402` | 16 | **`24881403`** |

The latest output is [analysis 24881403](N4_L66_res/streams72_p26136_analysis_24881403/).
Its inputs and `streams.csv` identify all 72 distinct seeds.
Targets are 0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00. The original twelve
also have the earlier seven-beta analysis `22622027`. MCMC reference:
`22587511` at beta=0.9.

## L=90: 72-stream production

All streams use source beta=0.7, 50 live points, 48,600 proposals/update,
and 210,000 NS updates at final depth.

| L | Cohort or segment | Simulation job history | Independent streams represented |
| ---: | --- | --- | ---: |
| 90 | Original depth study | `22635195` (80k) -> `22779059` (140k) -> `22810844` (210k) | 4 |
| 90 | Two additional fresh batches | `22810845`, `22810846` (210k each) | 8 |
| 90 | 12 → 24 | `24211897`, `24165975`, `24165976` (210k each) | 12 |
| 90 | 24 → 32 | `24393420`, `24393421` | 8 |
| 90 | 32 → 44 | `24595655`, `24595656`, `24595657` | 12 |
| 90 | 44 → 56 | `24732556`, `24732557`, `24732558` | 12 |
| 90 | 56 → 72 | `24881404`, `24881405`, `24881406`, `24881407` | 16 |

`24211897` replaces node-failed `24165974` using the same intended four
seeds; count this batch once. Obsolete analysis `24165977` was cancelled.
The recovered combined24 analysis is **24212058**, copied with a completion
marker and 24 distinct seeds to
`N4_L90_res/streams24_p48600_analysis_24212058/`. The 32- and 44-stream
analyses are `24393422` and `24595658`. The 56-stream analysis is `24732559`.
The latest output is [analysis 24881408](N4_L90_res/streams72_p48600_analysis_24881408/)
with 72 distinct seeds. Targets are 0.90, 0.95, 1.00. MCMC reference: `22635137`
at beta=0.95.

Earlier completed screening analyses are `22779028` (80k), `22803861`
(140k), and `22810847` (original12 at 210k). The 12-stream robustness
analysis `22974797` reuses those original streams.

## L=120: separate 86,400- and 172,800-proposal ensembles

Both ensembles use source beta=0.7, theta=0, 50 live points and 300,000 NS
updates per stream. The lower-proposal ensemble has **24 streams**; the
higher-proposal ensemble has **72 streams**. Keep the ensembles separate
when comparing proposal counts. Within each table, all rows represent
four streams; arrows denote successive segments of the same streams.

### 86,400 proposals/update: 24 streams

| L | Four-stream batch | UBELIX simulation job history | Final depth |
| ---: | --- | --- | ---: |
| 120 | Original | `22780262` (120k) -> `22860149` (240k) -> `22885157` (300k) | 300,000 |
| 120 | Additional batch 1 | `22904261` (150k) -> `22904262` (300k) | 300,000 |
| 120 | Additional batch 2 | `22904263` (150k) -> `22904264` (300k) | 300,000 |
| 120 | Additional batch 3 | `23350702` (150k) -> `23350703` (300k) | 300,000 |
| 120 | Additional batch 4 | `23350704` (150k) -> `23350705` (300k) | 300,000 |
| 120 | Additional batch 5 | `23350706` (150k) -> `23350707` (300k) | 300,000 |

Completed analyses: `22780264` (original4 at 120k), `22860160` (original4
at 240k), `22885274` (original4 at 300k), `22904265` (original12 at 300k),
and **23350708** (combined24 at 300k). The latest baseline output is
`N4_L120_res/combined24x300_analysis_23350708/`; the baseline24 input paths
are also recorded in the later proposal-comparison exports.

### 172,800 proposals/update: 72 streams

| L | Four-stream batch | UBELIX simulation job history | Final depth |
| ---: | --- | --- | ---: |
| 120 | Initial control batch 1 | `23502235` (100k) -> `23502236` (200k) -> `23502237` (300k) | 300,000 |
| 120 | Initial control batch 2 | `23502238` (100k) -> `23502239` (200k) -> `23502240` (300k) | 300,000 |
| 120 | Expansion batch 1 | `23615819` (100k) -> `23615820` (200k) -> `23615821` (300k) | 300,000 |
| 120 | Expansion batch 2 | `23615822` (100k) -> `23615823` (200k) -> `23615824` (300k) | 300,000 |
| 120 | Expansion batch 3 | `23615825` (100k) -> `23615826` (200k) -> `23615827` (300k) | 300,000 |
| 120 | Expansion batch 4 | `23615828` (100k) -> `23615829` (200k) -> `23615830` (300k) | 300,000 |
| 120 | 24 → 32, batch 1 | `24165978` (100k) -> `24165979` (200k) -> `24229114` (300k) | 300,000 |
| 120 | 24 → 32, batch 2 | `24165981` (100k) -> `24165983` (200k) -> `24165984` (300k) | 300,000 |
| 120 | 32 → 44, batch 1 | `24595659` → `24595660` → `24595661` | 300,000 |
| 120 | 32 → 44, batch 2 | `24595662` → `24595663` → `24595664` | 300,000 |
| 120 | 32 → 44, batch 3 | `24595665` → `24595666` → `24595667` | 300,000 |
| 120 | 44 → 56, batch 1 | `24732560` → `24732561` → `24732562` | 300,000 |
| 120 | 44 → 56, batch 2 | `24732563` → `24732564` → `24732565` | 300,000 |
| 120 | 44 → 56, batch 3 | `24732566` → `24732567` → `24732568` | 300,000 |
| 120 | 56 → 72, batch 1 | `24881409` → `24881410` → `24881411` | 300,000 |
| 120 | 56 → 72, batch 2 | `24881412` → `24881413` → `24881414` | 300,000 |
| 120 | 56 → 72, batch 3 | `24881415` → `24881416` → `24881417` | 300,000 |
| 120 | 56 → 72, batch 4 recovery | `24881418` → `24994625` → `24994626` | 300,000 |

`24229114` repeats only the final 100k from completed parent `24165979`;
it replaces node-failed `24165980`. Partial output from the failed stage
is excluded. The replacement inherits the same four streams, so the
32-stream expansion counts that batch once. Obsolete analysis `24165985` was
cancelled; its replacement analysis is **24229115**.

Completed analyses are `23502241` (initial control8 versus baseline24),
`23615831` (expanded control24 versus baseline24), `24229115`
(high-proposal old24/fresh8/full32), `24595668` (full44),
[24732569](N4_L120_res/streams56_p172800_analysis_24732569/) (full56), and
[24994627](N4_L120_res/streams72_p172800_analysis_24994627/) (full72).
The latest analysis has both completion markers and lists 18 accepted leaves
and 72 distinct seeds. Batch 4 recovery retains the seeds of `24881418` and
replaces the failed stage `24881419` and blocked leaf `24881420`. The added
three-stage batches reach 100k, 200k, and 300k. Targets are 0.90, 0.95, 1.00.
The direct beta=1.0 MCMC reference remains `22780263` for both proposal cohorts.

## Shared raw-data paths

For L38/L66/L90/L120, NS raw data and checkpoints live below:

```text
/scratch/network/users/lb25v444/out_data/ns_N4_beta0p7_volume_benchmark/L<L>/job_<SIMULATION_ID>/run_<0..3>/
```

Some copied records use the `/rs_scratch/users/lb25v444/out_data/` prefix.
Keep parent directories alongside continuation leaves: the loader follows
`parent_run` and removes repeated checkpoint measurements. Local
`N4_L<L>_res/` directories primarily hold copied analyses and manifests.

## Direct MCMC

| L | Beta | UBELIX simulation job ID | Dataset and location | Status |
| ---: | ---: | --- | --- | --- |
| 120 | 1.0 | `22780263` | `/scratch/network/users/lb25v444/out_data/mcmc_120_N4_beta1p0_3x100k/job_22780263/run_<0..2>/` | Produced: three chains, 100,000 measurements each before cuts |
| 90 | 0.95 | `22635137` | `/scratch/network/users/lb25v444/out_data/mcmc_90_N4_beta0p95_3x100k/job_22635137/run_<0..2>/` | Produced: three chains, 100,000 measurements each before cuts |
| 66 | 0.9 | `22587511` | `/scratch/network/users/lb25v444/out_data/mcmc_66_N4_beta0p9_3x100k/job_22587511/run_<0..2>/` | Produced; copied binning and matched NS comparison available |
| 38 | 1.0 | `22121710` | `/scratch/network/users/lb25v444/out_data/mcmc_38_N4_beta1p0_3x100k/job_22121710/run_<0..2>/` | Produced: three chains, 100,000 measurements each before cuts |
| 22 | 0.7 | `21347214` | `/scratch/network/users/lb25v444/out_data/mcmc_22_N4_beta0p7_3x1M/job_21347214/run_<0..2>/` | Produced; copied pooled binning and NS comparison in `N4_L66_res/volume_scan.T1n611/` |

L=38 analysis copies are in `N4_L38_res/mcmc_analysis/`,
`mcmc_analysis_burn20000/`, and `mcmc_correlators_burn20000/`. The latter two
discard 20,000 MC steps and retain 98,000 measurements per chain. They are
analyses of the same three chains, not additional generated datasets.

The L22 reference has 10,000,000 MC steps per chain; the other four volumes
have 1,000,000. Measurements are every ten steps. A 20,000-step burn-in cut
retains 998,000 measurements/chain at L22 and 98,000 at the other volumes,
before any final incomplete-block trimming.

### L120 source-initialization pilot

Simulation **23502233** contains four beta=0.7 MC chains of 10,000 cycles,
with two cold and two hot starts. It is a source-prior initialization check,
separate from direct beta=1.0 reference `22780263`. Raw path:
`/scratch/network/users/lb25v444/out_data/mcmc_120_N4_beta0p7_initpilot/job_23502233/run_<0..3>/`.
Completed analysis **23502234** is copied to
`N4_L120_res/source_init_23502233_analysis_23502234/` with its completion
marker and four seeds recorded in `inputs.json`.

## Additional saved analysis products

All IDs in this section are analysis jobs; they add no simulation streams.

| L | Analysis job IDs | Dataset reused / local output |
| --- | --- | --- |
| 22, 38, 66 | `22622025`, `22622026`, `22622027`, comparison `22622028` | Completed seven-beta scan in `N4_L66_res/volume_scan.T1n611/`; 100 selected L22 streams, 24 L38 streams at 8,664 proposals, original12 L66 streams |
| 38 | `22583510`, `22587312` | Completed additional-8,664 and 12,996-proposal comparisons under `N4_L38_res/` |
| 90, 120 | `22974797`, `22974798` | Completed original12 robustness analyses: `N4_L90_res/robustness_steps12_22974797/`, `N4_L120_res/robustness_steps12_22974798/` |
| 38, 66, 90, 120 | `23205440` | Completed charge-moment exports under each `N4_L<L>_res/charge_moments/job_23205440/`; older stream selections |
| 120 | Prepare `23463724`, evaluation array `23463726`, report `23463729` | Completed baseline24 stream-count study in `N4_L120_res/stream_count24.9OJpLn/` |
| 120 | `23600131` | Completed baseline24 versus high-proposal control8 charge histograms in `N4_L120_res/proposal_charge_distributions/job_23600131/` |
| 120 | `24148080` | Completed charge-versus-depth exports for baseline24 and high-proposal control24 in `N4_L120_res/charge_evolution/job_24148080/` |
| 66, 90, 120 | `24732555`, `24732559`, `24732569` | Completed old44/fresh12/full56 analyses with canonical observables, action and conditional correlator diagnostics, depth and stream-count checks, exact charge moments and histograms |
| 66, 90, 120 | `24881403`, `24881408`, `24994627` | Completed old56/fresh16/full72 analyses with the same exports |

Seven-beta means 0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00. The shared
seven-beta comparison predates the L66 expansion, so its L66 selection is
12 streams even though the current L66 pool has 72. Plot revisions,
different burn-in cuts, bin/block choices, and stream subsets reuse the
underlying datasets. A local analysis completion marker establishes that
the export finished, not that all physics validation questions are resolved.

## Timing and local validation data

The completed UBELIX timing campaign used beta 0.7, four matched chains per
job, and lengths of 200 and 2,000 NS updates. Original-code timings exist at
L=22 and 38; optimized timings exist at L=22, 38, 66, 90, and 120. Successful
job IDs were not included in the completed timing report supplied in the
previous chat. The campaign's `cpn_ns_timing.*/jobs.tsv` on UBELIX is the place
to recover them. See `N4_volume_benchmark/PERFORMANCE.md` and `time_ubelix.sh`.

An earlier timing attempt mentioned long-job IDs `22033002` (L=22 original),
`22033006` (L=38 original), `22033011` (L=22 optimized), `22033014` (L=38
optimized), `22033017` (L=66 optimized), `22033022` (L=90 optimized), and
`22033025` (L=120 optimized). An `output_root: unbound variable` launch failure
was subsequently reported for step `22033009.0`. These IDs describe the
earlier unsuccessful/incomplete attempt and must not be assigned to the
successful timing results.

The later L90/L120 timing campaign used scratch directory
`cpn_N4_L90_L120_timing.r4itZM/`. The L120 README records completed timing
jobs `22630183`, `22630184`, `22630185`, `22630187`, `22630188`, `22630189`.
They are timing allocations, separate from the production ensembles above;
the per-job NS/MC workload mapping was not recovered in this update.

Additional local datasets, without UBELIX job IDs:

| L | Dataset | Local evidence |
| --- | --- | --- |
| 22 | N=4 NS runtime smoke test, beta 0.6, two repetitions of five NS updates, 15,500 proposals/update | `N4_L22_runs/smoke_runtime_20261020/` |
| 22 | Regular-MC runtime/checkpoint benchmark, beta 0.7, three seeds, 20,000 MC steps per timing run | `out_data_mc_N4_L22_benchmark_20261106/` |
| 22, 38, 66, 90, 120 | NS optimization timing and validation; matched original/optimized timing at 22 and 38, optimized timing at all five sizes | `out_data_cpn_ns_perf/` reports/scripts and `N4_volume_benchmark/PERFORMANCE.md`; raw runs were on WSL |

Short unit-test and launcher-smoke outputs are validation artifacts rather
than independent physics production datasets. Production at L66, L90 and
L120 is now confirmed by the copied completed analyses described above.

## Sources checked

- `sh_files/analyze_N4_L22_ubelix.sh`: all 32 simulation job IDs and run ranges.
- `analysis_results/**/results.json` for N=4: recorded simulation input paths,
  lattice sizes, stream counts, lengths, source betas, and analysis settings.
- `N4_L22_runs/ns_constraint_22_N4_beta0p7_10x50000_stoc1500/README.md` and
  `../data_N4_UBELIX/run_750/input.conf`: L=22 setup and copied-stream identity.
- `N4_volume_benchmark/README.md`, `PERFORMANCE.md`, and
  `analyze_L38_action_bins_ubelix.sh`: L=38 ensembles, MCMC reference, and timings.
- Original `L38_depth_22*.csv` files in the checkout root, plus saved CSVs and
  plots under `N4_L38_res/`.
- Completed analysis `inputs.json`, `streams.csv`, and markers in
  `N4_L66_res/streams56_p26136_analysis_24732555/`,
  `N4_L90_res/streams56_p48600_analysis_24732559/`, and
  `N4_L120_res/streams56_p172800_analysis_24732569/`.
- [56-stream job and seed manifest](N4_volume_benchmark/reported_N4_56_stream_jobs_20261209.tsv)
  and [44-stream results review](N4_volume_benchmark/N4_44_STREAMS_REVIEW_20261209.md).
- Pulled 72-stream outputs [24881403](N4_L66_res/streams72_p26136_analysis_24881403/),
  [24881408](N4_L90_res/streams72_p48600_analysis_24881408/), and
  [24994627](N4_L120_res/streams72_p172800_analysis_24994627/).
- `N4_L38_res/extra8664.m3YXfE/new_jobs.tsv` and
  `stoc12996.pXcxr0/new_jobs.tsv`, corresponding analysis IDs, depth CSVs,
  and completion markers.
- `N4_L90_res/reported_210k_jobs_20261119.tsv`, L120 `reported_*.tsv`, and
  `N4_volume_benchmark/reported_stream_expansion_jobs_20261130.tsv`:
  simulation ancestry and historical submission records.
- L90/L120 `reported_recovery_jobs_20261201.tsv` and copied recovery
  manifests: accepted replacement IDs, inherited streams and excluded failed
  jobs. Completed exports supersede earlier submission-only status notes.
- Per-volume READMEs and reviews, including
  `N4_L120_res/RESULTS_32_STREAMS_REVIEW_20261202.md`.
- Previous chat **Plan L90 and L120 benchmarks**
  (`01a1eef9-db06-7ba1-ae19-5df0745ffbc5`): latest completed expansion and
  recovery reports, through 2026-12-02.
- Previous chat **Optimize N=4 nested sampling**
  (`01a1d0b4-63cf-7392-be14-bb0a253822f3`): original continuation sequence,
  completed timing report, MCMC job, and user-supplied fresh-ensemble IDs,
  including the latest updates through 2026-11-18.
- Previous chat **Benchmark regular MC at N=4**
  (`01a1b12c-5e6d-73c0-b641-5305b3ef32ef`): L=22 MCMC setup; no confirmed
  UBELIX submission/result in that chat.
