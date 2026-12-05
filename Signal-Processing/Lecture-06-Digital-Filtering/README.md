# Lecture 06 — Practical Digital Filtering

## Objective

This assignment investigates the design, application, and evaluation of digital filters for synthetic sensor measurements and audio signals contaminated with 50 Hz interference.

The experiments compare FIR and IIR low-pass filters, narrow and wide band-stop filters, zero-phase filtering, frequency responses, spectral measurements, and reconstruction errors.

## Development Environment

- MATLAB R2026b Update 3
- Signal Processing Toolbox
- Visual Studio Code
- macOS — Apple Silicon
- Git and GitHub

## Part A — Sensor Signal Filtering

### Experimental Parameters

| Parameter | Value |
| --- | ---: |
| Sampling frequency | 1000 Hz |
| Recording duration | 2 seconds |
| Number of samples | 2000 |
| Useful frequencies | 5 Hz and 12 Hz |
| Interference frequencies | 50 Hz and 137 Hz |
| Random noise standard deviation | 0.25 |
| Random seed | 7 |
| Low-pass cutoff | 20 Hz |

### Filter Designs

Two low-pass filters were implemented:

- FIR filter: order 60, containing 61 taps.
- Butterworth IIR filter: order 4.

Both filters were applied using `filtfilt()` to perform offline forward-backward filtering without introducing the usual phase delay.

### Time-Domain Comparison

![Sensor Time Comparison](results/sensor_time_comparison.png)

### Frequency Responses

![Frequency Responses](results/sensor_frequency_response.png)

The experiment compares both the single-pass filter responses and the effective forward-backward responses. Forward-backward filtering squares the magnitude response, increasing attenuation in decibels while cancelling phase distortion away from boundary effects.

### Frequency Spectrum

![Sensor Spectrum](results/sensor_spectrum.png)

The measured frequency component amplitudes were:

| Frequency | Noisy input | FIR output | IIR output |
| --- | ---: | ---: | ---: |
| 5 Hz | 0.999107 | 0.930344 | 0.998784 |
| 12 Hz | 0.349705 | 0.229844 | 0.343186 |
| 50 Hz | 0.345776 | 0.000416 | 0.001382 |
| 137 Hz | 0.204654 | 0.000128 | 0.000417 |

Both filters significantly reduced the unwanted 50 Hz and 137 Hz components.

However, the FIR filter also attenuated the useful 12 Hz component considerably. The Butterworth IIR filter preserved both useful frequency components more accurately.

### RMSE Evaluation

![RMSE Comparison](results/sensor_rmse.png)

| Method | RMSE | Error reduction |
| --- | ---: | ---: |
| Noisy input | 0.380117 | 0% |
| FIR | 0.105590 | 72.22% |
| IIR | 0.054774 | 85.59% |

The IIR filter achieved the lowest reconstruction error and was selected as the preferred filter for this sensor experiment.

RMSE measures the difference between the processed signal and the known clean reference. However, it cannot independently identify frequency-specific distortion, phase errors, or the importance of individual signal features.

### Boundary Effects

![Sensor Edge Effects](results/sensor_edge_effects.png)

Forward-backward filtering can introduce transient effects near the beginning and end of finite recordings. These regions should be considered when interpreting filtered measurements.

## Part B — Audio Hum Reduction

### Experimental Setup

The built-in MATLAB Handel recording was used as the clean reference. A controlled sinusoidal interference signal at 50 Hz with an amplitude of 0.15 was added.

Two Butterworth band-stop filters were investigated:

- Narrow stop band: 49–51 Hz.
- Wide stop band: 45–55 Hz.

Both filters were applied using `filtfilt()`.

### Audio Waveform Comparison

![Audio Waveform](results/audio_waveform.png)

### Audio Spectrum

![Audio Spectrum](results/audio_spectrum.png)

The power spectral density was calculated using Welch's method. The analysis focuses on the low-frequency region containing the added 50 Hz interference.

### Bandwidth Comparison

![Notch Bandwidth Comparison](results/notch_bandwidth_comparison.png)

The wider band-stop filter suppresses a larger range of frequencies around 50 Hz. This provides greater tolerance to frequency variations but may also remove useful neighboring audio components.

