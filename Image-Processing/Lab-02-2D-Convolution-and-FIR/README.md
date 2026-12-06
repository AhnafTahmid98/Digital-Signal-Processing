# Lab 02 — 2D Convolution and FIR Image Filters

This lab investigates how a finite grid of filter coefficients changes a photograph: which details are smoothed, which edges are emphasized, and how the output depends on samples beyond the frame. An impulse, two ramps and a constant image give known answers against which to check the photographic results.

## 0. Image preparation

The script reads MATLAB’s bundled `peppers.png` (384 rows × 512 columns × 3 channels, `uint8`). Applying `rgb2gray` followed by `im2double` produced a 384 × 512 `double` array with 196,608 pixels and measured intensities from 0.031373 to 1. Ordinary intensity panels throughout the lab share the display range [0, 1].

![Grayscale peppers reference](results/original_grayscale.png)

## 1. Convolution and the impulse response

For pixel coordinates $(m,n)$ and a finite kernel $h$, two-dimensional convolution is

$$
y[m,n] = \sum_i \sum_j h[i,j]\,x[m-i,n-j].
$$

For a unit impulse at the origin, the only nonzero term selects $h[m,n]$. Moving the impulse moves this output by the same amount in a shift-invariant system. Each input pixel can therefore be treated as a scaled impulse, and linearity lets their shifted responses add. The kernel is the finite impulse response (FIR).

With the impulse at MATLAB index (51, 51), exactly nine output pixels were nonzero. Each equaled 1/9, their sum was 1 to numerical precision, and the central 3 × 3 output matched the kernel with zero maximum error. The input panel spans 0–1; white in the two response panels denotes 1/9.

![Unit impulse, averaging coefficients, full output and enlarged central region](results/impulse_response.png)

## 2. Box and Gaussian low-pass filters

A local weighted average retains slow brightness changes while suppressing rapid changes between neighboring pixels. With replicated borders, all three kernels had coefficient sum 1. The crop shows a highlight on a narrow pepper stem: most of its fine structure disappears with the 7 × 7 box, while the Gaussian retains more of its shape.

| Output | Mean | Sample SD | RMSE vs. original | Gradient energy |
|---|---:|---:|---:|---:|
| Original | 0.320233 | 0.182646 | 0 | 0.00153610 |
| 3 × 3 box | 0.320233 | 0.180583 | 0.013581 | 0.00071784 |
| 7 × 7 box | 0.320229 | 0.176047 | 0.029627 | 0.00032696 |
| 7 × 7 Gaussian, σ = 1.2 px | 0.320232 | 0.179308 | 0.017478 | 0.00054926 |

Gradient energy is the mean of squared horizontal and vertical forward differences added at each pixel where both neighbors exist. The 7 × 7 box spreads weight uniformly over 49 pixels, giving the strongest smoothing here. A Gaussian of the same size favors samples near its center. Averaging can suppress noise, but this experiment has no noisy/clean reference pair. Some of the lost gradient energy is visible image detail.

![Full images and identical enlarged crops for the original, two box filters and Gaussian](results/lowpass_comparison.png)

### 2A. Gaussian separability

The 7 × 7 kernel is the outer product of a seven-tap Gaussian vector with itself. Filtering horizontally and then vertically with the same replicated boundaries agreed with direct 2D filtering: maximum absolute difference **4.44 × 10⁻¹⁶**, RMSE **4.88 × 10⁻¹⁷**. The residual panel uses its own intensity scale to make floating-point differences visible.

![Direct and separable Gaussian outputs with an independently scaled absolute difference](results/gaussian_separability.png)

### 2B. Frequency response

A zero-padded 512 × 512 FFT samples each kernel’s response in cycles per pixel. The maps and slices share a −65 dB display floor. All three measured DC gains were 1 (0 dB), so a constant input passes unchanged away from boundary effects. The 7 × 7 box has a narrower central lobe than the 3 × 3 box, with the first horizontal null near 1/7 rather than 1/3 cycle/pixel. Beyond each null, the box response rises again in sidelobes. The Gaussian slice falls more smoothly over most of the band. Its small upturn near Nyquist is consistent with using a sampled, truncated seven-tap Gaussian.

![Three normalized 2D magnitude responses and their horizontal zero-vertical-frequency slices](results/frequency_response_comparison.png)

## 3. Unsharp masking

Subtracting the Gaussian blur from the original forms a signed detail mask. Adding that mask back with gain 1 strengthens local contrast. In the mask panel, mid-gray is zero: light and dark outlines show the two sides of an edge. The mask ranged from −0.312428 to +0.357229, with mean 7.07 × 10⁻⁷ and sample SD 0.017478.

Before clamping, 0.01882% of pixels fell below zero and 0.31484% exceeded one. The final image spanned [0, 1]. Gradient energy increased from 0.00153610 to 0.00369169. Clipping is a measured cost here. Higher gain can also amplify noise and produce halos near strong transitions.

