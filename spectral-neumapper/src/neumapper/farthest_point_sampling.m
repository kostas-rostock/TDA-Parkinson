function [L, DL, R] = farthest_point_sampling(D, n, seed)
% FARTHEST_POINT_SAMPLING  Greedy max-min landmark selection on a distance matrix.
%
% Starting from the seed point, repeatedly add the point whose distance to
% its nearest already-chosen landmark is largest (ties: lowest index).
% This is the standard farthest point sampling used by Mapper/NeuMapper to
% place the landmarks of the cover.
%
% Inputs:
%   D    : (N,N) symmetric distance matrix
%   n    : number of landmarks (n >= 1)
%   seed : index of the first landmark (default 1)
%
% Outputs:
%   L    : (1,n) landmark indices in order of selection
%   DL   : (n,N) distances from each landmark to all points (DL(a,:) = D(L(a),:))
%   R    : covering radius, max over points of the distance to the nearest landmark
%
% Written for this project; it replaces the Plex toolbox function px_maxmin
% that the original NeuMapper uses for the same step.

if nargin < 3 || isempty(seed), seed = 1; end
N = size(D,1);
if size(D,2) ~= N
    error('farthest_point_sampling:notSquare', 'D must be a square distance matrix.');
end
if n < 1 || n ~= round(n)
    error('farthest_point_sampling:badN', 'n must be a positive integer.');
end
if seed < 1 || seed > N || seed ~= round(seed)
    error('farthest_point_sampling:badSeed', 'seed must be an index between 1 and %d.', N);
end

L  = zeros(1,n);
DL = zeros(n,N);

L(1)    = seed;
DL(1,:) = D(seed,:);
DDmin   = DL(1,:);                 % distance of every point to its nearest landmark

for a = 2:n
    [~, newL] = max(DDmin, [], 2);
    L(a)    = newL;
    DL(a,:) = D(newL,:);
    DDmin   = min(DDmin, DL(a,:));
end
R = max(DDmin);
end
