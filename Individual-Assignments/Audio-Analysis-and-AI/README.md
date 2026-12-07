# Environmental Sound Classification Using Traditional MFCC Features and Pretrained YAMNet Embeddings

**Option A — Compare Sound Classifiers.** The two pipelines each classified 7/8 test clips correctly. Both methods saw the same eight held-out environmental recordings. [Executed analysis notebook](analysis.ipynb)

## Recordings and partitions

The teacher's *Audio Course Student Package* supplies a 40-clip ESC-50 subset, a fixed manifest and file hashes. The lecture's Block 4 defines the classification experiment. The ZIP's lecture notebook matched the separately supplied notebook byte-for-byte. The [audio manifest and audit](results/dataset_summary.csv) lists every filename, split, source group, recording URL, available attribution, digest and audio format.

| Class | Train | Validation | Test |
| --- | --- | --- | --- |
| clock_tick | 6 | 2 | 2 |
| crackling_fire | 6 | 2 | 2 |
| dog | 6 | 2 | 2 |
| rain | 6 | 2 | 2 |

All 40 recordings decoded. Original sampling rates were 44100 Hz, channel counts were 1, and the format was WAV (PCM_16). Durations ranged from 5.00 to 5.00 seconds, with a median of 5.00 seconds. No source group crossed a partition. There were 0 cross-partition duplicate sets by file hash and 0 by decoded working-waveform hash. These checks do not detect all similar-sounding recordings.

## Features and training

SoundFile decodes PCM to float32. The channel mean produces mono, and librosa uses high-quality SOXR resampling to 16 kHz when required. The pipelines use full-length waveforms at their recorded levels, without added silence, truncation or peak normalization. YAMNet handles its own patch framing internally.

**MFCC + SVM.** A 512-sample Hann window (32 ms) advances by 160 samples (10 ms). Forty Mel bands summarize short-time spectral power. A decibel transform compresses the energies, and the orthonormal type-II discrete cosine transform yields 20 cepstral coefficients. Frame means and standard deviations give 40 features per clip. StandardScaler and the balanced RBF SVM (C = 1, gamma = scale) fit only the 24 training rows.

