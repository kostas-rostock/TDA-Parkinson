# Spectral NeuMapper

Topological (Mapper) analysis of **neurons through their Fourier spectra obtained form time series**.
Give the pipeline a matrix of time series; it computes a spectrum per series, builds a
[NeuMapper](https://github.com/braindynamicslab/neumapper) graph on the spectra, and
reports graph metrics, cluster separation, node homogeneity, component features and
frequency-band proportions.

```
time series (samples x series)
   -> smoothed power spectra (one per series)
   -> transpose: one spectrum per row
   -> NeuMapper graph (L1 distance integrated over frequency, trapezoid rule)
   -> graph metrics, node homogeneity, component evaluation (Q, silhouette),
      component features, band proportions, figures + tables
```

Built on NeuMapper (Clear BSD License). See [NOTICE.md](NOTICE.md) for what was changed.

## Requirements

- MATLAB R2020a or newer
- Statistics and Machine Learning Toolbox (`knnsearch`, `linkage`, `cluster`, `quantile`)
- Signal Processing Toolbox is optional (`findpeaks`; a simple fallback is used otherwise)

## Quick start

1. Clone the repository and open the folder in MATLAB.
2. Run `run_analysis` (creates synthetic demo data on first run and analyses two demo conditions).
3. Look in `results/<condition>/` and `results/summary_across_conditions.csv`.

## Using your own data

Open `run_analysis.m` and edit the SETTINGS block:

```matlab
cfg.input.conditions(1) = struct('name','healthy', ...
    'file','data/healthy.mat', 'variable','ts', ...
    'time_file','', 'time_variable','time_ms');
```

- **Data**: a `samples x series` matrix (one time series per column), `.mat` or `.csv`.
- **Time**: a vector in **milliseconds** (`time_variable`), or set `cfg.input.fs_hz` and leave
  `time_variable` empty.
- Use `cfg.input.sample_range` / `series_range` to analyse a subset.
- **Which data**: `cfg.run.condition` selects one condition by name or index (or `'all'`).
- **NeuMapper parameters**: set `resolution`, `k`, `gain` and the graph is built with them
  (`cfg.mapper.mode = 'manual'`). The slow `get_optimal_q_val` grid search only runs when you ask:
  `cfg.run.optimal_q = true` (add `cfg.run.build_graph = false` for a search without a graph).
  Results go to `parameter_sweep.csv`. `cfg.mapper.mode = 'auto'` builds the graph from the best
  sweep result. Narrow the grid with `cfg.mapper.sweep`.
- **Colouring**: `cfg.color.feature` is one of `peak_freq`, `centroid_freq`, `total_power`,
  `spectral_entropy`, `bandwidth`, `num_peaks`.
- All options and defaults are in `src/pipeline/default_config.m`.

## Outputs (`results/<condition>/`)

| File | Content |
|---|---|
| `fig_mapper.png` | Mapper graph coloured by the chosen spectral feature |
| `fig_spectra.png`, `fig_components.png`, `fig_features.png` | Example spectra, spectra per component, features per component |
| `node_table.csv` | Node size, median within-node distance, homogeneity flag |
| `band_proportions.csv` | Share of nodes per frequency band |
| `component_feature_means.csv` | Mean spectral features of the largest components |
| `parameter_sweep.csv` | Grid-search results (auto mode only) |
| `results.mat` | Everything above plus the NeuMapper result |

## Repository layout

```
run_analysis.m          entry point
src/pipeline/           config, loading, pipeline, cross-condition summary
src/spectral/           spectra, spectral features, distance matrix
src/neumapper/          NeuMapper core (modified from the original), farthest point sampling
src/analysis/           graph metrics, homogeneity, cluster evaluation, parameter search
examples/               synthetic demo data generator
```

## Notes

- Distance between spectra: `trapz(faxis, abs(Xi - Xj))`.
- `get_optimal_q_val` tests thousands of parameter combinations; expect long run times.
- Never commit recordings or patient data: `data/` is git-ignored.

## Citing

If you use this software, please cite this repository (GitHub's "Cite this repository" button
uses `CITATION.cff`) and the original NeuMapper paper:

> Geniesse, C., Chowdhury, S., & Saggar, M. (2022). NeuMapper: A Scalable Computational
> Framework for Multiscale Exploration of the Brain's Dynamical Organization.
> *Network Neuroscience*. doi:10.1162/netn_a_00229

## License

The Clear BSD License, see [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).
