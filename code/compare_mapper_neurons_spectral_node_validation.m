% ==========================================================
% Healthy vs Parkinsonian — NEURON-BASED CLASSICAL MAPPER
% (UPDATED: COMMON COLOR SCALE + FULL NODE ANALYSIS PIPELINE)
%
% Data: Membrane potential for first 244 neurons
% Feature per neuron: Smoothed power spectrum
% Distance between neurons: area between spectra
% Lens: t-SNE (2D) on spectral features
% Clustering inside bins: DBSCAN on precomputed spectral distance
% Graph edges: overlap of neurons between nodes
%
% ADDED FEATURES:
% 1) Summary table
% 2) Print members of each node
% 3) Compute intra-node spectral distances
% 4) Compare any two nodes
% 5) Print inter-node spectral distances
% 6) Plot spectra for selected nodes
% 7) Dominant-frequency distribution plots
% 8) Node-size distribution plots
% 9) Spectral distance matrix Q plots
% 10) Mean intra-node distance plots
% 11) Node mean dominant-frequency plots
%
% IMPORTANT:
% Common colour scale is preserved for BOTH t-SNE and Mapper graphs
% using clim = [0 40], so the visual scale is not affected.
% ==========================================================

clear; clc; close all;
rng(7);

%% ==========================
% FILES + VARIABLES
%% ==========================
healthyFile    = 'C:\Users\s-dhivlaks\OneDrive\Data Science-2025\Karlstad\Data\Data\gpi2_norm.mat';
pdFile         = 'C:\Users\s-dhivlaks\OneDrive\Data Science-2025\Karlstad\Data\Data\GPI_park.mat';

healthyVar     = 'yyq';     % healthy membrane matrix variable
pdVar          = 'gpi';     % PD membrane matrix variable

T_use_healthy  = 20000;     % number of time points to use
T_use_pd       = 10000;

neurons        = 1:244;     % first 244 neurons

%% ==========================
% SAMPLING INTERVAL
%% ==========================
% IMPORTANT:
% Set the correct sampling interval of your data in milliseconds.
dt_ms = 0.1;

%% ==========================
% MAPPER SETTINGS
%% ==========================
params.numBins           = 6;
params.overlapFrac       = 0.3;

% DBSCAN settings
params.dbMinPts          = 2;
params.dbEps             = [];
params.dbEpsQuantile     = 0.10;

% t-SNE settings
params.lensDims          = 2;
params.tsnePerplexity    = 30;
params.tsneExaggeration  = 4;
params.tsneLearnRate     = 200;

%% ==========================
% LOAD HEALTHY
%% ==========================
S_h = load(healthyFile);
Xh_full = double(S_h.(healthyVar));
if size(Xh_full,1) < size(Xh_full,2); Xh_full = Xh_full'; end
Th = min(T_use_healthy, size(Xh_full,1));
Xh = Xh_full(1:Th, neurons);
th = (0:Th-1)' * dt_ms;

S_p = load(pdFile);
Xp_full = double(S_p.(pdVar));
if size(Xp_full,1) < size(Xp_full,2); Xp_full = Xp_full'; end
Tp = min(T_use_pd, size(Xp_full,1));
Xp = Xp_full(1:Tp, neurons);
tp = (0:Tp-1)' * dt_ms;

%% ==========================
% RUN NEURON-BASED MAPPER
%% ==========================
outH = neuron_mapper_spectral(Xh, th, params, 'HEALTHY');
outP = neuron_mapper_spectral(Xp, tp, params, 'PARKINSONIAN');

%% ==========================
% GLOBAL COLOR SCALE
%% ==========================
globalMin = min([outH.DomFreq; outP.DomFreq]);
globalMax = max([outH.DomFreq; outP.DomFreq]);

clim = [globalMin globalMax];

fprintf('\nGlobal colour scale: %.2f Hz -> %.2f Hz\n', globalMin, globalMax);


%% ==========================
% NODE VALIDATION
%% ==========================
[outH, ValH] = validate_mapper_nodes(outH);
[outP, ValP] = validate_mapper_nodes(outP);

disp(' ');
disp('==============================================');
disp('NODE VALIDATION TABLE: HEALTHY');
disp('==============================================');
disp(ValH);

disp(' ');
disp('==============================================');
disp('NODE VALIDATION TABLE: PARKINSONIAN');
disp('==============================================');
disp(ValP);


%% ==========================
% NODE VALIDATION SUMMARY
%% ==========================

NodeSummary = table;

NodeSummary.Condition = {'Healthy'; 'PD'};

NodeSummary.NumNodes = [outH.NumNodes; outP.NumNodes];

NodeSummary.AvgIntraDist = [mean(outH.NodeIntraDistMean); ...
                            mean(outP.NodeIntraDistMean)];

NodeSummary.AvgNearestInter = [mean(outH.NodeNearestInterDistMean, 'omitnan'); ...
                              mean(outP.NodeNearestInterDistMean, 'omitnan')];

