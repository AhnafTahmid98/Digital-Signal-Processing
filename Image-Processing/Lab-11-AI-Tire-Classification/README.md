# Studded Tire Checkpoint

Could a roadside camera distinguish studded tires from non-studded tires well enough to refer a vehicle for inspection? This project compares a classical classifier with the teacher's pretrained YOLO11n classifier, then measures how both respond to simulated motion blur, low light and restoration. The decision concerns a **whole photograph**. The ground truth gives one label per image.

[Executed notebook](studded_tire_checkpoint.ipynb) · [Frozen configuration](configs/frozen_experiment.json) · [Measurements](results/tables) · [Verification record](docs/validation.md)

## Data and experimental design

The supplied archive contains 500 readable RGB JPEGs. Native widths range from 112 to 1,200 pixels and heights from 145 to 960 pixels. OpenCV decoded each to BGR. Images larger than 512 pixels on their longest side were reduced with area interpolation, preserving aspect ratio. All degradations, candidate areas, blur lengths and full-reference quality measurements refer to this working resolution.

| Official split | Non-studded | Studded | Purpose |
| --- | ---: | ---: | --- |
| Training | 175 | 175 | Fit the scaler and SVM |
| Validation | 38 | 38 | Select detector, SVM, Wiener regularization, decision threshold and challenge preprocessing |
| Test | 37 | 37 | Evaluate every frozen pipeline on the same images |

The 256-bit difference hash flagged 26 pairs within ten differing bits. Eleven crossed splits, 17 were byte-identical across the whole collection, and one near-pair had conflicting labels. Five validation images and three test images had a near-duplicate in another split. Shared visual content can inflate apparent generalization. A future split should keep near-duplicate clusters and all captures of a given tire or vehicle together and adjudicate conflicting labels. The primary experiment retained every official test image. [Pair list](results/tables/duplicate_audit.csv) · [Image inventory](results/tables/image_inventory.csv)

![Eight training examples per class](results/figures/dataset_examples.png)

The training grid shows close-ups with several clearly visible metal points alongside whole wheels where tread details occupy only a few pixels. Bright spokes and repeating tread edges provide competing cues. A tire stack photographed outdoors has a different background from an isolated wheel on white. A whole-image classifier can therefore exploit framing or background correlations.

## Classical vision and classification

Grayscale isolates intensity. CLAHE improves local contrast, Gaussian smoothing suppresses fine fluctuations, and Otsu thresholds the smoothed image into two intensity groups. Canny highlights boundaries. Opening removes small foreground islands and closing fills narrow gaps in the binary mask.

![Classical operations on one image per class](results/figures/classical_toolbox.png)

The detector uses an elliptical white top-hat after CLAHE. It thresholds at the larger of Otsu's threshold and the configured floor, then filters connected components by area. Validation selected an 11 × 11 kernel, floor 40 and area 6–400 pixels by maximum count-ranking ROC AUC. Its best AUC was only 0.442. Median counts were 146.5 on studded and 184 on non-studded validation images. In the overlays, some marked points coincide with bright inserts, but many also follow grooves, spokes and background texture. Two non-studded images produced 586 and 494 candidates. The overlays illustrate the limits of counting bright components. Image labels cannot establish stud-level precision or recall.

![Candidate counts on validation](results/figures/stud_candidate_boxplot.png)

![Validation count extremes and candidate centroids](results/figures/stud_candidate_examples.png)

The classifier concatenates four blob statistics with 1,764 HOG values from a 128 × 128 CLAHE grayscale image. HOG uses nine orientations, 16 × 16 cells and 2 × 2 cell blocks. For each candidate C, the scaler and RBF SVM were fitted solely on training images. C = 10 and 100 tied at 54/76 validation images correct. Grid order selected C = 10. [Detector search](results/tables/stud_detector_tuning.csv) · [SVM search](results/tables/classical_classifier_tuning.csv)

## Held-out baselines

