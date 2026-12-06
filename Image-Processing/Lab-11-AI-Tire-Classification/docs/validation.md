# Verification record

## Inputs and split integrity

| Course asset | SHA-256 |
| --- | --- |
| Dataset ZIP | `515c217e75b927442622aa600725e2266dd355f0ba7c5597500c41a3a1b2cb89` |
| Classifier weights (3,188,162 bytes) | `817a00f0e56cd51e7e554f6ff842874ae1e6ba3428d2d9a7a097a5409f6eb977` |

The project copies and Desktop originals were compared after execution, including the original starter notebook. Each of the 500 extracted JPEGs was checked against its recorded SHA-256. The archive was preflighted for destination containment and symbolic links. Image verification and OpenCV decoding succeeded for every file. The 17 byte-identical pairs are included in the 26 perceptual near-pairs. The conflicting pair is byte-identical across train and validation.

## Execution and numerical checks

- The starter's ten self-checks passed. Additional checks covered zero candidates and the Fourier kernel's response to a centered impulse.
- Both clean kernels used the official split order, seed 42, aspect-preserving maximum side of 512 pixels and the same CPU weights. The 350-row standardized SVM feature matrix had 1,768 columns. All tuning and the threshold freeze preceded test classification. The pretrained model's own training history is unavailable.
- The scoped notebook writes all 2,100 validation and test derivatives as lossless PNGs. Counts are 600 motion-blurred, 300 low-light, 150 combined and 1,050 restored. The source filename, including its original extension, is retained before the new PNG suffix.
- The 46 classifier/condition/preprocessing combinations each contained the same ordered 74 test identifiers. Accuracy, precision, recall, F1 and all four confusion counts were independently reconstructed from the 3,404 saved decisions. The default YOLO decision uses the highest-probability class. The separate referral experiment thresholds the saved positive-class score.
- Both individual accuracy and paired difference intervals were independently recalculated with 1,000 resamples. All eight held-out threshold confusion matrices were recomputed from per-image scores. All non-timing CSVs and frozen choices were compared across local executions. Timing varies between runs.
- The final notebook was checked against the nbformat schema, sequential code execution counts, embedded figures and absence of cell errors. All 18 exported PNGs were decoded and visually inspected. Report links were checked against files in the submission. The original council memo contained 429 whitespace-delimited words; the finalized memo contains 457 and is included in both README and the primary notebook. Both original local runs executed all 18 code cells.
- The user subsequently supplied an executed Google Colab notebook and runtime CSV on 6 December 2026. Their hosted CPU timing has now been verified and integrated as described below. Hidden challenge accuracy remains instructor-only and unverified.

## Execution protocol adjustments

Earlier starter sections scored test images before subsequent tuning. Those cells retain classifier setup and validation work. Part 6 now performs final scoring after the saved configuration, and Part 7 applies the frozen threshold. Strict vocabulary checking replaced the starter's positional fallback. The score for the positive class comes explicitly from the model's `st` index. Archive extraction and image decoding include path and integrity checks.

An independent bitwise implementation reproduced all 26 near-pairs. The standalone identity pipeline returned identical images for all 76 combined validation inputs.

The original helper definitions for CLAHE, condition construction, per-image seeding, PSF alignment, PSNR/SSIM, classifier metrics, bootstrap intervals and threshold selection were retained. All eight primary conditions and both official low-light gamma/noise pairs are represented. The validation tie between identity and mild gamma was resolved by grid order using integer counts to avoid floating-point tie ambiguity.

[Executed notebook](../studded_tire_checkpoint.ipynb) · [Frozen choices](../configs/frozen_experiment.json) · [Individual predictions](../results/tables/per_image_predictions.csv) · [Pinned local versions](../requirements.txt)

## Verified Google Colab CPU execution

On 6 December 2026 the user supplied Desktop `colab_runtime.csv` and `studded_tire_checkpoint.ipynb`. No duplicate-suffixed candidates were present. The originals were read only and hashed before and after integration. The [raw CSV](../results/evidence/colab/colab_runtime.csv) and [raw executed notebook](../results/evidence/colab/studded_tire_checkpoint_colab.ipynb) are archived byte-for-byte; their SHA-256 values are in the [environment record](../results/evidence/colab/environment.json).

The hosted execution is supported by the user's Colab provenance, `google.colab` detection in the unchanged setup, `/content` output paths, Linux x86_64 setup output, `Google Colab` runtime rows, and the model's printed `device cpu`. The recorded CPU is **Intel(R) Xeon(R) CPU @ 2.20GHz**; its exact SKU was not recorded. Both input SHA-256 assertions succeeded, as did the final archive/model integrity assertions. The model reports a classification task, `{0: 'nst', 1: 'st'}` mapping and `[224, 224]` input.

