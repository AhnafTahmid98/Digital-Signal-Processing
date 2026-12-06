# Lab 10 — Low-Light Image Enhancement with a Pretrained SID Model

Can the pretrained low-light camera pipeline recover visible lettering after an already dark image is dimmed and corrupted with noise? SID brightened the input, but the lettering visible in the supplied image became indistinct. A percentile contrast stretch made the outline of the sign easier to see while also emphasizing mottled texture.

![Supplied image, simulated low light with noise, and the pretrained network prediction at a common display scale](results/low_light_enhancement_comparison.png)

## Input and simulation

The teacher supplied `Example_03.png`. The assignment copy is byte-identical to the Desktop PNG. It contains 331 × 331 pixels with three 8-bit color channels and an entirely opaque alpha channel. The script reads transparency separately. The supplied RGB values were used directly. A grayscale input would be replicated across RGB, and partially transparent pixels would be composited on black. Public sharing of this input and the results was confirmed. [Input PNG](input/Example_03.png)

![Native dark photograph with a sign at upper left and vertical structural edges](results/original_image.png)

The assigned resize produces a 512 × 512 × 3 single-precision array. A factor of 0.03 reduces its mean grayscale intensity from 0.045930 to 0.001378. Even the brightest simulated signal is only 0.03 before noise. The added Gaussian noise has mean zero, variance 0.002 and nominal standard deviation **0.04472**, larger than that signal maximum. MATLAB clips the noisy samples to [0, 1]. In the seeded run **48.753% of RGB samples were zero**, and the mean grayscale intensity rose to 0.018547. Clipping negative excursions introduces an upward bias. This is a simplified additive noise experiment on a processed image. Physical camera noise also depends on exposure, signal level and sensor readout.

![Assigned darkening and Gaussian noise simulation without automatic contrast rescaling](results/low_light_simulation.png)

## Fake RAW and pretrained inference

The script converts the noisy RGB image to grayscale and replicates the same plane four times. The network receives a single-precision `dlarray` labeled `SSCB` with height 512, width 512, four channels, and batch size one. A planar Bayer input would instead hold red, two green, and blue samples from different positions in each sensor block. Four identical planes discard chromatic differences and carry no exposure metadata. The predicted color therefore cannot serve as evidence of the scene’s true color.