The supplied model reported a classification head, 224 × 224 inference input, CPU execution and the vocabulary `{0: "nst", 1: "st"}`. We used the original weights for inference only. Default classifier decisions are the SVM margin sign and YOLO's highest-scoring class. Precision, recall and F1 use studded as positive.

| classifier | accuracy | precision | recall | F1 | TN | FP | FN | TP | 95% CI low | 95% CI high |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| YOLO | 0.905 | 0.841 | 1.000 | 0.914 | 30 | 7 | 0 | 37 | 0.838 | 0.960 |
| Classical | 0.689 | 0.684 | 0.703 | 0.693 | 25 | 12 | 11 | 26 | 0.581 | 0.797 |

![Classical confusion matrix](results/figures/classical_confusion_matrix.png)

![YOLO confusion matrix](results/figures/yolo_confusion_matrix.png)

All seven errors on the original test photographs were false positives. In the six shown below, close-up tread fills much of the frame in four views, while two show stacked tires. The strongest error (0.971 studded score) has shiny grooves and scattered bright specks. Another photograph includes a hand holding a coin against the tread. Those are visible confounders worth testing with targeted negatives. The images alone cannot identify which pixels drove the network. [Ranked errors](results/tables/yolo_errors.csv)

![Highest-confidence incorrect test decisions](results/figures/yolo_confident_errors.png)

## Degradation and restoration

The simulation convolves each channel with a normalized horizontal line using reflected boundaries. Low light raises normalized intensity to the chosen gamma, then adds Gaussian noise in 8-bit levels. The combined condition applies L = 15, gamma = 2 and noise SD = 10, in that order. The noise generator is initialized with 42 plus the image's position in the split. Blur spreads small bright points along the tread. Darkening reduces separation in shadows, and added noise introduces other bright points.

![Validation views of all seven degradations alongside the original](results/figures/degradation_grid.png)

The Wiener filter applies the conjugate of the optical transfer function divided by its squared magnitude plus K. An impulse test checks kernel centering. Blur uses reflected edges while FFT inversion assumes a periodic image, so opposite edges can interact. A small K amplifies noise where the transfer function is weak. Frequencies at a kernel zero cannot be recovered by inversion. Wrong kernels leave blur or introduce ringing around tread edges.

On L = 15 validation images, K = 0.01 maximized mean PSNR at 22.520 dB (SSIM 0.745). The SSIM maximum occurred at K = 0.003. The selection rule specified PSNR. The following held-out kernel comparison uses the same K throughout.

| Actual L (px) | Assumed L (px) | PSNR (dB) | SSIM |
| --- | --- | --- | --- |
| 15 | 15 | 22.324 | 0.740 |
| 15 | 9 | 18.020 | 0.298 |
| 15 | 21 | 16.547 | 0.296 |

![Validation PSNR across Wiener regularization values](results/figures/wiener_parameter_tuning.png)

![Matched and mismatched kernels on three test images](results/figures/wiener_kernel_comparison.png)

For low light, inverse gamma is followed by non-local means denoising with h = 5 and luminance CLAHE. For combined degradation the teacher's restoration applies Wiener inversion first. These are oracle-assisted experiments because the simulated gamma and blur length are known. Applying a linear inverse after nonlinear darkening, clipping and added noise only approximates the forward process.

Mean full-reference quality on 74 test images is shown below. An identical original has infinite PSNR and SSIM 1. Its PSNR standard deviation is undefined. The degradation table records sample standard deviations across images. [Degradation means and spread](results/tables/degradation_metrics.csv) · [Per-image quality](results/tables/image_quality.csv)

| condition | Before (dB) | SSIM before | After (dB) | SSIM after |
| --- | --- | --- | --- | --- |
| blur_L5 | 23.896 | 0.759 | 27.798 | 0.922 |
| blur_L15 | 19.726 | 0.461 | 22.324 | 0.740 |
| blur_L25 | 18.492 | 0.376 | 20.060 | 0.624 |
| blur_L35 | 17.784 | 0.335 | 18.809 | 0.548 |
| dark_g1.5_s5 | 18.579 | 0.836 | 19.397 | 0.830 |
| dark_g2.5_s15 | 12.187 | 0.420 | 15.340 | 0.580 |
| combined | 12.630 | 0.250 | 12.347 | 0.302 |

