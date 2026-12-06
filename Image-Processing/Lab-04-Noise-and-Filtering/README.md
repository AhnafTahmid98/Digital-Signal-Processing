# Lab 04 — Image noise and filtering

Which 3 × 3 filter best reconstructs a known clean image? For the two noise realizations tested here, the uniform mean gave the lowest error for Gaussian noise, while the median gave the lowest error for salt-and-pepper noise. The difference is visible in the crop of a dark pepper stem against a bright pepper.

## 0. Clean reference

MATLAB loaded its bundled `peppers.png`, converted the RGB image to grayscale with `rgb2gray`, and scaled it to `double` with `im2double`. The 384 × 512 reference contains 196,608 finite intensities from 0.031373 to 1. Its mean is 0.320233 and its sample standard deviation is 0.182646. All photographic panels use the same [0, 1] display range.

![Clean grayscale peppers used as the reference for every error calculation](results/original_grayscale.png)

## 1. Noise models

The script sets `rng(42,'twister')` once, then generates Gaussian noise followed by salt-and-pepper noise. Every filter receives the same realization within each experiment. Gaussian noise adds a perturbation with nominal mean 0, variance 0.01 and standard deviation 0.1. Salt-and-pepper noise instead selects pixels at random with density 0.05 and replaces them with black or white.

| Realized residual (noisy minus clean) | Mean | Population variance | Population SD | Min to max | Pixels changed |
|---|---:|---:|---:|---:|---:|
| Gaussian | +0.000542 | 0.009589 | 0.097921 | −0.43461 to +0.45840 | 196,441 (99.915%) |
| Salt and pepper | +0.008938 | 0.015685 | 0.125240 | −1 to +0.96863 | 9,768 (4.968%) |

The Gaussian residual is distributed across the image. Its observed variance reflects both finite sampling and clipping by `imnoise` at 0 and 1. For the impulse model, 4,874 pixels changed to black and 4,894 to white. The 5% parameter is a selection probability. The changed-pixel count measures the realized differences and excludes replacements that already matched the endpoint.

![Full images and identical enlarged crops for clean, Gaussian-noisy and impulse-noisy inputs](results/noise_comparison.png)

![Signed residuals on a common scale from minus one to one; mid-gray indicates no change](results/noise_residuals.png)

## 2. Measuring reconstruction error

For clean intensities $I$, output $Y$, and $n$ pixels, define $e=Y-I$. The script measures

$$
\mathrm{MSE}=\frac{1}{n}\sum e^2,\qquad
\mathrm{RMSE}=\sqrt{\mathrm{MSE}},\qquad
\mathrm{SNR}=10\log_{10}\frac{\sum I^2}{\sum e^2},\qquad
\mathrm{PSNR}=10\log_{10}\frac{1^2}{\mathrm{MSE}}.
$$

RMSE is in normalized intensity units. SNR uses the actual reference energy, while PSNR uses a peak intensity of 1. Lower MSE and higher SNR or PSNR mean closer pixel-level agreement with this reference. Comparing the reference to itself gives zero error and infinite SNR and PSNR. The script checks this case and compares manual MSE and PSNR against MATLAB’s `immse` and `psnr`.

## 3. Linear filtering

The mean filter weights all nine pixels by 1/9. The Gaussian kernel has the same 3 × 3 support and σ = 0.7 pixels but gives the center more weight. Both kernels sum to 1 and both use replicated borders. As linear weighted sums, they reduce distributed fluctuations. An isolated black or white pixel also contributes to several neighboring outputs, explaining the patches visible after averaging the salt-and-pepper image.

![Both noisy inputs beside the mean-filtered and Gaussian-filtered outputs](results/linear_filtering.png)

## 4. Median filtering and boundary handling

The median takes the fifth-ranked value in a nine-pixel neighborhood. An isolated extreme typically falls at one end of the ranking and contributes nothing to the selected value. Unlike a linear average, the selected pixel depends on the ordering of the input intensities.

![Mean and median outputs for salt-and-pepper noise above the corresponding Gaussian-noise outputs](results/median_filtering.png)

The teacher’s `medfilt2` calls use zero padding. The supplementary median uses symmetric padding. At radius one, reflection repeats the nearest border pixel, and an explicit replicate-pad/filter/crop check gave the identical result. Switching from zero to symmetric padding changed 1,785 outer-ring pixels for Gaussian noise and 1,213 for salt and pepper. The largest differences were 0.42097 and 0.40000. All interior outputs matched exactly.

![Gaussian-noise experiment with clean reference, noisy input and four filtered outputs](results/gaussian_noise_filter_comparison.png)

![Salt-and-pepper experiment with clean reference, noisy input and four filtered outputs](results/salt_pepper_filter_comparison.png)

## 5. Filter performance

