# Lab 03 — Frequency-domain image filtering with fft2

This lab tests how editing Fourier coefficients changes an image. A photograph shows the effect on real edges and texture, a unit step isolates ringing, and a matched spatial kernel tests whether FFT multiplication implements the intended convolution.

## 0. Image and environment

MATLAB R2026b Update 3 ran the experiment on a MacBook Air M3 with macOS and Image Processing Toolbox. MATLAB’s bundled `peppers.png` was a 384 × 512 × 3 `uint8` RGB image. After `rgb2gray` and `im2double`, the 384 × 512 reference contained 196,608 finite double-precision intensities from 0.031373 to 1.

## 1. Read the magnitude spectrum

The two-dimensional DFT describes the image as a sum of spatial sinusoids. Each complex coefficient carries magnitude and phase for a horizontal and vertical frequency pair. Frequencies near zero describe broad changes such as shading across a pepper. Frequencies farther from zero describe faster changes such as narrow highlights, outlines and fine texture. DC is the zero-frequency coefficient: its magnitude was 62,960.341176, equal to the sum of all intensities within 9.46 × 10⁻¹¹. Dividing DC by the pixel count gives the image mean, 0.320233.

![Grayscale peppers and the centered log-magnitude spectrum](results/magnitude_spectrum.png)

The plots use the natural logarithm $\ln(1+|F|)$ so the strong DC component and much weaker coefficients can be seen together. The FFT had the same dimensions as the grayscale input. Applying `ifft2` reconstructed it with maximum absolute error **5.55 × 10⁻¹⁶** and RMSE **1.14 × 10⁻¹⁶**. For MATLAB’s unscaled forward FFT, Parseval’s check is $\sum |I|^2=\sum |F|^2/(MN)$. Both energies were 26,720.666036 with relative error **9.53 × 10⁻¹⁶**.

![The same spectrum in native FFT order and centered order on identical color scales](results/fftshift_comparison.png)

## 2. Design the frequency masks

Both masks use the teacher’s radius $D=\sqrt{u^2+v^2}$ in **DFT bins**. The ideal mask has gain 1 through radius 40 inclusive (5,025 bins), then drops to zero. The Gaussian has gain $\exp[-D^2/(2\sigma^2)]$ with $\sigma=20$ bins. Its gain is 1 at DC and 0.135335 at radius 40. The profile shows that it already attenuates many frequencies that the ideal filter passes in full.

![Ideal and Gaussian masks with common gain scales and horizontal profiles through DC](results/lowpass_frequency_masks.png)

Horizontal frequency in cycles/pixel is $u/512$; vertical frequency is $v/384$. A radius of 40 bins reaches 0.078125 cycles/pixel horizontally and 0.104167 vertically. A circle in these bin coordinates therefore corresponds to an ellipse in cycles/pixel.

## 3. Apply the low-pass filters

The script multiplies the centered complex spectrum by each mask, reverses the shift, and takes the inverse FFT. With no padding, this implements circular convolution: opposite edges of the image are neighbors. The maximum imaginary residual was zero for both outputs. Measurements below use the raw real outputs; only the image displays use fixed limits of [0, 1].

| Output | Mean | Sample SD | Raw min–max | RMSE vs. original | Gradient energy | Spectral energy retained |
|---|---:|---:|---:|---:|---:|---:|
| Original | 0.320233 | 0.182646 | 0.03137–1.00000 | 0 | 0.00153610 | 100% |
| Ideal | 0.320233 | 0.180159 | 0.01105–1.05278 | 0.03004 | 0.00047581 | 99.336% |
| Gaussian | 0.320233 | 0.170224 | 0.04610–0.99644 | 0.04003 | 0.00019873 | 96.775% |

Gradient energy is the mean sum of squared horizontal and vertical forward differences on their common interior grid. Retained energy is the ratio of summed squared FFT magnitudes after and before filtering, including DC. The Gaussian softened the pepper stems and garlic outlines more at these settings. Both preserved the mean. The ideal filter put 0.27618% of pixels above 1 and none below 0. All Gaussian output pixels stayed in range.

![Original and raw low-pass results displayed with identical intensity limits](results/lowpass_comparison.png)

### 3A. Ringing at a known step

The synthetic input goes from 0 to 1 halfway across each row. The line plot shows the central transition; wraparound creates a second, falling edge at the frame boundary. Overshoot and undershoot were measured within a quarter-image width on either side of the central edge.

![Unit step, both filtered steps and the raw intensity profile across the central rising edge](results/ringing_comparison.png)

The ideal response reached **1.090462** on the bright side and **−0.090462** on the dark side. Its alternating peaks and dips are visible in the profile. The Gaussian’s two pixels straddling the edge were 0.45104 and 0.54896. It smoothed the transition with overshoot and undershoot of only 2.22 × 10⁻¹⁶.

