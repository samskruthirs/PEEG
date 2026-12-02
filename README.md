# PEEG: Phono-Electroencephalogram (EEG sonification)

Turn EEG rhythms into sound, so changes in brain activity can be **heard** as well as seen.

> **Note:** This is a 2026 re-implementation of my B.Eng. project *Phono Electroencephalogram (PEEG)*
> (B.M.S. College of Engineering, Bangalore). The original system used Arduino-based EEG acquisition
> and MATLAB. The original code was not preserved, so I rebuilt the signal-processing and sonification
> pipeline from scratch in MATLAB. It runs on synthetic EEG out of the box and on real recordings via CSV.

![EEG overview](results/eeg_overview.png)

## How it works

```
EEG signal ──► sliding-window FFT ──► band power ──► one tone per band ──► audio (.wav)
              (2 s Hann window)      δ θ α β        loudness = band power
```

| Band  | Range (Hz) | Tone (Hz) |
|-------|-----------|-----------|
| Delta | 1–4       | 220       |
| Theta | 4–8       | 330       |
| Alpha | 8–13      | 440       |
| Beta  | 13–30     | 660       |

Band powers are log-scaled and normalised per band, then each tone's loudness follows its band over
time. In the demo you can hear the 440 Hz (alpha) tone rise whenever the synthetic subject "closes
their eyes", a well-known EEG effect.

## Quick start

Requires MATLAB (R2019b or newer). No toolboxes needed.

```matlab
cd peeg-eeg-sonification
run_demo
```

This writes `results/eeg_overview.png` and `results/peeg_demo.wav`.

### Use your own EEG

Export one channel as CSV (one sample per row) and replace the signal section in `run_demo.m`:

```matlab
[eeg, fs] = load_eeg_csv('my_eeg.csv', 256);   % 256 = sampling rate of the recording
```

Public EEG datasets are available on [PhysioNet](https://physionet.org/).

## Files

| File | Purpose |
|------|---------|
| `run_demo.m` | End-to-end demo: signal, band power, sound, figures |
| `src/generate_synthetic_eeg.m` | Synthetic EEG with eyes-open / eyes-closed blocks and 1/f noise |
| `src/band_power.m` | Sliding-window FFT band power (no toolboxes) |
| `src/sonify_band_power.m` | Maps band powers to tones and writes audio |
| `src/load_eeg_csv.m` | Loads a real EEG channel from CSV |

## Limitations

- The synthetic EEG is a simplified model (sinusoidal rhythms plus noise), not a physiological simulation.
- Single channel only; no artefact removal (eye blinks, muscle) in this version.
- Not a medical device and not intended for diagnosis.

## Ideas for next steps

- Multi-channel sonification (stereo panning by electrode position)
- Artefact rejection before band power
- Real-time mode with a live EEG stream

## License

MIT