NodeSummary.AvgQualityRatio = [mean(outH.NodeQualityRatio, 'omitnan'); ...
                               mean(outP.NodeQualityRatio, 'omitnan')];

NodeSummary.NumStrong = [sum(strcmp(outH.NodeValidationClass,'Strong')); ...
                         sum(strcmp(outP.NodeValidationClass,'Strong'))];

NodeSummary.NumWeak = [sum(strcmp(outH.NodeValidationClass,'Weak')); ...
                       sum(strcmp(outP.NodeValidationClass,'Weak'))];

disp(' ');
disp('==============================================');
disp('NODE VALIDATION SUMMARY');
disp('==============================================');
disp(NodeSummary);

% ✅ SAVE IT
writetable(NodeSummary, 'node_validation_summary.csv');

%% ==========================
% SUMMARY TABLE
%% ==========================
Summary = table;
Summary.Condition              = {'Healthy'; 'PD'};
Summary.NumNeurons             = [size(Xh,2); size(Xp,2)];
Summary.NumSpectralNodes       = [outH.NumNodes; outP.NumNodes];
Summary.NumEdges               = [outH.NumEdges; outP.NumEdges];
Summary.NumComponents          = [outH.NumComponents; outP.NumComponents];

Summary.AvgNodeSize            = [mean(outH.NodeSizes); mean(outP.NodeSizes)];
Summary.MedianNodeSize         = [median(outH.NodeSizes); median(outP.NodeSizes)];
Summary.MaxNodeSize            = [max(outH.NodeSizes); max(outP.NodeSizes)];

Summary.MeanDominantFreq_Hz    = [mean(outH.DomFreq); mean(outP.DomFreq)];
Summary.StdDominantFreq_Hz     = [std(outH.DomFreq); std(outP.DomFreq)];

% --- validation summary additions ---
Summary.AvgIntraNodeDist       = [mean(outH.NodeIntraDistMean); mean(outP.NodeIntraDistMean)];
Summary.MedianIntraNodeDist    = [median(outH.NodeIntraDistMean); median(outP.NodeIntraDistMean)];

Summary.AvgNearestInterDist    = [mean(outH.NodeNearestInterDistMean, 'omitnan'); ...
                                  mean(outP.NodeNearestInterDistMean, 'omitnan')];

Summary.AvgQualityRatio        = [mean(outH.NodeQualityRatio, 'omitnan'); ...
                                  mean(outP.NodeQualityRatio, 'omitnan')];

Summary.MedianQualityRatio     = [median(outH.NodeQualityRatio, 'omitnan'); ...
                                  median(outP.NodeQualityRatio, 'omitnan')];

Summary.MinQualityRatio        = [min(outH.NodeQualityRatio); min(outP.NodeQualityRatio)];
Summary.MaxQualityRatio        = [max(outH.NodeQualityRatio); max(outP.NodeQualityRatio)];

Summary.NumStrongNodes         = [sum(strcmp(outH.NodeValidationClass,'Strong')); ...
                                  sum(strcmp(outP.NodeValidationClass,'Strong'))];

Summary.NumBorderlineNodes     = [sum(strcmp(outH.NodeValidationClass,'Borderline')); ...
                                  sum(strcmp(outP.NodeValidationClass,'Borderline'))];

Summary.NumWeakNodes           = [sum(strcmp(outH.NodeValidationClass,'Weak')); ...
                                  sum(strcmp(outP.NodeValidationClass,'Weak'))];

disp('=== Neuron-Based Mapper using spectral distance ===');
disp(Summary);
writetable(Summary, 'summary_mapper_results.csv');

%% ==========================
% PRINT NODE DETAILS
%% ==========================
disp(' ');
disp('==============================================');
disp('DETAILED NODE REPORT: HEALTHY');
disp('==============================================');
print_node_details(outH);

disp(' ');
disp('==============================================');
disp('DETAILED NODE REPORT: PARKINSONIAN');
disp('==============================================');
print_node_details(outP);

%% ==========================
% PRINT NODE-TO-NODE DISTANCE MATRICES
%% ==========================
disp(' ');
disp('=== Healthy: mean inter-node spectral distance matrix ===');
disp(array2table(outH.NodeInterDistMean));

disp(' ');
disp('=== PD: mean inter-node spectral distance matrix ===');
disp(array2table(outP.NodeInterDistMean));

%% ==========================
% EXAMPLE: COMPARE TWO NODES
%% ==========================
% Change these node numbers as needed
nodeA = 1;
nodeB = 2;

if outH.NumNodes >= max(nodeA, nodeB)
    compare_nodes(outH, nodeA, nodeB, 'HEALTHY');
    plot_node_spectra(outH, nodeA, nodeB, 'HEALTHY');
end

if outP.NumNodes >= max(nodeA, nodeB)
    compare_nodes(outP, nodeA, nodeB, 'PARKINSONIAN');
    plot_node_spectra(outP, nodeA, nodeB, 'PARKINSONIAN');
end

%% ==========================
% FIGURE 1: t-SNE HEALTHY
%% ==========================
fig1 = figure('Name','t-SNE - Healthy','Color','w');

