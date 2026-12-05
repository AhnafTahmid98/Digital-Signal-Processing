# Lecture 02 — Sampling and Aliasing

## Objective

The purpose of this assignment was to investigate how sampling frequency affects the digital representation of an analog signal.

A 10 Hz sinusoidal signal was generated in MATLAB and sampled at five different frequencies. The experiment demonstrates the Nyquist Sampling Theorem, aliasing, sampling limitations, and the importance of selecting a suitable sampling frequency for engineering applications.

## Development Environment

- MATLAB R2026b
- Visual Studio Code
- macOS (Apple Silicon)
- Git and GitHub

## Original Signal

The original signal was generated using:

`x(t) = sin(2π × 10 × t)`

| Parameter | Value |
| --- | ---: |
| Signal frequency | 10 Hz |
| Amplitude | 1 |
| Duration | 1 second |
| Signal period | 0.1 seconds |
| Reference sampling frequency | 10,000 Hz |
| Reference samples | 10,001 |

A small time step of 0.0001 seconds was used to approximate a continuous-time signal.

![Original Signal](original_signal.png)

## Nyquist Analysis

According to the Nyquist Sampling Theorem, the sampling rate must be sufficiently high to capture the highest frequency component of a signal.

The theoretical Nyquist rate is:

`Fs = 2 × fmax`

For the original signal:

`Fs = 2 × 10 = 20 Hz`

Therefore, the theoretical Nyquist rate is 20 Hz. However, reliable reconstruction requires sampling above this boundary when the signal contains a component at exactly 10 Hz.

| Sampling frequency | Nyquist frequency | Sampling condition |
| --- | ---: | --- |
| 15 Hz | 7.5 Hz | Below Nyquist |
| 20 Hz | 10 Hz | Critical boundary |
| 25 Hz | 12.5 Hz | Above Nyquist |
| 50 Hz | 25 Hz | Above Nyquist |
| 100 Hz | 50 Hz | Above Nyquist |

Sampling exactly at the Nyquist rate is not recommended because it provides no margin for frequency variations or practical anti-aliasing filter requirements.

In this experiment, sampling the zero-phase 10 Hz sine wave at 20 Hz places every sample at a zero crossing, resulting in a loss of signal information.

## Results

### Sampling Summary

| Sampling rate | Sampling period | Samples per cycle | Total samples |
| --- | ---: | ---: | ---: |
| 15 Hz | 66.67 ms | 1.5 | 16 |
| 20 Hz | 50 ms | 2 | 21 |
| 25 Hz | 40 ms | 2.5 | 26 |
| 50 Hz | 20 ms | 5 | 51 |
| 100 Hz | 10 ms | 10 | 101 |

The total sample counts include both the starting and ending points of the one-second interval.

### Sampling at 15 Hz

![Sampling at 15 Hz](sampling_15Hz.png)

The sampling frequency is below the Nyquist rate. The original 10 Hz signal becomes indistinguishable from an appropriately phase-adjusted 5 Hz signal at the sampling instants.

The alias frequency is:

`f_alias = |10 − 15| = 5 Hz`

### Sampling at 20 Hz

![Sampling at 20 Hz](sampling_20Hz.png)

This sampling frequency is exactly at the Nyquist boundary. For the zero-phase sine wave used in this experiment:

`x[n] = sin(πn) = 0`

The sampled values are effectively zero, apart from floating-point rounding errors. Therefore, the original waveform cannot be uniquely recovered.

### Sampling at 25 Hz

![Sampling at 25 Hz](sampling_25Hz.png)

The sampling frequency exceeds the Nyquist rate. The ideal 10 Hz signal can theoretically be reconstructed, although the relatively small number of samples per cycle provides limited visual detail.

### Sampling at 50 Hz

![Sampling at 50 Hz](sampling_50Hz.png)

Five samples are obtained per signal cycle. This provides a clearer time-domain representation and additional margin above the Nyquist boundary.

### Sampling at 100 Hz

![Sampling at 100 Hz](sampling_100Hz.png)

Ten samples are obtained per cycle. Among the tested frequencies, this produces the densest time-domain representation, although it requires more data storage and processing.

## Aliasing Discussion

Aliasing occurs at 15 Hz because the sampling frequency is insufficient to represent the original 10 Hz signal uniquely. As a result, the sampled signal can appear to have a frequency of 5 Hz.

At 20 Hz, sampling occurs exactly at the Nyquist boundary. For the sine wave used in this experiment, every sample falls at a zero crossing, causing the sampled amplitude to become approximately zero.

The sampling frequencies of 25 Hz, 50 Hz, and 100 Hz are above the Nyquist rate and avoid aliasing for the ideal 10 Hz input.

For the simplified industrial condition monitoring scenario, I would recommend 100 Hz. It provides ten samples per cycle and greater margin for practical filtering while maintaining a relatively low data rate. This recommendation assumes that the relevant vibration frequencies are limited to approximately 10 Hz.

## Engineering Recommendation

A sampling frequency of 100 Hz is recommended for the signal investigated in this assignment.

Compared with sampling at 50 Hz, it provides twice as many samples per second and greater flexibility when designing an anti-aliasing filter.

For a real industrial condition monitoring system, the sampling rate must be selected according to the complete vibration frequency range, sensor bandwidth, fault detection requirements, and processing capacity.

An analog anti-aliasing filter should be applied before analog-to-digital conversion to reduce unwanted high-frequency components.

The recommended 100 Hz sampling rate is appropriate for this simplified experiment, but it should not be treated as a universal sampling rate for industrial vibration monitoring.

## AI Usage

### AI Tool Used

ChatGPT

### Prompt(s)

I provided the official assignment instructions and asked ChatGPT to guide me through generating a 10 Hz signal, investigating different sampling frequencies, and understanding the Nyquist theorem and aliasing.

### Summary of AI Response

ChatGPT suggested generating a high-resolution reference signal, using a loop to investigate the five sampling frequencies, and displaying the sampled values using stem plots.

It also explained the 5 Hz alias produced by sampling at 15 Hz and the zero-crossing problem associated with sampling at 20 Hz.

### What I Modified

With AI guidance, I used consistent plotting limits, a white figure background, descriptive axis labels, and high-resolution PNG exports.

The implementation was organized into a reusable loop instead of repeating the same plotting procedure for each sampling frequency.

### How I Verified the Results

I executed the MATLAB script locally and confirmed that the original signal and all five sampling figures were generated successfully.

I checked the theoretical Nyquist rate, sampling periods, samples per cycle, and expected alias frequency using mathematical calculations.

A separate student repository was consulted as study material. The submitted MATLAB figures were generated locally rather than copied from the reference repository.

## Running the MATLAB Script

Execute the following command from the assignment directory:

```bash
matlab -batch "sampling_aliasing"
```

The script generates all six PNG figures and prints the sampling characteristics in the terminal.

## Conclusion

This investigation demonstrates that selecting an appropriate sampling frequency is essential for reliable digital signal acquisition. Sampling below or exactly at the Nyquist boundary can result in ambiguity or loss of signal information, while higher sampling frequencies provide greater practical margin and improved time-domain visualization.