## 4. Recover detail with the complementary high-pass

The mask $H_{HP}=1-H_{LP}$ has zero DC gain and the two masks sum to one. The signed high-pass output ranged from **−0.41415 to +0.48261**, with mean **−3.61 × 10⁻²⁰**. Broad, slowly varying areas are near zero; the stems and pepper outlines have adjacent positive and negative responses. This residual can be added to a base image to emphasize detail.

![Original, min–max normalized high-pass display, and raw signed high-pass with zero at mid-gray](results/highpass_comparison.png)

Adding the **raw** high-pass to the Gaussian low-pass reconstructed the original with maximum error **5.55 × 10⁻¹⁶** and RMSE **1.12 × 10⁻¹⁶**. The middle panel uses `mat2gray` for viewing: it shifts and rescales the residual, so adding those displayed intensities would change brightness and detail amplitude.

## 5. Compare the Gaussian implementations

The teacher’s spatial filter uses a finite 7 × 7 kernel with σ = 1.2 **pixels** and replicated borders. The FFT mask uses σ = 20 **bins** and circular boundaries. Their means were close (0.32023215 spatial and 0.32023286 FFT), but the maximum pixel difference was **0.29341** and RMSE was **0.02791**. Spatial gradient energy was 0.00054926 versus 0.00019873 for the FFT output, a difference of 0.00035053. The difference panel picks out outlines where the two smoothing strengths matter.

![Teacher’s spatial and frequency Gaussian outputs with absolute difference](results/spatial_frequency_comparison.png)

### 5A. Test the convolution theorem with matched filters

Circular spatial convolution corresponds to pointwise DFT multiplication: $\mathcal{F}\{I*h\}=F\,H$. The matched test uses exactly the same 7 × 7 coefficients on both sides. `psf2otf` pads the kernel and places its center at the FFT origin. A second test extends each image border by the three-pixel kernel radius using replicated values, applies the FFT convolution on that larger grid, and crops back to the original dimensions.

| Matched boundary rule | Max absolute error | RMSE | Mean absolute difference |
|---|---:|---:|---:|
| Circular | 5.55 × 10⁻¹⁶ | 1.19 × 10⁻¹⁶ | 9.60 × 10⁻¹⁷ |
| Replicate, padded and cropped | 7.77 × 10⁻¹⁶ | 1.30 × 10⁻¹⁶ | 1.01 × 10⁻¹⁶ |

![Matched circular spatial and FFT convolution, with absolute differences on a roundoff-scale colorbar](results/convolution_theorem_verification.png)

## 6. Reflection questions

1. **Why does the ideal low-pass ring?** The abrupt cutoff discards all higher frequencies at once. Its spatial impulse response has alternating positive and negative lobes. Near a discontinuity those lobes extend onto both sides of the edge, producing the Gibbs oscillation measured here: about 9.05% of the unit step in each direction. The smoother Gaussian roll-off avoids an abrupt spectral truncation.
2. **What does fftshift do visually?** It reorders the bins. In the native-order plot DC is at the origin in the lower-left and its low-frequency neighbors wrap across the corners. The shifted plot brings those neighbors together in the center, with signed frequency axes. The coefficients and their energy are preserved. `ifftshift` restores their order for inversion.
3. **When is FFT filtering preferable?** For an $M \times N$ image and a $K \times K$ kernel, a direct implementation costs roughly $O(MNK^2)$ and separable filtering costs $O(MNK)$. Circular FFT filtering costs about $O(MN\log(MN))$ and needs storage for complex arrays. For full linear convolution, the padded grid is at least $P=M+K-1$ by $Q=N+K-1$, giving $O(PQ\log(PQ))$ work and $O(PQ)$ storage. Large nonseparable kernels, masks specified in frequency coordinates, and several masks sharing one image transform favor the FFT. Small or separable kernels can be cheaper in space-domain passes. These are operation-count comparisons; runtime was not benchmarked.

## Reproduce the lab

From this assignment directory, run:

~~~bash
matlab -batch "frequency_domain_filtering"
~~~

The [MATLAB script](frequency_domain_filtering.m) loads the installed example, runs the checks, and writes eight 300-DPI figures and the [measurement CSV](results/filter_metrics.csv) to `results/`. If peppers is unavailable it uses the built-in `cameraman.tif` image. Reported photograph measurements apply to peppers. RMSE describes change from the input; it does not establish a perceptual preference for one blur.

**AI assistance.** ChatGPT assisted with organizing the experiments and explaining the DSP concepts. Codex implemented and ran the MATLAB script, inspected the generated figures and measurements, and prepared this write-up from those outputs.

**Conclusion.** The step exposed ringing that the photograph alone makes difficult to quantify. The matched-kernel tests showed that spatial and FFT convolution reproduce the same result to roundoff once kernel centering and boundary handling agree.
