# Hearing and Seeing Aliasing

## Objective

The purpose of this experiment was to investigate how reducing the sampling frequency affects an audio signal and to understand how aliasing changes its frequency representation and perceived pitch.

## Experimental Setup

A 7 kHz sinusoidal audio signal was generated in MATLAB and downsampled without an anti-aliasing filter.

| Parameter | Value |
| --- | ---: |
| Original signal frequency | 7000 Hz |
| Original sampling frequency | 48000 Hz |
| Duration | 2 seconds |
| Amplitude | 0.20 |

The frequency spectra were calculated using the MATLAB `periodogram()` function.

## Nyquist Analysis

According to the Nyquist sampling principle, the theoretical Nyquist rate is twice the highest signal frequency.

`Fs = 2 × 7000 = 14000 Hz`

The theoretical Nyquist rate is therefore 14 kHz. Sampling above this rate allows the ideal 7 kHz signal to be represented without aliasing.

## Results

| Sampling frequency | Nyquist frequency | Expected spectral peak | Aliasing |
| --- | ---: | ---: | --- |
| 24 kHz | 12 kHz | 7 kHz | No |
| 16 kHz | 8 kHz | 7 kHz | No |
| 12 kHz | 6 kHz | 5 kHz | Yes |
| 8 kHz | 4 kHz | 1 kHz | Yes |

The measured spectral peak for the 24 kHz experiment was 7000.12 Hz. The small difference from 7000 Hz is consistent with the frequency resolution of the periodogram.

### Sampling at 24 kHz

![24 kHz Spectrum](sampling_24kHz.png)

The sampling frequency is sufficiently high to preserve the original 7 kHz frequency component.

### Sampling at 16 kHz

![16 kHz Spectrum](sampling_16kHz.png)

The Nyquist frequency is 8 kHz, which is higher than the original signal frequency. Aliasing is therefore not expected.

### Sampling at 12 kHz

![12 kHz Spectrum](sampling_12kHz.png)

The original frequency exceeds the Nyquist frequency of 6 kHz.

The resulting alias frequency is:

`f_alias = |12000 − 7000| = 5000 Hz`

### Sampling at 8 kHz

![8 kHz Spectrum](sampling_8kHz.png)

The Nyquist frequency is reduced to 4 kHz.

The resulting alias frequency is:

`f_alias = |8000 − 7000| = 1000 Hz`

## Questions and Answers

### 1. Which sampling frequencies represented the 7 kHz signal correctly?

The 24 kHz and 16 kHz sampling frequencies represented the original signal correctly because both exceed the theoretical Nyquist rate of 14 kHz.

### 2. When did the 7 kHz signal appear as another frequency?

Aliasing occurred when sampling at 12 kHz and 8 kHz. The corresponding theoretical alias frequencies were 5 kHz and 1 kHz.

### 3. What happened when the Nyquist frequency became lower than 7 kHz?

The original frequency could no longer be represented uniquely. It folded into a lower frequency within the available Nyquist range.

### 4. Did the aliased signal sound different?

The expected audible effect is a reduction in pitch. The 5 kHz aliased tone should sound lower than the original 7 kHz tone, while the 1 kHz tone should produce a much more noticeable difference.

### 5. Why can MATLAB not recover the original 7 kHz signal after aliasing?

After aliasing, different original frequencies can produce identical discrete-time samples. Without additional information about the original signal, MATLAB cannot uniquely determine which frequency generated those samples.

An anti-aliasing filter should therefore be applied before reducing the sampling frequency in practical signal processing systems.

## Implementation

The MATLAB implementation is based on the official assignment starter code, with additional functionality for spectral peak detection, numerical output and automatic PNG export.

ChatGPT assisted with these modifications and the explanation of the sampling results.

## Running the Experiment

Open `audio_aliasing.m` and set `fs_low` to one of the following values:

- 24000 Hz
- 16000 Hz
- 12000 Hz
- 8000 Hz

Execute the script after each change. The corresponding spectrum figure will be exported automatically.

Keep the audio playback volume low during the experiment.

## Conclusion

This experiment demonstrates how insufficient sampling can introduce frequency components that do not exist in the original analog signal. Selecting an appropriate sampling frequency and applying anti-aliasing filters are essential for reliable digital audio and signal processing.
