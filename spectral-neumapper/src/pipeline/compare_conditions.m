function summary = compare_conditions(outs, cfg)
% COMPARE_CONDITIONS  Side-by-side summary of several pipeline results.
%
% Inputs:
%   outs : cell array of run_neumapper_pipeline outputs
%   cfg  : settings struct (uses cfg.output)
% Output:
%   summary : table with one row per condition (also saved as
%             <cfg.output.dir>/summary_across_conditions.csv).
%   With two or more conditions a histogram of pairwise spectral distances is
%   drawn as well.

n = numel(outs);
names = strings(n,1);
vars = struct('res',[], 'k',[], 'g',[], 'nodes',[], 'edges',[], 'comps',[], 'diam',[], ...
    'asp',[], 'hom',[], 'Q',[], 'sil',[]);
V = repmat(vars, n, 1);
for i = 1:n
    o = outs{i};
    names(i) = string(o.name);
    V(i).res = o.params.resolution;  V(i).k = o.params.k;  V(i).g = o.params.gain;
    V(i).nodes = o.graph_metrics.num_nodes;
    V(i).edges = o.graph_metrics.num_edges;
    V(i).comps = numel(o.graph_metrics.comp_sizes_sorted);
    V(i).diam  = o.graph_metrics.diameter;
    V(i).asp   = o.graph_metrics.avg_shortest_path;
    V(i).hom   = o.homogeneity.fraction_valid;
    V(i).Q     = o.clusters.Q;
    V(i).sil   = o.clusters.meanSilhouette;
end
summary = table(names, [V.res]', [V.k]', [V.g]', [V.nodes]', [V.edges]', [V.comps]', ...
    [V.diam]', [V.asp]', [V.hom]', [V.Q]', [V.sil]', 'VariableNames', ...
    {'Condition','Resolution','K','Gain','Nodes','Edges','Components', ...
     'Diameter','AvgShortestPath','HomogeneousNodeFraction','SeparationQ','MeanSilhouette'});
disp(summary)

if n >= 2
    if ~isfolder(cfg.output.dir), mkdir(cfg.output.dir); end
    writetable(summary, fullfile(cfg.output.dir, 'summary_across_conditions.csv'));
    f = figure('Name','Spectral distance distributions');
    hold on
    for i = 1:n
        D = outs{i}.Dall;
        histogram(D(~eye(size(D,1))), 'DisplayName', char(names(i)), 'Normalization','probability');
    end
    hold off
    legend('Location','best', 'Interpreter','none');
    xlabel('L1 spectral distance'); ylabel('Probability');
    if cfg.output.save_figures
        try
            exportgraphics(f, fullfile(cfg.output.dir,'fig_distance_distributions.png'), 'Resolution',200);
        catch
            saveas(f, fullfile(cfg.output.dir,'fig_distance_distributions.png'));
        end
    end
end
end
