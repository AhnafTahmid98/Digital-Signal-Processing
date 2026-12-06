# Lab 09 — Metal Stud Detection and Tire Classification Using Traditional Image Processing

Can a single brightness-and-shape rule distinguish a studded winter tire from a non-studded summer tire? This experiment counts small, bright, approximately round regions on the visible tread. Both images pass through the same detector. Filenames supply the expected labels only after the detector makes its decisions.

## Inputs and scale

Both images were provided for the assignment. The supplied Desktop files were JPEGs. The working copies are byte-identical to the source files, including the winter image whose extension was standardized from `.jpeg` to `.jpg`. The user confirmed permission to publish both images and their derived figures. [Studded example](input/studded_tire.jpg) · [Summer example](input/summer_tire.jpg)

| Image | Original rows × columns | Original pixels | Resized rows × columns | Resized pixels |
| --- | ---: | ---: | ---: | ---: |
| Studded | 1,200 × 683 | 819,600 | 600 × 342 | 205,200 |
| Summer | 856 × 1,440 | 1,232,640 | 428 × 720 | 308,160 |

![Both tire photographs at the assigned half-resolution scale](results/original_images.png)

Both inputs and resized images are three-channel `uint8`. MATLAB applies `imresize(I,0.5)` before converting RGB to grayscale with `rgb2gray` and scaling to double with `im2double`. The script also accepts single-channel input. At half scale the measured grayscale ranges were [0, 1] and [0.00392, 1]. Grayscale retains the luminance difference between exposed metal and dark rubber, although a bright reflection can give a similar signal. A fixed component area in pixels represents a different physical area if camera distance or resolution changes.

![Grayscale images used by the detector](results/grayscale_comparison.png)

## Isolating the tread

The initial mask selects normalized intensity below **0.72**. A disk closing of radius 2 pixels bridges narrow gaps. The detector retains the largest 8-connected region and fills only enclosed holes smaller than 0.2% of its area (rounded to a pixel cutoff). This restores small bright islands inside the rubber while allowing large bright openings to survive. Dark parts of the winter tire’s center and parts of the summer rim or contact shadow can still enter the cleaned mask. Its area is a proxy for the tire footprint.

Both tires present the tread on the left. The detector searches from 8% to 92% of the mask height. On each row it keeps dark-mask pixels from 4% to 56% of the span between the leftmost and rightmost mask pixels. This geometric rule keeps much of the visible tread and excludes the right-hand rim, central opening, lettering and silhouette edges. It also excludes real studs near the ends and shoulders. It assumes this viewing direction and would need to be reconsidered for a mirrored or frontal view.

![Winter tire grayscale, initial mask, cleaned mask and outlined search region](results/studded_tire_mask.png)

![Summer tire grayscale, initial mask, cleaned mask and outlined search region](results/summer_tire_mask.png)

## Bright candidates and morphology

The primary rule selects `gray > 0.42` inside the search region. The median intensities there are 0.200 on the winter tire and 0.231 on the summer tire. At this threshold, bright patches of summer tread tend to remain connected and can be rejected by shape or size. Two exploratory local-contrast methods showed why separating more bright fragments can hurt.

- A white top-hat with radius 4 and response above 0.10, combined with the brightness threshold, produced 44 accepted components on the winter image and 28 on the summer image.
- Subtracting an 11 × 11 symmetrically padded local median and requiring a difference above 0.15 produced 122 and 17. The script retains this local-background comparison. Both variants split reflective rubber or tread texture into compact shapes and would classify the summer example as studded.

The final detector therefore uses the teacher’s absolute-brightness method as its primary path. This choice was informed by these two development images. The comparison uses the same search region, cleaning and shape criteria.

![Absolute brightness mask and supplementary median-background candidates](results/bright_candidate_comparison.png)

Cleaning removes 8-connected regions smaller than two pixels, fills enclosed holes and intersects the result with the search region. Hole filling can restore the darker center of a bright ring. Aggressive opening could erase small distant studs.

![Primary candidates before and after morphological cleaning](results/morphology_comparison.png)

## Measuring components and making the decision

Eight-neighbor connectivity groups adjacent bright pixels into one candidate. For each cleaned component, `regionprops` returns pixel area, boundary perimeter, eccentricity, centroid and bounding box. The centroid locates the component in image coordinates (column, row), and the bounding box describes its extent. Eccentricity approaches one for elongated shapes. Circularity is $4\pi A/P^2$ for positive finite perimeter and zero otherwise. Digital boundary estimates can give values above one for small regions.

