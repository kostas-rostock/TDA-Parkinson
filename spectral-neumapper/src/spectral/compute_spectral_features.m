function feat = compute_spectral_features(C, faxis)
% COMPUTE_SPECTRAL_FEATURES  Per-spectrum summary features used to colour the
% Mapper graph.
%
% Inputs:
%   C     : (nFreq, nSeries) spectra, one per column
%   faxis : (1, nFreq) frequency axis in Hz
%
% Output: struct with (nSeries,1) vectors
%   peak_freq         dominant frequency in Hz (DC bin ignored)
%   centroid_freq     spectral centroid in Hz
%   total_power       integral of the spectrum
%   spectral_entropy  Shannon entropy of the normalised spectrum
%   bandwidth         spectral standard deviation around the centroid (Hz)
%   num_peaks         number of local maxima above 20% of the largest peak

nSpec = size(C,2);
feat.peak_freq        = zeros(nSpec,1);
feat.centroid_freq    = zeros(nSpec,1);
feat.total_power      = zeros(nSpec,1);
feat.spectral_entropy = zeros(nSpec,1);
feat.bandwidth        = zeros(nSpec,1);
feat.num_peaks        = zeros(nSpec,1);

f = faxis(:);
for i = 1:nSpec
    spec = C(:,i);
    spec(spec < 0) = 0;                         % ensure non-negative

    if sum(spec) <= 0                           % flat/empty spectrum: leave zeros
        continue
    end

    % Dominant frequency (ignore DC)
    [~,idx] = max(spec(2:end));
    feat.peak_freq(i) = f(idx+1);

    % Spectral centroid
    fc = sum(f .* spec) / sum(spec);
    feat.centroid_freq(i) = fc;

    % Total spectral power
    feat.total_power(i) = trapz(f, spec);

    % Spectral entropy
    p = spec / sum(spec);
    feat.spectral_entropy(i) = -sum(p .* log(p + eps));

    % Spectral bandwidth
    feat.bandwidth(i) = sqrt(sum(((f - fc).^2) .* spec) / sum(spec));

    % Number of significant peaks
    pks = local_peaks(spec);
    if ~isempty(pks)
        feat.num_peaks(i) = sum(pks > 0.2 * max(spec));
    end
end
end

function pks = local_peaks(spec)
% Peak heights; uses findpeaks (Signal Processing Toolbox) when available,
% otherwise a simple local-maximum detector.
if exist('findpeaks','file')
    pks = findpeaks(spec);
else
    mid = spec(2:end-1);
    isPk = mid > spec(1:end-2) & mid >= spec(3:end);
    pks = mid(isPk);
end
end
