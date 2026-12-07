# N=21 prior diagnostics at L=72 and L=150

Reviewed the pulled worktree aggregates on 30 November 2026. Both analyses
have a `completed` marker. Each used four independent hot chains at β=0.60
and θ=0, each with 200,000 cycles and a measurement every cycle. The charge
is the geometric Q_U after 25 cooling sweeps.

| Volume | Simulation / analysis | Median wall s/cycle | Median process wall time | Peak RSS per process |
| ---: | --- | ---: | ---: | ---: |
| [72](mcmc_L72-b060_23568476/) | 23568475 / 23568476 | 0.11538 | 6 h 25 min | 8 MiB |
| [150](mcmc_L150-prior_23568480/) | 23568479 / 23568480 | 0.55730 | 30 h 58 min | 27 MiB |

Both jobs used AMD EPYC 7742 nodes. The medians were 0.12257 and
0.60208 s/cycle in the respective short pilots. The long L=150 run cost
4.83 times as much per cycle as L=72. These timings include measurements,
cooling and checkpoint I/O.

## Autocorrelation and spacing

Every observable in every chain produced a finite windowed estimate at both
burn-in cuts and met the analyzer's history-length criterion. The table gives
ranges across chains. The convention is τ_int = ½ + Σρ in MC cycles.

| L | Burn-in cycles | τ_int(Q_U) | τ_int(Q_U²) |
| ---: | ---: | ---: | ---: |
| 72 | 10,000 | 144–343 | 110–154 |
| 72 | 20,000 | 148–363 | 85–157 |
| 150 | 10,000 | 248–492 | 126–161 |
| 150 | 20,000 | 226–425 | 130–155 |

Across both volumes and cuts, action density has τ_int ≈ 2.9–3.0 cycles
and G₀ and Gₖ have τ_int ≈ 0.50–0.55 cycles. After the 20,000-cycle cut,
the chains visit 15–19 charge sectors at L=72 and 33–39 at L=150. The
larger volume has a longer median signed charge autocorrelation time despite
more frequent changes between adjacent stored charge sectors.

| L | Observable | ρ(8) | ρ(512) | ρ(1,024) | ρ(2,048) | ρ(4,096) |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 72 | Q_U | 0.967 to 0.975 | 0.041 to 0.202 | −0.069 to 0.048 | −0.007 to 0.068 | −0.052 to 0.012 |
| 72 | Q_U² | 0.938 to 0.953 | −0.057 to −0.003 | −0.047 to 0.066 | −0.015 to 0.019 | −0.019 to 0.022 |
| 150 | Q_U | 0.971 to 0.974 | 0.124 to 0.209 | −0.013 to 0.057 | −0.036 to 0.081 | −0.027 to 0.027 |
| 150 | Q_U² | 0.940 to 0.950 | 0.005 to 0.072 | −0.024 to 0.004 | −0.068 to −0.003 | −0.026 to 0.012 |

The ACF ranges above use the 20,000-cycle cut. At L=150, the maximum
absolute charge ACF at lag 4,096 across **both** cuts is 0.039, versus
0.096 at lag 2,048. The late-window export contains one 50-point window
per chain at spacing 2,048. A 50-point window at spacing 4,096 spans
200,704 cycles from first to last, beyond the retained history.
These point estimates support **2,048 cycles at L=72** and **4,096 cycles
at L=150** as provisional pilot spacings. Confirmation requires checking
the actual live sets and the residual dependence in topology.
[L=150 charge autocorrelation plot](mcmc_L150-prior_23568480/charge_autocorrelation.png)

## Burn-in and agreement across chains

The pooled estimates change little with the burn-in cut at either volume.
The table uses a 20,000-cycle cut and 8,192-cycle blocks, giving 21 complete
blocks per chain and 84 pooled. Errors are block jackknife standard errors.

| L | ⟨E⟩/(NV) | ξ_L² | ⟨Q_U⟩ | Vχ_t | 10⁴ χ_t |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 72 | 1.716713(14) | 8.42(18) | 0.008(58) | 4.616(125) | 8.904(241) |
| 150 | 1.7167245(76) | 9.89(1.41) | 0.128(132) | 20.953(576) | 9.312(256) |

At L=150 the largest pairwise susceptibility difference is 1.25 combined
block standard errors at the longest block and 1.76 at 2,048 cycles.
The pooled susceptibility error is 0.547, 0.569 and 0.576 at block
lengths 2,048, 4,096 and 8,192. These results support a controlled
L=150 NS initialization pilot with the wider spacing.

At L=72 the four individual Vχ_t estimates are 3.867(214), 4.900(255),
4.432(162) and 5.207(243). The first and fourth differ by 4.14 combined
standard errors. The largest pairwise difference stays above four at all
three block sizes. The standard error estimated from the spread of the four
chain means is about 0.29 for Vχ_t, compared with 0.125 from pooled blocking.
With four chains, the spread is a diagnostic of uncertainty in the pooled
result. Review time-resolved charge moments and cooling dependence before
using the smaller error for precision comparisons.

The pooled L=72 Vχ_t is below Bonanno's simulated-tempering value
4.943(8) by 2.62 combined standard errors with pooled blocking, or about
1.1 using the four-chain spread. Energy, ξ_L² and mean charge differ
by at most 0.63 combined block standard errors. The thesis cooling count
is unconfirmed. [Bonanno thesis values](LITERATURE_COMPARISON.md)

At β=0.60, the 31,000-proposal NS arm agrees with the new MCMC reference
within 0.82 combined block and bootstrap standard errors for the same
four observables. The largest difference for the 15,500 arm is mean charge,
at +2.71 combined standard errors. The β=0.61 target comparison uses
the separate direct MCMC run at that coupling. [Near-source NS results](L72_NEAR_SOURCE_RESULTS.md) · [β=0.61 comparison](MCMC_VALIDATION_RESULTS.md#l72-direct-mcmc-comparison)

## Next controlled NS tests

Use a provisional 20,000-cycle warmup for both volumes, matching the
late ACF cut. The cut scan of chain-wide means gives limited information
on when a hot start first reaches equilibrium. Inspect the charge
distribution and correlations in the new initial live sets. For L=72,
also test constrained charge decorrelation at fixed energy cutoffs
before expanding the 31,000-proposal arm. For L=150, benchmark the
initializer as well as the NS loop. At the proposed spacing, the current
50-live-point initializer would use 224,800 MC update cycles including
warmup. Its workload saves configurations at the live-point draws,
whereas the measured MCMC timing includes cooling every cycle.
