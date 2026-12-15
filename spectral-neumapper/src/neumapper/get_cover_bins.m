function memberMat = get_cover_bins(g,resolution,gain)
% Function get_cover_bins
% Modified: landmark selection calls farthest_point_sampling (same algorithm,
% seed = point 1) instead of the Plex function px_maxmin. See NOTICE.md.
% 
% Inputs:
% g             : rkNN graph
% resolution    : int, number of landmarks for farthest point sampling
% gain          : int, used to create overlaps
% 
% Outputs:
% memberMat     : cover bin membership matrix
% 
% Notes:
% For disconnected rkNN graphs, the number of landmarks is divided 
% proportional to the size of each connected component.

n = g.numnodes;
[cc,ccs] = conncomp(g);
binAlloc = ceil((ccs/n)*resolution); %grab extra landmarks if needed

memberMat = zeros(sum(binAlloc),n); %membership Matrix
landmk_idx_in_g = zeros(size(memberMat,1),1);

curr_row = 1;curr_col = 1;
% Loop over connected components
for ii = 1:size(ccs,2)
   sg = subgraph(g,cc==ii);
   dX = sg.distances;
   memberSubMat = zeros(binAlloc(ii),ccs(ii));
   
   % FPS
   [landmk_idx, dist_to_landmk, epsilon] = farthest_point_sampling(dX, binAlloc(ii), 1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % K-means clustering based
   % Replace [landmk_idx, ...] = px_maxmin(...) with:
    %%[idx, C] = kmeans(dX, binAlloc(ii)); 
    % C is the coordinates of the centers. 
    % To get the indices of the actual time frames closest to these centers:
    %%landmk_idx = zeros(binAlloc(ii), 1);
    %%for k = 1:binAlloc(ii)
      %%  [~, landmk_idx(k)] = min(sum((dX - C(k,:)).^2, 2));
    %%end
    % Pre-allocate the distance matrix
% Rows = number of landmarks, Columns = number of points in the component
    % 1. Calculate density (how many neighbors within distance 'epsilon')
    %sigma = median(dX(:)); % A heuristic for neighbor distance
    %density = sum(dX < sigma, 2);

% 2. Pick the top 'r' densest points
    %[~, sorted_idx] = sort(density, 'descend');
    %landmk_idx = sorted_idx(1:binAlloc(ii));

    %dist_to_landmk = zeros(binAlloc(ii), size(dX, 1));

    %for jj = 1:binAlloc(ii)
    % Calculate Euclidean distance from landmark jj to all points
    % sum((dX - C(jj,:)).^2, 2) is squared distance; sqrt makes it linear
        %%dist_to_landmk(jj,:) = sqrt(sum((dX - C(jj,:)).^2, 2))';
     %   diff = dX - dX(landmk_idx(jj), :);
     %   dist_to_landmk(jj, :) = sqrt(sum(diff.^2, 2))';
    %end
    % 1. For every point, find the distance to its CLOSEST landmark
    %min_dist = min(dist_to_landmk, [], 1);

    % 2. Epsilon is the largest of those minimum distances
    % This ensures every point is "covered" by at least one bin
    %epsilon = max(min_dist);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   for jj = 1:binAlloc(ii)
        tmp = dist_to_landmk(jj,:);
        pt_idx = tmp <= max((gain/100)*(4*epsilon), eps);
        % Gain should be at least 25 to make sure we're covering the dataset
        memberSubMat(jj,:) = pt_idx;
   end
   next_row = curr_row + binAlloc(ii) -1;
   next_col = curr_col+ccs(ii) -1;
   
   memberMat(curr_row:next_row,curr_col:next_col) = memberSubMat;
   landmk_idx_in_g(curr_row : next_row) = curr_col -1 + landmk_idx;
   
   curr_row = next_row + 1;
   curr_col = next_col + 1;
end

end