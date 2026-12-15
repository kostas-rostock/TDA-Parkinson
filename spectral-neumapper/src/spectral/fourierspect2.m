function [C, faxis] = fourierspect2(x, t)
% FOURIERSPECT2  Smoothed one-sided power spectrum of a single time series.
%
% Inputs:
%   x : (N,1) time series
%   t : (N,1) time stamps in MILLISECONDS (only the sampling interval
%       t(2)-t(1) is used, so sampling is assumed to be uniform)
%
% Outputs:
%   C     : (floor(N/2)+1,1) Gaussian-smoothed power spectrum
%   faxis : (1,floor(N/2)+1) frequency axis in Hz (0 ... Nyquist)
%
% Notes:
%   The mean is removed before the FFT. Smoothing is smoothdata(...,'gaussian',15).
%   faxis is built as (0:nf-1)*df, which is numerically identical to the
%   earlier (0:df:fNQ) but always has exactly the same length as the spectrum.

x  = x(:);
dt = (t(2) - t(1)) / 1000;      % sampling interval in seconds
N  = length(x);
T  = N * dt;                    % total duration in seconds

xf  = fft(x - mean(x));
Sxx = 2 * dt^2 / T * (xf .* conj(xf));

nf  = floor(N/2) + 1;           % keep non-negative frequencies only
Sxx = Sxx(1:nf);
df  = 1 / T;
faxis = (0:nf-1) * df;

C = smoothdata(Sxx, 'gaussian', 15);
end
