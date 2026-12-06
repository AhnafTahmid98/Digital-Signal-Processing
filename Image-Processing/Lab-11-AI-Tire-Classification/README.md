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

Both environments used the unchanged benchmark from the completed notebook: one two-image warm-up call, followed by 50 single-image calls on the first 50 sorted validation images (38 non-studded, 12 studded). A `time.perf_counter` interval around the loop is divided by 50. YOLO uses CPU inference with a 224 × 224 input; SVM timing includes feature extraction. Timing includes prediction-wrapper and loop overhead, and excludes model loading, camera capture, file reads, initial working-resolution resize and external restoration.

| Classifier | Execution environment | CPU | Images measured | Mean ms/image | Median ms/image | Approx. FPS |
| --- | --- | --- | ---: | ---: | --- | ---: |
| YOLO11n | MacBook Air / macOS | Apple M3 | 50 validation | 6.163 | Not recorded | 162.255 |
| HOG + blobs + SVM | MacBook Air / macOS | Apple M3 | 50 validation | 5.210 | Not recorded | 191.953 |
| YOLO11n | Google Colab / Linux | Intel Xeon @ 2.20 GHz | 50 validation | 18.724 | Not recorded | 53.408 |
| HOG + blobs + SVM | Google Colab / Linux | Intel Xeon @ 2.20 GHz | 50 validation | 9.395 | Not recorded | 106.435 |

The Colab mean latency was 3.04× the M3 latency for YOLO and 1.80× for the classical pipeline. FPS is `1000 / mean_ms`, an approximate classifier-only sequential capacity. Hardware and library versions both changed, so these ratios do not isolate CPU performance. Median, standard deviation, p95, min/max, separate model-loading time and effective thread counts were not recorded and cannot be recovered from aggregate means. The exact Xeon SKU was not reported. The same 74 test images underpin classification evaluation; **50 validation images**, not 74 test images, were timed in each accepted run.

The downloaded Colab notebook records Linux x86_64, Python 3.13.18, PyTorch 2.14.1+cpu, torchvision 0.29.1+cpu, Ultralytics 8.4.228, NumPy 2.4.6 and OpenCV 5.1.0.95. All 18 original code cells are unchanged and have consecutive execution counts 7–24, embedded outputs and no saved execution errors. The downloaded CSV matches both displayed runtime tables. The final notebook displays the combined CSV. Future benchmark runs replace only the rows for the current environment and CPU. [Combined runtime CSV](results/tables/runtime.csv) · [Unmodified Colab CSV](results/evidence/colab/colab_runtime.csv) · [Executed Colab evidence](results/evidence/colab/studded_tire_checkpoint_colab.ipynb) · [Recorded environment](results/evidence/colab/environment.json).

The original YOLO and classical baseline confusion counts agree across environments. Forty-four of 46 robustness rows agree at the displayed precision. Classical `blur_L15` + CLAHE and classical `combined` + restoration each have one fewer false positive in Colab, raising accuracy from 44/74 to 45/74. Colab also reselected a slightly different validation threshold, 0.47576838731765747, versus the retained 0.4757678806781769. These differences are consistent with environment sensitivity; their precise cause was not isolated. The original frozen configuration, 46 primary experiment rows and 3,404 predictions remain authoritative and unchanged. Colab's individual prediction CSV was not supplied, so agreement of every individual prediction or score is not claimed. [Detailed comparison](docs/validation.md#colab-classification-and-numerical-comparison).

Neither desktop nor hosted CPU timings establish actual throughput or latency on a Raspberry Pi, Jetson, or another roadside embedded device. Camera-to-decision performance needs measurements on the intended installation hardware.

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

On the Apple M3 CPU, warmed single-image YOLO inference averaged 6.16 milliseconds, approximately 162 images per second. Google Colab's Intel Xeon CPU at 2.20 GHz averaged 18.72 milliseconds, about 53 images per second. Classical feature extraction and classification took 5.21 milliseconds locally and 9.40 milliseconds in Colab. Both benchmarks timed 50 validation images and excluded capture, transfer, loading and optional restoration. Different library versions also limit hardware comparisons. Neither desktop nor hosted measurements establish performance on a roadside embedded device. Before choosing hardware, measure end-to-end delay, dropped frames and throughput from the proposed camera at the installation site.