MATLAB downloaded the official archive into `fullfile(tempdir,"Sony2025")`. It contained `trainedLowLightCameraPipelineNet.mat` and `license.txt` at its root. The MAT file supplied the initialized `dlnetwork` variable `netTrained`. The layer named `imageinput` declared an input size of 512 × 512 × 4. Inference used `predict` on CPU-resident arrays and produced a finite **1024 × 1024 × 3** single-precision output. MathWorks’ example uses paired sensor RAW and RGB data and a final depth-to-space operation to increase spatial resolution. Data Set provided by The MathWorks, Inc. (www.mathworks.com). [Official example](https://www.mathworks.com/help/images/learning-to-see-in-the-dark.html) · [Pretrained model ZIP](https://ssd.mathworks.com/supportfiles/vision/data/trainedLowLightCameraPipelineDlnetwork.zip)

Across all raw RGB samples, values ranged from **0.002739 to 0.281754**. Conversion with `im2uint8` quantizes [0, 1] to [0, 255] and would clamp out-of-range values. Zero samples required clamping in this run. The PNG below preserves the full network output dimensions. The faint rectangular sign region remains visible, but grain and blotches obscure the characters.

![Native-resolution 8-bit SID network prediction](results/sid_enhanced.png)

## Small change — percentile contrast stretch

After saving the original prediction, the script applies `imadjust(out,stretchlim(out,[0.01 0.99]),[])`. It estimates the low and high limits separately for each channel and linearly maps that interval to [0, 1]. In 8-bit values the fitted intervals were **15–41 for red, 12–37 for green, and 10–30 for blue**. Values outside those narrow intervals go to the corresponding endpoints. Separate slopes can change color balance as well as contrast.

![Unmodified network output and its contrast-stretched version on the same display scale](results/improvement_comparison.png)

The stretch expanded grayscale standard deviation from **0.018668 to 0.183507**. It exposed a horizontal boundary beneath the upper-left sign, together with widespread bright flecks and dark patches. It did not recover legible lettering. The stronger contrast is useful for inspecting what the network produced, but there is no verified bright reference for measuring restoration accuracy.

![Native-resolution contrast-adjusted SID output](results/sid_enhanced_adjusted.png)

## Measurements

All intensities below are normalized. Grayscale statistics use weighted RGB intensity, so a zero in one channel need not make a black pixel. Black and saturated percentages count grayscale pixels at or beyond the respective endpoints, allowing for floating-point roundoff at white. The CSV also records raw RGB extrema and the share of RGB samples strictly outside [0, 1]. [Full measurements](results/enhancement_metrics.csv)

| Stage | Dimensions (H × W) | Grayscale min–max | Mean | Sample SD | Black pixels | Saturated pixels |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Supplied native | 331 × 331 | 0–1 | 0.045848 | 0.072800 | 12.309% | 0.023% |
| Supplied resized | 512 × 512 | 0–1 | 0.045930 | 0.071009 | 8.630% | 0.014% |
| Darkened | 512 × 512 | 0–0.030000 | 0.001378 | 0.002130 | 8.630% | 0% |
| Darkened + noise | 512 × 512 | 0–0.132383 | 0.018547 | 0.017782 | 11.702% | 0% |
| SID raw | 1024 × 1024 | 0.012710–0.263778 | 0.089669 | 0.018653 | 0% | 0% |
| SID converted | 1024 × 1024 | 0.012979–0.265096 | 0.089667 | 0.018668 | 0% | 0% |
| SID adjusted | 1024 × 1024 | 0–1 | 0.409483 | 0.183507 | 0.542% | 0.993% |

The histograms use common intensity bins and a logarithmic vertical scale for the fraction of pixels per bin. The raw and converted SID distributions nearly coincide. The much broader adjusted distribution shows the effect of postprocessing.

![Six processing-stage histograms with common bins and axes](results/intensity_histograms.png)

![Four-stage pipeline from the resized teacher image to the adjusted output](results/complete_pipeline.png)

## Reproduction and verification

Run the following command from this directory. The [MATLAB script](low_light_enhancement.m) downloads the pretrained network on first use and reuses the temporary model cache. It requires internet access on a cache miss. The experiment ran under MATLAB R2026b Update 3 on a MacBook Air M3 with Image Processing Toolbox and Deep Learning Toolbox 26.2. Computer Vision Toolbox 26.2 was also installed. Only the pretrained network archive is downloaded.

```bash
matlab -batch "low_light_enhancement"
```

The recorded run took **3.323 s** to load the cached network and **3.945 s** for one CPU prediction and output extraction. These single-run timings exclude model download and figure export. The script checks the fake RAW channel equality, dimension labels, numerical range and finiteness. It rereads both native-resolution output PNGs and compares them with the arrays saved by MATLAB.

Two fresh MATLAB batch runs reproduced the seeded noisy input and stretch limits exactly. The largest absolute difference across all raw RGB predictions was zero. All seven CSV rows matched byte for byte and all eight 300-DPI PNG rasters matched pixel for pixel. Each figure was inspected for visibility, aspect ratio, labels and histogram scales.

## AI assistance and conclusion

ChatGPT and Codex assisted with the MATLAB implementation, verification, visual inspection and report. The pretrained MathWorks network produced the enhancement through local inference. The contrast stretch is a separate traditional processing step. No network training was performed.

For this single simulated exposure, the noise scale exceeded the entire darkened signal range. The network and contrast stretch increased brightness, but neither established recovery of the original scene detail. Testing restoration would require genuine sensor inputs and independently acquired, aligned well-exposed references.
