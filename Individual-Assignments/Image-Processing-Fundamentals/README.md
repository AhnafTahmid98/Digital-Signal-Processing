# Comparative Rice Grain Segmentation Using Global Thresholding, Background Correction and Adaptive Thresholding

**Option B — Compare Segmentation Routes.** Which method preserves grain boundaries when illumination changes across the image? On MATLAB’s `rice.png`, background-corrected Otsu and adaptive thresholding each retained 93 grain candidates. Global Otsu retained 87 and missed a clearly visible grain in the dark lower-left corner. [Executed Live Script](analysis.mlx) · [PDF with code, figures and results](analysis.pdf)

## Image and methods

The original grayscale image contains 65,536 pixels (256 × 256, `uint8`). Intensities range from 40 to 204, with mean 111.2468 and sample standard deviation 42.4935. The estimated background has a median intensity of 94 in the top-left 80 × 80 patch and 54 in the bottom-left patch. This difference helps explain why one global cutoff performs differently across the frame. The analysis uses the supplied image at its original intensities without added noise.

| Route | How the foreground is selected |
| --- | --- |
| Global Otsu | Apply `graythresh` to the original image, then `imbinarize` using that single histogram-based cutoff. |
| Background correction + Otsu | Open the grayscale image with `strel('disk',15)`, subtract the estimated background with `imsubtract`, stretch the resulting contrast with `imadjust`, then apply Otsu. |
| Adaptive | Apply `adaptthresh(I,0.5)` to the original image, using the default neighborhood and statistic. Compare each pixel with its local threshold. |

Each raw mask receives exactly one cleaning operation, `bwareaopen(BW,50)`, using the two-dimensional default of eight-connectivity. Measurements use `bwconncomp(mask,8)` and `regionprops`. A component occupying exactly 50 pixels is retained. [Background correction, including the original image](results/background_correction.png) · [Adaptive threshold map and masks](results/adaptive_threshold.png)

The normalized Otsu cutoffs were **0.513725** on the original image and **0.484314** after correction. The adaptive threshold ranged from **0.222424** to **0.661062**, with mean **0.480355**.

## Component measurements

| Segmentation route | Grain candidates | Mean area (px²) | Sample SD (px²) | Foreground pixels, raw → cleaned |
| --- | ---: | ---: | ---: | ---: |
| Global Otsu | 87 | 191.93 | 76.16 | 16,902 → 16,698 |
| Background correction + Otsu | 93 | 189.10 | 53.92 | 17,679 → 17,586 |
| Adaptive | 93 | 191.85 | 54.74 | 18,129 → 17,842 |

![Three cleaned masks at identical scale, with component counts](results/segmentation_comparison.png)

The global mask produced the widest area range, 51–448 px². Corrected Otsu yielded 61–404 px² and adaptive yielded 61–403 px². A wide range can reflect incomplete grains or joined objects, as well as natural size variation. The CSVs include foreground percentages, medians and individual areas and centroids. [Route metrics](results/segmentation_metrics.csv) · [Individual components](results/component_areas.csv) · [Area distributions](results/area_distribution.png)

## Dark-region inspection

![Identical lower-left crop from the original image and each cleaned mask](results/dark_region_comparison.png)

The panels use **rows 177–256 and columns 1–80**, inclusive, in MATLAB coordinates. Near **row 227, column 38**, a grain slopes downward to the right in the original. It disappears in the global mask. The narrower grain immediately above and to its right has a gap in its global outline. Both illumination-aware routes retain these grains and the dark gap between them. The 6,400-pixel crop contains 1,136 foreground pixels with global Otsu, 1,672 with corrected Otsu and 1,728 with adaptive thresholding.

**I prefer background-corrected Otsu for this image.** It recovers those two dark-region outlines while using 56 fewer foreground pixels in the crop than adaptive thresholding. The two masks are close, and the extra adaptive pixels cannot be called errors without reference outlines. Color in the labelled result identifies connected regions. Touching grains may share a label, and the size cutoff can discard small fragments. Estimating detection accuracy would require independently annotated grain outlines.

![Original rice image, corrected Otsu mask and color-coded connected components](results/labelled_grains.png)

## Reproduction

Run `analysis.mlx` from its folder in MATLAB Live Editor with **Run All**, then **Save** to retain the outputs. The analysis uses MATLAB R2026b Update 3 and Image Processing Toolbox 26.2. MATLAB supplies `rice.png` on its path. The script writes the figures and CSVs to `results/`. To regenerate the PDF from the saved Live Script, run `export("analysis.mlx","analysis.pdf",PageSize="A4",Margins=[22 36 22 36],HideCode=false)`.

Two complete Live Editor runs produced byte-identical route and component CSVs. The summary counts, means, sample standard deviations and foreground totals were also reconstructed from the 273 individual component records.

ChatGPT and Codex assisted with MATLAB programming, execution, visual inspection, verification and documentation.
