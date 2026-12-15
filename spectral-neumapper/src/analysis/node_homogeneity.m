function out = node_homogeneity(res, Dall, quantileLevel, minNodeSize)
% NODE_HOMOGENEITY  Flag Mapper nodes whose members are mutually close.
%
% A node is "homogeneous" if the median pairwise distance between its members
% is below the given quantile of ALL pairwise distances in the data set.
%
% Inputs:
%   res           : output struct of neumapper
%   Dall          : (n,n) spectral distance matrix (spectral_distance_matrix)
%   quantileLevel : default 0.25
%   minNodeSize   : nodes with fewer members are skipped (default 3)
%
% Output: struct with
%   threshold          distance threshold used
%   table              table(NodeID, Size, MedianDistance, Homogeneous) for evaluated nodes
%   fraction_valid     homogeneous nodes / evaluated nodes
%   fraction_all       homogeneous nodes / all nodes
%   node_size          (numNodes,1) number of points per node
%   homogeneous        (numNodes,1) 0/1 flag

if nargin < 3 || isempty(quantileLevel), quantileLevel = 0.25; end
if nargin < 4 || isempty(minNodeSize),   minNodeSize   = 3;    end

n = size(Dall,1);
offvals = Dall(~eye(n));
thresh  = quantile(offvals, quantileLevel);

numNodes = length(res.pts_in_clusterBins);
V = zeros(numNodes,1);
nodeMedianDistances = nan(numNodes,1);

for i = 1:numNodes
    idx = unique(res.pts_in_clusterBins{i});
    if length(idx) < minNodeSize
        continue
    end
    Dnode = Dall(idx,idx);
    offV = Dnode(~eye(length(idx)));
    if isempty(offV)
        continue
    end
    medDist = median(offV);
    nodeMedianDistances(i) = medDist;
    if medDist < thresh
        V(i) = 1;
    end
end

valid = ~isnan(nodeMedianDistances);
nodeSize = cellfun(@length, res.pts_in_clusterBins);
T = table((1:numNodes)', nodeSize(:), nodeMedianDistances, V, ...
    'VariableNames', {'NodeID','Size','MedianDistance','Homogeneous'});

out.threshold      = thresh;
out.table          = T(valid,:);
out.fraction_valid = sum(V(valid)) / sum(valid);
out.fraction_all   = sum(V) / numNodes;
out.node_size      = nodeSize(:);
out.homogeneous    = V;
end
