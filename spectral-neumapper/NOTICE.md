# Notice and attribution

This project builds on **NeuMapper** by Caleb Geniesse, Samir Chowdhury and
Manish Saggar (Brain Dynamics Lab), <https://github.com/braindynamicslab/neumapper>,
released under **The Clear BSD License**. The original copyright notice, license
conditions and disclaimer are reproduced in [`LICENSE`](LICENSE), as the license requires
for redistributed and modified source code.

This repository is an independent project. It is **not** affiliated with, endorsed by or
approved by the NeuMapper authors or the Brain Dynamics Lab.

## What comes from where

| File(s) | Status |
|---|---|
| `src/neumapper/get_cluster_bins.m`, `get_mapper_graph.m`, `find_cluster_cutoff.m` | Original NeuMapper, **unchanged** |
| `src/neumapper/neumapper.m` | NeuMapper, **modified**: trapezoidal-L1 spectral distance, required `options.faxis`, optional precomputed `options.dX`, plotting options (`colorLimits`, `colorLabel`) |
| `src/neumapper/get_rknn.m` | NeuMapper, **modified**: kNN search with a spectral distance over `options.faxis` |
| `src/neumapper/get_cover_bins.m` | NeuMapper, **modified**: calls `farthest_point_sampling` instead of `px_maxmin`; carries extra commented-out experiments |
| `src/neumapper/plot_mapper_graph.m` | NeuMapper, **modified**: colour range and colourbar label come from options instead of being hard-coded |
| `src/neumapper/farthest_point_sampling.m` | **New**. Farthest point sampling (max-min landmark selection), written for this project. The original NeuMapper uses the function `px_maxmin.m` from the Plex Metric Data Toolbox (Vin de Silva, Patrick Perry and contributors) for this step; it is **not** included here |
| `src/spectral/`, `src/analysis/`, `src/pipeline/`, `run_analysis.m`, `examples/` | **New** in this project |

## Files from the original NeuMapper repository that are not included

`readNPY.m`, `writeNPY.m`, `datToNPY.m`, `constructNPYheader.m`, `readNPYheader.m`
(npy-matlab, BSD 2-Clause), the `examples/`, `docs/` and `data/` folders. They are not needed by this pipeline. 

## Citing

If you use this software, please cite this project (see `CITATION.cff`; replace this line with
the paper reference once one exists):

> <Your name(s)> (2026). Spectral NeuMapper [Computer software]. https://github.com/<your-user>/spectral-neumapper

and, because it builds on it, NeuMapper:

> Geniesse, C., Chowdhury, S., & Saggar, M. (2022). NeuMapper: A Scalable Computational
> Framework for Multiscale Exploration of the Brain's Dynamical Organization.
> *Network Neuroscience*. doi:10.1162/netn_a_00229

and the Mapper approach:

> Saggar, M., et al. (2018). Towards a new approach to reveal dynamical organization of the
> brain using topological data analysis. *Nature Communications*, 9(1). doi:10.1038/s41467-018-03664-4
