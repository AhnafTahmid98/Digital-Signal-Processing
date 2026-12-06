# Lab 07 — Traditional vs AI Gaussian Filters

The experiment asks how much Gaussian noise each filter removes from a grayscale photograph, and which details survive. The main comparison pairs a 5 × 5 adaptive Wiener filter with MATLAB’s pretrained DnCNN. Both receive exactly the same noisy image. The clean image is used only for evaluation and visual comparison.

![Original cameraman, noisy input, adaptive Wiener output and pretrained DnCNN output](results/traditional_vs_ai.png)

## Image and noise

MATLAB’s bundled `cameraman.tif` is a 256 × 256 grayscale image with 65,536 pixels. After `im2double`, its intensity range is 0.027451 to 0.992157. The primary run uses Twister seed 42 and `imnoise` with Gaussian mean zero, standard deviation 0.04 and variance 0.0016. The measured residual (noisy minus original) had mean **0.00025324**, sample standard deviation **0.03939997** and sample variance **0.00155236**. A finite draw can deviate from the requested distribution, and clipping to [0, 1] limits the excursions of dark and bright pixels.

![Original and Gaussian-corrupted grayscale reference on the same display scale](results/noise_comparison.png)

## Spatial and learned filtering

The **adaptive Wiener filter** estimates the mean and variance in each 5 × 5 neighborhood. It uses the supplied noise variance of 0.0016 to shrink the center pixel toward the local mean. Where local variation is comparable to noise, the mean dominates. Near strong boundaries, a larger share of the center pixel survives. A weak line or fine texture can still be averaged away.

![Noisy image beside the 5 by 5 Wiener result](results/wiener_filtering.png)

The three supplementary spatial filters illustrate different assumptions. The **3 × 3 mean** gives every neighbor equal weight. The **3 × 3 median** takes the middle ordered value, which can suppress isolated outliers and can also remove thin lines. The **3 × 3 Gaussian** assigns larger weights near the center with spatial sigma 0.7 pixels. Mean and Gaussian filtering replicate the border, and the median uses symmetric padding. These configurations were fixed before measurement and were not tuned separately on the reference.

