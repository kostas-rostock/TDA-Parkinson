function out = run_neumapper_pipeline(ts, time_ms, cfg, name)
% RUN_NEUMAPPER_PIPELINE  Time series -> spectra -> NeuMapper graph -> analysis.
%
% Inputs:
%   ts      : (nSamples, nSeries) one time series per column
%   time_ms : (nSamples,1) time stamps in milliseconds
%   cfg     : settings struct (see default_config)
%   name    : label of this condition (used for folders and titles)
%
% Output: struct with spectra, features, NeuMapper result, graph metrics,
% homogeneity, component evaluation, band proportions and figure handles.
% Tables and figures are written to <cfg.output.dir>/<name>/.

if nargin < 4 || isempty(name), name = 'condition'; end
cfg = fill_defaults(cfg);
outDir = fullfile(cfg.output.dir, name);
if ~isfolder(outDir), mkdir(outDir); end
fprintf('\n=== %s ===\n', name);

%% 1. Select window and normalise
if ~isempty(cfg.input.sample_range)
    ts = ts(cfg.input.sample_range(1):cfg.input.sample_range(2), :);
    time_ms = time_ms(cfg.input.sample_range(1):cfg.input.sample_range(2));
end
if ~isempty(cfg.input.series_range)
    ts = ts(:, cfg.input.series_range(1):cfg.input.series_range(2));
end
switch cfg.input.normalize
    case 'none'
    case 'range',  ts = normalize(ts, 1, 'range');
    case 'zscore', ts = normalize(ts, 1, 'zscore');
    otherwise, error('Unknown cfg.input.normalize "%s".', cfg.input.normalize);
end
fprintf('Input: %d samples x %d series\n', size(ts,1), size(ts,2));

