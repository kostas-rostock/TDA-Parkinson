function h = plot_mapper_graph(res)
% Function plot_mapper_graph
% Modified: colour range and colourbar label are taken from res.options
% (colorLimits, colorLabel) instead of being hard-coded. See NOTICE.md.
% 
% Inputs:
% res       : struct containing several field. 
%       - filter_X          : first few coordinates of data   
%       - adjacency         : mapper graph adjacency matrix
%       - pts_in_clusterBins: points in mapper graph nodes
%       - labels            : (num_obs,1) vector of data point labels.
%                               Labels are expected to be integers 1,2,...
% 
% Outputs:
% h         : Figure handle

opts = res.options;
fig = figure;
titleStr = sprintf('r = %d, k = %d, g = %d', opts.resolution, opts.k, opts.gain);

g = graph(res.adjacency);
nodes = g.Nodes;

%% Set up colors for plotting
%cmap_timing = zeros(size(res.filter_X,1),3);
%color_vals = res.labels;
%unique_colors = unique(color_vals, 'rows');

% optimize colormap 
%num_timing_colors = numel(unique_colors);
%timing_colors = turbo(num_timing_colors+2);
%timing_colors = timing_colors(2:end-1,  :);     % drop darker end colors
%%
cmap_timing = zeros(length(res.labels),3);
color_vals = res.labels;
% normalize frequencies to [0,1]
%minFreq = min(color_vals);
%maxFreq = max(color_vals);
if isfield(opts,'colorLimits') && ~isempty(opts.colorLimits)
    minFreq = opts.colorLimits(1);
    maxFreq = opts.colorLimits(2);
else
    minFreq = min(color_vals);
    maxFreq = max(color_vals);
end
if maxFreq > minFreq
    color_vals = (color_vals - minFreq) / (maxFreq - minFreq);
else
    color_vals(:) = 0.5;
end
timing_colors = turbo(256);
for n = 1:length(color_vals)
    idx = round(1 + color_vals(n)*255);
    idx = max(1,min(256,idx));
    cmap_timing(n,:) = timing_colors(idx,:);
end
%% Suggested by AI
%filter_vals = mean(res.filter_X, 2);
%filter_vals = median(res.filter_X, 2);
%filter_vals = std(res.filter_X, 0, 2);
%filter_vals = skewness(res.filter_X, 1, 2);      % Skewness (Asymmetry)
%filter_vals = kurtosis(res.filter_X, 1, 2);      % Kurtosis (Outliers/Tail weight)

% Signal Strength / Amplitude
%filter_vals = rms(res.filter_X, 2);              % Root Mean Square
%filter_vals = peak2peak(res.filter_X, 2);        % Peak-to-Peak Range
%filter_vals = max(res.filter_X, [], 2) ./ rms(res.filter_X, 2); % Crest Factor

% Temporal / Frequency characteristics
% Zero Crossing Rate (Assumes data is a time-series per row)
%filter_vals = sum(abs(diff(res.filter_X > 0, 1, 2)), 2) / size(res.filter_X, 2);

% PCA component
%[~, pca_comp] = pca(res.filter_X,'NumComponents',1);
%filter_vals = pca_comp;

%For skewness and kurtosis
%num_desired_bins = 10;
%edges = linspace(min(filter_vals), max(filter_vals), num_desired_bins + 1);
%safe_edges = [-Inf, edges(2:end-1), Inf]; % Ensure first and last bins catch everything


%edges = min(filter_vals):4:max(filter_vals);
%safe_edges = [-Inf,edges, Inf];

%num_bins = length(safe_edges)-1;
%timing_colors = turbo(num_bins+2);
%timing_colors =timing_colors(2:end-1,:);
%color_vals = discretize(filter_vals, safe_edges);

%%
% finish mapping colors
%for n = 1:1:length(res.filter_X) %length(color_vals)
%    cmap_timing(n,:) = timing_colors(color_vals(n),:);
%end
%cmap_timing = timing_colors(color_vals, :);
%%
%fig = figure('Position', [0 0 1000 400]);
% plot embedding
%subplot(1,2,1)
%plot_embedding(res.filter_X,cmap_timing);

% plot mapper graph
%subplot(1,2,2)
%[h, node_sizes, node_colors] = plot_mapper(g, res.pts_in_clusterBins, cmap_timing, 'force');
if opts.colorNodes
    [h, node_sizes, node_colors] = plot_mapper(g, res.pts_in_clusterBins, cmap_timing, 'force');
    colormap(turbo)
    cb = colorbar;
    if isfield(opts,'colorLabel') && ~isempty(opts.colorLabel)
        cb.Label.String = opts.colorLabel;
    else
        cb.Label.String = 'Label';
    end
    %cb.Label.String = 'Spectral Centroid (Hz)';
    %cb.Label.String = 'Total power';
    %cb.Label.String = 'Spectral Entropy';
    %cb.Label.String = 'Spectral Bandwidth (Hz)';
    %cb.Label.String = 'Number of Signigicant peaks';
    if maxFreq > minFreq
        try
            clim([minFreq maxFreq]);   % R2022a+
        catch
            caxis([minFreq maxFreq]);
        end
    end
    %caxis([0 100]); 
else
    [h, node_sizes, node_colors] = plot_mapper_plain(g, res.pts_in_clusterBins, 'force');
end
%title(titleStr,'FontSize',14);
%ax = gca;
%ax.Visible = 'on';
%title(titleStr,'FontSize',10);
end
%% Helper functions

