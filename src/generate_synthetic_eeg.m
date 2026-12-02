function [eeg, t, labels] = generate_synthetic_eeg(fs, duration, seed)
%GENERATE_SYNTHETIC_EEG Create a single-channel synthetic EEG signal.
%   [eeg, t, labels] = GENERATE_SYNTHETIC_EEG(fs, duration, seed)
%
%   The signal mixes the classic EEG rhythms with 1/f background noise.
%   It alternates between "eyes open" (low alpha, more beta) and
%   "eyes closed" (strong alpha) segments of 10 s each, so the band
%   powers visibly change over time.
%
%   Inputs
%     fs        sampling rate in Hz            (default 256)
%     duration  length in seconds              (default 60)
%     seed      random seed for repeatability  (default 1)
%
%   Outputs
%     eeg     signal in microvolts (column vector)
%     t       time vector in seconds
%     labels  1 = eyes closed, 0 = eyes open (per sample)

    if nargin < 1 || isempty(fs),       fs = 256;     end
    if nargin < 2 || isempty(duration), duration = 60; end
    if nargin < 3 || isempty(seed),     seed = 1;     end

    rand('seed', seed); randn('seed', seed); %#ok<RAND> works in MATLAB and Octave

    n = round(fs * duration);
    t = (0:n-1)' / fs;

    % Eyes-open / eyes-closed blocks of 10 s
    labels = mod(floor(t / 10), 2) == 1;

    % Slowly varying amplitudes per rhythm (microvolts)
    smoothEnv = @(k) 0.5 + 0.5 * movavg(rand(n, 1), round(fs * k));

    delta = 20 * smoothEnv(4) .* sin(2*pi*2.0*t  + 2*pi*rand);
    theta = 10 * smoothEnv(3) .* sin(2*pi*6.0*t  + 2*pi*rand);
    alpha = (5 + 25 * labels) .* smoothEnv(1) .* sin(2*pi*10.0*t + 2*pi*rand);
    beta  = (8 - 4 * labels)  .* smoothEnv(1) .* sin(2*pi*20.0*t + 2*pi*rand);

    eeg = delta + theta + alpha + beta + pink_noise(n) * 5;
end

function y = movavg(x, w)
%MOVAVG Simple moving average with a window of w samples.
    w = max(1, w);
    y = filter(ones(w, 1) / w, 1, x);
    y = (y - min(y)) / (max(y) - min(y) + eps);
end

function y = pink_noise(n)
%PINK_NOISE Approximate 1/f noise by shaping white noise in the frequency domain.
    X = fft(randn(n, 1));
    f = (0:n-1)';
    f(f > n/2) = n - f(f > n/2);
    f(1) = 1;
    y = real(ifft(X ./ sqrt(f)));
    y = y / std(y);
end