%% 2. Spectra and spectral features
[C, faxis] = compute_spectra(ts, time_ms);       % C: nFreq x nSeries
feat = compute_spectral_features(C, faxis);
if ~isfield(feat, cfg.color.feature)
    error('Unknown cfg.color.feature "%s". Choose from: %s', cfg.color.feature, ...
        strjoin(fieldnames(feat)', ', '));
end
labels = feat.(cfg.color.feature);

%% 3. NeuMapper expects one observation per row -> transpose
X = C';
Dall = spectral_distance_matrix(X, faxis);

%% 4. Parameters
sweepTable = [];
useAuto = strcmp(cfg.mapper.mode, 'auto');
if cfg.run.optimal_q || useAuto
    sweepTable = get_optimal_q_val(X, faxis, cfg.mapper.sweep);
    if ~isempty(sweepTable)
        writetable(array2table(sweepTable, 'VariableNames', ...
            {'resolution','k','gain','Q','largestCluster','coverage','numClusters'}), ...
            fullfile(outDir,'parameter_sweep.csv'));
        fprintf('Parameter sweep saved to %s\n', fullfile(outDir,'parameter_sweep.csv'));
    end
end
if ~cfg.run.build_graph           % sweep only: nothing else to do
    out = struct('name',name, 'sweep_table',sweepTable, 'res',[]);
    return
end
if useAuto
    if isempty(sweepTable)
        error(['Automatic parameter search found no acceptable set. Relax ' ...
               'cfg.mapper.sweep (e.g. thresholdQ, minCoverage) or use mode = ''manual''.']);
    end
    row = sweepTable(min(cfg.mapper.auto_rank, size(sweepTable,1)), :);
    params = struct('resolution',row(1),'k',row(2),'gain',row(3),'Q_sweep',row(4));
else
    params = struct('resolution',cfg.mapper.resolution,'k',cfg.mapper.k, ...
                    'gain',cfg.mapper.gain,'Q_sweep',NaN);
end
fprintf('NeuMapper parameters: resolution = %d, k = %d, gain = %d\n', ...
    params.resolution, params.k, params.gain);

%% 5. NeuMapper graph
options = struct();
options.faxis       = faxis;
options.resolution  = params.resolution;
options.k           = params.k;
options.gain        = params.gain;
options.labels      = labels;
options.colorNodes  = true;
options.plotGraph   = true;
options.colorLimits = cfg.color.limits;
options.colorLabel  = cfg.color.labels.(cfg.color.feature);
options.dX          = Dall;
[res, hGraph] = neumapper(X, options);
figMapper = ancestor(hGraph, 'figure');
if ~isempty(figMapper)   % the graph axes are hidden, so label the window instead of the axes
    figMapper.Name = sprintf('%s mapper (r=%d, k=%d, g=%d)', name, ...
        params.resolution, params.k, params.gain);
end

%% 6. Graph metrics, node homogeneity, component evaluation
gm  = graph_metrics(res);
fprintf('Nodes: %d, edges: %d, components: %d\n', gm.num_nodes, gm.num_edges, numel(gm.comp_sizes_sorted));
fprintf('Largest component: diameter %.2f, average shortest path %.2f\n', gm.diameter, gm.avg_shortest_path);

hom = node_homogeneity(res, Dall, cfg.analysis.homogeneity_quantile, cfg.analysis.min_node_size);
fprintf('Homogeneous nodes: %.3f of evaluated, %.3f of all\n', hom.fraction_valid, hom.fraction_all);

clusters = evaluate_mapper_clusters(X, res, faxis, Dall, true);

%% 7. Component feature comparison and band proportions
nTop = min(cfg.analysis.top_components, numel(clusters.clusterData));
clusterFeat = cell(1,nTop);
for c = 1:nTop
    clusterFeat{c} = extract_cluster_features(clusters.clusterData{c}');
end
featSummary = table();
for c = 1:nTop
    row = varfun(@(v) mean(v,'omitnan'), clusterFeat{c}(:,2:end));
    row.Properties.VariableNames = clusterFeat{c}.Properties.VariableNames(2:end);
    row = addvars(row, c, clusters.clusterSizes(c), 'Before', 1, ...
        'NewVariableNames', {'Component','NumSpectra'});
    featSummary = [featSummary; row]; %#ok<AGROW>
end

bandStats = node_band_proportions(res, feat.peak_freq, cfg.analysis.band_names, cfg.analysis.band_edges);
disp(bandStats)

%% 8. Figures
figs = struct('mapper', figMapper);

figs.spectra = figure('Name',[name ' spectra']);
nShow = min(3, size(C,2));
plot(faxis, C(:,1:nShow)); xlim(cfg.output.xlim_hz);
xlabel('Frequency (Hz)'); ylabel('Power'); title([name ': example spectra'], 'Interpreter','none');
legend(compose('Series %d', 1:nShow));

if nTop > 0
    figs.components = figure('Name',[name ' components']);
    tl = tiledlayout(1, nTop);
    for c = 1:nTop
        nexttile; plot(faxis, clusters.clusterData{c}'); xlim(cfg.output.xlim_hz);
        title(sprintf('Component %d (n = %d)', c, clusters.clusterSizes(c)));
        xlabel('Frequency (Hz)'); ylabel('Power');
    end
    title(tl, name, 'Interpreter','none');

    figs.features = figure('Name',[name ' component features']);
    cols = clusterFeat{1}.Properties.VariableNames(2:end);
    tl = tiledlayout('flow');
    colors = lines(nTop);
    for i = 1:numel(cols)
        nexttile; hold on
        for c = 1:nTop
            scatter(1:height(clusterFeat{c}), clusterFeat{c}.(cols{i}), 25, colors(c,:), 'filled');
        end
        xlabel('Spectrum index'); ylabel(strrep(cols{i},'_',' '));
    end
    legend(compose('Component %d', 1:nTop), 'Location','best');
    title(tl, [name ': spectral features by component'], 'Interpreter','none');
end

%% 9. Package and save
out = struct();
out.name = name;
out.params = params;
out.sweep_table = sweepTable;
out.faxis = faxis;
out.spectra = C;
out.features = feat;
out.res = res;
out.graph_metrics = gm;
out.homogeneity = hom;
out.clusters = clusters;
out.cluster_features = clusterFeat;
out.cluster_feature_summary = featSummary;
out.band_stats = bandStats;
out.Dall = Dall;

saveOut = rmfield(out, 'Dall');   %#ok<NASGU> distances can be recomputed; keeps the file small
save(fullfile(outDir,'results.mat'), 'saveOut', 'cfg', '-v7.3');
writetable(hom.table, fullfile(outDir,'node_table.csv'));
writetable(bandStats, fullfile(outDir,'band_proportions.csv'));
if ~isempty(featSummary), writetable(featSummary, fullfile(outDir,'component_feature_means.csv')); end
if cfg.output.save_figures
    fn = fieldnames(figs);
    for i = 1:numel(fn)
        if isgraphics(figs.(fn{i}))
            save_figure(figs.(fn{i}), fullfile(outDir, ['fig_' fn{i} '.png']));
        end
    end
end
out.figures = figs;
fprintf('Results written to %s\n', outDir);
end

function cfg = fill_defaults(cfg)
d = default_config();
cfg = merge_structs(d, cfg);
end

function a = merge_structs(a, b)
% fields of b override a (recursively for nested structs)
f = fieldnames(b);
for i = 1:numel(f)
    if isfield(a, f{i}) && isstruct(a.(f{i})) && isstruct(b.(f{i})) ...
            && isscalar(a.(f{i})) && isscalar(b.(f{i}))
        a.(f{i}) = merge_structs(a.(f{i}), b.(f{i}));
    else
        a.(f{i}) = b.(f{i});
    end
end
end

function save_figure(fig, file)
try
    exportgraphics(fig, file, 'Resolution', 200);
catch
    saveas(fig, file);
end
end
