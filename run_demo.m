%RUN_DEMO PEEG demo: synthetic EEG -> band power -> sound.
%   Run this script from the repository root. It creates:
%     results/eeg_overview.png   signal, spectrogram and band powers
%     results/peeg_demo.wav      the sonified EEG
%
%   To use your own data instead of synthetic EEG, replace the
%   "1. Signal" section with:  [eeg, fs] = load_eeg_csv('my_eeg.csv', 256);

clear; close all;
addpath('src');
if ~exist('results', 'dir'), mkdir('results'); end

%% 1. Signal
fs = 256;                                      % Hz
[eeg, t, eyesClosed] = generate_synthetic_eeg(fs, 60, 1);

%% 2. Band power over time
[power, tc, bandNames] = band_power(eeg, fs, 2, 0.25);

%% 3. Sonification
[audio, fsAudio] = sonify_band_power(power, tc, struct('speedup', 4));
audiowrite(fullfile('results', 'peeg_demo.wav'), audio, fsAudio);
fprintf('Wrote results/peeg_demo.wav (%.1f s of audio)\n', numel(audio) / fsAudio);

%% 4. Plots
fig = figure('Position', [100 100 900 700], 'Color', 'w');

subplot(3, 1, 1);
plot(t, eeg, 'k'); hold on;
yl = ylim;
shade = yl(1) + eyesClosed * (yl(2) - yl(1));   % top of axis when eyes closed, bottom otherwise
area(t, shade, yl(1), 'FaceColor', [0.8 0.9 1], 'EdgeColor', 'none');
ylim(yl);
plot(t, eeg, 'k');
xlabel('Time (s)'); ylabel('\muV');
title('Synthetic EEG (shaded: eyes closed)');

subplot(3, 1, 2);
win = 2 * fs; step = round(0.25 * fs);
starts = 1:step:(numel(eeg) - win + 1);
f = (0:win/2-1) * fs / win;
S = zeros(win/2, numel(starts));
h = 0.5 - 0.5 * cos(2*pi*(0:win-1)' / (win - 1));
for k = 1:numel(starts)
    X = abs(fft(eeg(starts(k):starts(k)+win-1) .* h)).^2;
    S(:, k) = X(1:win/2);
end
imagesc((starts + win/2) / fs, f, 10*log10(S + eps));
axis xy; ylim([0 35]); colorbar;
xlabel('Time (s)'); ylabel('Frequency (Hz)'); title('Spectrogram (dB)');

subplot(3, 1, 3);
plot(tc, 10*log10(power), 'LineWidth', 1.5);
legend(bandNames, 'Location', 'eastoutside');
xlabel('Time (s)'); ylabel('Power (dB)'); title('Band power');

print(fig, fullfile('results', 'eeg_overview.png'), '-dpng', '-r120');
fprintf('Wrote results/eeg_overview.png\n');

%% 5. Listen (comment out if you have no audio device)
% sound(audio, fsAudio);
