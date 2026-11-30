# L120 charge definitions across nested-sampling depth

The original `checking_ns_heatbath_local_ubelix.ipynb` plots charge against
`-log(x_list)`. The existing `analyze_nested_sampling.py` reproduces this
as `topological_charge.png`, with panels for Q_U, Q_z and Q_plaquette.
The new L120 export uses the same diagnostic, with explicit stream views,
all-point occupancy and the target-beta weight region.

The pulled L120 summaries and charge histograms do not contain pointwise
charge histories versus depth. This job reads the existing raw histories
on UBELIX; it runs no new simulations and needs no rebuild.

## Run on UBELIX

Sync `plot_L120_charge_evolution.py` and its launcher to the updated
checkout, then submit from the repository root:

```bash
sbatch N4_volume_benchmark/plot_L120_charge_evolution_ubelix.sh
```

The job requests one CPU, 8 GiB and four hours. It uses the completed
analysis 23615831 selection: baseline24 at 86400 proposals/update and
expanded24 at 172800, both at 300k updates/stream, N=4, L=120, source
beta=0.7 and theta=0. The default charge measurement is after **50 cooling
sweeps**, consistent with the recent charge-distribution comparison.

To select a different stored cooling step, give the **actual sweep count**:

```bash
CHARGE_COOLING_STEP=5 sbatch N4_volume_benchmark/plot_L120_charge_evolution_ubelix.sh
```

The current L120 files store 0,5,...,50 sweeps. The old notebook's
`cool_stp=1` was a row index multiplied by its cooling-measurement spacing;
it was not necessarily one cooling sweep. The new exporter verifies that
the requested sweep is available in every segment.

## Meaning of the horizontal axis

`X` is the mass remaining under the **normalized canonical source prior
at beta=0.7**. It is not the beta=1 mass or a uniform-field prior. After
merging one cohort's dead points by decreasing energy, the plotted
expected-shrinkage coordinate is:

```text
-log X_j = j / sum(num_live_pts), j=1,2,...
```

For each 24-stream cohort, the denominator is 24 x 50 = **1200**.
The source coordinate is unchanged when canonical beta=1 weights are
computed. The exporter uses log X directly, avoiding underflow of exp(log X)
at L120 depths near 6000.

Continuation segments are joined by the existing validated history loader,
removing the repeated checkpoint measurement. Each cohort is restricted to
its common energy support, as in the canonical analysis. The final plotted
depth is therefore slightly below the naive 300000/50=6000.

## Outputs

Pull back:

```text
N4_L120_res/charge_evolution/job_<JOB_ID>/
```

The main figures compare both cohorts side by side:

- `plots/charge_evolution_full.png` / `.pdf`: Q_U, Q_z and Q_plaquette versus
  -log X over the full retained run. A fourth row shows normalized source
  and target quadrature mass per unit depth.
- `plots/charge_evolution_target_window.png` / `.pdf`: the same plot zoomed
  to each cohort's **0.1%–99.9% beta=1 target-weight region**.
- `plots/charge_occupancy_full.png` / `.pdf`: charge-versus-depth occupancy
  from **every retained dead point**, normalized within each depth slice.
  This preserves rare sectors that scatter thinning might miss.

Each cohort also gets `stream_Q_U_full.png` / `.pdf` and
`stream_Q_U_target_window.png` / `.pdf`, showing every independent stream
in its own panel. They use each point's global energy-ordered source X,
not a separately inferred single-stream X or MCMC time. In control24,
panels 1–8 are inherited streams and 9–24 are the sixteen fresh streams;
seed labels and full paths are saved in the metadata.

Scatter displays contain up to 60000 evenly spaced rank samples in each
full/zoom view, with up to 2000 points per stream in the full stream grid.
Charges are shown as measured, without rounding, averaging or
symmetrization. The occupancy map uses unit-width charge bins centered on
integers and 600 depth bins, accounting for every retained point. Weight
curves likewise sum all points, not just the scatter samples. Gold shading
or dashed boundaries identify the target-weight window.

These are diagnostic dead-point traces across a changing constraint, not
stationary MCMC histories or canonical unweighted averages. A shrinking
charge range at very deep constraints can reflect the physical restriction
of accessible configurations; it is not by itself a proof of freezing.
The separate stream views help identify differences concealed by pooling.

## Replot locally without the raw files

Each cohort's `charge_evolution.npz` stores the thinned pointwise data,
per-stream display samples, complete charge-depth occupancy counts and
source/target weight curves. Metadata records seeds, support, exact point
counts, X convention, cooling, source/selection hashes and cache hashes.
The parent completion marker is written only after all plots succeed.

```bash
python N4_volume_benchmark/plot_L120_charge_evolution.py plot \
  N4_L120_res/charge_evolution/job_JOBID
```

The cached export can be plotted without the raw UBELIX files. Replotting
verifies cache integrity and writes PNG/PDF figures. It cannot reconstruct
every individual raw point omitted from the scatter sample; their occupancy
counts remain available.

## Local validation

Tests check global expected-shrinkage ranks, alignment of all three charges,
complete occupancy counts including a rare state omitted by thinning,
normalized weight curves, requested cooling sweeps, output guards and
replotting with only compact cache data. A smoke run uses real local L22
sample histories; those plots are validation data, not L120 results.
