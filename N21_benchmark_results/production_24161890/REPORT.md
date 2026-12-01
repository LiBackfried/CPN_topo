# N=21 L=72 UBELIX benchmark

Fresh beta=0.6, theta=0, 50 live points and 24 distinct seeds. Warmup 20,000 cycles, then one live point every 2,048 cycles.

| Proposals | CPU model | Streams | Median wall s/update | Range | Max RSS MiB |
| ---: | --- | ---: | ---: | --- | ---: |
| 31000 | AMD EPYC 7742 64-Core Processor | 16 | 0.186426 | 0.182202–0.189300 | 8.0 |
| 31000 | AMD EPYC 9654 96-Core Processor | 8 | 0.188345 | 0.183827–0.193922 | 7.5 |

CPU models are grouped separately. Ranges describe stream variation, not confidence intervals.
Loop timings exclude initialization and the first measurement; process timings include them.
These timings include UBELIX scratch I/O and concurrent streams.
Review charge versus depth and compare to direct MCMC when assessing the longer initialization.
