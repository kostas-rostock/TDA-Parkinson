function cfg = default_config()
% DEFAULT_CONFIG  All user-adjustable settings of the pipeline with defaults.
% run_analysis.m starts from this struct and overrides what it needs.

% ---- input ---------------------------------------------------------
cfg.input.conditions  = struct('name',{},'file',{},'variable',{}, ...
                               'time_file',{},'time_variable',{});
cfg.input.fs_hz        = [];    % sampling rate in Hz; used when no time vector is given
cfg.input.sample_range = [];    % [first last] rows to use; [] = all samples
cfg.input.series_range = [];    % [first last] columns to use; [] = all series
cfg.input.normalize    = 'none';% 'none' | 'range' (min-max per series) | 'zscore'

% ---- what to run ----------------------------------------------------------
cfg.run.condition   = 1;       % which condition to analyse: name or index; 'all' = every condition
cfg.run.optimal_q   = false;   % true: run the get_optimal_q_val grid search (slow) and save parameter_sweep.csv
cfg.run.build_graph = true;    % false: skip graph and analysis (use with optimal_q = true for a sweep only)

% ---- NeuMapper parameters ---------------------------------------------
% mode decides which parameters the graph uses:
%   'manual' = resolution/k/gain below (a sweep, if requested, is only reported)
%   'auto'   = best parameter set of the sweep (forces the sweep to run)
cfg.mapper.mode       = 'manual';   % 'manual' | 'auto'
cfg.mapper.resolution = 50;         % used when mode = 'manual'
cfg.mapper.k          = 15;
cfg.mapper.gain       = 45;
cfg.mapper.auto_rank  = 1;          % mode = 'auto': use the row with this rank (1 = highest Q)
cfg.mapper.sweep      = struct();   % optional overrides, see get_optimal_q_val (r_range, k_range, ...)

% ---- colouring of the Mapper graph -----------------------------------
% one of: peak_freq | centroid_freq | total_power | spectral_entropy | bandwidth | num_peaks
cfg.color.feature = 'peak_freq';
cfg.color.limits  = [];             % [min max]; [] = data range
cfg.color.labels  = struct('peak_freq','Dominant frequency (Hz)', ...
    'centroid_freq','Spectral centroid (Hz)', 'total_power','Total power', ...
    'spectral_entropy','Spectral entropy', 'bandwidth','Spectral bandwidth (Hz)', ...
    'num_peaks','Number of significant peaks');

% ---- analysis -----------------------------------------------------------
cfg.analysis.homogeneity_quantile = 0.25;
cfg.analysis.min_node_size        = 3;
cfg.analysis.top_components       = 3;   % components used for the feature comparison
cfg.analysis.band_names = ["Delta";"Theta";"Alpha";"Beta";"Gamma"];
cfg.analysis.band_edges = [1 4; 4 8; 8 13; 13 30; 30 80];   % Hz, [low high)

% ---- output -------------------------------------------------------------
cfg.output.dir          = 'results';
cfg.output.save_figures = true;
cfg.output.xlim_hz      = [0 100];      % x-range of spectrum plots
end
