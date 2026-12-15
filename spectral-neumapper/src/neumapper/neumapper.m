function [res,h] = neumapper(X,options)
% Function neumapper
% authors: Samir Chowdhury, Caleb Geniesse, Manish Saggar
% Modified for spectral (Fourier) data: trapezoidal-L1 spectral distance,
% extra plotting options and optional precomputed distance matrix.
% See NOTICE.md in the repository root for details.
% 
% Inputs:
% X : (num_obs, num_features) data matrix.
%     Although not a requirement, NeuMapper is best used for data
%     with num_features > 5
% options : struct containing several parameters.
%       - faxis      : (REQUIRED) frequency axis of the spectra in X. Distances
%                      are L1 norms integrated with trapz(faxis, ...).
%       - k          : int, parameter for reciprocal nearest neighbor graphs
%       - resolution : int, resolution parameter used during farthest point sampling
%       - gain       : int, gain parameter used when building cover bins (>= 25)
%       - labels     : (num_obs,1) vector of data point labels used for colouring
%       - plotGraph  : logical, draw the Mapper graph (default true)
%       - colorNodes : logical, colour nodes by mean label (default true)
%       - colorLimits: [min max] colour range for labels (default: data range)
%       - colorLabel : char, colourbar label (default 'Label')
%       - dX         : optional precomputed (num_obs,num_obs) distance matrix
%                      (see spectral_distance_matrix). Skips recomputation,
%                      which makes parameter sweeps much faster.
%       (options.metric of the original NeuMapper is no longer used.)
% 
% Outputs:
% res : struct containing the NeuMapper graph.
% h   : figure handle 

%% Set up options
%if ~isfield(options,'metric') % commented for fourier spectrum analysis only 
 %   options.metric = 'cityblock'; % Default to Euclidean
%end

if ~isfield(options,'k')
    options.k = 12; 
end

if ~isfield(options,'resolution')
    options.resolution = floor(0.25*size(X,1)); 
end

if ~isfield(options,'gain')
    options.gain = 50; 
end

if options.gain < 25
    fprintf('Gain should be at least 25, updating\n')
    options.gain = 25;
end

if ~isfield(options,'labels')
    options.labels = (1:size(X,1))'; 
end

%%
% for column analysis only
if ~isfield(options, 't')||isempty(options.t)
    options.t = (1:size(X,1));
end

if ~isfield(options,'faxis') || isempty(options.faxis)
    error('For spectral analysis, options.faxis must be provided.');
end

if ~isfield(options,'plotGraph')
    options.plotGraph = true;
end

if ~isfield(options,'colorNodes')
    options.colorNodes = true;
end
%%
% for time analysis
% not to be used for column analysis
%if ~isfield(options,'t') || isempty(options.t)
 %   options.t = (1:size(X,1))';
%end

%if ~isfield(options,'lambda') || isempty(options.lambda)
 %   options.lambda = 1;
%end


%% Generate initial distance matrix
    
%dX = pdist2(X,X,options.metric);
%dX = (dX+dX')/2; % force symmetrization to avoid round-off errors

%% for spectral analysis only
%% Build spectral representation

%C = zeros(5001,size(X,2));

%for i = 1:size(X,2)
%    [C(:,i),faxis] = fourierspect2(X(:,i),options.t);
%end

% Normalize spectra
%for i = 1:size(C,2)
%    nrm = norm(C(:,i));
%    if nrm > 0
%        C(:,i) = C(:,i)/nrm;
%    end
%end

%X = C';
%%
n = size(X,1);
if isfield(options,'dX') && ~isempty(options.dX)
    dX = options.dX;
    if ~isequal(size(dX), [n n])
        error('options.dX must be %d x %d.', n, n);
    end
else
    dX = spectral_distance_matrix(X, options.faxis);
end

%% Generate rkNN graph
g = get_rknn(X,options);


%% Obtain cover and cluster bins
coverBins = get_cover_bins(g,options.resolution,options.gain);
pts_in_coverBins = cellfun(@find,num2cell(coverBins,2),'UniformOutput',false);

[pts_in_clusterBins, clusterBins] = get_cluster_bins(pts_in_coverBins,dX);

%% Construct mapper graph

[adjacency, clusterBins, pts_in_clusterBins] = get_mapper_graph(clusterBins);

res = struct;

%max_dim_to_store        = min(size(X,2),3); % Store only up to 3 columns of data
max_dim_to_store        = size(X,2);
res.filter_X            = X(:,1:max_dim_to_store);
res.clusterBins         = clusterBins;
res.pts_in_clusterBins  = pts_in_clusterBins;
res.adjacency           = adjacency;
res.labels              = options.labels;
res.options             = options;

if options.plotGraph
    h = plot_mapper_graph(res);
else
    h = [];
end
%h = plot_mapper_graph(res);

end

