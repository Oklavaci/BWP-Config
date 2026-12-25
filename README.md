# BWP-Config

MATLAB simulations of choosing a bandwidth part (BWP) for sending data during satellite visibility windows. Each run covers 24 hours with 6 satellites that have random periods, visibility times and bandwidths.

## Files

| File | Purpose |
|---|---|
| `bwp1.m` | Data every 10 minutes; tries bandwidths from smallest to largest, with random retransmissions |
| `bwp2.m` | Random data interval (beta distribution); always uses the smallest bandwidth and counts successful transmissions |
| `bwp3.m` | Same method as `bwp1.m`, with a random data interval and shorter visibility times |
| `Time2Transmit.m` | Transmission time for a random data size and SNR at a given bandwidth |
| `generateBinaryOutput.m` | Random retransmission decision (returns 1 with 80% probability) |

`sim1.m` is empty, and `bwp1.asv` is a MATLAB autosave file.

## Usage

Run `bwp1`, `bwp2` or `bwp3` in MATLAB from the repository folder. `bwp2` and `bwp3` need the Statistics and Machine Learning Toolbox for `betarnd`. Results are printed in the command window and change on every run.