### Numerical Results

The amplitude of the 50 Hz component was estimated using sinusoidal least-squares fitting.

| Method | 50 Hz amplitude | RMSE | Attenuation |
| --- | ---: | ---: | ---: |
| Clean audio | 0.000382 | 0 | — |
| Hum-added audio | 0.150197 | 0.106065 | 0 dB |
| Narrow filter | 0.001025 | 0.005262 | 43.32 dB |
| Wide filter | 0.000243 | 0.003319 | 55.81 dB |

Both filters successfully reduced the measured 50 Hz component.

The wider filter achieved greater attenuation and a lower reconstruction error for this recording. Nevertheless, its effectiveness depends on the frequency content of the original audio.

The measured 50 Hz amplitude includes any natural audio content at that frequency, not only the artificially added interference.

### Listening Experiment

The clean, hum-added, narrow-filtered, and wide-filtered audio signals were played using the same playback gain to allow a fair comparison.

The numerical measurements demonstrate substantial hum reduction. Subjective listening observations should be considered separately from the numerical results.

## Engineering Questions

### 1. Why is a 20 Hz low-pass filter reasonable?

The wanted sensor signal contains components at 5 Hz and 12 Hz, while the interference occurs at 50 Hz and 137 Hz.

A 20 Hz cutoff provides separation between the useful signal and the unwanted higher-frequency components. This assumes that important sensor information is concentrated below the cutoff frequency.

### 2. Which filter gives the better result?

The fourth-order Butterworth IIR filter performed better for the sensor experiment.

It achieved an RMSE of 0.054774 compared with 0.105590 for the FIR filter.

It also preserved the 12 Hz component more accurately, retaining approximately 98.1% of its measured input amplitude, compared with approximately 65.7% for the FIR filter.

For audio, the wide band-stop filter achieved the lowest measured RMSE and the greatest 50 Hz attenuation.

### 3. How would the implementation change for live sensor filtering?

The `filtfilt()` function is unsuitable for ordinary real-time filtering because it requires access to future samples.

For live processing, a causal filter should be implemented using `filter()` with persistent filter states.

The fourth-order IIR filter requires fewer coefficients and generally less computation than the 61-tap FIR filter. Its nonlinear phase response and frequency-dependent delay must nevertheless be evaluated.

The causal symmetric FIR filter has a constant group delay of 30 samples, corresponding to 30 ms at a sampling frequency of 1000 Hz.

### 4. Why is a narrow band-stop appropriate for a steady 50 Hz hum?

A narrow band-stop filter removes frequencies around the interference while minimizing unnecessary attenuation of nearby useful audio components.

If the interference frequency drifts, a wider stop band or an adaptive notch filter could be used.

The bandwidth should be selected according to the expected frequency variation and the importance of neighboring audio frequencies.

### 5. What are the limitations and possible improvements?

The sensor experiment uses synthetic signals with known interference frequencies, while real sensor measurements may contain nonstationary noise, changing operating conditions, and unexpected frequency components.

A real measurement system should be evaluated using representative sensor recordings under different operating conditions.

Additional improvements could include testing multiple noise realizations, measuring processing latency, evaluating filter stability, and applying adaptive filtering where appropriate.

## Reproducing the Experiments

Run the following command from the assignment directory:

`matlab -batch "digital_filtering"`

The script generates PNG figures and CSV measurement files in the `results` directory.

Audio files are not included in this repository.

## Data Sources and AI Usage

The signal definitions and initial filter designs were provided in the official course assignment.

The Handel recording is a built-in MATLAB example dataset.

ChatGPT assisted with MATLAB syntax, figure formatting, numerical evaluation, filter comparison, and interpretation of the measured results.

All experiments were executed locally using MATLAB. The reported numerical results were obtained from the generated CSV files.

## Conclusion

The experiments demonstrate that digital filter selection requires a balance between interference suppression and useful signal preservation.

The Butterworth IIR filter provided the best reconstruction accuracy for the synthetic sensor signal, while the wider band-stop filter achieved better measured hum reduction for the selected audio recording.

These results demonstrate the importance of evaluating filters using both frequency-domain measurements and numerical reconstruction errors rather than relying solely on visual smoothness.
