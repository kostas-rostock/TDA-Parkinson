function featureTable = extract_cluster_features(X)
% EXTRACT_CLUSTER_FEATURES  Descriptive statistics of every spectrum in a cluster.
%
% Input:
%   X : (m, n) matrix with one spectrum per COLUMN (m frequency bins, n spectra).
%       For a component from evaluate_mapper_clusters use results.clusterData{c}'.
% Output:
%   table with one row per spectrum and columns
%   Series_Index, Mean, Std, Kurtosis, Skewness, Maximum, RMS,
%   Peak_to_Peak, Crest_Factor, Zero_Crossing_Rate
%
% Note: statistics are taken over the frequency axis of each spectrum.

[m, n] = size(X);

means = zeros(1,n);  stds = zeros(1,n);  kurtoses = zeros(1,n);
skewnesses = zeros(1,n);  maximum = zeros(1,n);  rmses = zeros(1,n);
p2p = zeros(1,n);  crestFactors = zeros(1,n);  zcrs = zeros(1,n);

for i = 1:n
    signal = X(:,i);

    means(i)      = mean(signal);
    stds(i)       = std(signal);
    kurtoses(i)   = kurtosis(signal);
    skewnesses(i) = skewness(signal);
    maximum(i)    = max(signal);
    rmses(i)      = sqrt(mean(signal.^2));       % same as rms(), no toolbox needed
    p2p(i)        = max(signal) - min(signal);

    if rmses(i) > 0
        crestFactors(i) = max(abs(signal)) / rmses(i);
    else
        crestFactors(i) = NaN;
    end

    % Zero-crossing rate of the mean-centred signal (normalised by length)
    zcrs(i) = sum(diff(sign(signal - means(i))) ~= 0) / m;
end

featureTable = table((1:n)', means', stds', kurtoses', skewnesses', maximum', ...
    rmses', p2p', crestFactors', zcrs', 'VariableNames', ...
    {'Series_Index','Mean','Std','Kurtosis','Skewness','Maximum', ...
     'RMS','Peak_to_Peak','Crest_Factor','Zero_Crossing_Rate'});
end
