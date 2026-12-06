# Lab 06 — Image Enhancement and Edge Extraction for Robotic Vision

## Objective and photograph

How much of a drone workbench can an edge detector recover from a single photograph? The controller sits beside a dark laptop on a light bench. Its silhouette is a strong intensity boundary, while its buttons, the laptop keys, and the small hardware behind the controller occupy fewer pixels. This project tests how the same preprocessing affects features at those different scales.

Ahnaf Tahmid supplied the original photograph, `drone.jpeg`, and approved public sharing of the photograph and derived figures. The lab copy has the same decoded pixels as the original with ancillary metadata removed. The scene shows a drone workbench photographed from outside the aircraft. [Input photograph](input/robot_vision.jpg) · [Source credit](input/source.txt)

## Pipeline

```text
Photograph → grayscale → 3 × 3 median → fixed contrast stretch
                                          ├── Canny → binary edges and overlay
                                          └── centered FFT → low-pass mask → inverse FFT
```

1. **Grayscale.** For RGB input, MATLAB applies `rgb2gray` and scales the result with `im2double`. Grayscale input uses the same intensity conversion. All subsequent spatial operations use one double-precision sample per pixel. Boundaries distinguished primarily by color can disappear during this conversion.
2. **Median.** The middle of nine ordered samples replaces each pixel. This nonlinear operation resists an isolated impulse surrounded by similar neighbors. It can also erase a narrow line. The assigned `medfilt2(I,[3 3])` uses zero padding, which can darken bright corners. The detail panels use identical coordinates centered on a strong interior transition, marked on the full input.
3. **Contrast.** The assigned `imadjust` maps [0.2, 0.8] linearly onto [0, 1], a slope of about 1.67. Intensities at or below 0.2 become black, and those at or above 0.8 become white. This increases separation within the interval while discarding differences in the tails. The shared histogram bins and clipping percentages reveal the cost for the selected exposure.
4. **Canny.** Gaussian smoothing precedes gradient estimation. Non-maximum suppression thins candidate boundaries along the gradient direction. Hysteresis retains weak responses above the low threshold (0.10) when connected to strong responses selected by the high threshold (0.25). The script applies the same thresholds to the original, median, and enhanced images. Abrupt structural transitions contain high spatial frequencies, as can texture and noise. The overlay locates the responses on the same pixel grid as the enhanced photograph.
5. **Frequency filtering.** A centered 2D FFT expresses the enhanced image as spatial-frequency components. The ideal circular mask passes bins at radius strictly below 60 and sets the rest to zero. The centered coordinates include the correct DC bin for both odd and even image sizes. The convolution theorem makes frequency multiplication equivalent to circular spatial convolution on this unpadded frame. Opposite borders therefore interact. The abrupt cutoff can introduce oscillations near a sharp transition. A radius in DFT bins also depends on image dimensions.
6. **Supplementary Gaussian filter.** Its amplitude gain at radius $r$ is $2^{-(r/60)^2/2}$. It passes DC, reaches $1/\sqrt{2}$ at 60 bins, and continues attenuating beyond that radius. The ideal mask already reaches zero at 60. The smooth roll-off can reduce ringing at the expense of attenuating some structure inside the ideal passband. Both comparisons use the same crop and display limits.

## Experimental results

![Full pipeline from grayscale input to Canny contours and the ideal low-pass reconstruction](results/integrated_pipeline.png)

### Spatial filtering and contrast

The 8-bit RGB image has 2,048 rows and 1,152 columns. Conversion yields 2,359,296 finite grayscale intensities spanning [0, 1]. In grayscale the controller loses its distinctive green color, but the sticks and buttons still contrast with its housing.

![RGB workbench photograph beside its grayscale conversion](results/original_image.png)

| Stage | Minimum | Maximum | Range | Mean | Sample SD | Gradient energy |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Original | 0 | 1 | 1 | 0.503161 | 0.309653 | 0.00097244 |
| Median | 0 | 0.996078 | 0.996078 | 0.503112 | 0.309360 | 0.00081070 |
| Enhanced | 0 | 1 | 1 | 0.507585 | 0.420284 | 0.00184682 |

The median changed the input by **0.007339 RMSE** and reduced gradient energy by **16.63%**. The enlarged crop near the laptop's left bezel shows a small label and screen markings softened while the diagonal bezel stays distinct. The small RMSE and stable mean describe a modest overall change. There is no clean reference for measuring how much noise the median removed.

![Same laptop bezel and small label before and after the median](results/denoising_comparison.png)

The assigned stretch drives **29.61%** of pixels to black and **23.63%** to white. The proportion strictly outside [0.2, 0.8] before remapping is **52.62%**. Input values equal to the limits also reach black or white. The two large histogram peaks correspond to visible loss of tonal detail in the dark sleeve and the bright tabletop. The standard deviation rises from **0.3094 to 0.4203**, even as those regions flatten.

![Median output and contrast stretch on the same display scale](results/contrast_enhancement.png)

![Common-bin histograms with large enhanced peaks at black and white](results/histogram_comparison.png)

### Structural edges

| Input to Canny | Edge pixels | Coverage | 8-connected components |
| --- | ---: | ---: | ---: |
| Original grayscale | 56,043 | 2.375% | 520 |
| Median | 44,498 | 1.886% | 331 |
| Enhanced | 52,404 | 2.221% | 467 |

