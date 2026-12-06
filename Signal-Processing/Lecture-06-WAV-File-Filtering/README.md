# Lecture 06 — In-Class WAV File Filtering

The objective was to identify a steady tone in a WAV recording, remove it with a narrow band-stop filter, and measure how much of the tone remained.

## Recording and inspection

The input is a controlled test recording. A 3500 Hz sine wave with amplitude 0.08 was added to MATLAB’s built-in Handel recording before normalization. “Original” in the figures means this WAV with the interference added. The script reads it with `audioread`.

| Property | Measured value |
| --- | ---: |
| Sampling frequency | 8192 Hz |
| Channels | 1 (mono) |
| Samples | 73,113 |
| Duration | 8.925 s |
| Encoding | 16-bit PCM |

The waveform shows the amplitude rising around 0.25 s. The spectrogram identifies the unwanted component more clearly: a horizontal line at 3500 Hz persists while the musical components vary over time.

![First half-second of the input waveform](results/original_waveform.png)

![Input spectrogram with a persistent line at 3500 Hz](results/original_spectrogram.png)

## Filter design and comparison

The Butterworth band-stop filter targets 3450–3550 Hz. Both edges are below the 4096 Hz Nyquist frequency. The narrow stop band targets the tone while retaining frequencies on either side. The design order parameter in `butter` is 2, which produces a fourth-order band-stop filter. Applying it forward and backward with `filtfilt` gives zero phase shift and squares the single-pass magnitude response.

![Original and filtered waveforms above their corresponding spectrograms](results/filtering_comparison.png)

Both waveforms use the same time and amplitude limits. Both spectrograms use the same 0–4000 Hz frequency axis and 80 dB color range. The bright line in the original becomes a dark band around 3500 Hz after filtering. The playback comparison also uses the same gain for both signals.

## Measurement and interpretation

A least-squares fit over the full recording estimates the sine and cosine coefficients at 3500 Hz along with a constant offset. The tone amplitude is the square root of the sum of the two squared sinusoidal coefficients. Attenuation is `20*log10(amplitudeBefore/amplitudeAfter)`, measured before scaling the filtered samples for WAV export.

| Measurement | Result |
| --- | ---: |
| Original 3500 Hz amplitude | 0.0798594754642606 |
| Filtered 3500 Hz amplitude | 0.00001811582872298 |
| Attenuation | 72.885364946973 dB |

The [measured values](results/filter_metrics.csv) confirm suppression of the steady tone. The fit includes any musical content at exactly 3500 Hz. The filter also attenuates useful harmonics within and near its stop band. A single-tone measurement cannot establish overall fidelity, and no subjective listening assessment was recorded.

## Reproduce the experiment

Tested with MATLAB R2026b Update 3 and Signal Processing Toolbox on a MacBook Air M3 running macOS. The script was edited in Visual Studio Code. Start MATLAB in this assignment directory with an audio output device available. Run this block to generate the local input and execute the assignment:

```matlab
if ~isfolder('input')
    mkdir('input');
end
d = load('handel.mat');
music = d.y(:);
t = (0:numel(music)-1)' / d.Fs;
mix = music + 0.08*sin(2*pi*3500*t);
mix = mix / max(1, max(abs(mix)));
audiowrite(fullfile('input', 'recording.wav'), mix, d.Fs, 'BitsPerSample', 16);
wav_filtering
```

For subsequent runs, use `matlab -batch "wav_filtering"` from the assignment directory. The script writes the figures and CSV to `results/` and the filtered audio to `input/filtered.wav`. Both WAV recordings stay local.

## AI assistance

ChatGPT assisted with the MATLAB workflow and interpretation of the filter measurements. Codex edited and ran the script, checked the exported figures and measurements, verified input regeneration, and helped prepare this README.

## Conclusion

The band-stop filter reduced the fitted 3500 Hz tone by 72.89 dB in this recording. The before-and-after spectrogram shows where that improvement occurs and which nearby musical frequencies are also affected.
