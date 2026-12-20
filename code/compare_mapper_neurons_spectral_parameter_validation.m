% ==========================================================
% HEALTHY vs PARKINSONIAN — SPECTRAL MAPPER PARAMETER VALIDATION
%
% Purpose:
%   Validate Mapper parameters for neuron-based spectral-distance Mapper
%
% Output:
%   1) Parameter validation table for Healthy
%   2) Parameter validation table for Parkinsonian
%   3) Optimal Mapper parameter row for Healthy
%   4) Optimal Mapper parameter row for Parkinsonian
%   5) Combined summary table
%
% Parameter grid:
%   - numBins
%   - overlapFrac
%   - dbMinPts
%   - dbEpsQuantile
%
% Notes:
%   - Spectral distance = area between smoothed spectra
%   - Lens = t-SNE on z-scored spectra
%   - Clustering = DBSCAN on precomputed spectral distance
%   - Graph edges = overlap between Mapper nodes
%
% ==========================================================
clear; clc; close all;
rng(7);

%% ==========================
% FILES + VARIABLES
%% ==========================
healthyFile    = 'C:\Users\s-dhivlaks\OneDrive\Data Science-2025\Karlstad\Data\Data\gpi2_norm.mat';
pdFile         = 'C:\Users\s-dhivlaks\OneDrive\Data Science-2025\Karlstad\Data\Data\GPI_park.mat';

healthyVar     = 'yyq';
pdVar          = 'gpi';

T_use_healthy  = 20000;
T_use_pd       = 10000;

neurons        = 1:244;
dt_ms          = 0.1;

%% ==========================
% BASE SETTINGS
%% ==========================
baseParams.lensDims          = 2;
baseParams.tsnePerplexity    = 30;
baseParams.tsneExaggeration  = 4;
baseParams.tsneLearnRate     = 200;

% Default / initial values
baseParams.numBins           = 8;
baseParams.overlapFrac       = 0.5;
baseParams.dbMinPts          = 3;
baseParams.dbEpsQuantile     = 0.15;

%% ==========================
% PARAMETER GRID TO VALIDATE
%% ==========================
grid.numBins         = [6 8 10 12];
grid.overlapFrac     = [0.3 0.4 0.5 0.6 0.7];
grid.dbMinPts        = [2 3 4 5];
grid.dbEpsQuantile   = [0.05 0.10 0.15 0.20 0.25];

%% ==========================
% LOAD HEALTHY
%% ==========================
S_h = load(healthyFile);
Xh_full = double(S_h.(healthyVar));
if size(Xh_full,1) < size(Xh_full,2)
    Xh_full = Xh_full';
end
Th = min(T_use_healthy, size(Xh_full,1));
Xh = Xh_full(1:Th, neurons);
th = (0:Th-1)' * dt_ms;

%% ==========================
% LOAD PD
%% ==========================
S_p = load(pdFile);
Xp_full = double(S_p.(pdVar));
if size(Xp_full,1) < size(Xp_full,2)
    Xp_full = Xp_full';
end
Tp = min(T_use_pd, size(Xp_full,1));
Xp = Xp_full(1:Tp, neurons);
tp = (0:Tp-1)' * dt_ms;

%% ==========================
% PRECOMPUTE SPECTRAL FEATURES + DISTANCES + t-SNE LENS
%% ==========================
fprintf('\n=====================================================\n');
fprintf('PRECOMPUTING HEALTHY SPECTRAL FEATURES AND LENS\n');
fprintf('=====================================================\n');
preH = prepare_spectral_mapper_data(Xh, th, baseParams, 'HEALTHY');

fprintf('\n=====================================================\n');
fprintf('PRECOMPUTING PD SPECTRAL FEATURES AND LENS\n');
fprintf('=====================================================\n');
preP = prepare_spectral_mapper_data(Xp, tp, baseParams, 'PARKINSONIAN');

%% ==========================
% PARAMETER VALIDATION: HEALTHY
%% ==========================
fprintf('\n=====================================================\n');
fprintf('RUNNING PARAMETER VALIDATION: HEALTHY\n');
fprintf('=====================================================\n');
[ParamTableH, BestH] = parameter_validation_spectral(preH, baseParams, grid, 'HEALTHY');

