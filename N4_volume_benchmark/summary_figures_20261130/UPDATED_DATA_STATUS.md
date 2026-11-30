# Plot update and missing data, 2026-11-30

The figures in this directory were regenerated from the copied results.
Earlier figures in `summary_figures_20261123` remain historical snapshots.
Current remote Slurm state and raw scratch files were not queried.

## Correlation lengths, susceptibility and energy

| Cohort | Data used | Couplings present | Plot treatment |
|---|---|---|---|
| L90 | `N4_L90_res/combined210_ns22810844_analysis_22810847/`: 12 streams, 210k updates, 48600 proposals | 0.90, 0.95, 1.00 | Existing data retained; no newer L90 ensemble found in the copied files |
| L120 baseline | `N4_L120_res/combined24x300_analysis_23350708/`: 24 streams, 300k updates, 86400 proposals | 0.90, 0.95, 1.00 | Replaces the older 12-stream baseline; open circles |
| L120 doubled proposals | `N4_L120_res/proposals172800_24streams_analysis_23615831/proposal_comparison/observables.csv`: control24, 300k updates, 172800 proposals | **1.00 only** | Separate open triangle; never pooled or joined to the baseline curve |

The latest high-proposal canonical bootstrap errors are taken from
`observables.csv`, not from the separately seeded prefix/depth scan. L120's
shared MCMC reference uses the matching 512-measurement-block estimates in
that table. Other MCMC points keep the existing 128-measurement blocks.
All MCMC points use the 20000-MC-step cut.

Missing for the **172800-proposal L120 cohort**: reweighted canonical
estimates at beta=0.90 and 0.95. The circles at those couplings belong to
the separate 86400-proposal baseline.

## Charge means and second moments

`charge_moments.*` retains the exact moment estimates and statistical errors
exported by job 23205440. L90 uses 12 streams at 210k updates. **L120 still
uses the older 12-stream, 86400-proposal export**, which is stated on the
figure and in its provenance JSON.

Missing: exact means and second moments, with errors, for all three charges
in both newer L120 24-stream cohorts. The new histogram exports do not
provide exact moments of the unbinned charges or enough joint information
to reconstruct their errors. Bin-center approximations have not been
substituted for these quantities.

## Charge distributions

The two completed 24-stream L120 histogram exports from analysis 23615831
are plotted separately in:

- `charge_distributions/L120_86400/`: baseline24, beta=1.00;
- `charge_distributions/L120_172800/`: control24, beta=1.00;
- `charge_distributions/L120_proposal_comparison/`: both cohorts and their shared MC reference.

Source: `N4_L120_res/proposals172800_24streams_analysis_23615831/charge_distributions/`.
Plots include Q_U, Q_z and Q_plaquette, with linear/log views and bin errors.

Missing locally: L90 charge histograms, and L120 histograms at beta=0.90 and
0.95 for either newer cohort. No histogram exports were found for L22, L38
or L66 either, so a five-volume distribution overlay cannot yet be made.
Existing charge-moment files are not distribution data.

## Files to update when the missing data are exported

- Exact moments: export all six moments for the 24-stream baseline and
  172800-proposal cohort, with their NS stream-bootstrap errors.
- Reweighting: analyze the 172800-proposal 24-stream L120 cohort at 0.90/0.95.
- Histograms: copy completed distribution CSVs and metadata for L90 and the
  remaining requested volume/coupling combinations.
- Newer L90 runs, if intended: their copied analysis directory/manifest is
  absent from this checkout; the latest identified physics ensemble remains 12x210k.