scatter(outH.Lens(:,1), outH.Lens(:,2), ...
    50, outH.DomFreq, 'filled');

caxis([0 80]);
colormap turbo;
colorbar;
grid on;

title('t-SNE - Healthy');
xlabel('t-SNE 1');
ylabel('t-SNE 2');

% exportgraphics(fig1,'t-SNE_Healthy.png','Resolution',300);

%% ==========================
% FIGURE 2: t-SNE PD
%% ==========================
fig2 = figure('Name','t-SNE - PD','Color','w');

scatter(outP.Lens(:,1), outP.Lens(:,2), ...
    50, outP.DomFreq, 'filled');

caxis([0 80]);
colormap turbo;
colorbar;
grid on;

title('t-SNE - PD');
xlabel('t-SNE 1');
ylabel('t-SNE 2');

% exportgraphics(fig2,'t-SNE_PD.png','Resolution',300);

%% ==========================
% FIGURE 3: MAPPER GRAPH HEALTHY
%% ==========================
fig3 = figure('Name','Mapper Graph Healthy','Color','w');

plot_mapper_graph_neurons(outH,'Mapper Graph - Healthy',clim);

% exportgraphics(fig3,'Mapper_Graph_Healthy.png','Resolution',300);

%% ==========================
% FIGURE 4: MAPPER GRAPH PD
%% ==========================
fig4 = figure('Name','Mapper Graph PD','Color','w');

plot_mapper_graph_neurons(outP,'Mapper Graph - PD',clim);

% exportgraphics(fig4,'Mapper_Graph_PD.png','Resolution',300);

%% ==========================
% PLOT 3: Node-size distributions
%% ==========================
fig5 = figure('Name','Neuron Mapper node-size distribution','Color','w');

subplot(1,2,1);
histogram(outH.NodeSizes);
title('Healthy: node sizes');
xlabel('node size'); ylabel('count'); grid on;

subplot(1,2,2);
histogram(outP.NodeSizes);
title('PD: node sizes');
xlabel('node size'); ylabel('count'); grid on;
exportgraphics(fig5, 'node_size_distribution.png', 'Resolution', 300);

%% ==========================
% PLOT 4: Spectral distance matrices
%% ==========================
fig6 = figure('Name','Spectral distance matrices Q','Color','w');

subplot(1,2,1);
imagesc(outH.Q); axis image; colorbar;
title('Healthy: spectral distance matrix Q');
xlabel('Neuron'); ylabel('Neuron');

subplot(1,2,2);
imagesc(outP.Q); axis image; colorbar;
title('PD: spectral distance matrix Q');
xlabel('Neuron'); ylabel('Neuron');
exportgraphics(fig6, 'spectral_distance_matrix.png', 'Resolution', 300);


%% ==========================
% PLOT 5: Dominant-frequency distributions
%% ==========================
figure('Name','Dominant frequency distributions','Color','w');

subplot(1,2,1);
histogram(outH.DomFreq);
title('Healthy: dominant frequency');
xlabel('Hz'); ylabel('count'); grid on;
xlim(clim);

subplot(1,2,2);
histogram(outP.DomFreq);
title('PD: dominant frequency');
xlabel('Hz'); ylabel('count'); grid on;
xlim(clim);

%% ==========================
% PLOT 6: Node mean intra-distance
%% ==========================
figure('Name','Mean intra-node spectral distance','Color','w');

subplot(1,2,1);
bar(outH.NodeIntraDistMean);
title('Healthy: mean intra-node distance');
xlabel('Node'); ylabel('Mean spectral distance'); grid on;

subplot(1,2,2);
bar(outP.NodeIntraDistMean);
title('PD: mean intra-node distance');
xlabel('Node'); ylabel('Mean spectral distance'); grid on;

%% ==========================
% PLOT 7: Node mean dominant frequency
%% ==========================
figure('Name','Node mean dominant frequency','Color','w');

subplot(1,2,1);
bar(outH.NodeMeanDomFreq);
title('Healthy: node mean dominant frequency');
xlabel('Node'); ylabel('Hz'); grid on;
ylim(clim);

subplot(1,2,2);
bar(outP.NodeMeanDomFreq);
title('PD: node mean dominant frequency');
xlabel('Node'); ylabel('Hz'); grid on;
ylim(clim);

%% ==========================
% PLOT 8: Node validation quality ratio
%% ==========================
fig7 = figure('Name','Node validation quality ratio','Color','w');

subplot(1,2,1);
bar(outH.NodeQualityRatio);
title('Healthy: node quality ratio');
xlabel('Node'); ylabel('Nearest inter / intra'); grid on;
yline(1,'r--','Ratio = 1');

subplot(1,2,2);
bar(outP.NodeQualityRatio);
title('PD: node quality ratio');
xlabel('Node'); ylabel('Nearest inter / intra'); grid on;
yline(1,'r--','Ratio = 1');
exportgraphics(fig7, 'node_quality_ratio.png', 'Resolution', 300);