**DnCNN** uses learned convolution kernels to estimate the noise residual from local patterns across successive layers. MATLAB subtracts the predicted residual from the input. The supplied network processes a single grayscale channel, with no training or fine-tuning in this lab. The noise distribution matters because the learned residual estimator can suppress genuine texture or miss unfamiliar noise. [MathWorks pretrained model](https://www.mathworks.com/help/images/ref/denoisingnetwork.html) · [MathWorks inference function](https://www.mathworks.com/help/images/ref/denoiseimage.html)

![Noisy image beside the pretrained DnCNN result](results/dncnn_filtering.png)

## Primary measurements

| Method | MSE | RMSE | PSNR (dB) | SSIM |
| --- | ---: | ---: | ---: | ---: |
| Noisy | 0.00155240 | 0.039400 | 28.090 | 0.63052 |
| Mean | 0.00269031 | 0.051868 | 25.702 | 0.78241 |
| Median | 0.00218899 | 0.046787 | 26.598 | 0.76563 |
| Gaussian | 0.00144530 | 0.038017 | 28.400 | 0.81900 |
| Wiener | 0.00062239 | 0.024948 | 32.059 | 0.88198 |
| DnCNN | 0.00057204 | 0.023917 | 32.426 | 0.89481 |

At sigma 0.04, DnCNN has the lowest MSE and RMSE and the highest PSNR and SSIM. Compared with Wiener it reduces squared error by **8.09%**, gains **0.366 dB**, and raises SSIM by **0.01283**. Relative to the noisy input, MSE falls **63.15%** for DnCNN and **59.91%** for Wiener. Two rankings illustrate the limits of any one metric. The mean filter improves SSIM over the noisy input even as MSE rises. It also scores above the median on SSIM despite having the larger squared error.

MSE is mean squared pixel error and RMSE is its square root, in normalized intensity units. For peak intensity 1, PSNR equals $-10\log_{10}(\mathrm{MSE})$ dB. Lower MSE therefore always gives higher PSNR on this comparison. SSIM also accounts for local luminance, contrast and structure, so its ranking can differ. None of the three describes every visually important feature. The [measurement CSV](results/denoising_metrics.csv) includes each method’s raw intensity range, improvement from the noisy baseline, and noise-generation parameters.

![Clean reference, noisy input and all five filter outputs](results/all_filters_comparison.png)

![Mean squared error, PSNR and SSIM with measured values](results/quality_metrics_comparison.png)

## Detail preservation and reconstruction error

Each row shows the same 48 × 48 pixels across methods. In the grass crop, DnCNN preserves the horizontal band but smooths much of the original mottled texture. Wiener leaves more of that texture together with visible grain. Both filters retain the dark diagonal tripod member and the adjacent bright vertical member. DnCNN gives the clearest separation between those members and the smooth background. In the sky crop both reduce grain, with fewer isolated speckles in the DnCNN output.

![Matched original, noisy, Wiener and DnCNN crops for grass, tripod and sky](results/detail_preservation.png)

Both error maps use output minus original. Red indicates an estimate that is too bright, blue an estimate that is too dark, and white zero error. Both maps show concentrated error around the camera body and across the grass. The DnCNN map has weaker traces along parts of the coat outline, while errors from fine grass texture remain evident. The raw DnCNN range was **−0.021188 to 0.999957**. Negative values were retained for quantitative evaluation.

![Signed Wiener and DnCNN reconstruction errors on one centered intensity scale](results/residual_comparison.png)

## Noise robustness

The supplementary runs use Twister seeds 41, 42 and 43 at noise standard deviations 0.02, 0.04 and 0.08 respectively. The middle point reuses the primary run. Each pair of filters receives the same realization, and Wiener receives the matching variance. DnCNN uses the same pretrained weights at all three levels.

| Noise SD | Noisy PSNR / SSIM | Wiener PSNR / SSIM | DnCNN PSNR / SSIM |
| ---: | ---: | ---: | ---: |
| 0.02 | 34.01 / 0.8399 | 36.94 / 0.9465 | 35.14 / 0.9348 |
| 0.04 | 28.09 / 0.6305 | 32.06 / 0.8820 | 32.43 / 0.8948 |
| 0.08 | 22.30 / 0.4035 | 27.66 / 0.7536 | 29.71 / 0.8384 |

At the lowest noise level, Wiener scored **1.80 dB above** DnCNN and also had lower MSE and higher SSIM. At the highest level, DnCNN scored **2.05 dB above** Wiener. These results cover one image and one realization per level. Some noise conditions may differ from those best represented by the pretrained network. Generalization to another camera, noise distribution, or image would need separate measurements.

![Measured MSE, PSNR and SSIM across three Gaussian noise levels](results/noise_level_comparison.png)

## Execution and computational cost

MATLAB R2026b Update 3 ran natively on the MacBook Air M3 CPU (macOS, MACA64). Image Processing, Deep Learning and Signal Processing Toolbox 26.2 were installed and licensed. The experiment uses the first two. MATLAB resolved all six requested functions and loaded the bundled `defaultDnCNN-B-Grayscale.mat` successfully. The loaded `dlnetwork` had **58 layers** and **668,225 trainable single-precision values** (about **2.55 MiB** of parameters alone). The input layer declares 50 × 50 × 1. Inference accepted the full 256 × 256 grayscale array, converted it internally to single precision, and returned a 256 × 256 double image.

In the recorded run, model loading took **2.142 s**. Five warmed calls on the same image took a median of **1.89 ms for Wiener** and **251.67 ms for DnCNN**. The DnCNN call was about 133 times slower on this CPU. These timings exclude model loading, plotting and file I/O. They describe this machine and image size.

Wiener computes local statistics with small neighborhoods. DnCNN applies many learned convolutions and stores both weights and intermediate feature maps. Deployment on a robot would require measuring latency, working memory and accuracy on that device with its actual camera noise.

## Reproduction and checks

Run the following command from this assignment directory on a MATLAB installation with Image Processing Toolbox, Deep Learning Toolbox, the bundled grayscale DnCNN weights and `cameraman.tif`.

```bash
matlab -batch "traditional_ai_denoising"
```

The [MATLAB script](traditional_ai_denoising.m) creates the results directory and exports nine 300-DPI figures. All photograph panels display [0, 1] at the original aspect ratio. Metrics use the raw output, including values outside the display interval. The script checks dimensions and finiteness, checks `immse` against mean squared pixel differences, and checks `psnr` against the peak-one formula. Timing fields apply only to the benchmarked methods. Blank or NaN timing fields indicate an unmeasured quantity.

Two complete MATLAB batch runs reproduced the numerical CSV fields, including the raw DnCNN range and all three noise-level comparisons. The repeat timing medians were 2.00 ms for Wiener and 313.85 ms for DnCNN, illustrating the run-to-run variation in wall-clock measurements. The nine 300-DPI PNGs reproduced pixel for pixel. Visual inspection covered all panels, signed error scales, chart labels, and crop alignment.

## AI assistance

ChatGPT and Codex assisted with the experiment design, MATLAB implementation, verification, and report. The pretrained DnCNN under evaluation generated the denoised pixels through local inference. MATLAB generated all measurements and figures.

## Conclusion

For this photograph at sigma 0.04, DnCNN offers a measurable but modest full-reference improvement over Wiener. The price on this CPU is about 250 ms of extra processing per image and visible smoothing of fine grass texture. Wiener also delivered the more accurate reconstruction at sigma 0.02. The choice depends on the noise level, acceptable detail loss and available inference time.