The controller and phone outlines persist across all three maps. Median filtering removes many short responses, especially around the keyboard. The contrast stretch brings back more individual key boundaries. The overlay aligns with both the outside of the laptop and the bright marks on its screen. Both contribute to the count, although they serve different purposes if the aim is to trace the laptop outline.

![Original, median and enhanced Canny maps with identical thresholds](results/preprocessing_edge_comparison.png)

![Enhanced photograph and binary Canny map](results/edge_extraction.png)

![Orange Canny traces on the controller, keyboard, phones and bench](results/edge_overlay.png)

### Frequency-domain reconstruction

| Measurement | Ideal low-pass | Gaussian low-pass |
| --- | ---: | ---: |
| DC gain | 1 | 1 |
| Spectral energy retained | 98.478% | 97.832% |
| RMSE vs. enhanced input | 0.081313 | 0.059813 |
| Gradient energy | 0.00038418 | 0.00041103 |
| Gradient energy change | −0.00146263 | −0.00143579 |
| Raw minimum / maximum | −0.196825 / 1.218139 | −7.89 × 10⁻¹⁶ / 1.000000 |
| Pixels strictly outside [0, 1] | 26.111% | 7.060% |
| Maximum imaginary residual | 0 | 0 |

The ideal filter passes **11,277** of 2,359,296 bins. It preserves most of the spectral energy while blurring the narrow marks on the laptop screen. In the crop, light and dark bands appear beside the bezel and small accessory. The ideal reconstruction overshoots both intensity limits substantially. The Gaussian crop has a smoother transition and lower RMSE. Its strict out-of-range count includes floating-point excursions at the intensity limits, with extrema within rounding precision of [0, 1].

![Centered spectrum, ideal mask, passed frequencies and ideal reconstruction](results/frequency_domain_filtering.png)

![Matched laptop bezel crops comparing ringing and Gaussian smoothing](results/lowpass_filter_comparison.png)

The machine-readable table contains all 66 measurements, including filter parameters and raw extrema. [Download the CSV](results/pipeline_metrics.csv)

## Interpreting the measurements

The table includes sample standard deviation and mean squared gradient magnitude per pixel. MATLAB's `gradient` uses centered differences in the interior and one-sided differences at the border. Median-stage RMSE measures the change from the original exposure. Demonstrating noise-removal accuracy would require a clean reference. The contrast table counts pixels mapped to each endpoint and separately counts inputs *strictly* outside [0.2, 0.8].

Canny coverage is the fraction of all pixels marked as edges. Components use eight-neighbor connectivity. These descriptive measures help compare fragmentation and density. A higher count can reflect texture or shadow. A ground-truth boundary map would be needed to evaluate localization, missed boundaries, and false detections.

Frequency-domain energy retention is the ratio of summed squared FFT magnitudes after and before filtering, including DC. The fraction is undefined for an all-zero enhanced frame. A high retained percentage can coexist with blurred fine detail. Reconstruction RMSE, gradient energy, extrema, and the out-of-range percentage use raw real-valued reconstructions. The images use [0, 1] for display. The maximum imaginary residual is measured before the real part is taken.

## Reproduction

The implementation uses MATLAB R2026b Update 3 and Image Processing Toolbox on macOS. From this lab directory:

The script reads the included image and credit line from `input/` and creates `results/` automatically. Run it from this directory.

```bash
matlab -batch "integrated_image_pipeline"
```

It checks dimensions, finite grayscale values, intensity bounds, logical edge maps, mask dimensions, unit DC gain, and inverse FFT residuals. To repeat the verification, save the first outputs separately, rerun with the same MATLAB environment, then compare the CSV and decoded PNG pixels.

## Software verification

MATLAB R2026b Update 3 ran the complete script on two temporary calibration patterns, a 193 × 257 RGB input and a 192 × 256 grayscale input. Both passed the assertions and produced all 66 CSV measurements. An independent check confirmed the passed-bin counts on both FFT grids. Two runs of the RGB case produced byte-identical CSV files and identical raster data for each of the ten 300-DPI figures. Visual inspection covered all ten figure layouts, including the edge overlay, the shared spectrum scale, and the matched detail crops. The same batch procedure was repeated on the supplied photograph. The photo runs reproduced all 66 measurements byte for byte and all ten PNG rasters pixel for pixel at 300 DPI. All photograph figures were inspected for alignment, panel titles, aspect ratio, and shared display scales.

## Engineering limitations and next steps

The extracted boundaries could supply line or contour features for subsequent robotic perception. Determining object class, distance, and navigability would require additional sensing or inference. Camera calibration would help relate image coordinates to viewing directions. Multi-scene tests with annotated boundaries would support precision and recall measurements. Adaptive contrast enhancement could be evaluated on uneven lighting, and an edge-preserving denoiser could be compared on thin structures. The Gaussian comparison is implemented. Embedded runtime, memory use, and camera integration remain future work.

## AI usage

OpenAI Codex assisted with the MATLAB implementation, test design, and report. Experimental figures are exported by MATLAB. Synthetic calibration patterns used for software checks are kept outside the assignment.

## Conclusion

On this workbench, the median preserved the main silhouettes with a small change in intensity. The fixed stretch made keyboard boundaries easier to trace, but clipped over half the image to black or white. For following the phone and controller outlines, even the median-stage Canny map retained useful structure. For preserving fine screen markings, the radius-60 ideal low-pass filter was too aggressive despite retaining 98.48% of total spectral energy.