**YAMNet + logistic regression.** The frozen AudioSet-pretrained network produces 1,024 embedding values per patch. The temporal mean produces one 1,024-dimensional feature vector per clip. This run computed embeddings directly from the waveforms. The classifier is a training-only StandardScaler followed by balanced logistic regression (C = 1, maximum 2,000 iterations, L-BFGS solver). The linear classifier learns the course labels while the neural network weights stay fixed. [Google YAMNet v1](https://tfhub.dev/google/yamnet/1) · [TensorFlow model tutorial](https://www.tensorflow.org/hub/tutorials/yamnet)

## Validation and test results

Both classifiers used the teacher's settings, with seed 42. The validation partition was scored without a hyperparameter search. Macro-F1 weights each of the four classes equally.

| Method | Validation accuracy | Validation macro-F1 |
| --- | --- | --- |
| MFCC + SVM | 0.750 | 0.750000 |
| YAMNet + logistic regression | 0.875 | 0.866667 |

| Method | Accuracy | Macro-F1 | Correct predictions | Incorrect predictions |
| --- | --- | --- | --- | --- |
| MFCC + SVM | 0.875 | 0.867 | 7 | 1 |
| YAMNet + logistic regression | 0.875 | 0.867 | 7 | 1 |

![Classifier performance](results/classifier_comparison.png)

![MFCC and SVM test confusion matrix](results/mfcc_svm_confusion_matrix.png)

![YAMNet and logistic regression test confusion matrix](results/yamnet_logistic_confusion_matrix.png)

Rows are true labels and columns are predicted labels. MFCC + SVM errors (true → predicted): clock_tick → dog (1). YAMNet + logistic regression errors (true → predicted): crackling_fire → rain (1). [Per-class precision, recall and F1](results/per_class_metrics.csv) · [Individual test decisions](results/test_predictions.csv) · [Test metrics](results/classifier_metrics.csv)

Two fresh Jupyter kernels produced byte-identical copies of all four CSV tables. An independent check reconstructed accuracy, macro-F1 and per-class scores from the eight saved predictions. The listening cell was also tested with playback enabled and emitted an 80,000-frame mono WAV at 16 kHz.

## Selected clip

The manifest labels **classification/5-186924-A-12.wav** as **crackling_fire**. MFCC + SVM predicted **crackling_fire** (one-vs-rest decision score 3.192). YAMNet + logistic regression predicted **rain** (assigned probability 0.769). The selection rule favors a disagreement, then a shared error. If both pipelines classify every clip correctly it selects the first test recording.

![Selected clip waveform](results/selected_audio_waveform.png)

![Selected clip spectrogram](results/selected_audio_spectrogram.png)

Across the selected clip, the 10th and 90th percentiles of frame RMS were 0.3905 and 0.6457 on the decoded amplitude scale. Both methods pool over time, so neither classifier sees the original sequence of events directly. In the log-Mel spectrogram, a band of low-frequency energy persists across almost the full five seconds, with brief vertical streaks extending into higher bands. A plausible explanation for the rain decision is that averaging YAMNet’s patch embeddings emphasizes the persistent texture and dilutes short events. The plots alone cannot establish which features drove the classifier.

**Student listening observation.** The clip sounded like rain with thunder to me. The impression of rain agrees with YAMNet’s prediction. The course manifest labels this clip as crackling fire, which is the reference for both classifiers.

The selected recording derives from *Fire_Loop.wav* by ReadeOnly, credited under CC0 in the course package. [Original recording on Freesound](https://freesound.org/people/ReadeOnly/sounds/186924/)

## Conclusion and limitations

The two pipelines each classified 7/8 test clips correctly. With only two clips per class, one decision changes overall accuracy by 12.5 percentage points and per-class recall by 50 points. This test compares the combination of representation and classifier. A follow-up could hold logistic regression fixed and compare both representations on a new, source-grouped evaluation set. Overlap with YAMNet’s pretraining material has not been ruled out.

## Reproduction and attribution

1. Place the original `Audio_Course_Student_Package.zip` in `course/` or beside the notebook.
2. On the Mac, run `uv sync --frozen --python 3.12` from this directory and open `uv run --frozen jupyter lab analysis.ipynb`. The measured environment was Python 3.12.13, macOS on Apple M3. [Exact package versions](requirements.txt) · [Dependency lock](uv.lock)
   If Matplotlib 3.10.1 raises a macOS font-discovery error mentioning `_items`, launch the synced environment with `PATH="$PWD/.venv/bin:/usr/bin:/bin" .venv/bin/jupyter lab analysis.ipynb`. This lets Matplotlib use its bundled fonts.
3. On Colab use a compatible Python 3.12 CPU runtime. Upload the notebook, requirements file and ZIP to `/content`, install `%pip install -r /content/requirements.txt`, restart the kernel, then run all cells. YAMNet loads from its official handle on first use. A local copy of that SavedModel can also be placed in `models/yamnet/`. Verification was performed locally.
4. To listen, set `play_selected = True` in the playback cell after running the analysis. The player peak-normalizes the selected 16 kHz waveform for listening. The classifiers use its original resampled level. The published output omits embedded audio. Preserve the course ZIP for the original recordings and accompanying licenses.

The ESC-50 collection is credited to Karol J. Piczak and the individual Freesound contributors. The course package includes `licenses/ESC50_LICENSE.txt` with individual clip attribution and license details. The subset is distributed separately by the course. [ESC-50 source and licensing](https://github.com/karolpiczak/ESC-50)

ChatGPT and Codex assisted with programming, execution, verification and writing. YAMNet served as the pretrained feature extractor in the measured AI pipeline.