![Test quality with one standard deviation across images](results/figures/degradation_quality.png)

![Low-light and combined restoration examples](results/figures/lowlight_restoration.png)

![Mean quality before and after matched restoration](results/figures/restoration_quality_comparison.png)

## Robustness and paired uncertainty

Each entry is accuracy on the same 74 test images at the classifier's default decision rule. The original has two preprocessing choices and each degraded condition has three, giving 46 comparisons across the two classifiers. No classifier was refitted. [Full precision, recall, F1, confusion counts and intervals](results/tables/robustness_results.csv) · [All 3,404 individual decisions and scores](results/tables/per_image_predictions.csv)

| condition | Classical none | Classical clahe | Classical restore | YOLO none | YOLO clahe | YOLO restore |
| --- | --- | --- | --- | --- | --- | --- |
| original | 0.689 | 0.703 | — | 0.905 | 0.878 | — |
| blur_L5 | 0.689 | 0.649 | 0.635 | 0.905 | 0.851 | 0.932 |
| blur_L15 | 0.622 | 0.595 | 0.689 | 0.703 | 0.676 | 0.865 |
| blur_L25 | 0.541 | 0.568 | 0.608 | 0.595 | 0.595 | 0.743 |
| blur_L35 | 0.527 | 0.554 | 0.595 | 0.568 | 0.595 | 0.662 |
| dark_g1.5_s5 | 0.703 | 0.608 | 0.689 | 0.865 | 0.851 | 0.811 |
| dark_g2.5_s15 | 0.662 | 0.635 | 0.635 | 0.770 | 0.878 | 0.757 |
| combined | 0.608 | 0.608 | 0.595 | 0.662 | 0.581 | 0.662 |

Matched Wiener restoration increased YOLO accuracy at L = 15 by 16.2 percentage points (paired 95% interval +8.1 to +24.3) and at L = 25 by 14.9 points (+5.4 to +24.3). The L = 5 and L = 35 changes had intervals spanning zero. Under severe low light, CLAHE alone gained 10.8 points (+4.1 to +18.9), while full low-light restoration lost 1.4 points. On combined degradation, restoration preserved aggregate accuracy at 49/74 and CLAHE lost 8.1 points. Raw YOLO exceeded raw classical on the original, L = 5 and mild low-light sets with intervals above zero. The other raw-classifier differences remained unresolved.

![Accuracy across blur lengths with image-bootstrap intervals](results/figures/accuracy_vs_blur.png)

![YOLO accuracy by preprocessing method](results/figures/hybrid_performance_comparison.png)

![Accuracy, precision, recall and F1 across the test conditions](results/figures/robustness_heatmap.png)

Accuracy intervals use the 2.5th and 97.5th percentiles over 1,000 image resamples (seed 42). For differences, each resample uses the same image indices for both methods. In the table, CLAHE and restoration are measured against raw YOLO. A positive difference favors the named method. An interval spanning zero leaves the direction unresolved at this sample size. These exploratory intervals are unadjusted for multiple comparisons, and repeated images can make image-level uncertainty too small. [All paired comparisons](results/tables/bootstrap_comparisons.csv)

| condition | comparison | delta | low | high | Includes zero |
| --- | --- | --- | --- | --- | --- |
| original | clahe | -0.027 | -0.122 | 0.068 | True |
| original | YOLO minus Classical | 0.216 | 0.095 | 0.324 | False |
| blur_L15 | clahe | -0.027 | -0.108 | 0.068 | True |
| blur_L15 | restore | 0.162 | 0.081 | 0.243 | False |
| blur_L15 | YOLO minus Classical | 0.081 | -0.054 | 0.216 | True |
| combined | clahe | -0.081 | -0.176 | 0.014 | True |
| combined | restore | 0.000 | -0.135 | 0.149 | True |
| combined | YOLO minus Classical | 0.054 | -0.081 | 0.189 | True |

