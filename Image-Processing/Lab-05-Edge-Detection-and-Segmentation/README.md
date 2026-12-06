# Lab 05 — Edge detection and segmentation

This lab asks two different questions about the same photograph: where does intensity change abruptly, and which bright pixels form connected regions? Four edge detectors answer the first question. Otsu thresholding and connected-component labeling answer the second. A separate rectangle-and-disk experiment tests edge localization against known boundaries.

## 0. Image preparation

The script reads MATLAB’s bundled `peppers.png`, converts RGB to grayscale, and scales the result to `double` with `im2double`. The 384 × 512 reference contains 196,608 finite intensities between 0.031373 and 1. Its mean is 0.320233 and its sample standard deviation is 0.182646.

![Original grayscale peppers used throughout the lab](results/original_grayscale.png)

## 1. Sobel and Prewitt

An abrupt brightness change over a short distance has high spatial-frequency content. First derivatives estimate the rate of change between neighboring columns and rows. Combining the two directional responses as $\sqrt{G_x^2+G_y^2}$ gives a gradient magnitude independent of the sign of the change. Fine texture and noise can also produce a large gradient.

MATLAB’s Sobel template has rows [1 2 1], [0 0 0], [−1 −2 −1]. The Prewitt template has rows [1 1 1], [0 0 0], [−1 −1 −1]. In these orientations the difference is across rows, so a horizontal boundary produces a response. Transposing each template detects changes across columns. Sobel gives more weight to the central sample along the smoothing direction. Both `edge` calls used automatic thresholds.

![Sobel on the left and Prewitt on the right, with closely matching pepper outlines](results/sobel_prewitt_comparison.png)

## 2. Canny

Canny smooths the image with a Gaussian, estimates the gradient, and applies non-maximum suppression along the gradient direction. The last step keeps local peaks and narrows the candidate contours. Double thresholding with the specified low/high pair **[0.05, 0.2]** identifies weak and strong candidates. Hysteresis keeps weak candidates connected to strong ones. In the photograph this follows much of the upper pepper outline and the right-hand garlic boundary in long, thin traces.

![Canny edge map with the assigned thresholds](results/canny_edges.png)

## 3. Laplacian of Gaussian

The LoG smooths before taking the Laplacian, a sum of second spatial derivatives. MATLAB detects qualified zero crossings of this response. Sobel, Prewitt and Canny instead use first-order gradients. Smoothing limits the effect of high-frequency noise, but second derivatives are still sensitive to small intensity fluctuations. The default LoG settings picked up fine interior lines and scattered short traces on the backdrop.

![Default Laplacian of Gaussian zero-crossing map](results/log_edges.png)

### 3A. Photograph comparison

| Detector | Threshold returned or specified | Edge pixels | Density | 8-connected edge components |
|---|---|---:|---:|---:|
| Sobel | 0.061516 (auto) | 4,757 | 2.420% | 336 |
| Prewitt | 0.060392 (auto) | 4,740 | 2.411% | 336 |
| Canny | 0.05 / 0.20 (fixed) | 6,821 | 3.469% | 89 |
| LoG | 0.002582 (auto) | 8,386 | 4.265% | 622 |

The thresholds apply to different detector responses. Sobel and Prewitt shared **4,497** pixels out of a union of **5,000** (Jaccard overlap **0.8994**). In the crop, both pick out the bright pepper’s curved boundary but leave gaps around the adjacent stem. Canny connects more of the stem outline. LoG traces additional internal detail and breaks some transitions into short segments. These counts describe the maps; the photograph has no verified reference contours for scoring accuracy.

![Full-frame comparison of grayscale, Sobel, Prewitt, Canny and LoG](results/edge_detector_comparison.png)

![Same 88 by 136 pixel pepper-and-stem crop in all five panels](results/edge_detail_comparison.png)

### 3B. Controlled boundary test

MATLAB generated a 144 × 192 image with background intensity 0.20, a rectangle at 0.78 and a disk at 0.50. Their binary shape masks define a **454-pixel reference**: the inner pixels touching background through a horizontal or vertical neighbor. The noisy copy adds Gaussian noise with standard deviation 0.04, using Twister seed 42, then clips intensities to [0, 1]. Both copies use the same detector settings as the photograph, including automatic thresholds where specified.

A detection can match a reference pixel within **two pixels Euclidean distance**. A maximum-cardinality one-to-one matching gives each detection and each reference pixel at most one partner. Precision is matches divided by detections, recall is matches divided by reference pixels, and F1 is their harmonic mean. Extra responses along a thick contour therefore count against precision.

