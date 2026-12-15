function [ts, time_ms] = load_timeseries(cond, fs_hz)
% LOAD_TIMESERIES  Read one condition's time series and time vector.
%
% cond : struct with fields
%   file, variable        data file (.mat with the named variable, or .csv/.txt/.xlsx
%                         where 'variable' is ignored) holding a (samples x series) matrix
%   time_file, time_variable   optional; time stamps in MILLISECONDS. time_file
%                         defaults to cond.file. If time_variable is empty, the
%                         time axis is built from fs_hz.
% fs_hz : sampling rate in Hz (used only when no time variable is given)
%
% ts      : (nSamples, nSeries) one series per column
% time_ms : (nSamples,1) time in milliseconds

if nargin < 2, fs_hz = []; end

ts = read_matrix(cond.file, cond.variable);
ts = double(ts);

if ~isempty(cond.time_variable)
    tf = cond.time_file;
    if isempty(tf), tf = cond.file; end
    time_ms = double(read_matrix(tf, cond.time_variable));
    time_ms = time_ms(:);
    % auto-fix a transposed data matrix
    if numel(time_ms) ~= size(ts,1) && numel(time_ms) == size(ts,2)
        ts = ts.';
    end
elseif ~isempty(fs_hz)
    time_ms = (0:size(ts,1)-1)' * 1000 / fs_hz;
else
    error('load_timeseries:noTime', ...
        ['Condition "%s": give a time variable (cond.time_variable) or a ' ...
         'sampling rate (cfg.input.fs_hz).'], cond.name);
end

if size(ts,1) < size(ts,2)
    warning('load_timeseries:orientation', ...
        ['Condition "%s": data is %d x %d (fewer rows than columns). ' ...
         'Expected samples x series (one time series per column).'], ...
        cond.name, size(ts,1), size(ts,2));
end
end

function M = read_matrix(file, variable)
if ~isfile(file)
    error('load_timeseries:noFile', 'File not found: %s', file);
end
[~,~,ext] = fileparts(file);
switch lower(ext)
    case '.mat'
        S = load(file);
        if ~isfield(S, variable)
            error('load_timeseries:noVar', 'Variable "%s" not in %s. Available: %s', ...
                variable, file, strjoin(fieldnames(S)', ', '));
        end
        M = S.(variable);
    case {'.csv','.txt','.xlsx','.xls','.dat'}
        M = readmatrix(file);
    otherwise
        error('load_timeseries:ext', 'Unsupported file type: %s', ext);
end
end