function plot_embedding(filter_X, cmap_timing)

    if size(filter_X,2) == 2
        
        % 2d scatter plot
        h = scatter(filter_X(:,1), filter_X(:,2),[], cmap_timing, 'filled');
        ax = get(h,'Parent');   % only keep tick labels at bounds and zeros
        xtick = get(ax,'XTick');
        ytick = get(ax,'YTick');
        set(ax,'XTick',sort(unique([xtick(1), 0, xtick(end)])));
        set(ax,'YTick',sort(unique([ytick(1), 0, ytick(end)])));
        xlabel('Filter 1', 'interpreter', 'none');
        ylabel('Filter 2', 'interpreter', 'none');
        
    elseif size(filter_X,2) == 3

        % 3d scatter plot
        h = scatter3(filter_X(:,1), filter_X(:,2), filter_X(:,3), [], cmap_timing, 'filled');
        ax = get(h,'Parent');   % only keep tick labels at bounds and zeros
        xtick = get(ax,'XTick');
        ytick = get(ax,'YTick');
        ztick = get(ax,'ZTick');
        set(ax,'XTick',sort(unique([xtick(1), 0, xtick(end)])));
        set(ax,'YTick',sort(unique([ytick(1), 0, ytick(end)])));
        set(ax,'ZTick',sort(unique([ztick(1), 0, ztick(end)])));
        xlabel('Filter 1', 'interpreter', 'none');
        ylabel('Filter 2', 'interpreter', 'none');
        zlabel('Filter 3', 'interpreter', 'none');

    elseif size(filter_X,2) > 3
        
        % heatmap (TODO: rugplot?)
        h = imagesc(filter_X);
        xlabel('Filters', 'interpreter', 'none');
        ylabel('Time frames (TR)', 'interpreter', 'none');
        cmap = colormap('turbo');
        cbar = colorbar;
         
    else
        
        % 1d scatter plot (hack to match heatmaps, plot top to bottom)
        h = scatter(filter_X(:,1), -[1:1:size(filter_X,1)], [], cmap_timing, 'filled');
        ax = get(h,'Parent');   % only keep tick labels at bounds and zeros
        
        % fix xtick lables
        xtick = get(ax,'XTick');
        xtick = sort(unique([xtick(1), 0, xtick(end)]));
        if numel(unique(filter_X(:,1))) < 10
            xtick = unique(filter_X(:,1));
        end
        set(ax,'XTick',xtick);
        
        % simulate TR labels (plot from top to bottom)
        set(ax, 'YLim',[-size(filter_X,1), 0]);
        ytick = get(ax,'YTick');
        %ytick = sort(unique([ytick, -size(filter_X,1)]));
        set(ax,'YTick', ytick);
        set(ax,'YTickLabels',abs(ytick(1:1:end)));
        ylabel('Time frames (TR)', 'interpreter', 'none');

    end
    
    %set(gcf,'Color','none');
    %set(gca,'Color','none');
    axis square;

end

function plot_embedding_heatmap(filter_X, cmap_timing)

    % heatmap (TODO: rugplot?)
    h = imagesc(filter_X);
    %h.Title = 'Correlation Matrix';
    xlabel('Filters', 'interpreter', 'none');
    ylabel('Time frames (TR)', 'interpreter', 'none');
    cmap = colormap('turbo');
    cbar = colorbar;
    %h.ColorLimits = [-1 1];
    
    %set(gcf,'Color','none');
    %set(gca,'Color','none');
    axis square;

end


function [h, node_sizes, node_colors] = plot_mapper(g, smallBins, cmap_timing, useLayout)

if ~exist('useLayout','var')
  useLayout = 'force';
end

nodes = g.Nodes;
nn    = size(nodes,1);

node_colors = zeros(nn,3);
%node_colors = zeros(nn,10);

%% create a scaling parameter for the node sizes
smallBin_sizes = cellfun('size',smallBins,2);
%max_size = max(smallBin_sizes);
%node_sizes = 5+log(1+smallBin_sizes);
node_sizes = 5+log(1+smallBin_sizes);

%% Plot the graph and highlight nodes
for ii = 1:nn
    node_colors(ii,:) = mean(cmap_timing(smallBins{ii},:),1); %
    %node_colors(ii,:) = std(cmap_timing(smallBins{ii},:),1);
    %node_colors(ii,:) = max(cmap_timing(smallBins{ii},:));
end

h = plot(g,'Layout', useLayout,'NodeLabel',{});
%h = plot(g,'Layout',useLayout,'NodeLabel',string(1:nn));
if strcmp(useLayout,'force') || strcmp(useLayout,'force3')
    layout(h,useLayout,'UseGravity',true,'WeightEffect','none');
end

h.MarkerSize = node_sizes;
h.NodeColor = node_colors;
h.EdgeColor = [0 0 0];
h.LineWidth = 1;

axis equal;
if strcmp(useLayout,'force3')
  view(gca, [-30, 15.0]);
else
  set(gca,'Visible','off');
end

end

function [h,node_sizes,node_colors] = plot_mapper_plain(g,smallBins,useLayout)

if ~exist('useLayout','var')
    useLayout = 'force';
end

nn = numnodes(g);
smallBin_sizes = cellfun('size',smallBins,2);
node_sizes = 5 + log(1 + smallBin_sizes);
node_colors = repmat([0 0 1],nn,1);
h = plot(g,'Layout',useLayout,'NodeLabel',{});
%h = plot(g,'Layout',useLayout,'NodeLabel',string(1:nn));
if strcmp(useLayout,'force') || strcmp(useLayout,'force3')

    layout(h,...
        useLayout,...
        'UseGravity',true,...
        'WeightEffect','none');

end

h.MarkerSize = node_sizes;

h.NodeColor = node_colors;

h.EdgeColor = [0 0 0];

h.LineWidth = 1;

axis equal

set(gca,'Visible','off')

end