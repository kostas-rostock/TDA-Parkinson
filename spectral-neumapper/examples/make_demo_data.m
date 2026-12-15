%% MAKE_DEMO_DATA  Create synthetic time series so the pipeline runs without real data.
% Writes data/demo_A.mat and data/demo_B.mat, each with
%   ts      (6000 x 120)  sinusoids plus noise, one series per column
%   time_ms (6000 x 1)    time in milliseconds (1 kHz sampling)
% Condition A has three oscillation groups (6, 20, 45 Hz); condition B has two
% (10 and 30 Hz) plus broader frequency jitter.

root = fileparts(fileparts(mfilename('fullpath')));
if ~isfolder(fullfile(root,'data')), mkdir(fullfile(root,'data')); end
rng(1);
N = 6000; nSeries = 120;
time_ms = (0:N-1)';          % 1 ms steps
t = time_ms / 1000;          % seconds

make = @(freqs, jitter) build_series(t, nSeries, freqs, jitter);
ts = make([6 20 45], 0.5);   %#ok<NASGU>
save(fullfile(root,'data','demo_A.mat'), 'ts', 'time_ms');
ts = make([10 30], 1.5);     %#ok<NASGU>
save(fullfile(root,'data','demo_B.mat'), 'ts', 'time_ms');
fprintf('Demo data written to %s\n', fullfile(root,'data'));

function ts = build_series(t, nSeries, freqs, jitter)
ts = zeros(numel(t), nSeries);
for i = 1:nSeries
    f0  = freqs(mod(i-1, numel(freqs)) + 1) + jitter*randn;
    amp = 1 + 0.2*randn;
    ts(:,i) = amp*sin(2*pi*f0*t + 2*pi*rand) + 0.5*randn(numel(t),1);
end
end