%% ==========================
% PLOT 9: Intra vs nearest inter distance
%% ==========================
fig8 = figure('Name','Node validation: Intra vs Nearest inter distance','Color','w');

subplot(1,2,1);
scatter(outH.NodeIntraDistMean, outH.NodeNearestInterDistMean, 70, outH.NodeQualityRatio, 'filled');
hold on;
mx = max([outH.NodeIntraDistMean; outH.NodeNearestInterDistMean]);
plot([0 mx],[0 mx],'k--','LineWidth',1.2);
hold off;
xlabel('Mean intra-node distance');
ylabel('Nearest inter-node distance');
title('Healthy');
grid on; colorbar;

subplot(1,2,2);
scatter(outP.NodeIntraDistMean, outP.NodeNearestInterDistMean, 70, outP.NodeQualityRatio, 'filled');
hold on;
mx = max([outP.NodeIntraDistMean; outP.NodeNearestInterDistMean]);
plot([0 mx],[0 mx],'k--','LineWidth',1.2);
hold off;
xlabel('Mean intra-node distance');
ylabel('Nearest inter-node distance');
title('PD');
grid on; colorbar;
exportgraphics(fig8, 'intra_vs_inter distance.png', 'Resolution', 300);


% ==========================
% PLOT: LARGEST NODE SPECTRA 
%% ==========================

% Healthy
[~, largestNodeH] = max(outH.NodeSizes); % Healthy: largest node
figure;
pts = outH.NodeList{largestNodeH};
hold on;
for i = 1:numel(pts)
    plot(outH.faxis, outH.Spec(pts(i),:));
end
hold off;
title(['Healthy - Largest Node (' num2str(largestNodeH) ')']);
xlim([0 100]);
xlabel('Frequency (Hz)');
ylabel('Power');
grid on;
exportgraphics(gcf, 'largest_node_spectra_healthy.png', 'Resolution', 300);

% PD
[~, largestNodeP] = max(outP.NodeSizes); % PD: largest node
figure;
pts = outP.NodeList{largestNodeP};
hold on;
for i = 1:numel(pts)
    plot(outP.faxis, outP.Spec(pts(i),:));
end
hold off;
title(['PD - Largest Node (' num2str(largestNodeP) ')']);
xlim([0 100]);
xlabel('Frequency (Hz)');
ylabel('Power');
grid on;
exportgraphics(gcf, 'largest_node_spectra_pd.png', 'Resolution', 300);

%% ==========================
% OPTIONAL INTERACTIVE NODE INSPECTION
%% ==========================
% Uncomment this block if you want manual node comparison from console
%
% condChoice = input('Choose condition: 1=Healthy, 2=PD : ');
% if condChoice == 1
%     out = outH;
%     label = 'HEALTHY';
% else
%     out = outP;
%     label = 'PARKINSONIAN';
% end
%
% n1 = input(sprintf('Choose first node (1 to %d): ', out.NumNodes));
% n2 = input(sprintf('Choose second node (1 to %d): ', out.NumNodes));
%
% compare_nodes(out, n1, n2, label);
% plot_node_spectra(out, n1, n2, label);

% ==========================================================
% ------------------- LOCAL FUNCTIONS ----------------------
% ==========================================================

function out = neuron_mapper_spectral(Xmem, t, params, label)

% Neuron-based classical Mapper using spectral features
% Xmem: [time x neurons]
% t   : time vector in milliseconds

    fprintf('\n--- Running neuron-based spectral Mapper [%s] ---\n', label);

    n = size(Xmem,2);   % number of neurons

    %% 1) Compute smoothed power spectrum for each neuron
    for i = 1:n
        [Sxx, faxis] = fourierspect2(Xmem(:,i), t);
        if i == 1
            Spec = zeros(n, numel(Sxx));
        end
        Spec(i,:) = Sxx(:)';
    end

    % Standardise spectral features across neurons
    SpecZ = zscore(Spec);

    %% 2) Pairwise spectral distance Q(i,j)
    Q = zeros(n,n);
    dist_all = [];

    for i = 1:n-1
        for j = i+1:n
            Q(i,j) = trapz(faxis, abs(Spec(i,:) - Spec(j,:)));
            dist_all(end+1) = Q(i,j);
        end
    end
    Q = Q + Q';

% ==========================
% Early exit (for temporary run to compute Q only)
% ==========================
%if isempty(globalEps)
 %   out = struct();
  %  out.Q = Q;
   % out.NumNodes = 0;
    %out.NumEdges = 0;
    %out.NumComponents = 0;
    %return;
