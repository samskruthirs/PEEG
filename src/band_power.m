function [power, tc, bandNames] = band_power(x, fs, winSec, stepSec, bands)
%BAND_POWER Sliding-window EEG band power using the FFT (no toolboxes needed).
%   [power, tc, bandNames] = BAND_POWER(x, fs, winSec, stepSec, bands)
%
%   Inputs
%     x        EEG signal (vector)
%     fs       sampling rate in Hz
%     winSec   window length in seconds        (default 2)
%     stepSec  step between windows in seconds (default 0.25)
%     bands    struct array with fields name, lo, hi (Hz)
%              (default: delta, theta, alpha, beta)
%
%   Outputs
%     power      [nWindows x nBands] mean power spectral density per band
%     tc         window centre times in seconds
%     bandNames  cell array of band names

    if nargin < 3 || isempty(winSec),  winSec = 2;     end
    if nargin < 4 || isempty(stepSec), stepSec = 0.25; end
    if nargin < 5 || isempty(bands),   bands = default_bands(); end

    x = x(:) - mean(x);
    win  = round(winSec * fs);
    step = round(stepSec * fs);
    starts = 1:step:(numel(x) - win + 1);

    hannWin = 0.5 - 0.5 * cos(2*pi*(0:win-1)' / (win - 1));
    f = (0:win-1)' * fs / win;
    half = 1:floor(win/2);

    nB = numel(bands);
    power = zeros(numel(starts), nB);
    for k = 1:numel(starts)
        seg = x(starts(k):starts(k)+win-1) .* hannWin;
        P = abs(fft(seg)).^2 / (fs * sum(hannWin.^2));
        P = P(half);
        for b = 1:nB
            idx = f(half) >= bands(b).lo & f(half) < bands(b).hi;
            power(k, b) = mean(P(idx));
        end
    end

    tc = (starts' - 1 + win/2) / fs;
    bandNames = {bands.name};
end

function bands = default_bands()
    bands = struct('name', {'delta', 'theta', 'alpha', 'beta'}, ...
                   'lo',   {1,       4,       8,       13}, ...
                   'hi',   {4,       8,       13,      30});
end
