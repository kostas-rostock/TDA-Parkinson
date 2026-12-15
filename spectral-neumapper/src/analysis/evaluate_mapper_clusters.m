function results = evaluate_mapper_clusters(X, res, faxis, Dall, verbose)
% EVALUATE_MAPPER_CLUSTERS  Evaluate the connected components of a NeuMapper
% graph as clusters of spectra.
%
% Inputs:
%   X     : (n, nFreq) spectra, one per row
%   res   : output struct of neumapper
%   faxis : (1, nFreq) frequency axis in Hz
%   Dall  : (optional) precomputed (n,n) spectral distance matrix
%   verbose : (optional) print a summary (default true)
%
% Output: struct with
%   clusterData      cell, spectra (rows) of every component, sorted by size
%   clusterSizes     component sizes (descending)
%   clusterIndices   cell, spectrum indices of every component
%   clusterDist      cell, pairwise distances between components
%   M                summary matrix (median within/between component distance)
%   Q                separation ratio median(off-diagonal M)/median(diagonal M)
%   pointLabels      component id of every spectrum
%   Dall             spectral distance matrix
%   silhouetteValues, meanSilhouette (components with >1 spectrum only)

if nargin < 4, Dall = []; end
if nargin < 5 || isempty(verbose), verbose = true; end

%% Connected components
G = graph(res.adjacency);
[bins, binsizes] = conncomp(G);
numClusters = length(binsizes);
rawClusterData = cell(1,numClusters);
clusterIndices = cell(1,numClusters);
clusterSizes = zeros(1,numClusters);
for i = 1:numClusters
    nodesInCluster = find(bins == i);
    entries = cellfun(@(x) x(:), res.pts_in_clusterBins(nodesInCluster),'UniformOutput', false);
    ptIndices = unique(vertcat(entries{:}));
    clusterIndices{i} = ptIndices;
    rawClusterData{i} = X(ptIndices,:);
    clusterSizes(i) = length(ptIndices);
end

%% Sort by component size
[~,sortIdx] = sort(clusterSizes,'descend');
clusterData    = rawClusterData(sortIdx);
clusterIndices = clusterIndices(sortIdx);
clusterSizes   = clusterSizes(sortIdx);

%% Point labels
nPts = size(X,1);
pointLabels = zeros(nPts,1);
for i = 1:numClusters
    pointLabels(clusterIndices{i}) = i;
end

%% Component distance matrices and summary matrix M
clusterDist = cell(numClusters,numClusters);
M = zeros(numClusters);
for i = 1:numClusters
    Xi = clusterData{i};
    for j = i:numClusters
        Xj = clusterData{j};
        Dij = zeros(size(Xi,1),size(Xj,1));
        for p = 1:size(Xi,1)
            for q = 1:size(Xj,1)
                Dij(p,q) = trapz(faxis,abs(Xi(p,:) - Xj(q,:)));
            end
        end
        clusterDist{i,j} = Dij;
        if i ~= j
            clusterDist{j,i} = Dij';
        end
        if i == j
            if size(Dij,1) > 1
                tmp = Dij(~eye(size(Dij)));
                M(i,i) = median(tmp);
            else
                M(i,i) = 0;
            end
        else
            M(i,j) = median(Dij(:));
            M(j,i) = M(i,j);
        end
    end
end

%% Separation ratio Q
diagVals = diag(M);
diagVals = diagVals(diagVals > 0);
offVals = M(~eye(size(M)));
Q = median(offVals)/median(diagVals);   % NaN if only one component

%% Global distance matrix
if isempty(Dall)
    Dall = spectral_distance_matrix(X, faxis);
end

%% Silhouette score (components with more than one spectrum)
validClusterMask = clusterSizes > 1;
pointLabelsSil = zeros(nPts,1);
newLabel = 0;
for i = 1:numClusters
    if validClusterMask(i)
        newLabel = newLabel + 1;
        pointLabelsSil(clusterIndices{i}) = newLabel;
    end
end
validPts = pointLabelsSil > 0;
if verbose
    fprintf('\nComponent sizes:\n');
    disp(clusterSizes)
    fprintf('Points used for silhouette: %d\n',sum(validPts));
    fprintf('Components used for silhouette: %d\n',newLabel);
end
Dsil = Dall(validPts,validPts);
labels = pointLabelsSil(validPts);
nSil = length(labels);
silhVals = zeros(nSil,1);
uniqueClusters = unique(labels);
for i = 1:nSil
    myCluster = labels(i);
    sameCluster = find(labels == myCluster);
    sameCluster(sameCluster == i) = [];
    if isempty(sameCluster)
        a = 0;
    else
        a = mean(Dsil(i,sameCluster));
    end
    b = Inf;
    for c = uniqueClusters'
        if c == myCluster
            continue;
        end
        otherCluster = find(labels == c);
        b = min(b, mean(Dsil(i,otherCluster)));
    end
    if max(a,b) > 0
        silhVals(i) = (b - a)/max(a,b);
    else
        silhVals(i) = 0;
    end
end
meanSilhouette = mean(silhVals);

%% Output
results = struct();
results.clusterData = clusterData;
results.clusterSizes = clusterSizes;
results.clusterIndices = clusterIndices;
results.clusterDist = clusterDist;
results.M = M;
results.Q = Q;
results.pointLabels = pointLabels;
results.Dall = Dall;
results.silhouetteValues = silhVals;
results.meanSilhouette = meanSilhouette;

if verbose
    fprintf('\nNumber of components : %d\n',numClusters);
    fprintf('Median separation Q : %.3f\n',Q);
    if ~isnan(meanSilhouette)
        fprintf('Mean silhouette : %.3f\n',meanSilhouette);
        if meanSilhouette > 0.7
            fprintf('Interpretation : Strong cluster separation\n');
        elseif meanSilhouette > 0.5
            fprintf('Interpretation : Good cluster separation\n');
        elseif meanSilhouette > 0.25
            fprintf('Interpretation : Moderate cluster separation\n');
        elseif meanSilhouette > 0
            fprintf('Interpretation : Weak cluster separation\n');
        else
            fprintf('Interpretation : Overlapping clusters\n');
        end
    end
end
end