%end

    %% 3) Dominant frequency per neuron
    [~, peakIdx] = max(Spec(:,2:end), [], 2);
    peakIdx = peakIdx + 1;
    DomFreq = faxis(peakIdx)';

    %% 4) t-SNE lens on spectral features
    Lens = tsne(SpecZ, 'NumDimensions', 2, 'Perplexity', 30);

    %% 5) Cover lens space with overlapping bins
    bins = make_cover_bins(Lens, params.numBins, params.overlapFrac);

    globalEps = quantile(dist_all, params.dbEpsQuantile);

    %% 6) DBSCAN inside each bin using precomputed spectral distance
   
    fprintf('%s: spectral DBSCAN epsilon = %.4f, minPts = %d\n', ...
        label, globalEps, params.dbMinPts);

    node_list = {};
    node_id = 1;

    for b = 1:numel(bins)
        idx_bin = bins{b};

        if numel(idx_bin) < 2
            continue;
        end

        Dbin = Q(idx_bin, idx_bin);

        % DBSCAN on precomputed distance matrix
        cl = dbscan(Dbin, globalEps, params.dbMinPts, 'Distance', 'precomputed');

        % If all points are noise, keep full bin as one node
        if all(cl == -1)
            node_list{node_id} = idx_bin; %#ok<AGROW>
            node_id = node_id + 1;
            continue;
        end

        u = unique(cl);
        u(u == -1) = [];

        for c = u'
            pts = idx_bin(cl == c);
            if numel(pts) >= params.dbMinPts
                node_list{node_id} = pts; %#ok<AGROW>
                node_id = node_id + 1;
            end
        end
    end

    NumNodes = numel(node_list);

    %% 7) Build Mapper graph using overlap between nodes
    edges = [];
    for i = 1:NumNodes
        for j = i+1:NumNodes
            if ~isempty(intersect(node_list{i}, node_list{j}))
                edges(end+1,:) = [i j]; %#ok<AGROW>
            end
        end
    end

    if isempty(edges)
        G = graph;
    else
        G = graph(edges(:,1), edges(:,2));
    end

    %% 8) Node summaries
    NodePos = zeros(NumNodes,2);
    NodeSizes = zeros(NumNodes,1);
    NodeMeanDomFreq = zeros(NumNodes,1);
    NodeMeanSpectralPower = zeros(NumNodes,1);

    for i = 1:NumNodes
        pts = node_list{i};

        NodePos(i,:) = mean(Lens(pts,:), 1);
        NodeSizes(i) = numel(pts);
        NodeMeanDomFreq(i) = mean(DomFreq(pts));
        NodeMeanSpectralPower(i) = mean(mean(Spec(pts,:),2));
    end

    %% 8b) Intra-node spectral distance summaries
    NodeIntraDistMean = zeros(NumNodes,1);
    NodeIntraDistMedian = zeros(NumNodes,1);
    NodeIntraDistMin = zeros(NumNodes,1);
    NodeIntraDistMax = zeros(NumNodes,1);
    NodeIntraDistStd = zeros(NumNodes,1);

    for i = 1:NumNodes
        pts = node_list{i};

        if numel(pts) > 1
            D = Q(pts, pts);
            mask = triu(true(size(D)),1);
            vals = D(mask);

            NodeIntraDistMean(i)   = mean(vals);
            NodeIntraDistMedian(i) = median(vals);
            NodeIntraDistMin(i)    = min(vals);
            NodeIntraDistMax(i)    = max(vals);
            NodeIntraDistStd(i)    = std(vals);
        else
            NodeIntraDistMean(i)   = 0;
            NodeIntraDistMedian(i) = 0;
            NodeIntraDistMin(i)    = 0;
            NodeIntraDistMax(i)    = 0;
            NodeIntraDistStd(i)    = 0;
        end
    end

    %% 8c) Inter-node spectral distance summaries
    NodeInterDistMean   = nan(NumNodes, NumNodes);
    NodeInterDistMedian = nan(NumNodes, NumNodes);
    NodeInterDistMin    = nan(NumNodes, NumNodes);
    NodeInterDistMax    = nan(NumNodes, NumNodes);

    for i = 1:NumNodes
        pts_i = node_list{i};

        for j = i:NumNodes
            pts_j = node_list{j};

            if i == j
                NodeInterDistMean(i,j)   = NodeIntraDistMean(i);
                NodeInterDistMedian(i,j) = NodeIntraDistMedian(i);
                NodeInterDistMin(i,j)    = NodeIntraDistMin(i);
                NodeInterDistMax(i,j)    = NodeIntraDistMax(i);
            else
                D = Q(pts_i, pts_j);
                vals = D(:);

                NodeInterDistMean(i,j)   = mean(vals);
                NodeInterDistMedian(i,j) = median(vals);
                NodeInterDistMin(i,j)    = min(vals);
                NodeInterDistMax(i,j)    = max(vals);

                NodeInterDistMean(j,i)   = NodeInterDistMean(i,j);
                NodeInterDistMedian(j,i) = NodeInterDistMedian(i,j);
                NodeInterDistMin(j,i)    = NodeInterDistMin(i,j);
                NodeInterDistMax(j,i)    = NodeInterDistMax(i,j);
            end
        end
    end

    NumEdges = numedges(G);
    if NumNodes > 0 && NumEdges > 0
        NumComponents = max(conncomp(G));
    elseif NumNodes > 0
        NumComponents = NumNodes;
    else
        NumComponents = 0;
    end

    fprintf('%s: Nodes=%d, Edges=%d, Components=%d\n', ...
        label, NumNodes, NumEdges, NumComponents);

    %% 9) Output
    out.Label                 = label;
    out.Spec                  = Spec;
    out.SpecZ                 = SpecZ;
    out.faxis                 = faxis;
    out.Q                     = Q;
    out.DomFreq               = DomFreq;

    out.Lens                  = Lens;
    out.Bins                  = bins;
    out.NodeList              = node_list;

    out.G                     = G;
    out.NodePos               = NodePos;
    out.NodeSizes             = NodeSizes;
    out.NodeMeanDomFreq       = NodeMeanDomFreq;
    out.NodeMeanSpectralPower = NodeMeanSpectralPower;

    out.NodeIntraDistMean     = NodeIntraDistMean;
    out.NodeIntraDistMedian   = NodeIntraDistMedian;
    out.NodeIntraDistMin      = NodeIntraDistMin;
    out.NodeIntraDistMax      = NodeIntraDistMax;
    out.NodeIntraDistStd      = NodeIntraDistStd;

    out.NodeInterDistMean     = NodeInterDistMean;
    out.NodeInterDistMedian   = NodeInterDistMedian;
    out.NodeInterDistMin      = NodeInterDistMin;
    out.NodeInterDistMax      = NodeInterDistMax;

    out.NumNodes              = NumNodes;
    out.NumEdges              = NumEdges;
    out.NumComponents         = NumComponents;
    out.dbEpsUsed             = globalEps;