All 18 original code-cell sources match the primary notebook exactly. Their saved execution counts are consecutive from 7 to 24. The self-checks pass, the 500-image audit passes, all original figures and numerical displays are present, and no cell contains a saved error output. The raw notebook contains 46 cells and 20 embedded PNGs: the 42 original cells, four additional code cells and two extra charts. Those extra cells were executed later and are not in execution order; one chart is placed before `R` is defined. The download therefore records a successful core execution plus later interactive additions, not proof that its current complete cell order will run from an empty kernel. The primary notebook retains its clean original implementation, all 18 original M3 figure outputs and original code execution counts, and adds a clearly labeled appendix of genuine Colab output excerpts. It is the reproduction entry point; the raw download is provenance evidence. No original code output was relabeled as Colab, and no experiments were run during integration.

### Recorded software environment

| Package / interpreter | Original MacBook run | Colab executed setup output |
| --- | --- | --- |
| Python | 3.12.13 | 3.13.18 |
| NumPy | 1.26.4 | 2.4.6 |
| pandas | 2.3.3 | 2.2.3 |
| OpenCV package | 4.11.0.86 | 5.1.0.95 |
| matplotlib | 3.10.9 | 3.10.0 |
| scikit-image | 0.26.0 | 0.25.2 |
| scikit-learn | 1.8.0 | 1.6.1 |
| Ultralytics | 8.4.228 | 8.4.228 |
| PyTorch | 2.10.0 | 2.14.1+cpu |
| torchvision | 0.25.0 | 0.29.1+cpu |
| Pillow | 12.3.0 | 11.3.0 |

The raw notebook's top-level `language_info.version` remains 3.12.13, inherited from the earlier notebook. The executed setup explicitly prints 3.13.18 and is the source for the actual Colab interpreter version. The environment JSON preserves the other printed package versions. The local requirements and lockfile remain unchanged; they are not presented as the installed Colab environment.

### Runtime protocol and comparison

Both accepted runs used the original `ms_per_image` helper and the same first **50 sorted validation images** (38 non-studded, 12 studded). Each classifier receives one **two-image warm-up call** outside the timer, followed by 50 **single-image** predictions. The timer wraps the whole loop with `time.perf_counter`; elapsed time divided by 50 is mean latency. This is single-image latency rather than batch throughput. The same 74 test images still underpin classification evaluation; they were not the timed sample.

| Classifier | Execution environment | CPU | Images measured | Mean ms/image | Median ms/image | Approx. FPS |
| --- | --- | --- | ---: | ---: | --- | ---: |
| YOLO11n | MacBook Air / macOS | Apple M3 | 50 validation | 6.163 | Not recorded | 162.255 |
| HOG + blobs + SVM | MacBook Air / macOS | Apple M3 | 50 validation | 5.210 | Not recorded | 191.953 |
| YOLO11n | Google Colab / Linux | Intel Xeon @ 2.20 GHz | 50 validation | 18.724 | Not recorded | 53.408 |
| HOG + blobs + SVM | Google Colab / Linux | Intel Xeon @ 2.20 GHz | 50 validation | 9.395 | Not recorded | 106.435 |


The full-precision Colab CSV matches both runtime displays (executions 16 and 23) to their six displayed decimal places. FPS is independently checked as `1000 / mean_ms`. The combined runtime CSV appends two Colab rows while retaining both original M3 rows byte-for-byte. Colab mean latency is 3.04× the M3 mean for YOLO and 1.80× for classical processing; those ratios combine hardware and software differences.

YOLO timing includes its original wrapper, Ultralytics preprocessing, forward inference, probability conversion/validation and class decision. Classical timing includes HOG/blob features, scaling and SVM decision. Both include loop overhead and exclude file reads, initial 512-pixel working resize, model loading, warm-up, external restoration, capture and transfer. Loading is outside the timer but its duration was not recorded. The setup requests one OpenCV and two PyTorch threads; effective counts after library initialization are not printed and are not assumed. Per-image timing samples, median, sample standard deviation, p95, minimum and maximum are unavailable and cannot be reconstructed from the mean. Neither these desktop nor hosted measurements establish performance on roadside embedded hardware.

The optional `colab_cpu_benchmark.ipynb` remains an **unexecuted extended protocol** for 74 test images and latency distributions. It was prepared before the user supplied the full-study run and is not the source of the accepted measurements. The required hosted mean CPU benchmark is complete; optional distribution measurements are not represented as completed.

## Colab classification and numerical comparison

The primary frozen configuration and all original classification tables remain unchanged. The downloaded full notebook independently ran the existing training/validation workflow, rather than the optional frozen-only timing notebook. No new training, tuning, inference or parameter selection was performed during this integration. The following differences are reported separately instead of replacing the primary study.