%% ==========================
% PARAMETER VALIDATION: PD
%% ==========================
fprintf('\n=====================================================\n');
fprintf('RUNNING PARAMETER VALIDATION: PARKINSONIAN\n');
fprintf('=====================================================\n');
[ParamTableP, BestP] = parameter_validation_spectral(preP, baseParams, grid, 'PARKINSONIAN');

%% ==========================
% DISPLAY TABLES
%% ==========================
disp(' ');
disp('=====================================================');
disp('PARAMETER VALIDATION TABLE — HEALTHY');
disp('=====================================================');
disp(ParamTableH);

disp(' ');
disp('=====================================================');
disp('PARAMETER VALIDATION TABLE — PARKINSONIAN');
disp('=====================================================');
disp(ParamTableP);

disp(' ');
disp('=====================================================');
disp('OPTIMAL PARAMETERS — HEALTHY');
disp('=====================================================');
disp(BestH);

disp(' ');
disp('=====================================================');
disp('OPTIMAL PARAMETERS — PARKINSONIAN');
disp('=====================================================');
disp(BestP);

%% ==========================
% COMBINED OPTIMAL SUMMARY
%% ==========================
OptimalSummary = table;
OptimalSummary.Condition             = {'Healthy'; 'Parkinsonian'};
OptimalSummary.numBins               = [BestH.numBins; BestP.numBins];
OptimalSummary.overlapFrac           = [BestH.overlapFrac; BestP.overlapFrac];
OptimalSummary.dbMinPts              = [BestH.dbMinPts; BestP.dbMinPts];
OptimalSummary.dbEpsQuantile         = [BestH.dbEpsQuantile; BestP.dbEpsQuantile];
OptimalSummary.dbEpsValue            = [BestH.dbEpsValue; BestP.dbEpsValue];
OptimalSummary.NumNodes              = [BestH.NumNodes; BestP.NumNodes];
OptimalSummary.NumEdges              = [BestH.NumEdges; BestP.NumEdges];
OptimalSummary.NumComponents         = [BestH.NumComponents; BestP.NumComponents];
OptimalSummary.AvgNodeSize           = [BestH.AvgNodeSize; BestP.AvgNodeSize];
OptimalSummary.AvgIntraNodeDist      = [BestH.AvgIntraNodeDist; BestP.AvgIntraNodeDist];
OptimalSummary.AvgNearestInterDist   = [BestH.AvgNearestInterDist; BestP.AvgNearestInterDist];
OptimalSummary.AvgQualityRatio       = [BestH.AvgQualityRatio; BestP.AvgQualityRatio];
OptimalSummary.NumStrongNodes        = [BestH.NumStrongNodes; BestP.NumStrongNodes];
OptimalSummary.NumBorderlineNodes    = [BestH.NumBorderlineNodes; BestP.NumBorderlineNodes];
OptimalSummary.NumWeakNodes          = [BestH.NumWeakNodes; BestP.NumWeakNodes];
OptimalSummary.DB_Index              = [BestH.DB_Index; BestP.DB_Index];
OptimalSummary.FinalScore            = [BestH.FinalScore; BestP.FinalScore];

disp(' ');
disp('=====================================================');
disp('COMBINED OPTIMAL PARAMETER SUMMARY');
disp('=====================================================');
disp(OptimalSummary);

%% ==========================
% OPTIONAL: SAVE RESULTS
%% ==========================
writetable(ParamTableH, 'Healthy_Spectral_Mapper_ParameterValidation.csv');
writetable(ParamTableP, 'PD_Spectral_Mapper_ParameterValidation.csv');
writetable(OptimalSummary, 'Optimal_Spectral_Mapper_Parameters.csv');

%% =========================================================
% LOCAL FUNCTIONS
%% =========================================================

