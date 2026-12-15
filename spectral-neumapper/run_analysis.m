%% RUN_ANALYSIS  Time series -> spectra -> NeuMapper graph -> analysis
%
% Edit the SETTINGS block, then run this script (F5). For every condition it
%   1. loads the time series (samples x series) and time vector,
%   2. computes smoothed Fourier power spectra,
%   3. builds the NeuMapper graph on the spectra (L1 distance, trapezoid rule),
%   4. computes graph metrics, node homogeneity, component separation (Q,
%      silhouette), component features and frequency-band proportions,
%   5. saves figures, tables and a results.mat in results/<condition>/.
%
% Requirements: MATLAB R2020a+ with Statistics and Machine Learning Toolbox.
% Signal Processing Toolbox is optional (findpeaks has a fallback).

clear; clc; close all;
root = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(root, 'src')));      % only for this session, no savepath

%% ------------------------------ SETTINGS ------------------------------
cfg = default_config();

% --- Input data ---------------------------------------------------------
% Each condition: a data file holding a (samples x series) matrix, and a time
% vector in MILLISECONDS (alternatively set cfg.input.fs_hz and leave
% time_variable empty). Files can be .mat (give the variable name) or .csv.
%
% The demo data are synthetic; create them once with examples/make_demo_data.m
%demoA = fullfile(root, 'data', 'demo_A.mat');
%demoB = fullfile(root, 'data', 'demo_B.mat');
%if ~isfile(demoA) || ~isfile(demoB)
%    run(fullfile(root, 'examples', 'make_demo_data.m'));
%end
%cfg.input.conditions(1) = struct('name','demo_A', 'file',demoA, 'variable','ts', ...
%                                 'time_file','', 'time_variable','time_ms');
%cfg.input.conditions(2) = struct('name','demo_B', 'file',demoB, 'variable','ts', ...
%                                 'time_file','', 'time_variable','time_ms');

% Example for real data (one file per condition, shared time vector):
%cfg.input.conditions(1) = struct('name','healthy', ...
%     'file',fullfile(root,'data','gpi2_norm.mat'), 'variable','yyq', ...
%     'time_file',fullfile(root,'data','gpi2_norm.mat'), 'time_variable','xq');
%cfg.input.conditions(2) = struct('name','PD', ...
%     'file',fullfile(root,'data','GPI_park.mat'), 'variable','gpi', ...
%     'time_file',fullfile(root,'data','gpi2_norm.mat'), 'time_variable','xq');
%cfg.input.sample_range = [1 10000];   % use the first 10000 samples
%cfg.input.series_range = [1 244];     % and the first 244 series

% --- What to run ----------------------------------------------------------
cfg.run.condition   = 'PD';  % one condition by name or index, or 'all'
cfg.run.optimal_q   = false;     % true: also run the get_optimal_q_val grid search (slow)
cfg.run.build_graph = true;      % false + optimal_q = true: parameter search only, no graph
%   typical use:  graph with your own parameters      -> optimal_q = false, build_graph = true
%                 look for good parameters (no graph) -> optimal_q = true,  build_graph = false
%                 both, graph still uses your values  -> optimal_q = true,  build_graph = true

% --- NeuMapper parameters -----------------------------------------------
cfg.mapper.mode       = 'manual';   % 'manual' = the values below; 'auto' = best sweep result
cfg.mapper.resolution = 60;
cfg.mapper.k          = 15;
cfg.mapper.gain       = 35;         % >= 25
% cfg.mapper.auto_rank = 1;         % mode 'auto': 2 = second best, ...
% cfg.mapper.sweep.r_range = 35:2:70;   % optional: narrow the grid to save time

% --- What colours the graph ---------------------------------------------
cfg.color.feature = 'peak_freq';    % peak_freq | centroid_freq | total_power |
                                    % spectral_entropy | bandwidth | num_peaks
cfg.color.limits  = [];             % e.g. [0 80] for a fixed colour scale

% --- Output -------------------------------------------------------------
cfg.output.dir = fullfile(root, 'results');
% ----------------------------------------------------------------------

%% ------------------------------ RUN -----------------------------------
conds = cfg.input.conditions;
sel = cfg.run.condition;
if (ischar(sel) || isstring(sel)) && strcmpi(sel, 'all')
    idx = 1:numel(conds);
elseif ischar(sel) || isstring(sel)
    idx = find(strcmp({conds.name}, char(sel)));
else
    idx = sel;
end
if isempty(idx) || any(idx < 1 | idx > numel(conds))
    error('cfg.run.condition does not match any condition. Available: %s', strjoin({conds.name}, ', '));
end

outs = cell(1, numel(idx));
for i = 1:numel(idx)
    [ts, time_ms] = load_timeseries(conds(idx(i)), cfg.input.fs_hz);
    outs{i} = run_neumapper_pipeline(ts, time_ms, cfg, conds(idx(i)).name);
end

built = outs(cellfun(@(o) ~isempty(o.res), outs));   % skip sweep-only runs
if ~isempty(built)
    summary = compare_conditions(built, cfg);
end
