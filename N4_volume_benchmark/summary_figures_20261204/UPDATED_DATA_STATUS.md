# Plot update and data availability, 2026-12-04

All figures use the completed, copied analyses listed below. The 2026-11-23,
2026-11-30 and 2026-12-02 figure directories remain historical snapshots.
Remote Slurm accounting and raw scratch data were not queried.

| Ensemble | Independent NS streams | Proposals/update | Updates/stream | Exported target beta |
|---|---:|---:|---:|---|
| L22 | 100 | 1500 | 50000 | 0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00 |
| L38 | 24 | 8664 | 35000 | 0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00 |
| L66, expanded | 32 | 26136 | 110000 | 0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00 |
| L90, expanded | 32 | 48600 | 210000 | 0.90, 0.95, 1.00 |
| L120, baseline | 24 | 86400 | 300000 | 0.90, 0.95, 1.00 |
| L120, expanded higher proposals | 32 | 172800 | 300000 | 0.90, 0.95, 1.00 |

The new source directories are:

- `N4_L66_res/streams32_p26136_analysis_24393419/`
- `N4_L90_res/streams32_p48600_analysis_24393422/`
- `N4_L120_res/streams32_p172800_analysis_24229115/`

Each has its main completion marker, exact charge-moment CSV, and completed
charge-distribution export. Their stream manifests contain 32 distinct seeds
per volume. Canonical estimates and bootstrap errors use
the `full32` rows of `observables.csv`, rather than the separately
seeded depth scans or old/fresh subsets. The expanded L66/L90 selections
replace their previous 24-stream selections. The L120 baseline remains a
separate ensemble in the canonical plots; it is never pooled with or joined
to the higher-proposal triangles.

Updated figures:

- `correlation_length_susceptibility.*`: xi, L/xi and 10^4 chi_t versus beta.
- `L_over_xi_L.*`: separate ratio figure.
- `xi_L_vs_volume.*` and `xi_L_vs_volume_table_targets.*`.
- `energy_summary.*`: intensive and extensive energies.
- `charge_moments.*`: all three charge means and measured second moments.
- `charge_distributions/charge_distributions_beta*_linear.*` and `*_log.*`:
  L66/L90/L120 volume overlays, wherever their couplings overlap.
- `charge_distributions/L120_proposal_comparison/`: baseline24/86400 versus
  expanded32/172800 at beta=1, with the shared MCMC reference. This unchanged
  comparison is retained from the 2026-12-02 snapshot.

The canonical and moment figures have PNG/PDF/SVG versions; distributions
have PNG/PDF versions. Point CSVs and provenance JSONs accompany the figures.
Open markers and separate Blues/Oranges volume gradients are retained;
the Table III correlation-length references retain their Greens gradient.

NS errors bootstrap independently seeded whole streams. The updated MCMC
references for L66/L90/L120 use the matching 512-measurement block jackknife;
L22/L38 retain 128-measurement blocks. All use the 20000-MC-step cut.
Direct MCMC couplings are 0.70, 1.00, 0.90, 0.95 and 1.00 for
L22, L38, L66, L90 and L120, respectively.

Validation: all 67 unit tests and Python syntax checks passed. A local
two-stream N=4 smoke analysis completed on 100000 dead points; its temporary
outputs were removed. Updated summary, charge-moment and distribution
figures were visually inspected.

## Data still missing or unresolved

- L22 and L38 have exact charge moments, but no completed histogram exports
  were found locally. Their distributions are absent from the overlays.
- The L120 **baseline24/86400** ensemble still lacks exact six-moment exports
  with statistical errors. It has histograms only at beta=1.00; baseline
  histograms at beta=0.90 and 0.95 are missing. Current L120 moment and volume
  distribution plots use **expanded32/172800**, clearly marked by triangles.
- No updated coupling, exact-moment or histogram exports are missing for
  expanded L66/L90/L120 within the target sets listed above.
- For L38 at beta=0.70 and L66 at beta=0.70/0.75, xi squared minus its
  standard error is nonpositive. Derived xi and L/xi are omitted from the
  figures because the first-order transformation is unresolved there.
  Raw xi-squared estimates and errors remain in `plotted_points.csv`;
  susceptibility, energy and charges are still plotted.
- Table III supplies xi and L/xi only; it supplies no energy, susceptibility
  or charge-distribution measurements.

## Reproduce

From the repository, using the `fpaction2` Python environment:

```powershell
python N4_volume_benchmark/plot_physics_summary.py
python N4_volume_benchmark/plot_energy_summary.py
python N4_volume_benchmark/plot_xi_vs_volume.py
python N4_volume_benchmark/plot_charge_moments.py
python N4_volume_benchmark/plot_charge_distributions.py plot
python N4_volume_benchmark/plot_L120_proposal_charges.py plot N4_L120_res/proposals172800_24streams_analysis_23615831/charge_distributions --control N4_L120_res/streams32_p172800_analysis_24229115/charge_distributions --output N4_volume_benchmark/summary_figures_20261204/charge_distributions/L120_proposal_comparison
```