## Operating threshold and CPU runtime

Validation selected the lowest observed studded score giving at least 95% precision. Frozen threshold performance uses the greater-than-or-equal rule. The test precision–recall curves are descriptive. A predeclared pilot criterion required both accuracy ≥ 0.85 and precision ≥ 0.95 at this operating point. [All operating conditions](results/tables/decision_threshold_metrics.csv)

| split | condition | threshold | Referrals | accuracy | precision | recall | FP | FN |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| val | original | 0.476 | 38 | 0.974 | 0.974 | 0.974 | 1 | 1 |
| test | original | 0.476 | 44 | 0.905 | 0.841 | 1.000 | 7 | 0 |
| test | blur_L15 | 0.476 | 23 | 0.703 | 0.826 | 0.514 | 4 | 18 |
| test | combined | 0.476 | 30 | 0.662 | 0.700 | 0.568 | 9 | 16 |

![Validation threshold and descriptive test curves](results/figures/precision_recall_threshold.png)

Runtime includes image-to-decision processing in a warmed, single-image call on 50 validation images. SVM timing includes feature extraction. It excludes model loading, camera capture, file reads and external restoration.

| classifier | environment | CPU | Images | Mean ms/image | Images/s |
| --- | --- | --- | --- | --- | --- |
| YOLO | Darwin | Apple M3 | 50 | 6.163 | 162.255 |
| Classical | Darwin | Apple M3 | 50 | 5.210 | 191.953 |

## Bonus challenge

Identity, luminance CLAHE and mild gamma correction (0.85) were compared with an equal vote for each image across original, L = 15 and combined validation conditions. Identity and mild gamma each classified 177/228 condition-image cases correctly. The declared grid order selected identity. An identity pass preserves shape, BGR order and uint8 values and requires neither a degradation label nor a second model. Only the instructor can evaluate the hidden challenge set.

| pipeline | blur_L15 | combined | original |
| --- | --- | --- | --- |
| clahe | 0.671 | 0.579 | 0.868 |
| identity | 0.724 | 0.618 | 0.987 |
| mild_gamma | 0.776 | 0.592 | 0.961 |

![Validation accuracy for the three challenge candidates](results/figures/challenge_validation_comparison.png)

## Engineering memo to the city council

Council members, I recommend a supervised pilot that uses YOLO to refer tire photographs for human inspection. On the 74 original test images, YOLO found all 37 studded tires and flagged seven non-studded tires. Its accuracy was 90.5%, precision 84.1%, recall 100% and F1 0.914. The classical system achieved 68.9% accuracy, 68.4% precision, 70.3% recall and F1 0.693. The paired accuracy advantage for YOLO was 21.6 percentage points, with a 95% interval from 9.5 to 32.4 points. The dataset includes near-duplicates across splits, so independently collected photographs may give a smaller advantage.

A false positive could expose an innocent driver to a fine. A false negative lets a studded tire pass. For the pilot, retain the original photograph for review and ask for another capture when the tread is indistinct. Validation selected a studded-score threshold of 0.475768. Of 38 positive referrals, 37 were correct, giving 97.4% precision and 97.4% recall. On the original test set this same rule produced 44 referrals, seven false positives and zero false negatives. The scores have no established roadside calibration. Even the strongest incorrect prediction scored 0.971. A trained reviewer should verify physical evidence before any enforcement action.

We specified minimum accuracy of 85% and precision of 95% before test scoring. Only the five-pixel blur condition met both requirements with the frozen threshold. The original images missed the precision target. At fifteen pixels of blur, the system missed 18 studded tires and flagged four non-studded tires. Combined blur, darkness and noise produced sixteen misses and nine wrongful referrals. Matched deblurring helped at fifteen pixels, but it required knowledge of motion length. These trials cannot establish a safe vehicle speed, exposure time or darkness limit for a roadside camera.

