function [audio, fsAudio] = sonify_band_power(power, tc, opts)
%SONIFY_BAND_POWER Turn EEG band powers into sound.
%   [audio, fsAudio] = SONIFY_BAND_POWER(power, tc, opts)
%
%   Each EEG band is mapped to one audible tone. The loudness of each tone
%   follows the (normalised) power of its band over time, so a listener can
%   hear, for example, alpha rising when the eyes close.
%
%   Inputs
%     power  [nWindows x nBands] band powers (from band_power)
%     tc     window centre times in seconds
%     opts   optional struct:
%              .fsAudio    audio sampling rate      (default 22050)
%              .speedup    playback speed vs. EEG   (default 4)
%              .toneHz     tone per band            (default [220 330 440 660])
%
%   Outputs
%     audio    mono audio in [-1, 1]
%     fsAudio  audio sampling rate

    if nargin < 3, opts = struct(); end
    fsAudio = get_opt(opts, 'fsAudio', 22050);
    speedup = get_opt(opts, 'speedup', 4);
    toneHz  = get_opt(opts, 'toneHz', [220 330 440 660]);

    nB = size(power, 2);
    if numel(toneHz) < nB
        error('sonify_band_power:tones', 'Need one tone per band.');
    end

    % Log-scale and normalise each band to [0, 1] so all bands are audible
    p = log10(power + eps);
    p = (p - min(p, [], 1)) ./ (max(p, [], 1) - min(p, [], 1) + eps);

    durAudio = (tc(end) - tc(1)) / speedup;
    nA = round(durAudio * fsAudio);
    ta = (0:nA-1)' / fsAudio;
    tEeg = tc(1) + ta * speedup;            % map audio time back to EEG time

    audio = zeros(nA, 1);
    for b = 1:nB
        env = interp1(tc, p(:, b), tEeg, 'linear', 'extrap');
        env = max(0, min(1, env));
        audio = audio + env .* sin(2*pi*toneHz(b)*ta);
    end

    % Short fade in/out and normalisation to avoid clicks and clipping
    fade = min(nA, round(0.05 * fsAudio));
    ramp = linspace(0, 1, fade)';
    audio(1:fade) = audio(1:fade) .* ramp;
    audio(end-fade+1:end) = audio(end-fade+1:end) .* flipud(ramp);
    audio = 0.9 * audio / (max(abs(audio)) + eps);
end

function v = get_opt(s, name, default)
    if isfield(s, name), v = s.(name); else, v = default; end
end