end

%function Y = tsne_embed_safe_features(X, params, label)
% Safe t-SNE wrapper for feature matrix X = [neurons x features]

    %n = size(X,1);

    % Perplexity must be less than (n-1)/3
    %maxP = floor((n-1)/3);
    %P = min(params.tsnePerplexity, maxP);
    %P = max(P, 5);

    % Learn-rate heuristic
    %LR = max(params.tsneLearnRate, round(n/12));

    %fprintf('%s: t-SNE lens with N=%d neurons, perplexity=%d, learnRate=%d\n', ...
        %label, n, P, LR);

    %Y = tsne(X, ...
       % 'NumDimensions', params.lensDims, ...
        %'Perplexity', P, ...
        %'Exaggeration', params.tsneExaggeration, ...
        %'LearnRate', LR, ...
        %'Standardize', true, ...
        %'Algorithm', 'barneshut', ...
        %'Verbose', 0);
%end

function bins = make_cover_bins(L, numBins, overlapFrac)
% Build overlapping 2D grid cover on lens space

    %if overlapFrac < 0 || overlapFrac >= 1
        %error('overlapFrac must be in [0,1).');
    %end
    %if size(L,2) ~= 2
        %error('Lens must be 2D.');
    %end

    %mn = min(L, [], 1);
    %mx = max(L, [], 1);
    mn = min(L);
    mx = max(L);
    span = mx - mn;

    binSize = span / numBins;
    step = (1 - overlapFrac) * binSize;

    bins = {};
    for i = 1:numBins
        for j = 1:numBins
            x0 = mn(1) + (i-1)*step(1);
            x1 = x0 + binSize(1);

            y0 = mn(2) + (j-1)*step(2);
            y1 = y0 + binSize(2);

            idx = find(L(:,1) >= x0 & L(:,1) <= x1 & ...
                       L(:,2) >= y0 & L(:,2) <= y1);

            if ~isempty(idx)
                bins{end+1} = idx; %#ok<AGROW>
            end
        end
    end
end

function plot_mapper_graph_neurons(out, titlePrefix, clim)
% Plot Mapper graph for neuron-based spectral analysis
% Common colour scale is preserved with caxis(clim)

    if out.NumNodes == 0
        title([titlePrefix ': No nodes']);
        return;
    end

    if out.NumEdges > 0
        p = plot(out.G, 'XData', out.NodePos(:,1), 'YData', out.NodePos(:,2));
        ms = 5 + 20 * (out.NodeSizes / max(out.NodeSizes));
        p.MarkerSize = ms;
        p.NodeLabel = {};
        p.NodeCData = out.NodeMeanDomFreq;
        p.EdgeAlpha = 0.2;
        p.LineWidth = 0.5;
        colormap turbo; colorbar;
        caxis([0 80]);
    else
        scatter(out.NodePos(:,1), out.NodePos(:,2), ...
            30 + 100*(out.NodeSizes / max(out.NodeSizes)), ...
            out.NodeMeanDomFreq, 'filled');
        colormap turbo; colorbar;
        caxis([0 80]);
    end

    title(sprintf('%s: nodes=%d, comps=%d', ...
        titlePrefix, out.NumNodes, out.NumComponents));
    xlabel('Lens 1'); ylabel('Lens 2');
    axis tight; grid on;
end