| Detector | Clean precision | Clean recall | Clean F1 | Noisy precision | Noisy recall | Noisy F1 |
|---|---:|---:|---:|---:|---:|---:|
| Sobel | 0.993 | 1.000 | 0.997 | 0.985 | 1.000 | 0.992 |
| Prewitt | 0.998 | 0.991 | 0.994 | 0.989 | 0.991 | 0.990 |
| Canny | 0.604 | 1.000 | 0.753 | 0.888 | 1.000 | 0.941 |
| LoG | 1.000 | 1.000 | 1.000 | 0.558 | 1.000 | 0.716 |

![Clean and noisy synthetic shapes, independently defined boundaries, and all four detector outputs](results/synthetic_edge_verification.png)

Canny covered all 454 reference pixels on the clean shapes but returned 752 detections, leaving 298 unmatched. On the noisy image, LoG still covered all reference pixels but returned 814 detections, with extra responses visible in the flat regions. Sobel had the highest F1 on this noisy example. Two shapes, one noise realization and a two-pixel tolerance cannot establish a general ranking; a match within tolerance also does not imply exact pixel alignment.

## 4. Otsu segmentation

`graythresh(I)` evaluated the histogram of the **original grayscale image**. `imbinarize(I,level)` selected pixels brighter than **0.396078**, equivalent to **101/255**. All 196,608 pixels are accounted for: **53,972 foreground (27.452%)** and **142,636 background (72.548%)**. The bright garlic bulb is foreground, but the mask also includes bright cloth and omits shaded parts of peppers.

![Grayscale input alongside its binary bright-pixel mask](results/otsu_segmentation.png)

![256-bin intensity histogram with the measured Otsu threshold marked](results/otsu_histogram.png)

## 5. Labeling and connectivity

`bwlabel(BW)` uses eight neighbors in two dimensions. Background pixels have label 0, and each foreground component has a positive integer ID. The 89 component areas sum to exactly 53,972 pixels. Areas ranged from 1 to 19,430 pixels, with mean **606.43**, median **3**, and **29 single-pixel regions**. A few large regions account for much of the foreground. The [region statistics](results/region_statistics.csv) give every label’s area, centroid and bounding box in image coordinates (x = column, y = row).

![Eight-connected regions with arbitrary label colors and white background](results/labeled_regions.png)

Four-connectivity links pixels sharing a side and gives **144 regions**. Eight-connectivity also links pixels touching at a corner and gives **89** on the identical mask. In the enlarged crop, the orange pixel that is separate under four-connectivity joins the blue region under eight-connectivity. The crops use local palettes and a black background for readability. Colors identify labels within a view; they do not represent object categories or the photograph’s original colors.

![Four- and eight-connected labels above enlarged views of the same diagonal contact](results/connectivity_comparison.png)

## 6. Reflection questions

1. **Which operator gives the thinnest, cleanest edges?** For following the main pepper outlines, I would choose Canny from these figures. In the crop its thin traces follow the curved boundary and stem with fewer breaks. Sobel and Prewitt also give narrow lines but fragment the contours; LoG adds fine surface responses that can distract from the outline. Apparent width alone is insufficient to rank localization. On the clean synthetic image, LoG matched the reference best within the stated tolerance.
2. **Why can Canny outperform simple gradient filters?** Gaussian smoothing reduces noise before differentiation, suppression narrows the gradient ridges, and hysteresis links weak segments to strong evidence. This helps explain why Canny produced more edge pixels than Sobel but fewer disconnected pieces in the photograph. Its thresholds and smoothing scale still matter: the clean rectangle example shows the cost of extra edge pixels even with full recall.
3. **How does Otsu relate to histogram-based thresholding?** For each candidate split, Otsu considers the class weights and means and maximizes between-class variance, equivalently minimizing weighted within-class variance. Here the histogram has a large dark peak near 0.19 and a broad brighter tail. The selected split at 0.3961 separates intensity classes. Lighting and reflectance overlap across objects, so connected foreground can join neighboring peppers, split one pepper, or include cloth. Semantic recognition would require evidence about object identity beyond intensity and connectivity.

## Reproduce the results

Tested on macOS, MacBook Air M3, MATLAB R2026b Update 3 with Image Processing Toolbox. From this assignment directory, run:

~~~bash
matlab -batch "edge_detection_segmentation"
~~~

The [script](edge_detection_segmentation.m) loads the installed example, generates the synthetic inputs locally, and creates eleven 300-DPI figures, the [segmentation metrics](results/segmentation_metrics.csv), and the region table. Its assertions check map dimensions and types, matching bounds, the foreground/background partition, label IDs, region areas and connectivity.

**AI assistance.** ChatGPT assisted with structuring the lab and explaining the DSP concepts. Codex implemented and ran the MATLAB experiments, inspected the generated figures and measurements, and drafted the write-up from those outputs.

**Conclusion.** Canny gave connected traces of the main photographic boundaries, while the controlled test exposed detector-specific tradeoffs in precision and recall. Otsu answered a different question about brightness. The change from 144 to 89 regions came entirely from allowing diagonal contact, with every foreground pixel preserved.
