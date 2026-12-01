# N=21 L=72 fixed-cutoff topology results

Analysis 24213676 completed for all 24 chains. Each of the three cutoffs
has four paired starts, one set for 4 and one for 8 overrelaxation sweeps.
Every block uses 31,000 constrained heatbath proposals. Each chain ran
8,000 blocks and measured geometric charge after 25 cooling sweeps.
[Campaign setup and jobs](L72_FIXED_CUTOFF.md) · [Selection record](fixed_cutoff_24213676/selection.json)

## Eight sweeps increase the observed sector-change rate

The table uses the last 6,000 blocks of each chain, after discarding
2,000. A sector change is a change in rounded Q_U between successive
measurements. Counts sum over four chains. Rates divide those counts
by the summed measured kernel time, excluding cooling and output.

| β=0.61 weight quantile | Energy-density cutoff | Sector changes, 4 / 8 sweeps | Median kernel ms/block, 4 / 8 | Changes per 100 kernel s, 4 / 8 |
| ---: | ---: | ---: | ---: | ---: |
| 10% | 0.84710845 | 510 / 876 | 59.6 / 75.4 | 35.7 / 48.3 |
| 50% | 0.84372899 | 448 / 744 | 59.1 / 75.3 | 31.6 / 41.1 |
| 90% | 0.84042841 | 392 / 663 | 59.8 / 76.3 | 27.5 / 36.2 |

Eight sweeps gave 66–72% more sector changes per block at about
27% higher measured kernel time. The resulting increase in sector
changes per kernel second was 30–35% across the three cutoffs. The
500-block burn-in cut gave increases of 33–37%. These rates can
include repeated moves between neighboring sectors. The aggregate
export does not identify the compute node for each arm.
[Charge-sector counts](fixed_cutoff_24213676/charge_sectors.csv) · [Per-chain diagnostics](fixed_cutoff_24213676/diagnostics.csv)

## Charge still retains memory across hundreds of blocks

After the 2,000-block burn-in, the lag-one charge autocorrelation is
0.994–0.999 across all 24 chains. At lag 256, the median across the
four starts declines with eight sweeps at all three cutoffs, with
considerable overlap across starts.

| Energy-density cutoff | Median lag-256 Q_U ACF, 4 / 8 | Range, 4 sweeps | Range, 8 sweeps |
| ---: | ---: | ---: | ---: |
| 0.84710845 | 0.438 / 0.424 | 0.401–0.583 | 0.232–0.477 |
| 0.84372899 | 0.521 / 0.391 | 0.131–0.793 | 0.129–0.511 |
| 0.84042841 | 0.554 / 0.466 | 0.512–0.625 | 0.267–0.666 |

The signed-charge integrated autocorrelation window is unresolved in
all 24 chains at both burn-in cuts. At the 2,000-block cut, Q_U²
has 18 unresolved windows and six estimates around 36–58 blocks,
all flagged as limited history. The energy-density autocorrelation
time is 0.44–0.57 blocks. The largest change in a chain's retained
mean energy between the two burn-in cuts is 8.9 × 10⁻⁶
in energy-density units. This supports energy equilibration from the
deep starts. Charge equilibration requires more evidence.

The histories show frequent short excursions with eight sweeps and
long stretches dominated by a few neighboring sectors in both arms.
Each panel uses its own charge-axis scale.
[Fixed-cutoff charge histories](fixed_cutoff_24213676/charge_histories.png)

## Implication for the replacement kernel

Eight sweeps are a candidate for improving the replacement kernel.
The high lag-one correlation at both sweep counts shows that a
single 31,000-proposal block retains almost all of the signed-charge
correlation in these fixed-cutoff chains. Before changing the
production setting, run longer matched chains at the middle cutoff
ε = 0.843729 and check Q_U and Q_U² autocorrelation and
agreement across starts. Compare the integrated times in kernel
seconds once the estimates resolve.