The original shape thresholds were retained: **4–120 pixels** in area, **circularity ≥ 0.60**, and **eccentricity ≤ 0.85**. Each accepted component contributes one count. The common decision rule is **STUDDED TIRE when count > 10**. Density is reported both per cleaned tire-mask area and per searched area. [Image-level measurements](results/detection_metrics.csv) · [Accepted and rejected components](results/component_statistics.csv)

| Image | Candidate count (cleaned) | Accepted studs | Rejected | Stud density per 10,000 tire / search pixels | Prediction | Expected label |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| Studded example | 153 | 37 | 116 | 2.270 / 4.902 | STUDDED TIRE | STUDDED TIRE |
| Summer example | 17 | 0 | 17 | 0 / 0 | NON-STUDDED TIRE | NON-STUDDED TIRE |

The winter tire mask covered **163,014 pixels (79.44%)** and the search region **75,485 (36.79%)** of the resized photograph. Brightness thresholding selected 17,856 pixels in 198 components. After cleaning there were 18,879 pixels in 153 components. The summer tire mask covered **88,479 pixels (28.71%)**, with **39,919 (12.95%)** searched. The initial 11,538 bright pixels in 32 components became 12,043 pixels in 17 components. Hole filling explains how the selected pixel area can grow even as the component count falls.

![Winter tire input, cleaned candidates and accepted boundaries](results/studded_tire_detection.png)

![Summer tire input, cleaned candidates and final overlay](results/summer_tire_detection.png)

![Counts compared with the common decision threshold](results/classification_comparison.png)

## Detection quality

A visual check used a 140 × 110 crop of the resized winter image, columns 35–174 and rows 241–350. Eight fully visible, ring-like stud heads were marked on the unlabelled crop before comparing them with the final overlay. Their approximate centers in full resized-image (x, y) coordinates were (76, 265), (169, 260), (46, 274), (120, 280), (150, 290), (100, 302), (160, 316), and (62, 339). These review marks were kept separate from threshold selection and the detector's inputs.

Excluding a three-pixel crop margin, the detector returned 12 centroids. Seven lay within four pixels of distinct reference centers. It missed the bright ring near (76, 265). Five extra centroids appeared without a matching stud head, including small tread features near (63, 246) and (148, 270). Several visible studs on the upper winter tread merge with bright rubber in the binary mask and do not receive individual outlines. The summer search region admits a thin sliver of contact shadow at the bottom. That patch and the broad bright rubber regions were all rejected in the primary run. The crop is a spot check. Neither full photograph has a verified inventory of every visible stud, and the back of each tire is outside the frame.

![Accepted green pluses and rejected orange crosses, full frame and tread detail](results/component_analysis.png)

## Threshold sensitivity

One parameter at a time was varied around the primary configuration. Brightness cutoffs 0.34 and 0.50 gave winter counts of 34 and 40, and summer counts of 2 and 2. Tightening circularity from 0.60 to 0.75 reduced the winter count from 37 to 33. Moving the upper area bound to 80 or 160 made no difference. Lowering the minimum area to 3 admitted two summer candidates. The strict decision thresholds of 6, 10 and 14 all separated the two examples. Across all eleven configurations per image the ranges were **33–40** and **0–2**. [Full sensitivity results](results/threshold_sensitivity.csv)

![Accepted counts and decision thresholds for both tires on common axes](results/threshold_sensitivity.png)

## Reproduction and verification

Run the following command from this directory. The [MATLAB script](tire_stud_detector.m) reads the supplied working copies and creates the results directory. It uses MATLAB R2026b Update 3 and Image Processing Toolbox on macOS, MacBook Air M3.

```bash
matlab -batch "tire_stud_detector"
```

Two complete final MATLAB runs produced identical component tables, metrics and sensitivity results, and identical raster data for each of the eleven 300-DPI figures. Assertions and an independent CSV check verified dimensions, search-region containment, component counts, circularity, acceptance gates, densities and decisions. All overlays and charts were inspected visually. The source JPEGs and local copies were compared byte for byte.

## AI assistance

ChatGPT and Codex assisted with MATLAB programming, experiment design, visual review and reporting. The detector uses fixed image-processing operations, measured geometry and a count rule. MATLAB generated the detections and figures locally.

## Conclusion

The absolute brightness and shape rules separated these two examples without learning from labels at runtime. The winter crop shows why the 37 accepted regions cannot be interpreted as an exact stud inventory. For a stronger evaluation, fix the rules and test additional independently labeled tires under varied lighting, sizes and poses. Use full visible-stud annotations to evaluate localization separately from tire-type decisions.