- Original-image baseline confusion counts agree: YOLO TN=30, FP=7, FN=0, TP=37; classical TN=25, FP=12, FN=11, TP=26. Their displayed accuracy, precision, recall and F1 agree with the original report.
- All 23 YOLO robustness rows and 21 of 23 classical rows agree in aggregate metrics and intervals at the three-decimal display precision. Two classical rows differ as shown below. [Extracted displayed table](../results/evidence/colab/robustness_displayed.csv) contains **rounded notebook output**, not a full-precision export.
- All 23 paired bootstrap comparison rows agree at displayed precision. All nine operating-point rows agree in confusion counts and displayed metrics. This does not prove that the local threshold applied to Colab scores would give identical decisions: the raw full-score data were not supplied.
- Detector selection (kernel 11, floor 40, area 6–400), SVM C=10, HOG settings, Wiener K=0.01 and the identity bonus winner agree. The complete printed Colab configuration differs from the original only in its validation-selected threshold: **0.47576838731765747** versus the retained **0.4757678806781769** (difference approximately 5.07e-7). The Colab value is recorded as evidence and is not adopted.
- Small component-count, YOLO confidence and restoration-quality differences are also visible. For example, the non-studded validation mean candidate count changes from 196.000000 to 196.026316, and the confidence for `test/nst/34.jpg` is displayed as 0.805399 instead of the primary 0.8053996. Shared source and matching input hashes with different library versions/architecture make environment sensitivity a plausible explanation; no controlled package-by-package causal test was performed.
- The Colab per-image prediction CSV was not among the supplied files. It is therefore impossible to establish bitwise equality of all 3,404 predictions/scores or identify the changed individual decisions from aggregate displays alone. The 3,404 **original** records are preserved and independently checked against all 46 primary metric rows.

| Classical condition / preprocessing | Primary correct | Colab correct | Primary TN / FP | Colab TN / FP | TP / FN in both |
| --- | ---: | ---: | --- | --- | --- |
| blur_L15 / clahe | 44/74 | 45/74 | 35 / 2 | 36 / 1 | 9 / 28 |
| combined / restore | 44/74 | 45/74 | 12 / 25 | 13 / 24 | 32 / 5 |

## Final assignment audit

| Section | Verified submission evidence |
| --- | --- |
| Part 0 — Setup and data audit | 500 inventory entries and original image hashes; official 350/76/74 split; 37+37 test classes; original near-duplicate/leakage caveat retained; both supplied input hashes match. |
| Part 1 — Classical image processing | Toolbox, detector selection, counts and overlays remain visible; fixed detector parameters preserved. |
| Part 2 — Classical classifier | Training/validation source and selected C=10 preserved; 1,768 features, original baseline metrics and confusion figure retained. |
| Part 3 — YOLO baseline | Original weights/class mapping/CPU 224 input verified; baseline confusion counts and confident-error outputs retained; actual Colab timing evidence added. |
| Part 4 — Degradation simulation | All original conditions, seed handling and BGR maximum-side-512 preparation unchanged; degradation grid and quality tables remain present. |
| Part 5 — Restoration | Wiener validation search, K=0.01, matched/mismatched kernels and low-light restoration source/results preserved. |
| Part 6 — Robustness experiment | All 46 primary rows and 3,404 original prediction records preserved; recomputed metrics/intervals agree; 74 identical ordered IDs in each group; Colab discrepancies documented separately. |
| Part 7 — Engineering recommendation | Actual local/hosted CPU comparison, fixed referral threshold, reliability criteria, hardware limits and identical 457-word memo in README and notebook. |
| Bonus challenge | Original identity pipeline unchanged; validation comparison/tie-break and 47/76 combined validation result retained; hidden-set evaluation belongs to the instructor. |

The final notebook passes nbformat validation, has no saved error outputs and retains all original experimental outputs. In the timing cell, only the CSV export was revised to preserve other hosts’ measurements on rerun. A separately executed reporting cell reads the four archived rows. Its execution count starts at one in a fresh kernel. All 18 original exported figures and embedded PNGs decode successfully; README image/file links resolve. The original prediction, metrics and frozen-configuration files are checked against the pre-integration SHA-256 snapshot. Desktop originals remain unchanged. The dataset ZIP, model and all 500 image-inventory hashes are reverified. No new split changes, test-based tuning or additional leakage were introduced; existing cross-split duplicate limitations remain documented. The staged content includes only intended Lab 11 files, with no dataset/model uploads or credential material. The raw evidence notebook is the only full additional notebook execution artifact; its output provenance is explicitly distinguished from the primary M3 run.
