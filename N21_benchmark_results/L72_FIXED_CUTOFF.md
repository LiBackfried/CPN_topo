# N=21 L=72 fixed-cutoff topology pilot

This checks the constrained replacement update used in the L=72
production run. The sampled distribution is the β=0.60 canonical
prior restricted to an energy density below a fixed threshold, at θ=0.
The β=0.61 reweighting determines which thresholds to test.

## Starting configurations and cutoffs

The preparation job uses the 24 production streams from analysis
24161890. It takes the energy densities at the 10%, 50% and 90%
cumulative β=0.61 weight quantiles, ordered by decreasing energy.
The code recomputes the quadrature weights at the common energy cutoff.
[Production analysis](L72_PRODUCTION_RESULTS.md)

The production jobs kept their final live configurations. The
preparation job inspects two slots per stream and selects four starts
from distinct streams, aiming for both signs and a range of cooled
charge. It checks that every start lies strictly below all three
cutoffs and copies the four configurations into the new scratch
campaign. This lets the existing data supply starts without another
NS run. Final live points lie deeper than the thresholds under test.
Use the energy and charge diagnostics after the two burn-in cuts to
check whether the chains have settled. A targeted NS replay ending
near each threshold would supply closer starts if needed. The
production runs kept scalar histories and final live fields, with
`save_dead 0` for intermediate fields.

## Overrelaxation comparison

For each cutoff, start four chains in each of two arms. A block
applies **4 or 8 complete overrelaxation sweeps** followed by the
same **31,000 constrained heatbath proposals**. The two arms use
the same four starting configurations and independent random seeds.
The probe uses the production update kernel, checks the constraint,
and measures geometric Q_U after 25 cooling sweeps on a copy of
the current field. Each chain runs 8,000 blocks.

Overrelaxation preserves the action. Extra sweeps can help the
subsequent heatbath explore, while their effect on topological
transitions is an empirical question. Compare charge and charge-squared
autocorrelations in blocks, sector occupancy from different starts,
and the kernel time per effective observation. The energy and charge
estimates after 500 and 2,000 discarded blocks provide a check on the
deep starts. Unresolved or constant series warrant particular attention.

## UBELIX

Sync the updated source, build helper, and fixed-cutoff scripts to the
UBELIX checkout. The build writes the separate `cpn_ns_fixed_N21`
executable.

```bash
cd /storage/homefs/lb25v444/cpn_nestsampl/CPN_topo
bash N21_L72_ubelix_benchmark/build_N21_ubelix.sh fixed-cutoff
bash N21_L72_ubelix_benchmark/submit_fixed_cutoff_ubelix.sh
```

The default input is the scratch campaign
`/scratch/network/users/lb25v444/out_data/ns_N21_L72_production.FxkyaWbN`.
The submission script accepts that campaign path as an optional
argument. Slurm runs one preparation job, six four-chain jobs and one
dependent analysis job. The worktree receives `diagnostics.csv`,
`charge_sectors.csv`, `charge_histories.png` and the selected cutoffs,
initial energies and starting charges under
`N21_benchmark_results/fixed_cutoff_<analysis_job_id>/`. Raw probe
histories and copied configurations stay on scratch.

## Reported UBELIX submission

Preparation job `24213669` supplies the cutoffs and starting
configurations. Analysis job `24213676` depends on all six
four-chain jobs succeeding.
The [completed pilot review](L72_FIXED_CUTOFF_RESULTS.md) compares
sector-change rates, charge autocorrelation and runtime.

| Cumulative β=0.61 weight at cutoff | 4 sweeps | 8 sweeps |
| ---: | ---: | ---: |
| 10% | 24213670 | 24213671 |
| 50% | 24213672 | 24213673 |
| 90% | 24213674 | 24213675 |

Scratch campaign `/scratch/network/users/lb25v444/out_data/ns_N21_L72_fixed_cutoff.58Ctj8pR`.

Worktree results `/storage/homefs/lb25v444/cpn_nestsampl/CPN_topo/N21_benchmark_results/fixed_cutoff_24213676`.

The successful submission used `--mem-per-cpu=4G` for the one-CPU
preparation and analysis jobs.

```bash
sacct -j 24213669,24213670,24213671,24213672,24213673,24213674,24213675,24213676 \
  --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS
```
