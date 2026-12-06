%% WAV File Inspection and Digital Filtering

clear;
clc;
close all;

%% Load audio recording

inputFile = fullfile('input', 'recording.wav');

assert(isfile(inputFile), ...
    'Audio recording was not found.');

[x, Fs] = audioread(inputFile);

%% Audio properties

N = size(x,1);

channels = size(x,2);

duration = N/Fs;

t = (0:N-1)'/Fs;

fprintf('\n--- Audio File Information ---\n');

fprintf('Sampling frequency: %d Hz\n', Fs);
fprintf('Duration: %.3f seconds\n', duration);
fprintf('Number of channels: %d\n', channels);
fprintf('Number of samples: %d\n', N);

fprintf('Peak amplitude: %.4f\n', ...
    max(abs(x(:))));

%% Prepare output directory

outputDir = 'results';

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

%% Waveform inspection

figWaveform = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 550]);

plot(t, x, 'LineWidth', 1);

title('Original Audio Waveform', ...
    'Color', 'black');

xlabel('Time (s)', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

xlim([0 min(0.5,duration)]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

exportgraphics(figWaveform, ...
    fullfile(outputDir, ...
    'original_waveform.png'), ...
    'Resolution', 300);

close(figWaveform);

%% Spectrogram inspection

% Inspect the first channel without modifying
% the original multichannel recording.

analysisSignal = x(:,1);

windowLength = min(2048, N);

overlap = floor(0.75*windowLength);

nfft = max(4096, windowLength);

[S,F,T] = spectrogram( ...
    analysisSignal, ...
    hann(windowLength), ...
    overlap, nfft, Fs);

spectrogramDB = 20*log10(abs(S)+eps);

figSpectrogram = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 650]);

imagesc(T, F, spectrogramDB);

axis xy;

colormap(parula);

cb = colorbar;
cb.Label.String = 'STFT Magnitude (dB)';
cb.Color = 'black';

title('Original Audio Spectrogram', ...
    'Color', 'black');

xlabel('Time (s)', 'Color', 'black');
ylabel('Frequency (Hz)', 'Color', 'black');

ylim([0 min(8000, Fs/2)]);

set(gca, ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

exportgraphics(figSpectrogram, ...
    fullfile(outputDir, ...
    'original_spectrogram.png'), ...
    'Resolution', 300);

close(figSpectrogram);

%% Listen to original audio

playbackGain = 0.15/max(1,max(abs(x(:))));

player = audioplayer(playbackGain*x, Fs);

disp('Playing original audio.');

playblocking(player);

disp('Audio inspection completed successfully.');

%% Design a Butterworth band-stop filter

stopBand = [3450 3550];
filterOrder = 2;

assert(Fs/2 > stopBand(2), ...
    'Stop-band frequency exceeds Nyquist limit.');

[b, a] = butter(filterOrder, ...
    stopBand/(Fs/2), 'stop');

%% Apply zero-phase filtering

filtered = filtfilt(b, a, x);

assert(isequal(size(filtered), size(x)));
assert(all(isfinite(filtered(:))));

fprintf('\n--- Filter Design ---\n');
fprintf('Filter: Butterworth band-stop\n');
fprintf('Stop band: %d-%d Hz\n', stopBand);
fprintf('Sampling frequency: %d Hz\n', Fs);
fprintf('Filtering method: filtfilt\n');

%% Calculate filtered spectrogram

[SFiltered, FFiltered, TFiltered] = spectrogram( ...
    filtered(:,1), ...
    hann(windowLength), ...
    overlap, nfft, Fs);

filteredDB = 20*log10(abs(SFiltered)+eps);

%% Consistent comparison scales

commonAmplitude = 1.1 * ...
    max(abs([x(:); filtered(:)]));

maxDB = max([spectrogramDB(:); filteredDB(:)]);

colorLimits = [maxDB-80, maxDB];

%% Original and filtered comparison

figComparison = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1300 850]);

subplot(2,2,1);

plot(t, x, 'b');

title('Original Audio', 'Color', 'black');
xlabel('Time (s)');
ylabel('Amplitude');

xlim([0 min(0.5,duration)]);
ylim([-commonAmplitude commonAmplitude]);

grid on;

subplot(2,2,2);

plot(t, filtered, ...
    'Color', [0.15 0.60 0.25]);

title('Filtered Audio', 'Color', 'black');
xlabel('Time (s)');
ylabel('Amplitude');

xlim([0 min(0.5,duration)]);
ylim([-commonAmplitude commonAmplitude]);

grid on;

subplot(2,2,3);

imagesc(T, F, spectrogramDB);

axis xy;
clim(colorLimits);

ylim([0 min(4000, Fs/2)]);

title('Original Spectrogram', 'Color', 'black');
xlabel('Time (s)');
ylabel('Frequency (Hz)');

yline(3500, '--w', '3500 Hz');

cb = colorbar;
cb.Label.String = 'Magnitude (dB)';
cb.Color = 'black';

subplot(2,2,4);

imagesc(TFiltered, FFiltered, filteredDB);

axis xy;
clim(colorLimits);

ylim([0 min(4000, Fs/2)]);

title('Filtered Spectrogram', 'Color', 'black');
xlabel('Time (s)');
ylabel('Frequency (Hz)');

yline(3500, '--w', '3500 Hz');

cb = colorbar;
cb.Label.String = 'Magnitude (dB)';
cb.Color = 'black';

colormap(parula);

%% Figure formatting

axesList = findall(figComparison, 'Type', 'axes');

for k = 1:numel(axesList)

    set(axesList(k), ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

end

sgtitle('Audio Filtering: Before and After', ...
    'Color', 'black');

exportgraphics(figComparison, ...
    fullfile(outputDir, 'filtering_comparison.png'), ...
    'Resolution', 300);

close(figComparison);

%% Measure interference reduction

targetFrequency = 3500;

basis = [
    sin(2*pi*targetFrequency*t), ...
    cos(2*pi*targetFrequency*t), ...
    ones(size(t))
];

originalCoefficients = basis \ x(:,1);
filteredCoefficients = basis \ filtered(:,1);

amplitudeBefore = hypot( ...
    originalCoefficients(1), ...
    originalCoefficients(2));

amplitudeAfter = hypot( ...
    filteredCoefficients(1), ...
    filteredCoefficients(2));

attenuationDB = 20*log10( ...
    max(amplitudeBefore,eps) / ...
    max(amplitudeAfter,eps));

fprintf('\n--- Filtering Results ---\n');

fprintf('3500 Hz amplitude before: %.8f\n', ...
    amplitudeBefore);

fprintf('3500 Hz amplitude after: %.8f\n', ...
    amplitudeAfter);

fprintf('Measured attenuation: %.2f dB\n', ...
    attenuationDB);

%% Save measurement results

metrics = table( ...
    amplitudeBefore, ...
    amplitudeAfter, ...
    attenuationDB);

writetable(metrics, ...
    fullfile(outputDir, 'filter_metrics.csv'));

%% Save filtered audio for local listening

audiowrite( ...
    fullfile('input','filtered.wav'), ...
    filtered/max(1,max(abs([x(:); filtered(:)]))), Fs);

%% Playback at identical gain

commonGain = 0.15 / ...
    max(1,max(abs([x(:); filtered(:)])));

disp('Playing original audio with interference.');

playerOriginal = audioplayer(commonGain*x, Fs);
playblocking(playerOriginal);

pause(1);

disp('Playing filtered audio.');

playerFiltered = audioplayer(commonGain*filtered, Fs);
playblocking(playerFiltered);

disp('Audio filtering completed successfully.');
