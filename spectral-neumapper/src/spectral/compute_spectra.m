function [C, faxis] = compute_spectra(ts, time_ms)
% COMPUTE_SPECTRA  Smoothed power spectrum of every column of a time-series matrix.
%
% Inputs:
%   ts      : (nSamples, nSeries) one time series per COLUMN
%   time_ms : (nSamples,1) time stamps in milliseconds (uniform sampling)
%
% Outputs:
%   C       : (nFreq, nSeries) spectra, one per column
%   faxis   : (1, nFreq) frequency axis in Hz
%
% Note: NeuMapper expects one observation per ROW, so the pipeline passes
% C' (nSeries x nFreq) to neumapper.

time_ms = time_ms(:);
[nSamples, nSeries] = size(ts);

if numel(time_ms) ~= nSamples
    error('compute_spectra:sizeMismatch', ...
        'time vector has %d entries but the data has %d samples (rows).', ...
        numel(time_ms), nSamples);
end
if nSamples < 16
    error('compute_spectra:tooShort', 'Need at least 16 samples per series.');
end
dts = diff(time_ms);
if any(dts <= 0) || (max(dts) - min(dts)) > 1e-6 * max(abs(dts))
    warning('compute_spectra:nonUniform', ...
        'Time stamps are not uniformly spaced; spectra assume dt = t(2)-t(1).');
end

[c1, faxis] = fourierspect2(ts(:,1), time_ms);
C = zeros(numel(c1), nSeries);
C(:,1) = c1;
for i = 2:nSeries
    C(:,i) = fourierspect2(ts(:,i), time_ms);
end
end
