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
- The final notebook was checked against the nbformat schema, sequential code execution counts, embedded figures and absence of cell errors. All 18 exported PNGs were decoded and visually inspected. Report links were checked against files in the submission. The council memo contains 429 whitespace-delimited words. Both runs executed all 18 code cells.
- The hosted Google Colab runtime was inaccessible from this session. Its CPU benchmark and hidden challenge accuracy remain unverified. Local and hosted timing use the same warmed single-image benchmark when run in their respective environments.

## Execution protocol adjustments

Earlier starter sections scored test images before subsequent tuning. Those cells retain classifier setup and validation work. Part 6 now performs final scoring after the saved configuration, and Part 7 applies the frozen threshold. Strict vocabulary checking replaced the starter's positional fallback. The score for the positive class comes explicitly from the model's `st` index. Archive extraction and image decoding include path and integrity checks.

An independent bitwise implementation reproduced all 26 near-pairs. The standalone identity pipeline returned identical images for all 76 combined validation inputs.

The original helper definitions for CLAHE, condition construction, per-image seeding, PSF alignment, PSNR/SSIM, classifier metrics, bootstrap intervals and threshold selection were retained. All eight primary conditions and both official low-light gamma/noise pairs are represented. The validation tie between identity and mild gamma was resolved by grid order using integer counts to avoid floating-point tie ambiguity.

[Executed notebook](../studded_tire_checkpoint.ipynb) · [Frozen choices](../configs/frozen_experiment.json) · [Individual predictions](../results/tables/per_image_predictions.csv) · [Pinned local versions](../requirements.txt)


## Supplementary Colab CPU benchmark (pending)

On 6 December 2026 the public notebook opened successfully in the connected browser, but connecting a hosted runtime displayed **Google sign-in required**. The user had a signed-in Chrome session; that session was not exposed to the available browser tools. No hosted CPU benchmark was executed during preparation, and no Colab latency or hardware values are claimed.

The [standalone benchmark](../colab_cpu_benchmark.ipynb) is a supplementary execution path. Its `load_split` and `yolo_predict` definitions are copied verbatim from the completed notebook at commit `7656026`. It embeds the unchanged frozen configuration, the 74 ordered test image hashes, and the original baseline YOLO decisions for verification. The dataset ZIP and model hashes are checked before use and again after inference. Extraction checks official split counts, destination containment and symlinks. Only test images are decoded for inference.

The dependency cell creates an isolated Python 3.12 environment, using the original pinned inference package versions and CPU builds of PyTorch 2.10.0 and torchvision 0.25.0. It records exact installed versions. Host-level accelerator checks supplement the CPU device check because CPU-only PyTorch cannot detect an attached GPU. Effective input size is asserted as 224 × 224, vocabulary as `{0: "nst", 1: "st"}`, and inference as CPU FP32. The original OpenCV-one-thread/PyTorch-two-thread setup is preserved before model initialization; Ultralytics may override the latter, so the effective thread counts are recorded after warm-up rather than assumed.

Five single-image warm-ups precede 74 independently timed calls to the existing `yolo_predict([im])`, in the original sorted test order. `time.perf_counter` includes Ultralytics preprocessing, forward inference, postprocessing, NumPy probabilities, probability validation and the class decision. File decoding, initial aspect-preserving maximum-side resize, model loading, initialization/warm-up, external restoration, capture and transfer are excluded. Loading and total warm-up times are recorded separately. Summary statistics are mean, median, sample standard deviation (`ddof=1`), linearly interpolated 95th percentile, minimum, maximum and `1000 / mean_ms` classifier-only FPS.

The required `colab_cpu_benchmark.csv`, individual samples in `colab_cpu_benchmark_per_image.csv`, and provenance in `colab_cpu_benchmark_environment.json` support subsequent validation. The latter two and summary are bundled in `colab_cpu_benchmark_evidence.zip`; the executed notebook must also be downloaded to preserve visible outputs. These files are generated only after successful runtime, integrity and baseline-decision checks. No measurement CSV is included before actual execution.

Preparation checks validated the notebook schema and all code-cell syntax, exact helper-function equivalence, the frozen configuration, archive rejection on a bad hash, extraction and all 74 test image hashes/order/class counts. Two local smoke predictions (one per class) matched the saved scores within `1e-5`, with the expected model mapping, FP32 CPU execution and 224 × 224 input. Deterministic tests checked single-image timing and summary statistics, plus rejection of GPU/TPU allocations independently of PyTorch. A Linux/Python 3.12 dependency-resolution dry run succeeded with the pinned CPU PyTorch wheels; this verifies resolution, not hosted installation. **These local checks are not hosted measurements.** Hosted installation, upload widgets, full execution and downloads remain unverified until the user runs the notebook.

No fitted SVM artifact was saved, so the optional classical Colab comparison is omitted to avoid prohibited retraining. The existing MacBook timings used 50 validation images; this supplementary run uses all 74 test images and a different warm-up protocol. Any future comparison must note those differences. Neither desktop nor hosted CPU measurements establish performance on a Raspberry Pi, Jetson, or another embedded roadside device. The original runtime CSV, classification results, frozen parameters, main executed notebook and 429-word engineering memo remain unchanged while Colab evidence is pending.
