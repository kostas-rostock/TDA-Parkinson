# data/

Put your input files here (they are git-ignored on purpose; do not commit
patient or recording data). Expected format: a matrix of size
`samples x series` (one time series per column) plus a time vector in
milliseconds, or a sampling rate in Hz. See `run_analysis.m`.

`examples/make_demo_data.m` creates synthetic demo files in this folder.