Improvements are relative to the noisy input in the same experiment. SNR and PSNR gain the same number of dB because both reference numerators are fixed and only the error energy changes.

| Noise | Method | MSE | RMSE | SNR (dB) | PSNR (dB) | MSE reduction | SNR / PSNR gain (dB) |
|---|---|---:|---:|---:|---:|---:|---:|
| Gaussian | Noisy input | 0.009589 | 0.09792 | 11.51 | 20.18 | 0% | 0 |
| Gaussian | Mean | 0.001271 | 0.03564 | 20.29 | 28.96 | 86.75% | 8.78 |
| Gaussian | Gaussian | 0.001840 | 0.04290 | 18.68 | 27.35 | 80.81% | 7.17 |
| Gaussian | Median, zero | 0.001873 | 0.04327 | 18.61 | 27.28 | 80.47% | 7.09 |
| Gaussian | Median, symmetric | 0.001836 | 0.04285 | 18.69 | 27.36 | 80.85% | 7.18 |
| Salt and pepper | Noisy input | 0.015765 | 0.12556 | 9.36 | 18.02 | 0% | 0 |
| Salt and pepper | Mean | 0.002111 | 0.04595 | 18.09 | 26.75 | 86.61% | 8.73 |
| Salt and pepper | Gaussian | 0.003109 | 0.05576 | 16.41 | 25.07 | 80.28% | 7.05 |
| Salt and pepper | Median, zero | 0.000125 | 0.01118 | 30.37 | 39.03 | 99.21% | 21.01 |
| Salt and pepper | Median, symmetric | 0.000119 | 0.01090 | 30.59 | 39.25 | 99.25% | 21.23 |

![Grouped bars comparing the two noise experiments on common axes for each metric](results/quality_metrics_comparison.png)

### 5A. What happens at a pepper edge?

The crop uses MATLAB rows 175–222 and columns 194–257. In the salt-and-pepper row, isolated impulses become small patches after averaging, while the median keeps the curved pepper boundary distinct. Small highlights on the stem also change. The crop measurement compares forward horizontal and vertical differences with the **clean** gradients. Noise itself produces sharp changes, so high gradient energy alone is ambiguous.

| Gradient-vector RMSE (intensity/pixel) | Noisy | Mean | Gaussian | Median, zero |
|---|---:|---:|---:|---:|
| Gaussian noise | 0.19977 | 0.05433 | 0.06189 | 0.06780 |
| Salt and pepper | 0.24048 | 0.05999 | 0.07257 | 0.02891 |

![Identical stem and pepper boundary crops for both noise types and the three original filters](results/edge_preservation.png)

## 6. Reflection questions

1. **Which noise is best removed by the median filter, and why?** Salt-and-pepper noise in this experiment. Most neighborhoods still contain a majority of ordinary pixels, so the middle-ranked value rejects isolated extremes. With the teacher’s padding, median filtering reduced impulse-noise MSE by 99.21%, versus 80.47% for Gaussian noise. A narrow bright feature can also be outnumbered and removed.
2. **Why does linear filtering blur edges?** When a window straddles the dark stem and bright pepper, values on both sides enter the same weighted sum. The output near the boundary moves toward an intermediate intensity. Gaussian weighting reduces the contribution of distant neighbors, but the kernel still mixes across the edge. For Gaussian noise here, the uniform mean’s extra smoothing paid off in lower overall error.
3. **How could an adaptive filter preserve detail?** A local Wiener-style filter could smooth nearly uniform regions more strongly when their variance is close to the estimated noise variance. A bilateral filter could also downweight neighbors whose intensities differ sharply from the center, reducing mixing across edges. For isolated impulses, an adaptive median could expand its window only when the current neighborhood still appears corrupted. These are design proposals, outside the measured comparisons.

## Reproduction and limitations

Run from this assignment directory with MATLAB and Image Processing Toolbox installed:

~~~bash
matlab -batch "noise_filtering"
~~~

The [MATLAB script](noise_filtering.m) loads the installed example, creates `results/`, checks image sizes, values, metrics, and padding, and exports nine figures at 300 DPI. The [metrics CSV](results/noise_metrics.csv) contains the full-precision measurements. Tested on macOS, MacBook Air M3, MATLAB R2026b Update 3. One image, one seed and fixed 3 × 3 windows limit how far the rankings generalize. Neither full-image error nor the single edge crop establishes perceived quality on other scenes.

**AI assistance.** ChatGPT assisted with organizing the experiment and explaining the DSP concepts. Codex implemented and ran the MATLAB script, inspected the generated figures and measurements, and prepared this write-up from those outputs.

**Conclusion.** With these parameters, averaging gave the closest reconstruction for distributed Gaussian noise. Ranking the neighbors was more effective for sparse impulse corruption. Matching the padding improved the median’s full-image metrics slightly without changing the interior pixels.