function [C,faxis] = fourierspect2(x,t)
% Compute one-sided smoothed power spectrum
% x = signal
% t = time vector in milliseconds

    dt = (t(2)-t(1)) / 1000;   % convert ms to seconds
    N  = length(x);            % number of samples
    T  = N * dt;               % total duration

    xf = fft(x - mean(x));     % remove mean, then FFT
    Sxx = 2 * dt^2 / T * (xf .* conj(xf));   % power spectrum
    %Sxx = Sxx(1:floor(length(x)/2) + 1);     % keep positive frequencies
    Sxx = Sxx(1:floor(N/2) + 1); 
    df = 1 / T;
    fNQ = 1 / (2 * dt);
    faxis = (0:df:fNQ);

    % Match lengths in case of odd/even numerical mismatch
    minLen = min(length(Sxx), length(faxis));
    Sxx = Sxx(1:minLen);
    faxis = faxis(1:minLen);

    % Smooth spectrum
    C = smoothdata(real(Sxx), 'gaussian', 15);
end

function print_node_details(out)
% Print full node details

    if out.NumNodes == 0
        fprintf('No nodes found.\n');
        return;
    end

    for i = 1:out.NumNodes
        fprintf('\n--------------------------------------\n');
        fprintf('Node %d\n', i);
        fprintf('--------------------------------------\n');

        members = out.NodeList{i};
        fprintf('Members (neuron indices): ');
        fprintf('%d ', members);
        fprintf('\n');

        fprintf('Node size: %d\n', out.NodeSizes(i));
        fprintf('Mean dominant frequency: %.4f Hz\n', out.NodeMeanDomFreq(i));
        fprintf('Mean spectral power: %.4f\n', out.NodeMeanSpectralPower(i));

        fprintf('Mean intra-node spectral distance: %.4f\n', out.NodeIntraDistMean(i));
        fprintf('Median intra-node spectral distance: %.4f\n', out.NodeIntraDistMedian(i));
        fprintf('Min intra-node spectral distance: %.4f\n', out.NodeIntraDistMin(i));
        fprintf('Max intra-node spectral distance: %.4f\n', out.NodeIntraDistMax(i));
        fprintf('Std intra-node spectral distance: %.4f\n', out.NodeIntraDistStd(i));
    end
end

function compare_nodes(out, nodeA, nodeB, label)
% Compare two selected nodes

    if nodeA < 1 || nodeA > out.NumNodes || nodeB < 1 || nodeB > out.NumNodes
        error('Node indices must be between 1 and %d.', out.NumNodes);
    end

    ptsA = out.NodeList{nodeA};
    ptsB = out.NodeList{nodeB};

    D = out.Q(ptsA, ptsB);

    fprintf('\n=================================================\n');
    fprintf('Comparing nodes %d and %d [%s]\n', nodeA, nodeB, label);
    fprintf('=================================================\n');

    fprintf('Node %d members: ', nodeA);
    fprintf('%d ', ptsA);
    fprintf('\n');

    fprintf('Node %d members: ', nodeB);
    fprintf('%d ', ptsB);
    fprintf('\n');

    fprintf('\nNode %d size: %d\n', nodeA, numel(ptsA));
    fprintf('Node %d size: %d\n', nodeB, numel(ptsB));

    fprintf('\nNode %d mean dominant frequency: %.4f Hz\n', nodeA, out.NodeMeanDomFreq(nodeA));
    fprintf('Node %d mean dominant frequency: %.4f Hz\n', nodeB, out.NodeMeanDomFreq(nodeB));

    fprintf('\nNode %d mean intra-distance: %.4f\n', nodeA, out.NodeIntraDistMean(nodeA));
    fprintf('Node %d mean intra-distance: %.4f\n', nodeB, out.NodeIntraDistMean(nodeB));

    fprintf('\nInter-node spectral distance statistics:\n');
    fprintf('Mean   = %.4f\n', mean(D(:)));
    fprintf('Median = %.4f\n', median(D(:)));
    fprintf('Min    = %.4f\n', min(D(:)));
    fprintf('Max    = %.4f\n', max(D(:)));
    fprintf('Std    = %.4f\n', std(D(:)));
end

function plot_node_spectra(out, nodeA, nodeB, label)
% Plot all spectra in two nodes plus their means

    ptsA = out.NodeList{nodeA};
    ptsB = out.NodeList{nodeB};

    figure('Name', sprintf('%s: Node %d vs Node %d spectra', label, nodeA, nodeB), 'Color', 'w');
    hold on;
    
    % Individual spectra, node A
    for i = 1:numel(ptsA)
        plot(out.faxis, out.Spec(ptsA(i),:), '-', 'LineWidth', 0.5, 'Color', [0.2 0.4 1 0.25]);
    end

    % Individual spectra, node B
    for i = 1:numel(ptsB)
        plot(out.faxis, out.Spec(ptsB(i),:), '-', 'LineWidth', 0.5, 'Color', [1 0.3 0.3 0.25]);
    end

    % Mean spectra
    meanA = mean(out.Spec(ptsA,:),1);
    meanB = mean(out.Spec(ptsB,:),1);

    plot(out.faxis, meanA, 'b-', 'LineWidth', 1.8);
    plot(out.faxis, meanB, 'r-', 'LineWidth', 1.8);

    title(sprintf('%s: spectra of node %d vs node %d', label, nodeA, nodeB));
    xlim([0 150]);
    xlabel('Frequency (Hz)');
    ylabel('Power');
    legend({'Node A members','Node B members','Node A mean','Node B mean'}, 'Location', 'best');
    grid on;
    hold off;