On the Apple M3 CPU, warmed single-image YOLO inference averaged 6.16 milliseconds, approximately 162 images per second. Classical feature extraction and classification took 5.21 milliseconds, about 192 images per second. These figures exclude capture, transfer, optional restoration and review. Colab CPU timing remains pending, and embedded hardware has yet to be measured. Before choosing hardware, measure end-to-end delay, dropped frames and throughput from the proposed camera at the installation site.

Collect independently labeled roadside sequences at several speeds, distances and angles, during daylight, nighttime, rain and snow. Include wet reflective tread, hard negatives with bright stones or deep grooves, different cameras, manufacturers and tread patterns. Record vehicle identity in a privacy-preserving grouping scheme so repeated captures stay in one evaluation group. Reserve geographically separate sites for the final field trial. Use its referral precision, missed detections and reviewer workload to decide whether the pilot merits expansion.

## Reproducing the study

Use Python 3.12 from this assignment directory. The recorded local run used Python 3.12.13 on an Apple M3 MacBook Air. The lockfile resolves transitive dependencies and the requirements file records the installed direct versions.

Local package versions were numpy 1.26.4, pandas 2.3.3, opencv-python 4.11.0.86, matplotlib 3.10.9, scikit-image 0.26.0, scikit-learn 1.8.0, ultralytics 8.4.228, torch 2.10.0, torchvision 0.25.0, pillow 12.3.0, jupyter 1.1.1, nbformat 5.11.1, nbclient 0.11.0, ipykernel 7.4.0.

1. Place the teacher archive in `data/dataset_v2_split-20261125T220825Z-1-001.zip` (the shorter `dataset_v2_split.zip` also works) and the original weights in `models/best.pt`.
2. Run `uv sync --frozen --python 3.12`, then `uv run --frozen jupyter lab studded_tire_checkpoint.ipynb`. Select the project Python kernel, restart it and run all cells.
3. For batch execution in the same environment use `uv run --frozen jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=3600 studded_tire_checkpoint.ipynb`.
4. **Supplementary Google Colab CPU benchmark (pending):** open [the standalone benchmark in Colab](https://colab.research.google.com/github/AhnafTahmid98/Digital-Signal-Processing/blob/master/Image-Processing/Lab-11-AI-Tire-Classification/colab_cpu_benchmark.ipynb), sign in, select **Runtime → Change runtime type → CPU** (hardware accelerator **None** if shown), and choose **Run all**. When prompted, upload the unchanged teacher ZIP and `best.pt`. It installs an isolated Python 3.12 environment with pinned inference versions, verifies hashes, and measures 74 separate test-image calls after five single-image warm-ups. Save the downloaded `colab_cpu_benchmark.csv` and `colab_cpu_benchmark_evidence.zip`; also choose **File → Download → Download .ipynb** to preserve execution outputs. This does not rerun training, tuning, restoration or the full study. If automatic downloads are blocked, download the files from `/content/lab11_cpu_benchmark` in Colab's Files pane. The benchmark remains pending until its genuine hosted outputs are validated. [Notebook source](colab_cpu_benchmark.ipynb) · [Protocol and verification status](docs/validation.md#supplementary-colab-cpu-benchmark-pending).
5. The notebook verifies the input hashes before loading the model, extracts into `data/original`, and saves generated PNGs under `data/blur`, `data/lowlight`, `data/combined` and `data/restored`. Split, class and source filename identify each image. Allow several GB of temporary storage and memory. The [standalone challenge function](src/challenge_pipeline.py) exposes the frozen validation winner for the instructor.

## AI assistance and limitations

ChatGPT and Codex assisted with study implementation, notebook execution, verification, interpretation and report drafting. The experimental values come from executing the supplied data and weights. The instructor's model training provenance, independence of repeated captures, stud locations and hidden challenge labels were unavailable. Results apply to these images and simulated conditions. A field pilot needs independently labeled roadside recordings and device-specific timing.

## Conclusion

The original-image test favors YOLO over the classical baseline. The seven wrongful positives and sharp loss of recall under blur limit its use to human-reviewed screening. Restoration improved specific simulated conditions. A blanket preprocessing rule and automatic enforcement both lack support from this experiment.
