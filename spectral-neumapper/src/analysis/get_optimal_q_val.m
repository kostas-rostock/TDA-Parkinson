function optimal_params = get_optimal_q_val(X,faxis,sweep)
% GET_OPTIMAL_Q_VAL  Grid search over NeuMapper parameters (resolution r,
% k, gain g), keeping parameter sets whose connected components are well
% separated (separation ratio Q) and not overly fragmented.
%
% Inputs:
%   X     : (n, nFreq) spectra, one per row
%   faxis : (1, nFreq) frequency axis in Hz
%   sweep : (optional) struct overriding the defaults below. Fields:
%           r_range, k_range, g_range, thresholdQ, maxComponents,
%           minLargestCluster, minCoverage, maxSingletonFraction
%
% Output:
%   optimal_params : rows [resolution k gain Q largestCluster coverage numClusters]
%                    sorted by Q (descending); [] if nothing passes the filters.

%% ------------------------------------------------
% Settings (defaults can be overridden through the 'sweep' struct)
%% ------------------------------------------------
if nargin < 3 || isempty(sweep), sweep = struct(); end
thresholdQ           = getfield_default(sweep,'thresholdQ',3);           % Q value
maxComponents        = getfield_default(sweep,'maxComponents',40);       % Maximum number of components
minLargestCluster    = getfield_default(sweep,'minLargestCluster',10);   % Minimum number of spectra in the largest component
minCoverage          = getfield_default(sweep,'minCoverage',0.60);       % Minimum share of the first three components
maxSingletonFraction = getfield_default(sweep,'maxSingletonFraction',0.50); % Maximum share of singleton components
r_range = getfield_default(sweep,'r_range',35:2:70);
k_range = getfield_default(sweep,'k_range',5:20);
g_range = getfield_default(sweep,'g_range',25:2:65);
% Mapper Options
options = struct();
options.faxis = faxis;
options.plotGraph = false;
%% ------------------------------------------------
% Precompute global spectral distance matrix
%% ------------------------------------------------
fprintf('\nComputing global trapz distance matrix...\n');
n = size(X,1);
Dall = spectral_distance_matrix(X, faxis);
options.dX = Dall;   % reused by every neumapper call in the sweep
fprintf('Distance matrix completed.\n\n');
%% ------------------------------------------------
% Storage
%% ------------------------------------------------
r_vals = [];
k_vals = [];
g_vals = [];
q_vals = [];
largest_vals = [];
coverage_vals = [];
numcluster_vals = [];
%% ------------------------------------------------
% Parameter iteration
%% ------------------------------------------------
for r = r_range
    for k = k_range
        for g = g_range
            fprintf('Testing r=%d  k=%d  g=%d\n',r,k,g);
            options.resolution = r;
            options.k = k;
            options.gain = g;
            %% ----------------------------------------
            % Build NeuMapper graph
            %% ----------------------------------------
            [res,~] = neumapper(X,options);
            G = graph(res.adjacency);
            [bins,binsizes] = conncomp(G);
            numClusters = length(binsizes);
            if numClusters < 2
                continue
            end
            %% ----------------------------------------
            % Extract components
            %% ----------------------------------------
            clusterIndices = cell(1,numClusters);
            clusterSizes = zeros(1,numClusters);
            for i = 1:numClusters
                nodesInCluster = find(bins == i);
                entries = cellfun(@(x)x(:), res.pts_in_clusterBins(nodesInCluster), 'UniformOutput',false);
                ptIndices = unique(vertcat(entries{:}));
                clusterIndices{i} = ptIndices;
                clusterSizes(i) = length(ptIndices);
            end
            %% ----------------------------------------
            % Sort by size
            %% ----------------------------------------
            [~,sortIdx] = sort(clusterSizes,'descend');
            clusterIndices = clusterIndices(sortIdx);
            clusterSizes = clusterSizes(sortIdx);
            %% ----------------------------------------
            % Fragmentation filters
            %% ----------------------------------------
            largestCluster = clusterSizes(1);
            coverage = sum(clusterSizes(1:min(3,end)))/sum(clusterSizes);
            numSingletons = sum(clusterSizes == 1);
            if numClusters > maxComponents % number of clusters should be less than maxComponents threshold
                continue
            end
            if largestCluster < minLargestCluster % size of the largest cluster should be greater than minLargestCluster threshold
                continue
            end
            if coverage < minCoverage % Proportion of data in the largest three clusters should be greater than minCoverage
                continue
            end
            if numSingletons > maxSingletonFraction*numClusters % number of singleton clusters should be less than maxSingletonFraction*numClusters
                continue
            end
            %% ----------------------------------------
            % Build summary matrix M
            %% ----------------------------------------
            M = zeros(numClusters);
            for i = 1:numClusters
                idx_i = clusterIndices{i};
                for j = i:numClusters
                    idx_j = clusterIndices{j};
                    Dij = Dall(idx_i,idx_j);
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
            %% ----------------------------------------
            % Compute Q
            %% ----------------------------------------
            diagVals = diag(M);
            diagVals = diagVals(diagVals > 0);
            offVals = M(~eye(size(M)));
            if isempty(diagVals)
                continue
            end
            if isempty(offVals)
                continue
            end
            Q = median(offVals) / median(diagVals);
            %% ----------------------------------------
            % Store good solutions
            %% ----------------------------------------
            if Q > thresholdQ
                fprintf('   Q = %.3f\n',Q);
                r_vals(end+1) = r;
                k_vals(end+1) = k;
                g_vals(end+1) = g;
                q_vals(end+1) = Q;
                largest_vals(end+1) = largestCluster;
                coverage_vals(end+1) = coverage;
                numcluster_vals(end+1) = numClusters;
            end
        end
    end
end
%% ------------------------------------------------
% Final output
%% ------------------------------------------------
if isempty(q_vals)
    fprintf('\nNo parameter set exceeded Q > %.2f\n',thresholdQ);
    optimal_params = [];
    return
end
optimal_params = [r_vals' k_vals' g_vals' q_vals', largest_vals', coverage_vals', numcluster_vals'];
optimal_params = sortrows(optimal_params,4,'descend');
%% ------------------------------------------------
% Display
%% ------------------------------------------------
fprintf('\n');
fprintf('Found %d acceptable parameter sets.\n', size(optimal_params,1));

fprintf('\nColumns are:\n');
fprintf('[resolution  k  gain  Q  largestCluster  coverage  numClusters]\n');
disp(optimal_params(1:min(20,end),:))

end

function v = getfield_default(s,name,default)
if isfield(s,name) && ~isempty(s.(name))
    v = s.(name);
else
    v = default;
end
end