end



function [out, ValidationTable] = validate_mapper_nodes(out)
% Validate Mapper nodes using spectral-distance-based compactness and separation

    NumNodes = out.NumNodes;

    NodeNearestInterDistMean = nan(NumNodes,1);
    NodeSeparationMargin     = nan(NumNodes,1);
    NodeQualityRatio         = nan(NumNodes,1);
    NodeCompactnessCV        = nan(NumNodes,1);
    NodeDomFreqStd           = nan(NumNodes,1);
    NodeOutlierNeuron        = nan(NumNodes,1);
    NodeOutlierAvgDist       = nan(NumNodes,1);
    NodeMeanMemberAvgDist    = nan(NumNodes,1);
    NodeValidationClass      = strings(NumNodes,1);

    for k = 1:NumNodes
        pts = out.NodeList{k};

        % --- nearest inter-node distance ---
        inter_k = out.NodeInterDistMean(k,:);
        inter_k(k) = NaN;
        NodeNearestInterDistMean(k) = min(inter_k, [], 'omitnan');

        % --- separation margin ---
        NodeSeparationMargin(k) = NodeNearestInterDistMean(k) - out.NodeIntraDistMean(k);

        % --- quality ratio (higher is better) ---
        NodeQualityRatio(k) = NodeNearestInterDistMean(k) / max(out.NodeIntraDistMean(k), eps);

        % --- compactness coefficient of variation ---
        NodeCompactnessCV(k) = out.NodeIntraDistStd(k) / max(out.NodeIntraDistMean(k), eps);

        % --- dominant frequency spread inside node ---
        NodeDomFreqStd(k) = std(out.DomFreq(pts));

        % --- per-neuron average distance to other neurons in same node ---
        if numel(pts) > 1
            D = out.Q(pts, pts);
            avgDistPerNeuron = zeros(numel(pts),1);

            for i = 1:numel(pts)
                others = setdiff(1:numel(pts), i);
                avgDistPerNeuron(i) = mean(D(i,others));
            end

            [NodeOutlierAvgDist(k), idxMax] = max(avgDistPerNeuron);
            NodeOutlierNeuron(k) = pts(idxMax);
            NodeMeanMemberAvgDist(k) = mean(avgDistPerNeuron);
        else
            NodeOutlierNeuron(k)     = pts(1);
            NodeOutlierAvgDist(k)    = 0;
            NodeMeanMemberAvgDist(k) = 0;
        end

        % --- soft heuristic label (optional, interpretive only) ---
        if NodeQualityRatio(k) >= 1.5
            NodeValidationClass(k) = "Strong";
        elseif NodeQualityRatio(k) >= 1.0
            NodeValidationClass(k) = "Borderline";
        else
            NodeValidationClass(k) = "Weak";
        end
    end

    % --- save back into out struct ---
    out.NodeNearestInterDistMean = NodeNearestInterDistMean;
    out.NodeSeparationMargin     = NodeSeparationMargin;
    out.NodeQualityRatio         = NodeQualityRatio;
    out.NodeCompactnessCV        = NodeCompactnessCV;
    out.NodeDomFreqStd           = NodeDomFreqStd;
    out.NodeOutlierNeuron        = NodeOutlierNeuron;
    out.NodeOutlierAvgDist       = NodeOutlierAvgDist;
    out.NodeMeanMemberAvgDist    = NodeMeanMemberAvgDist;
    out.NodeValidationClass      = cellstr(NodeValidationClass);

    % --- validation table ---
    ValidationTable = table( ...
        (1:NumNodes)', ...
        out.NodeSizes, ...
        out.NodeMeanDomFreq, ...
        out.NodeDomFreqStd, ...
        out.NodeIntraDistMean, ...
        out.NodeIntraDistStd, ...
        out.NodeNearestInterDistMean, ...
        out.NodeSeparationMargin, ...
        out.NodeQualityRatio, ...
        out.NodeCompactnessCV, ...
        out.NodeMeanMemberAvgDist, ...
        out.NodeOutlierNeuron, ...
        out.NodeOutlierAvgDist, ...
        out.NodeValidationClass, ...
        'VariableNames', { ...
        'Node', ...
        'Size', ...
        'MeanDomFreq_Hz', ...
        'DomFreqStd_Hz', ...
        'IntraMean', ...
        'IntraStd', ...
        'NearestInterMean', ...
        'SeparationMargin', ...
        'QualityRatio', ...
        'CompactnessCV', ...
        'MeanMemberAvgDist', ...
        'OutlierNeuron', ...
        'OutlierAvgDist', ...
        'ValidationClass'});
end