function pre = prepare_spectral_mapper_data(Xmem, t, params, label)
% Precompute spectral features, spectral distance matrix, dominant frequency,
% and t-SNE lens. This is done once per condition.

    fprintf('\n--- Preparing spectral Mapper data [%s] ---\n', label);

    n = size(Xmem,2);

    for i = 1:n
        [Sxx, faxis] = fourierspect2(Xmem(:,i), t);
        if i == 1
            Spec = zeros(n, numel(Sxx));
        end
        Spec(i,:) = Sxx(:)';
    end

    SpecZ = zscore(Spec);

    Q = zeros(n,n);
    dist_all = [];
    for i = 1:n-1
        for j = i+1:n
            Q(i,j) = trapz(faxis, abs(Spec(i,:) - Spec(j,:)));
            dist_all(end+1) = Q(i,j); %#ok<AGROW>
        end
    end
    Q = Q + Q';

    [~, peakIdx] = max(Spec(:,2:end), [], 2);
    peakIdx = peakIdx + 1;
    DomFreq = faxis(peakIdx)';

    Lens = tsne(SpecZ, 'NumDimensions', params.lensDims, ...
                       'Perplexity', params.tsnePerplexity);

    pre.Label     = label;
    pre.Spec      = Spec;
    pre.SpecZ     = SpecZ;
    pre.faxis     = faxis;
    pre.Q         = Q;
    pre.DomFreq   = DomFreq;
    pre.Lens      = Lens;
    pre.dist_all  = dist_all(:);
end

function [ResultTable, BestRow] = parameter_validation_spectral(pre, baseParams, grid, label)
% Sweep parameter combinations and build a summary table

    rows = [];
    rid = 1;

    totalComb = numel(grid.numBins) * numel(grid.overlapFrac) * ...
                numel(grid.dbMinPts) * numel(grid.dbEpsQuantile);
    ccount = 0;

    for nb = 1:numel(grid.numBins)
        for ov = 1:numel(grid.overlapFrac)
            for mp = 1:numel(grid.dbMinPts)
                for eq = 1:numel(grid.dbEpsQuantile)

                    ccount = ccount + 1;

                    params = baseParams;
                    params.numBins         = grid.numBins(nb);
                    params.overlapFrac     = grid.overlapFrac(ov);
                    params.dbMinPts        = grid.dbMinPts(mp);
                    params.dbEpsQuantile   = grid.dbEpsQuantile(eq);

                    fprintf('\n[%s] Combination %d / %d\n', label, ccount, totalComb);
                    fprintf('numBins=%d | overlap=%.2f | dbMinPts=%d | dbEpsQuantile=%.2f\n', ...
                        params.numBins, params.overlapFrac, params.dbMinPts, params.dbEpsQuantile);

                    out = build_mapper_from_precomputed(pre, params, label);
                    [out, ~] = validate_mapper_nodes(out);

                    % --- summary metrics for parameter validation ---
                    AvgNodeSize = mean_safe(out.NodeSizes);
                    AvgIntra    = mean_safe(out.NodeIntraDistMean);
                    AvgNearest  = mean_safe(out.NodeNearestInterDistMean);
                    AvgQR       = mean_safe(out.NodeQualityRatio);

                    NumStrong      = sum(strcmp(out.NodeValidationClass, 'Strong'));
                    NumBorderline  = sum(strcmp(out.NodeValidationClass, 'Borderline'));
                    NumWeak        = sum(strcmp(out.NodeValidationClass, 'Weak'));

                    DBidx = spectral_db_index(out.Q, out.NodeList);

                    rows(rid).Condition            = string(label);
                    rows(rid).numBins              = params.numBins;
                    rows(rid).overlapFrac          = params.overlapFrac;
                    rows(rid).dbMinPts             = params.dbMinPts;
                    rows(rid).dbEpsQuantile        = params.dbEpsQuantile;
                    rows(rid).dbEpsValue           = out.dbEpsUsed;
                    rows(rid).NumNodes             = out.NumNodes;
                    rows(rid).NumEdges             = out.NumEdges;
                    rows(rid).NumComponents        = out.NumComponents;
                    rows(rid).AvgNodeSize          = AvgNodeSize;
                    rows(rid).AvgIntraNodeDist     = AvgIntra;
                    rows(rid).AvgNearestInterDist  = AvgNearest;
                    rows(rid).AvgQualityRatio      = AvgQR;
                    rows(rid).NumStrongNodes       = NumStrong;
                    rows(rid).NumBorderlineNodes   = NumBorderline;
                    rows(rid).NumWeakNodes         = NumWeak;
                    rows(rid).DB_Index             = DBidx;

                    rid = rid + 1;
                end
            end
        end
    end

    ResultTable = struct2table(rows);

    % --- choose best parameter set ---
    valid_rows = ResultTable.NumNodes >= 2 & ~isnan(ResultTable.DB_Index);

    if ~any(valid_rows)
        warning('%s: No valid parameter rows found.', label);
        BestRow = ResultTable(1,:);
        BestRow.FinalScore = NaN;
        return;
    end

    T = ResultTable(valid_rows,:);

    % Higher is better
    qual_n   = normalize01(T.AvgQualityRatio);
    strong_n = normalize01(T.NumStrongNodes);
    edge_n   = normalize01(T.NumEdges);

    % Lower is better
    intra_n  = normalize01(T.AvgIntraNodeDist);
    db_n     = normalize01(T.DB_Index);
    weak_n   = normalize01(T.NumWeakNodes);
    comp_n   = normalize01(T.NumComponents);

    % Final heuristic score
    % You can adjust weights if needed
    FinalScore = ...
          0.30 * qual_n ...
        + 0.20 * strong_n ...
        + 0.10 * edge_n ...
        - 0.20 * intra_n ...
        - 0.10 * db_n ...
        - 0.05 * weak_n ...
        - 0.05 * comp_n;

    T.FinalScore = FinalScore;

    [~, idxBest] = max(T.FinalScore);
    BestRow = T(idxBest,:);

    % Put score back into full output table
    ResultTable.FinalScore = nan(height(ResultTable),1);
    ResultTable.FinalScore(valid_rows) = T.FinalScore;

    % Sort by score descending
    ResultTable = sortrows(ResultTable, 'FinalScore', 'descend');
