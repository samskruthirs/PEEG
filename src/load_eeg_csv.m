function [eeg, fs] = load_eeg_csv(filename, fs, channel)
%LOAD_EEG_CSV Load one EEG channel from a CSV file.
%   [eeg, fs] = LOAD_EEG_CSV(filename, fs, channel)
%
%   Use this to run the pipeline on real recordings (for example a channel
%   exported from a public PhysioNet dataset). The CSV should have one
%   column per channel and one row per sample, without a header.
%
%   Inputs
%     filename  path to the CSV file
%     fs        sampling rate in Hz of the recording
%     channel   column to use (default 1)

    if nargin < 3, channel = 1; end
    data = dlmread(filename, ',');
    if channel > size(data, 2)
        error('load_eeg_csv:channel', 'File has only %d column(s).', size(data, 2));
    end
    eeg = data(:, channel);
end
