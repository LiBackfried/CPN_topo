# L66 24-stream analysis review, 2026-12-01

The pulled `streams24_p26136_analysis_24165971/` contains both the main and
charge-distribution completion markers, provenance, canonical estimates,
old/fresh comparisons, depth/count scans, exact charge moments and plots.
The manifest identifies 24 distinct NS seeds: 12 old and 12 fresh streams,
with 26136 proposals/update, 110000 updates/stream, source beta=0.7, N=4.
All twelve recorded Python source hashes match the current local files.
This verifies the copied analysis outputs; raw scratch histories and Slurm
accounting have not been independently inspected.

## Direct comparison at beta=0.9

Errors below are the saved 200-replicate whole-stream NS bootstrap errors
and MCMC block errors, respectively. The MCMC reference is job 22587511,
using the existing 20000-cycle cut and blocks of 512 saved measurements.

| Observable | Combined NS, 24 streams | Direct MCMC | Difference / combined SE |
| --- | --- | --- | --- |
| Action density | 0.617320 ± 0.000458 | 0.6171197 ± 0.0000093 | 0.44 |
| xi_L_squared | 29.50 ± 2.13 | 29.82 ± 0.81 | -0.14 |
| chi_topological | 0.0013578 ± 0.0000147 | 0.0013540 ± 0.0000036 | 0.25 |
| G0 | 39.261 ± 0.646 | 38.894 ± 0.177 | 0.55 |
| Gk | 30.984 ± 0.267 | 30.623 ± 0.111 | 1.25 |

The old12 and fresh12 xi² estimates are 30.77 ± 2.75 and 28.41 ± 2.89;
their independent difference is 0.59 SE. The combined xi² error is about
23% smaller than old12. Error reductions vary by observable: roughly 20%
for susceptibility, 23% for action density, 40% for Gk, and only 2% for G0.
The largest old/fresh standardized difference among the six integrated
statistics is 1.44 SE (log_Z_ratio).

For full24, the action-bin joint bootstrap diagnostic gives p=0.350 and
the conditional G0/Gk joint diagnostic gives p=0.280. These separate
families use the saved 32 MCMC-derived action bins and 1000 joint draws.
Neither flags a discrepancy at 5%; this does not establish unbiased
constrained sampling or demonstrate mixing. Fresh12 alone has conditional
p=0.083; the groups are retained separately in the copied outputs.

## Depth and beta coverage

At beta=1, xi² is 100.9115 ± 3.2386. The 100k and 110k estimates agree to
the reported numerical precision for all six integrated statistics. Even
80k differs in xi² by only 0.0022, much less than its bootstrap error.
This supports observed prefix stability at the tested depths; it is not
a general mixing test or a rigorous bound on the unsampled tail. The
saved conservative missing-fraction bound remains uninformative.

The beta=0.7 and 0.75 xi² estimates remain poorly resolved
(14.44 ± 16.22 and 0.087 ± 5.323). The expansion therefore does not resolve
the near-source correlation length. Direct MCMC comparisons in this
analysis apply only at beta=0.9.

## Other volumes in the same campaign

On 2026-12-01, no local `N4_L90_res/streams24_p48600_analysis_24165977/`
or new L90 Slurm logs were found. The copied campaign records confirm
submission of simulation jobs 24165974/24165975/24165976 and analysis
24165977. The user subsequently provided accounting: **24165974 NODE_FAIL**,
**24165975/24165976 COMPLETED**, **24165977 PENDING**. A replacement of batch 1
and a new dependent analysis are prepared in
`N4_volume_benchmark/recover_L90_nodefail_24165974_ubelix.sh`; see
[the recovery instructions](../N4_volume_benchmark/N4_STREAM_EXPANSION_20261130.md#l90-node-failure-recovery).
The user reports that L120 is still running; its new 32-stream analysis has
not been reviewed.

To diagnose L90 on UBELIX, inspect accounting and the recorded analysis log:

```bash
sacct -j 24165974,24165975,24165976,24165977 \
    --format=JobID,JobName%28,State,Elapsed,Timelimit,ExitCode
tail -n 80 N4_volume_benchmark/stream_expansion.tNmGFo/slurm_L90_analysis_24165977.out
```

Do not rerun the fresh-stream submission helper to recover an analysis.
The original `retry_L90_analysis.txt` still references the failed batch.
Use the recovery helper to replace that batch and the analysis dependency.
