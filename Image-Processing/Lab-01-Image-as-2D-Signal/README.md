# Lab 01 — Image as a 2D Signal

This lab treats a grayscale image as a two-dimensional array of intensity samples. Its two questions are what happens when each pixel has fewer available brightness levels, and what happens when the same scene is measured at fewer positions.

## 0. Load and inspect

MATLAB loaded its bundled `peppers.png` as a 384 × 512 × 3 RGB array. The three channels describe the same 196,608 pixel positions. `rgb2gray` combined them into one 384 × 512 `uint8` image. Its intensities ran from 8 to 255, a range of 247. The central yellow pepper became one of the brightest areas, while the red pepper on the right became substantially darker.

![RGB peppers with a yellow pepper near the center and red peppers on the right](results/original_rgb.png)

![Grayscale conversion of the same scene](results/grayscale.png)

## 1. Quantization

The script rounds each pixel down to a multiple of the quantizer step. All three arrays still use one byte per pixel. Effective bit depth describes how many distinct output codes the quantizer permits; it does not change the array’s storage type.

| Effective depth | Step | Possible levels | Observed levels | Observed min–max |
|---|---:|---:|---:|---:|
| 8 bits | 1 | 256 | 248 | 8–255 |
| 6 bits | 4 | 64 | 62 | 8–252 |
| 4 bits | 16 | 16 | 16 | 0–240 |

![Three quantization depths with the same pepper-skin region enlarged below each image](results/quantization_comparison.png)

**Reflection 1 — How does bit depth affect visible banding?** In the enlarged crop, the original has a gradual transition into the horizontal highlight. The 6-bit crop looks similar at this scale. At 4 bits, adjacent shades merge into flat patches with visible boundaries around the highlight. Each output code now covers 16 consecutive input values, so a smooth gradient becomes a staircase.

## 2. Histogram and dynamic range

`mat2gray` linearly maps the observed endpoints 8 and 255 to 0 and 1. The table expresses its double-precision output in equivalent 0–255 units so the statistics and images share a scale. Black and white percentages count pixels at the two output endpoints. Each histogram contains 196,608 pixels in 256 bins.

| Image | Min–max | Range | Mean | Sample SD | Black (%) | White (%) |
|---|---:|---:|---:|---:|---:|---:|
| Original | 8–255 | 247 | 81.66 | 46.57 | 0.000 | 0.159 |
| Normalized | 0–255 | 255 | 76.05 | 48.08 | 0.007 | 0.159 |
| Contrast-stretched | 0–255 | 255 | 53.90 | 70.46 | 33.278 | 2.717 |

![Original and stretched histograms with common intensity and pixel-count axes](results/histogram_comparison.png)

![Original, normalized, and contrast-stretched images on the same display scale](results/contrast_enhancement.png)

**Reflection 2 — How does stretching affect the histogram and visible detail?** The specified `imadjust` maps input codes 51–204 across the full output range. Values at or below 51 become black, and those at or above 204 become white. This explains the large spike at zero and the smaller spike at 255. Midtone differences on the peppers are easier to distinguish, but folds in the dark backdrop and texture in the bright garlic lose detail. Linear normalization retains all 248 observed levels; the stretch leaves 154.

## 3. Gamma correction

For input intensity scaled to the interval 0–1, gamma correction raises each value to the power γ. Its slope changes with brightness, so equal input increments can produce different output increments. The measured mean rose from **81.66** to **124.44** at gamma 0.6 and fell to **47.25** at gamma 1.6. The lighter and darker backgrounds in the comparison show the same ordering.

![Original grayscale image, brightened gamma 0.6 image, and darkened gamma 1.6 image](results/gamma_comparison.png)

## 4. Spatial sampling and aliasing

A pixel samples the scene at a position on a grid. With the specified scale of 0.1, MATLAB rounded the output dimensions up to 39 × 52. This kept 2,028 of the original 196,608 pixel positions by count, a **98.969% reduction**. In the middle panel, the smaller grid is displayed at its size relative to the original. Nearest-neighbor enlargement restored the array to 384 × 512 by repeating sampled values. The large blocks are **pixelation**. The fine outlines of the stems are lost.

![Original image, reduced grid at relative size, and nearest-neighbor enlargement](results/spatial_sampling.png)

The supplementary experiment uses anti-aliased bicubic downsampling before the same nearest-neighbor enlargement. The filtered version has smoother transitions around the highlights. Both reconstructions show blocks. RMSE against the original was **24.65** intensity units for nearest sampling and **20.71** for anti-aliased sampling. These numbers measure pixel error for this scene. They do not measure perceived sharpness.

![Reconstructions from nearest and anti-aliased samples beside the original](results/antialiasing_comparison.png)

**Reflection 3 — Why does aggressive downsampling cause aliasing?** With a ten-pixel sample spacing, the spatial Nyquist limit is 0.05 cycles per original pixel along each axis. A finer repeating pattern can produce the same coarse-grid samples as a slower pattern. This false spatial frequency is **aliasing**. Low-pass filtering before sampling suppresses content above the new limit. Once two possible source patterns have produced the same samples, enlarging the array cannot tell which one was present.

## 5. Synthetic Moiré experiment

The generated 400 × 400 grating has frequencies of 0.195 cycles per pixel horizontally and 0.0025 vertically. The top-left panel shows a crop so the fine stripes are visible. Sampling every tenth pixel advances the horizontal phase by 1.95 cycles per sample, equivalent to −0.05; the vertical phase advances by 0.025 cycles. The resulting 40 × 40 grid shows two broad diagonal bands across a row. Its 2D FFT peak matches the predicted frequency pair (or its conjugate).

![Fine source stripes, broad diagonal aliases after sampling, and a nearly uniform anti-aliased result](results/moire_comparison.png)

Nearest-neighbor enlargement preserves those false bands. With anti-aliasing, the sampled grating is nearly gray: its intensity standard deviation falls from **90.01** to **2.06**. This controlled pattern makes aliases easy to identify. On a photograph, a blocky edge alone is insufficient evidence of a particular folded frequency.

## Reproduce the results

The lab was run on macOS on a MacBook Air M3 with MATLAB R2026b Update 3 and Image Processing Toolbox. From this assignment directory, run:

```bash
matlab -batch "image_as_2d_signal"
```

The [script](image_as_2d_signal.m) loads the installed example image, creates `results/`, checks the measurements, and exports nine figures at 300 DPI. If `peppers.png` is unavailable, it loads the bundled grayscale `cameraman.tif` and repeats its channel for the RGB display. The photograph-specific results above apply to `peppers.png`. The [metrics CSV](results/image_metrics.csv) contains full-precision values; reconstruction RMSE is populated only for the two enlarged photographs.

## AI assistance

ChatGPT assisted with organizing the lab and explaining the DSP concepts. Codex implemented the MATLAB script, ran the experiments, inspected the nine exported figures and measurements, and drafted this README from those outputs.

## Conclusion

Reducing intensity precision first showed up as bands in the pepper highlight. Reducing the spatial sample count removed fine detail and caused a predictable false pattern in the synthetic grating. Pre-filtering reduced that alias at the cost of suppressing detail the coarse grid could not represent.
