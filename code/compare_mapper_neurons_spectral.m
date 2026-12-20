% ==========================================================
% Healthy vs Parkinsonian — NEURON-BASED CLASSICAL MAPPER
% (UPDATED: COMMON COLOR SCALE FOR BOTH CONDITIONS)
% ==========================================================

clear; clc; close all;
rng(7);

%% ==========================
% FILES + VARIABLES
% Replace input data path in below parameters
%% ==========================
healthyFile    = 'C:\Users\s-dhivlaks\OneDrive\Data Science-2025\Karlstad\Data\Data\gpi2_norm.mat';
pdFile         = 'C:\Users\s-dhivlaks\OneDrive\Data Science-2025\Karlstad\Data\Data\GPI_park.mat';

healthyVar     = 'yyq';
pdVar          = 'gpi';

T_use_healthy  = 20000;
T_use_pd       = 10000;

neurons        = 1:244;

%% ==========================
% SAMPLING
%% ==========================
dt_ms = 0.1;

%% ==========================
% MAPPER SETTINGS
%% ==========================
params.numBins           = 6;
params.overlapFrac       = 0.3;

params.dbMinPts          = 2;
params.dbEps             = [];
params.dbEpsQuantile     = 0.10;

params.lensDims          = 2;
params.tsnePerplexity    = 30;
params.tsneExaggeration  = 4;
params.tsneLearnRate     = 200;

%% ==========================
% LOAD DATA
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
% RUN MAPPER
%% ==========================
outH = neuron_mapper_spectral(Xh, th, params, 'HEALTHY');
outP = neuron_mapper_spectral(Xp, tp, params, 'PD');

%% ==========================
% GLOBAL COLOR SCALE
%% ==========================
globalMin = min([outH.DomFreq; outP.DomFreq]);
globalMax = max([outH.DomFreq; outP.DomFreq]);

clim = [globalMin globalMax];

fprintf('\nGlobal colour scale: %.2f Hz -> %.2f Hz\n', globalMin, globalMax);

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

exportgraphics(fig1,'t-SNE_Healthy.png','Resolution',300);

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

exportgraphics(fig2,'t-SNE_PD.png','Resolution',300);

%% ==========================
% FIGURE 3: MAPPER GRAPH HEALTHY
%% ==========================
fig3 = figure('Name','Mapper Graph Healthy','Color','w');

plot_mapper_graph_neurons(outH,'Mapper Graph - Healthy',clim);

exportgraphics(fig3,'Mapper_Graph_Healthy.png','Resolution',300);

%% ==========================
% FIGURE 4: MAPPER GRAPH PD
%% ==========================
fig4 = figure('Name','Mapper Graph PD','Color','w');

plot_mapper_graph_neurons(outP,'Mapper Graph - PD',clim);

exportgraphics(fig4,'Mapper_Graph_PD.png','Resolution',300);
%% ==========================
% --------- FUNCTIONS --------
%% ==========================

function plot_mapper_graph_neurons(out, titlePrefix, clim)

    if out.NumNodes == 0
        title([titlePrefix ': No nodes']);
        return;
    end

    if out.NumEdges > 0
        p = plot(out.G, ...
            'XData', out.NodePos(:,1), ...
            'YData', out.NodePos(:,2));

        ms = 5 + 20 * (out.NodeSizes / max(out.NodeSizes));
        p.MarkerSize = ms;
        p.NodeLabel = {};
        p.NodeCData = out.NodeMeanDomFreq;

        p.EdgeAlpha = 0.2;
        p.LineWidth = 0.5;

        colormap turbo; colorbar;
        caxis([0 80]);  % <<< IMPORTANT

    else
        scatter(out.NodePos(:,1), out.NodePos(:,2), ...
            30 + 100*(out.NodeSizes / max(out.NodeSizes)), ...
            out.NodeMeanDomFreq, 'filled');

        colormap turbo; colorbar;
        caxis([0 80]);  % <<< IMPORTANT
    end

    title(sprintf('%s', titlePrefix));
    xlabel('Lens 1'); ylabel('Lens 2');
    grid on; axis tight;
