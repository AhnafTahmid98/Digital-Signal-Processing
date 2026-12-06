# Lab 08 — Hybrid K-means and SqueezeNet classification

Does isolating one color cluster help SqueezeNet classify MATLAB’s peppers photograph? The assigned hybrid pipeline keeps cluster 2 against a black background. The baseline classifies the entire photograph with the same model, resize operation, and CPU settings.

![The assigned pipeline from the peppers photograph through its mask to the classifier input](results/hybrid_pipeline.png)

## Image and classifier

MATLAB’s bundled `peppers.png` contains 196,608 pixels in a 384 × 512 frame with three unsigned 8-bit RGB channels. The scene contains several peppers, including red, yellow and green surfaces, together with garlic and background fabric. It supplies one image-level classification example.

![Original RGB peppers photograph](results/original_image.png)

The experiment ran on a MacBook Air M3 CPU under macOS with MATLAB R2026b Update 3. Image Processing Toolbox and Deep Learning Toolbox were installed and licensed. The teacher’s `squeezenet` call loaded a pretrained `DAGNetwork`. Its input layer requires 227 × 227 × 3, and its output layer supplies 1,000 class labels. The class list includes **bell pepper**, which was selected as the target from the photograph’s subject before comparing scores.

MathWorks recommends `imagePretrainedNetwork("squeezenet")` for new code. The original loader and the network’s `classify` method both worked here. The weights were available locally with Deep Learning Toolbox. [MathWorks SqueezeNet documentation](https://www.mathworks.com/help/deeplearning/ref/squeezenet.html)

## Traditional color segmentation

RGB records the red, green and blue channels. Conversion to CIE Lab separates lightness (L*) from the green–red (a*) and blue–yellow (b*) axes. Two-dimensional K-means uses only a* and b*, stored in single precision. Its assignments group pixels by distance to chromatic centroids, reducing the direct influence of lightness. Each centroid is the mean of the chromatic coordinates assigned to that cluster.

| Cluster | Pixels | Area | Mean a* | Mean b* | Mean RGB (0–255) |
| --- | ---: | ---: | ---: | ---: | --- |
| 1 | 143,281 | 72.88% | 13.37 | 1.68 | 92.06, 66.04, 67.57 |
| 2 | 53,327 | 27.12% | 48.15 | 46.12 | 197.94, 67.34, 30.94 |

Cluster 2 retains much of the red and orange produce and parts of the central yellow pepper. The green stems, garlic, cloth and even some highlights on the yellow pepper fall into cluster 1. Several peppers share a cluster, while some individual peppers are split across both. The assigned mask removes 72.88% of the frame.

![Original, color-coded labels, cluster 2 isolation and both binary masks](results/kmeans_segmentation.png)

A logical mask is applied at the original resolution across all three RGB channels. Pixels inside keep their original RGB values and pixels outside become black. The teacher’s choice of label 2 is fixed. Cluster numbers can swap with a different initialization, and disconnected patches can share a label. The complementary cluster is evaluated independently.

![Both cluster masks alongside their retained pixels on black backgrounds](results/cluster_selection_comparison.png)

## Classification and controlled comparisons

The traditional stage assigns a cluster to each pixel. SqueezeNet instead produces one score per class for the whole resized image. Its pretrained convolution kernels extract spatial patterns from color, texture and shape, which later layers combine into class scores. Every method uses the same default `imresize` operation to meet the network’s fixed dimensions. Resizing the 4:3 photograph directly to a square alters its proportions.

| Method | Predicted class | Top score | Bell pepper score | Bell pepper rank | Target change (pp) |
| --- | --- | ---: | ---: | ---: | ---: |
| Original | bell pepper | 0.41723 | 0.417227 | 1 | +0.00 |
| Cluster 2 | sea slug | 0.32842 | 0.000079 | 61 | -41.71 |
| Cluster 1 | ladybug | 0.18902 | 0.006838 | 22 | -41.04 |
| Cluster 2 crop | piggy bank | 0.63287 | 0.004353 | 11 | -41.29 |
| Cluster 2 gray | bell pepper | 0.27464 | 0.274639 | 1 | -14.26 |

With the full photograph, bell pepper leads cucumber by just 0.02173. For the assigned cluster-2 mask, sea slug, piggy bank and jack-o'-lantern occupy the first three places. Bell pepper drops to rank 61 and loses **41.71 percentage points**. The complementary cluster raises bell pepper to rank 22 but gives the highest score to ladybug. Changing clusters after looking at these scores would bias the comparison.

![Original, cluster 2 and cluster 1 network inputs with their predictions](results/original_vs_hybrid.png)

![Assigned cluster 2 input and its five highest SqueezeNet scores](results/ai_classification.png)

The normalized scores below use a 0–1 scale. A change of 0.01 corresponds to one percentage point. Ranks and labels come from the network’s output order. The script verifies that scores sum to one and uses them directly. [Classification metrics](results/classification_metrics.csv) · [Top five predictions for every method](results/top5_predictions.csv)

![Ranked class scores for all five inputs on the same axis scale](results/classification_scores.png)

## Crop and background

The crop is the tight rectangle enclosing every cluster-2 pixel, including disconnected regions. In one-based image coordinates it spans rows **109–352** and columns **3–508**, giving a **244 × 506** RGB crop. Its 53,327 retained pixels fill 43.19% of the crop, compared with 27.12% of the full frame. Resizing that wide crop to 227 × 227 enlarges the fragments vertically relative to the full-frame resize. Bell pepper rises to rank 11, while piggy bank becomes the top class at 0.63287. This is the highest top score in the experiment, assigned to a class inconsistent with the scene.

The gray comparison keeps the full cluster-2 mask, pixel positions and resize fixed. Before resizing, every removed RGB pixel becomes [128, 128, 128] instead of [0, 0, 0]. This single change restores bell pepper to rank 1, though its score remains **14.26 percentage points below** the unsegmented baseline. Black holes, cut boundaries and broad uniform regions visibly alter the input. The experiment demonstrates sensitivity to the fill color. It cannot identify which internal feature caused a particular prediction.

![Full original, cluster 2 on black, its bounding-box crop and the same cluster on gray](results/preprocessing_comparison.png)

## CPU performance

The model took **1.728 s** to load. After one warm-up, the median of five CPU runs on the same image was **15.24 ms** for the AI-only pipeline and **81.72 ms** for the assigned hybrid pipeline. Both totals include resizing and classification. Component medians were **65.35 ms** for RGB-to-Lab conversion plus K-means, **3.73 ms** for masking plus resizing, and **12.25 ms** for hybrid inference. Timers exclude model loading, plotting and file I/O. Each median was computed separately.

Segmentation dominated the extra cost. The hybrid path took about **5.36 times** as long while lowering the subject-class score. This benchmark measures batch MATLAB on this Mac and image size.

## Reproduce the experiment

From the Lab 08 directory, run the following command with MATLAB, Image Processing Toolbox and Deep Learning Toolbox installed.

```bash
matlab -batch "hybrid_traditional_ai"
```

The [MATLAB script](hybrid_traditional_ai.m) sets Twister seed 42 immediately before segmentation, exports eight 300-DPI figures, and writes three CSV files. It checks cluster coverage, dimensions, retained and replaced RGB values, normalized score ranges and sums, rank ordering, and agreement between the returned label and the highest score. [Cluster measurements](results/cluster_statistics.csv)

Two fresh MATLAB batch executions reproduced all three CSV files byte for byte and all eight PNG rasters pixel for pixel. The fixed seed reproduced the full label map on each timed hybrid pass as well. Visual inspection covered all image panels, both complementary masks, the input proportions, all ranked bar labels and the common 0–1 score axes.

## Limitations and conclusion

Color segmentation harmed recognition of bell pepper on this image under the teacher’s preprocessing rule. It discarded whole green peppers and portions of other peppers, together with the spatial context of the scene. The gray-background result shows that the surviving fragments still provide some evidence for the subject. This single photograph contains several objects and SqueezeNet must choose from its learned vocabulary. One top-ranked label and its normalized score do not measure dataset-level accuracy.

An evaluation of accuracy would require multiple independently labeled images and a held-out test set. Fix the cluster-selection, crop and background rules before testing. Compare paired top-one and top-five accuracy for the original and processed inputs and report uncertainty across images. A segmentation evaluation would separately require reference masks.

## AI assistance

ChatGPT and Codex assisted with the experimental comparison, MATLAB implementation, verification, and writing. The class predictions came from pretrained SqueezeNet running locally. MATLAB generated the figures and numerical results.