end

function out = build_mapper_from_precomputed(pre, params, label)
% Build Mapper graph from precomputed spectral distance and lens

    Q       = pre.Q;
    Spec    = pre.Spec;
    faxis   = pre.faxis;
    DomFreq = pre.DomFreq;
    Lens    = pre.Lens;

    bins = make_cover_bins(Lens, params.numBins, params.overlapFrac);

    globalEps = quantile(pre.dist_all, params.dbEpsQuantile);

    fprintf('%s: epsilon = %.4f, minPts = %d\n', label, globalEps, params.dbMinPts);

    node_list = {};
    node_id = 1;

    for b = 1:numel(bins)
        idx_bin = bins{b};

        if numel(idx_bin) < 2
            continue;
        end

        Dbin = Q(idx_bin, idx_bin);

        cl = dbscan(Dbin, globalEps, params.dbMinPts, 'Distance', 'precomputed');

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

    % --- Build graph using overlap between nodes ---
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

    NumEdges = numedges(G);

    if NumNodes > 0 && NumEdges > 0
        NumComponents = max(conncomp(G));
    elseif NumNodes > 0
        NumComponents = NumNodes;
    else
        NumComponents = 0;
    end

    % --- Node summaries ---
    NodePos               = zeros(NumNodes,2);
    NodeSizes             = zeros(NumNodes,1);
    NodeMeanDomFreq       = zeros(NumNodes,1);
    NodeMeanSpectralPower = zeros(NumNodes,1);

    for i = 1:NumNodes
        pts = node_list{i};
        NodePos(i,:)               = mean(Lens(pts,:), 1);
        NodeSizes(i)               = numel(pts);
        NodeMeanDomFreq(i)         = mean(DomFreq(pts));
        NodeMeanSpectralPower(i)   = mean(mean(Spec(pts,:),2));
    end

    % --- Intra-node spectral distances ---
    NodeIntraDistMean   = zeros(NumNodes,1);
    NodeIntraDistMedian = zeros(NumNodes,1);
    NodeIntraDistMin    = zeros(NumNodes,1);
    NodeIntraDistMax    = zeros(NumNodes,1);
    NodeIntraDistStd    = zeros(NumNodes,1);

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

    % --- Inter-node spectral distances ---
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

    out.Label                 = label;
    out.Spec                  = Spec;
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

        inter_k = out.NodeInterDistMean(k,:);
        inter_k(k) = NaN;
        NodeNearestInterDistMean(k) = min(inter_k, [], 'omitnan');

        NodeSeparationMargin(k) = NodeNearestInterDistMean(k) - out.NodeIntraDistMean(k);
        NodeQualityRatio(k)     = NodeNearestInterDistMean(k) / max(out.NodeIntraDistMean(k), eps);
        NodeCompactnessCV(k)    = out.NodeIntraDistStd(k) / max(out.NodeIntraDistMean(k), eps);
        NodeDomFreqStd(k)       = std(out.DomFreq(pts));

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

        if NodeQualityRatio(k) >= 1.5
            NodeValidationClass(k) = "Strong";
        elseif NodeQualityRatio(k) >= 1.0
            NodeValidationClass(k) = "Borderline";
        else
            NodeValidationClass(k) = "Weak";
        end
    end

    out.NodeNearestInterDistMean = NodeNearestInterDistMean;
    out.NodeSeparationMargin     = NodeSeparationMargin;
    out.NodeQualityRatio         = NodeQualityRatio;
    out.NodeCompactnessCV        = NodeCompactnessCV;
    out.NodeDomFreqStd           = NodeDomFreqStd;
    out.NodeOutlierNeuron        = NodeOutlierNeuron;
    out.NodeOutlierAvgDist       = NodeOutlierAvgDist;
    out.NodeMeanMemberAvgDist    = NodeMeanMemberAvgDist;
    out.NodeValidationClass      = cellstr(NodeValidationClass);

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

