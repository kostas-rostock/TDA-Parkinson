function bandStats = node_band_proportions(res, peakFreq, bandNames, bandEdges)
% NODE_BAND_PROPORTIONS  Share of Mapper nodes whose median dominant
% frequency falls in each frequency band.
%
% Inputs:
%   res       : output struct of neumapper
%   peakFreq  : (n,1) dominant frequency (Hz) of every spectrum
%   bandNames : (nBands,1) string array
%   bandEdges : (nBands,2) [low high) edges in Hz
%               e.g. delta [1 4], theta [4 8], alpha [8 13], beta [13 30], gamma [30 80]
%
% Output: table(Band, LowHz, HighHz, NodeCount, Proportion)

numNodes = numel(res.pts_in_clusterBins);
nodePeakFreq = nan(numNodes,1);
for i = 1:numNodes
    idx = unique(res.pts_in_clusterBins{i});
    if isempty(idx), continue, end
    nodePeakFreq(i) = median(peakFreq(idx), 'omitnan');   % node-level dominant frequency
end
nodePeakFreq = nodePeakFreq(~isnan(nodePeakFreq));

nBands = size(bandEdges,1);
counts = zeros(nBands,1);
props  = zeros(nBands,1);
for b = 1:nBands
    inBand = nodePeakFreq >= bandEdges(b,1) & nodePeakFreq < bandEdges(b,2);
    counts(b) = sum(inBand);
    props(b)  = counts(b) / numel(nodePeakFreq);
end

bandStats = table(bandNames(:), bandEdges(:,1), bandEdges(:,2), counts, props, ...
    'VariableNames', {'Band','LowHz','HighHz','NodeCount','Proportion'});
end