end

% ==========================================================
function out = neuron_mapper_spectral(Xmem, t, params, label)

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
            dist_all(end+1) = Q(i,j);
        end
    end
    Q = Q + Q';

    [~, idx] = max(Spec(:,2:end), [], 2);
    idx = idx + 1;
    DomFreq = faxis(idx)';

    Lens = tsne(SpecZ, 'NumDimensions', 2, 'Perplexity', 30);

    bins = make_cover_bins(Lens, params.numBins, params.overlapFrac);

    globalEps = quantile(dist_all, params.dbEpsQuantile);

    node_list = {};
    id = 1;

    for b = 1:numel(bins)
        idx_bin = bins{b};
        if numel(idx_bin) < 2; continue; end

        Dbin = Q(idx_bin, idx_bin);
        cl = dbscan(Dbin, globalEps, params.dbMinPts, 'Distance','precomputed');

        if all(cl == -1)
            node_list{id} = idx_bin; id=id+1; continue;
        end

        u = unique(cl); u(u==-1)=[];

        for c = u'
            pts = idx_bin(cl==c);
            if numel(pts)>=params.dbMinPts
                node_list{id} = pts; id=id+1;
            end
        end
    end

    NumNodes = numel(node_list);

    edges = [];
    for i = 1:NumNodes
        for j = i+1:NumNodes
            if ~isempty(intersect(node_list{i}, node_list{j}))
                edges(end+1,:) = [i j];
            end
        end
    end

    if isempty(edges); G=graph;
    else; G = graph(edges(:,1), edges(:,2));
    end

    NodePos = zeros(NumNodes,2);
    NodeSizes = zeros(NumNodes,1);
    NodeMeanDomFreq = zeros(NumNodes,1);

    for i = 1:NumNodes
        pts = node_list{i};
        NodePos(i,:) = mean(Lens(pts,:),1);
        NodeSizes(i) = numel(pts);
        NodeMeanDomFreq(i) = mean(DomFreq(pts));
    end
    
    out.Label = label;
    out.Spec = Spec;
    out.SpecZ = SpecZ;
    out.faxis = faxis;
    out.Lens = Lens;
    out.Bins = bins;
    out.NodeList = node_list;
    out.DomFreq = DomFreq;
    out.Q = Q;
    out.NodeList = node_list;
    out.G = G;
    out.NodePos = NodePos;
    out.NodeSizes = NodeSizes;
    out.NodeMeanDomFreq = NodeMeanDomFreq;
    out.NumNodes = NumNodes;
    out.NumEdges = numedges(G);
    out.dbEpsUsed = globalEps;
end

% ==========================================================
function bins = make_cover_bins(L, numBins, overlapFrac)

    mn = min(L); mx = max(L);
    span = mx - mn;

    binSize = span / numBins;
    step = (1 - overlapFrac) * binSize;

    bins = {};

    for i = 1:numBins
        for j = 1:numBins
            x0 = mn(1) + (i-1)*step(1); x1 = x0 + binSize(1);
            y0 = mn(2) + (j-1)*step(2); y1 = y0 + binSize(2);

            idx = find(L(:,1)>=x0 & L(:,1)<=x1 & ...
                       L(:,2)>=y0 & L(:,2)<=y1);

            if ~isempty(idx)
                bins{end+1} = idx;
            end
        end
    end
end

% ==========================================================
function [C,faxis] = fourierspect2(x,t)

    dt = (t(2)-t(1))/1000;
    N = length(x);
    T = N*dt;

    xf = fft(x - mean(x));
    Sxx = 2*dt^2/T * (xf .* conj(xf));
    Sxx = Sxx(1:floor(N/2)+1);

    df = 1/T;
    faxis = (0:df:1/(2*dt));

    minLen = min(length(Sxx), length(faxis));
    Sxx = Sxx(1:minLen);
    faxis = faxis(1:minLen);

    C = smoothdata(real(Sxx),'gaussian',15);
end