function bins = make_cover_bins(L, numBins, overlapFrac)
% Build overlapping 2D grid cover on lens space

    mn = min(L, [], 1);
    mx = max(L, [], 1);

    span    = mx - mn;
    binSize = span / numBins;
    step    = (1 - overlapFrac) * binSize;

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

function [C,faxis] = fourierspect2(x,t)
% Compute one-sided smoothed power spectrum

    dt = (t(2)-t(1)) / 1000;
    N  = length(x);
    T  = N * dt;

    xf = fft(x - mean(x));
    Sxx = 2 * dt^2 / T * (xf .* conj(xf));

    Sxx = Sxx(1:floor(N/2) + 1);

    df   = 1 / T;
    fNQ  = 1 / (2 * dt);
    faxis = (0:df:fNQ);

    minLen = min(length(Sxx), length(faxis));
    Sxx    = Sxx(1:minLen);
    faxis  = faxis(1:minLen);

    C = smoothdata(real(Sxx), 'gaussian', 15);
end

function db_idx = spectral_db_index(Q, nodes)
% Davies-Bouldin-like index for spectral-distance Mapper
% Uses medoids because we work from pairwise distances

    K = numel(nodes);

    if K < 2
        db_idx = NaN;
        return;
    end

    medoids  = zeros(K,1);
    scatterS = zeros(K,1);

    for i = 1:K
        pts = nodes{i};

        if numel(pts) == 1
            medoids(i) = pts(1);
            scatterS(i) = 0;
            continue;
        end

        D = Q(pts, pts);
        meanDist = mean(D, 2);
        [scatterS(i), idxMin] = min(meanDist);
        medoids(i) = pts(idxMin);
    end

    M = zeros(K,K);
    for i = 1:K
        for j = 1:K
            if i == j
                M(i,j) = Inf;
            else
                M(i,j) = Q(medoids(i), medoids(j));
                if M(i,j) == 0
                    M(i,j) = eps;
                end
            end
        end
    end

    R = zeros(K,K);
    for i = 1:K
        for j = 1:K
            if i ~= j
                R(i,j) = (scatterS(i) + scatterS(j)) / M(i,j);
            end
        end
    end

    Dmax = max(R, [], 2);
    db_idx = mean(Dmax);
end

function y = normalize01(x)
% Safe min-max normalisation
    x = x(:);
    mn = min(x);
    mx = max(x);
    y = (x - mn) ./ (mx - mn + eps);
end

function m = mean_safe(x)
% Mean with NaN safety
    if isempty(x)
        m = NaN;
    else
        m = mean(x, 'omitnan');
    end
end