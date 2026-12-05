# Lecture 03 — Discrete-Time Signal Operations and Convolution

## Objective

The purpose of this assignment was to investigate basic discrete-time signal operations and understand how moving-average filters reduce noise through convolution.

The experiment compares amplitude scaling, signal delay, and two moving-average filters with different filter lengths.

## Development Environment

- MATLAB R2026b
- Visual Studio Code
- macOS (Apple Silicon)
- Git and GitHub

## Original Signal

The clean discrete-time signal was generated using:

`x[n] = sin(0.1πn)`

| Parameter | Value |
| --- | ---: |
| Number of samples | 101 |
| Sample range | 0–100 |
| Signal amplitude | 1 |
| Signal period | 20 samples |
| Noise standard deviation | 0.4 |
| Random seed | 1 |

Gaussian random noise was added to simulate a noisy sensor measurement. A fixed random seed was used to ensure reproducibility.

![Clean and Noisy Signals](clean_vs_noisy.png)

## Task 1 — Amplitude Scaling

The noisy signal was multiplied by a scaling factor of 2.

`scaled = 2 × measured`

![Amplitude Scaling](signal_operations.png)

The operation doubles every sample value without changing the sample positions or the frequency components of the signal.

## Task 2 — Signal Delay

The noisy signal was delayed by inserting five zeros before the original samples.

![Signal Delay](signal_delay.png)

The signal moves five samples to the right while preserving its original shape. The total signal length increases from 101 to 106 samples.

## Task 3 — Five-Point Moving-Average Filter

A five-point moving-average filter was created using:

`h5 = ones(1,5)/5`

The noisy signal was filtered using MATLAB's convolution function:

`filtered5 = conv(measured,h5,'same')`

![Noise Filtering](noise_filtering.png)

The filter averages neighboring samples to reduce rapid random fluctuations.

## Task 4 — Filter Length Comparison

A second moving-average filter containing 15 coefficients was created and compared with the five-point filter.

![Filter Comparison](filter_comparison.png)

### Theoretical Filter Characteristics

| Property | 5-point filter | 15-point filter |
| --- | ---: | ---: |
| Filter length | 5 | 15 |
| Coefficient value | 0.2 | 0.0667 |
| Amplitude retained at the signal frequency | 90.4% | 30.1% |
| Amplitude attenuation | 9.6% | 69.9% |

These theoretical amplitude values describe the filter response to the sinusoidal component away from signal boundaries.

The MATLAB script also calculates RMSE and signal-to-error ratios to evaluate the combined effects of noise and signal distortion.

## Questions and Answers

### 1. Which operation changed the signal amplitude?

Amplitude scaling changed the signal amplitude. Multiplying the noisy signal by two doubled its sample values without changing its frequency or sample positions.

### 2. How did the five-sample delay change the signal?

The delay shifted the waveform five samples to the right. Its original shape and amplitude remained unchanged. Inserting five zeros increased the signal length to 106 samples.

### 3. What does the impulse response h[n] represent?

The impulse response describes how a linear time-invariant system responds to a unit impulse. In a moving-average filter, it contains the coefficients used to calculate the weighted average of neighboring samples.

### 4. How did convolution change the noisy signal?

Convolution combined the noisy signal with the filter coefficients. Averaging neighboring samples reduces rapid fluctuations and produces a smoother waveform.

### 5. What differences did you observe between the 5-point and 15-point filters?

The five-point filter is expected to preserve the original sinusoidal waveform more effectively. The fifteen-point filter provides stronger smoothing but significantly reduces the amplitude of the useful signal.

### 6. Which filter removed more noise?

The fifteen-point filter provides greater theoretical reduction of independent white noise because it averages more samples. However, stronger noise reduction does not necessarily mean better overall signal quality.

### 7. Did the longer filter remove or distort useful signal information?

The longer filter substantially attenuates the useful sinusoidal component. Its theoretical amplitude response is approximately 0.301, meaning that only about 30% of the original sinusoidal amplitude is retained away from the signal boundaries.

### 8. Which filter would you recommend for this signal?

I would recommend the five-point moving-average filter because it provides a better theoretical balance between noise reduction and preservation of the original waveform.

The signal period is 20 samples. A fifteen-point averaging window covers most of this period, causing considerable amplitude attenuation.

The five-point filter retains approximately 90% of the useful signal amplitude, making it more suitable for this particular signal.

### 9. Give one real engineering application for moving-average filtering

Moving-average filtering can be used in robotics to smooth noisy distance sensor measurements. Reducing random fluctuations can help prevent unstable control decisions. However, the filter length must be selected carefully to avoid suppressing important changes in the measured distance or introducing excessive delay.

## AI Usage

**Tool used:** ChatGPT

**How I used it:**

ChatGPT assisted with understanding amplitude scaling, signal delay, convolution, moving-average filtering, MATLAB plotting, and numerical performance evaluation.

**What I verified or changed:**

The MATLAB implementation was executed locally. The script includes automatic checks for amplitude scaling, signal delay, and filtered signal lengths.

Additional numerical measurements were included to compare the filters. A separate student repository was available as study material, while the implementation and figures were generated locally.

## Running the MATLAB Script

From the assignment directory, execute:

```bash
matlab -batch "discrete_time_convolution"
```

The script generates five PNG figures and prints numerical verification results.

## Conclusion

This assignment demonstrates that moving-average filtering can reduce noise but may also attenuate useful signal information. Selecting an appropriate filter length requires balancing noise reduction, waveform preservation, and system requirements.