Collect independently labeled roadside sequences at several speeds, distances and angles, during daylight, nighttime, rain and snow. Include wet reflective tread, hard negatives with bright stones or deep grooves, different cameras, manufacturers and tread patterns. Record vehicle identity in a privacy-preserving grouping scheme so repeated captures stay in one evaluation group. Reserve geographically separate sites for the final field trial. Use its referral precision, missed detections and reviewer workload to decide whether the pilot merits expansion.

## Reproducing the study

**Run reproductions in a disposable copy of the entire Lab 11 directory, including its inputs and supporting files; do not execute in the finalized submission directory.** The notebook regenerates configuration/results and overwrites `runtime.csv` with that run’s two rows. Keep this submission and its four-row comparison intact. Apply all steps below inside the disposable copy.

Use Python 3.12 from that copied assignment directory. The recorded local run used Python 3.12.13 on an Apple M3 MacBook Air. The lockfile resolves transitive dependencies and the requirements file records the installed direct versions.

Local package versions were numpy 1.26.4, pandas 2.3.3, opencv-python 4.11.0.86, matplotlib 3.10.9, scikit-image 0.26.0, scikit-learn 1.8.0, ultralytics 8.4.228, torch 2.10.0, torchvision 0.25.0, pillow 12.3.0, jupyter 1.1.1, nbformat 5.11.1, nbclient 0.11.0, ipykernel 7.4.0.

1. Place the teacher archive in `data/dataset_v2_split-20261125T220825Z-1-001.zip` (the shorter `dataset_v2_split.zip` also works) and the original weights in `models/best.pt`.
2. Run `uv sync --frozen --python 3.12`, then `uv run --frozen jupyter lab studded_tire_checkpoint.ipynb`. Select the project Python kernel, restart it and run all cells.
3. For batch execution in the same environment use `uv run --frozen jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=3600 studded_tire_checkpoint.ipynb`.
4. **Google Colab CPU execution is verified.** The [unmodified executed download](results/evidence/colab/studded_tire_checkpoint_colab.ipynb), [raw runtime CSV](results/evidence/colab/colab_runtime.csv) and [environment record](results/evidence/colab/environment.json) preserve the submitted evidence. Use the main notebook as the clean reproduction entry point: the raw download includes four later helper/chart cells, including a chart positioned before its inputs exist. To reproduce the main study in Colab, work on a copy, select a hosted CPU runtime, upload the unchanged teacher ZIP and `best.pt` to `/content`, and run the original cells in order. A full rerun performs the original training/validation workflow; do not overwrite the primary frozen artifacts with results from a different environment. The main notebook retains the original M3 outputs and appends the Colab evidence with explicit provenance. The [optional extended benchmark](colab_cpu_benchmark.ipynb) provides 74-test-image latency distributions with pinned dependencies; it was not the source of the accepted 50-validation-image measurements and has not been executed.
5. The notebook verifies the input hashes before loading the model, extracts into `data/original`, and saves generated PNGs under `data/blur`, `data/lowlight`, `data/combined` and `data/restored`. Split, class and source filename identify each image. Allow several GB of temporary storage and memory. The [standalone challenge function](src/challenge_pipeline.py) exposes the frozen validation winner for the instructor.

## AI assistance and limitations

ChatGPT and Codex assisted with study implementation, notebook execution, verification, interpretation and report drafting. The experimental values come from executing the supplied data and weights. The instructor's model training provenance, independence of repeated captures, stud locations and hidden challenge labels were unavailable. Results apply to these images and simulated conditions. A field pilot needs independently labeled roadside recordings and device-specific timing.

## Conclusion

The original-image test favors YOLO over the classical baseline. The seven wrongful positives and sharp loss of recall under blur limit its use to human-reviewed screening. Restoration improved specific simulated conditions. A blanket preprocessing rule and automatic enforcement both lack support from this experiment.
