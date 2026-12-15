function m = graph_metrics(res)
% GRAPH_METRICS  Basic topology summary of a NeuMapper graph.
%
% Input:  res : output struct of neumapper
% Output: struct with fields
%   num_nodes, num_edges
%   comp_sizes_sorted   Mapper nodes per connected component (descending)
%   comp_nodes          cell array, node ids of each component (same order)
%   diameter            diameter of the largest component (in hops)
%   avg_shortest_path   mean shortest path length in the largest component

G = graph(res.adjacency);
[bins, binsizes] = conncomp(G);

[sortedSizes, order] = sort(binsizes, 'descend');
comp_nodes = cell(1, numel(order));
for c = 1:numel(order)
    comp_nodes{c} = find(bins == order(c));
end

Gcc = subgraph(G, comp_nodes{1});
D = distances(Gcc);
finiteD = D(~isinf(D));
posD    = D(~isinf(D) & D > 0);

m = struct();
m.num_nodes         = numnodes(G);
m.num_edges         = numedges(G);
m.comp_sizes_sorted = sortedSizes;
m.comp_nodes        = comp_nodes;
m.diameter          = max(finiteD);
m.avg_shortest_path = mean(posD);       % NaN if the largest component is a single node
end