![Original and Gaussian-blurred peppers above the signed mask and sharpened image](results/unsharp_masking.png)

## 4. Sobel and Laplacian edge detection

MATLAB returned the Sobel rows [1 2 1], [0 0 0], [−1 −2 −1]. With the default correlation used by `imfilter`, the teacher’s variable **Gx** responds to changes **between rows** (horizontal edges). **Gy**, using the transpose, responds to changes **between columns** (vertical edges). On an increasing unit row ramp, the center responses were −8 and 0. On a column ramp they were 0 and −8. The two directional panels share signed limits.

The nonnegative magnitude combines both first derivatives as $\sqrt{G_x^2+G_y^2}$. The Laplacian (parameter 0.2) measures second-order spatial change and shows fine contours. Both Sobel kernel sums and constant-image responses were exactly zero. The Laplacian sum and maximum constant-image response were about 3.89 × 10⁻¹⁶ with replicated padding. Derivatives can also respond strongly to rapid noise fluctuations, especially the second derivative.

![Signed row and column Sobel responses, gradient magnitude and signed Laplacian](results/edge_detection.png)

## 5. Correlation versus convolution

Correlation applies the coefficients as written to the local neighborhood. Convolution rotates the kernel 180° for that operation. With the symmetric 3 × 3 box, equal zero padding and same-sized output, the maximum difference between `conv2` and `imfilter` in convolution mode was **3.33 × 10⁻¹⁶**. Switching to correlation gave the same agreement because the rotated box equals itself.

For the asymmetric check, only the coefficient immediately right of center was 1. Both convolution implementations placed the impulse at (51, 52) and agreed exactly. Correlation placed it at (51, 50). Their maximum absolute difference was **1**. The four panels show the same 7 × 7 window.

![Centered impulse followed by rightward convolution and leftward correlation responses](results/correlation_vs_convolution.png)

## 6. Boundary handling

A centered 7 × 7 average reaches three pixels in every direction. Only centers in the outer three-pixel border can use samples beyond the frame. MATLAB checked all six pairs of padding modes. The maximum interior difference was **zero** for every pair.

| Compared with replicate | Maximum border difference | Border RMSE |
|---|---:|---:|
| Symmetric | 0.06803 | 0.00408 |
| Circular | 0.13854 | 0.03938 |
| Zero | 0.23962 | 0.07141 |

![Four full-image outputs using identical intensity scales](results/boundary_comparison.png)

![Top-left corner, selected left-edge strip, and synthetic dark-to-light ramp for each boundary mode](results/boundary_detail.png)

## 7. Reflection questions

1. **Why prefer Gaussian filtering over a large box?** For this stem highlight, the Gaussian preserved a recognizable edge with less change from the original (RMSE 0.01748 versus 0.02963 for the 7 × 7 box). Its tapered weights also reduced the prominent box sidelobes. A box still makes sense when the required operation is a uniform neighborhood mean. Kernel width and the frequencies of interest determine the tradeoff.
2. **What does separability do for computational cost?** A direct $K \times K$ implementation requires about $K^2$ multiplications per pixel. Two 1D passes require about $2K$. For $K=7$, that is 49 versus 14, a 71.43% reduction and a 3.5:1 count ratio. These are theoretical counts. MATLAB may optimize the direct call internally, so the counts do not establish a runtime speedup.
3. **How do boundary modes change corners and edges?** Replicate extends the nearest pixel. Symmetric reflects the local samples and retains more of their variation. Circular borrows the opposite edge, which fits a periodic texture but introduces a bright strip on the dark side of the test ramp. Zero padding assumes a black exterior and darkens bright edges and corners. The middle of the image is identical under all four assumptions. Choosing a mode means choosing what continuation outside the frame is plausible.

## Reproduction and scope

Run from this assignment directory on a MATLAB installation with Image Processing Toolbox:

~~~bash
matlab -batch "convolution_fir_filters"
~~~

The [script](convolution_fir_filters.m) creates the results directory, runs the assertions and exports ten 300-DPI figures and a [CSV of measurements and theoretical counts](results/filter_metrics.csv). Tested on macOS, MacBook Air M3, MATLAB R2026b Update 3. The script loads the built-in image locally. If peppers is unavailable it uses the bundled cameraman image. The photograph-specific numbers above apply to peppers. RMSE describes change from that reference, not perceived quality.

**AI assistance.** ChatGPT assisted with structuring the lab and explaining the DSP concepts. Codex implemented and ran the MATLAB experiments, checked the numerical outputs and figures, and drafted the write-up from those results.

**Conclusion.** The impulse predicted the spatial response, and the frequency slices explained the different amounts of smoothing. Separable Gaussian filtering reproduced the direct result to floating-point precision. Kernel orientation and boundary assumptions mattered exactly where the ramp, impulse and border tests predicted.
