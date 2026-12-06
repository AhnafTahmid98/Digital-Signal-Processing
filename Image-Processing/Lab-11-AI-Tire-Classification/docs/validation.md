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
