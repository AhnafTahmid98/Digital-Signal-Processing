%% Practical Digital Filtering
% Part A - Sensor signal filtering

clear;
clc;
close all;

%% Output directory

outputDir = 'results';

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

%% Environment verification

fprintf('\n--- MATLAB Environment ---\n');

fprintf('MATLAB version: %s\n', version);

assert(license('test', 'Signal_Toolbox'), ...
    'Signal Processing Toolbox license unavailable.');

disp('Signal Processing Toolbox: Available');

%% Part A - Generate synthetic sensor signal

Fs = 1000;
duration = 2;

t = (0:1/Fs:duration-1/Fs)';

rng(7);

% Useful sensor measurement
clean = sin(2*pi*5*t) + ...
        0.35*sin(2*pi*12*t);

% Interference and random noise
noise = 0.35*sin(2*pi*50*t) + ...
        0.20*sin(2*pi*137*t) + ...
        0.25*randn(size(t));

% Simulated noisy sensor measurement
x = clean + noise;

%% Design FIR and IIR low-pass filters

fc = 20;

normalizedCutoff = fc/(Fs/2);

firOrder = 60;
iirOrder = 4;

% FIR low-pass filter
bFIR = fir1(firOrder, normalizedCutoff, 'low');

% Butterworth IIR low-pass filter
[bIIR, aIIR] = butter( ...
    iirOrder, normalizedCutoff, 'low');

%% Apply zero-phase filtering

yFIR = filtfilt(bFIR, 1, x);

yIIR = filtfilt(bIIR, aIIR, x);

%% Validate signal dimensions

assert(length(yFIR) == length(x));

assert(length(yIIR) == length(x));

assert(all(isfinite(yFIR)));

assert(all(isfinite(yIIR)));

%% Time-domain comparison

figTime = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1200 650]);

plot(t, clean, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 2);

hold on;

plot(t, x, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 1);

plot(t, yFIR, '--', ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.8);

plot(t, yIIR, '-.', ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 1.8);

title('Sensor Signal: FIR and IIR Filtering', ...
    'Color', 'black');

xlabel('Time (s)', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

% Compare an interior 0.2-second section
xlim([0.8 1.0]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

legend('Clean Reference', ...
    'Noisy Measurement', ...
    'FIR Output', ...
    'IIR Output', ...
    'Location', 'best', ...
    'Color', 'white', ...
    'TextColor', 'black');

hold off;

exportgraphics(figTime, ...
    fullfile(outputDir, ...
    'sensor_time_comparison.png'), ...
    'Resolution', 300);

close(figTime);

%% Calculate numerical errors

rmseNoisy = sqrt(mean((x-clean).^2));

rmseFIR = sqrt(mean((yFIR-clean).^2));

rmseIIR = sqrt(mean((yIIR-clean).^2));

%% Display initial results

fprintf('\n--- Sensor Filtering Analysis ---\n');

fprintf('Sampling frequency: %d Hz\n', Fs);

fprintf('Number of samples: %d\n', length(t));

fprintf('Cutoff frequency: %.1f Hz\n', fc);

fprintf('Normalized cutoff: %.4f\n', ...
    normalizedCutoff);

fprintf('FIR order: %d\n', firOrder);

fprintf('FIR taps: %d\n', length(bFIR));

fprintf('IIR order: %d\n', iirOrder);

fprintf('\n--- RMSE Results ---\n');

fprintf('Noisy input: %.6f\n', rmseNoisy);

fprintf('FIR output: %.6f\n', rmseFIR);

fprintf('IIR output: %.6f\n', rmseIIR);

disp('Initial sensor filtering completed successfully.');

%% Sensor filter frequency responses

nFreq = 8192;

[HFIR, fResponse] = freqz(bFIR, 1, nFreq, Fs);

[HIIR, ~] = freqz(bIIR, aIIR, nFreq, Fs);

% Single-pass magnitude responses
firDB = 20*log10(max(abs(HFIR), eps));
iirDB = 20*log10(max(abs(HIIR), eps));

% Effective forward-backward responses
firZeroPhaseDB = 2*firDB;
iirZeroPhaseDB = 2*iirDB;

figResponse = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 800]);

subplot(2,1,1);

plot(fResponse, firDB, ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5);

hold on;

plot(fResponse, iirDB, ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 1.5);

xline(fc, '--k', '20 Hz Cutoff');

title('Single-Pass Frequency Response', ...
    'Color', 'black');

xlabel('Frequency (Hz)', 'Color', 'black');
ylabel('Magnitude (dB)', 'Color', 'black');

legend('FIR', 'IIR', 'Cutoff', ...
    'Color', 'white', 'TextColor', 'black');

xlim([0 200]);
ylim([-120 5]);

grid on;
hold off;

subplot(2,1,2);

plot(fResponse, firZeroPhaseDB, ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5);

hold on;

plot(fResponse, iirZeroPhaseDB, ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 1.5);

xline(fc, '--k', '20 Hz Cutoff');

title('Effective Forward-Backward Response', ...
    'Color', 'black');

xlabel('Frequency (Hz)', 'Color', 'black');
ylabel('Magnitude (dB)', 'Color', 'black');

legend('FIR filtfilt', 'IIR filtfilt', 'Cutoff', ...
    'Color', 'white', 'TextColor', 'black');

xlim([0 200]);
ylim([-120 5]);

grid on;
hold off;

axesList = findall(figResponse, 'Type', 'axes');

for k = 1:numel(axesList)
    set(axesList(k), ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);
end

sgtitle('FIR and IIR Frequency Response Comparison', ...
    'Color', 'black');

exportgraphics(figResponse, ...
    fullfile(outputDir, 'sensor_frequency_response.png'), ...
    'Resolution', 300);

close(figResponse);

disp('Frequency response analysis completed.');

%% Sensor frequency spectrum comparison

N = length(x);

fSpectrum = Fs*(0:N/2)/N;

sensorSignals = [x, yFIR, yIIR];

Y = fft(sensorSignals);

P2 = abs(Y/N);

P1 = P2(1:N/2+1, :);

P1(2:end-1, :) = 2*P1(2:end-1, :);

figSpectrum = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1200 650]);

plot(fSpectrum, P1(:,1), ...
    'Color', [0.55 0.55 0.55], ...
    'LineWidth', 1.3);

hold on;

plot(fSpectrum, P1(:,2), '--', ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5);

plot(fSpectrum, P1(:,3), '-.', ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 1.5);

xline(5, '--b', '5 Hz', ...
    'HandleVisibility', 'off');

xline(12, '--b', '12 Hz', ...
    'HandleVisibility', 'off');

xline(50, '--r', '50 Hz', ...
    'HandleVisibility', 'off');

xline(137, '--r', '137 Hz', ...
    'HandleVisibility', 'off');

title('Sensor Signal Amplitude Spectra', ...
    'Color', 'black');

xlabel('Frequency (Hz)', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

legend('Noisy Input', 'FIR Output', 'IIR Output', ...
    'Location', 'northeast', ...
    'Color', 'white', ...
    'TextColor', 'black');

xlim([0 160]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;
hold off;

exportgraphics(figSpectrum, ...
    fullfile(outputDir, 'sensor_spectrum.png'), ...
    'Resolution', 300);

close(figSpectrum);

disp('Sensor spectrum analysis completed.');

%% Evaluate important frequency components

targetFrequencies = [5; 12; 50; 137];

measuredAmplitudes = zeros(4,3);

for k = 1:numel(targetFrequencies)

    [~, idx] = min(abs( ...
        fSpectrum-targetFrequencies(k)));

    measuredAmplitudes(k,:) = P1(idx,:);

end

frequencyMetrics = table( ...
    targetFrequencies, ...
    measuredAmplitudes(:,1), ...
    measuredAmplitudes(:,2), ...
    measuredAmplitudes(:,3), ...
    'VariableNames', ...
    {'Frequency_Hz', 'Noisy', 'FIR', 'IIR'});

fprintf('\n--- Frequency Component Analysis ---\n');

disp(frequencyMetrics);

writetable(frequencyMetrics, ...
    fullfile(outputDir, 'sensor_frequency_metrics.csv'));

%% RMSE comparison

filterNames = {'Noisy Input'; 'FIR'; 'IIR'};

rmseValues = [rmseNoisy; rmseFIR; rmseIIR];

improvementPercent = ...
    100*(1-rmseValues/rmseNoisy);

metrics = table( ...
    filterNames, ...
    rmseValues, ...
    improvementPercent, ...
    'VariableNames', ...
    {'Method', 'RMSE', 'RMSE_Reduction_Percent'});

fprintf('\n--- Sensor Performance Metrics ---\n');

disp(metrics);

writetable(metrics, ...
    fullfile(outputDir, 'sensor_metrics.csv'));

figRMSE = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 900 600]);

bars = bar(rmseValues, ...
    'FaceColor', 'flat');

bars.CData = [
    0.55 0.55 0.55
    0.85 0.33 0.10
    0.15 0.60 0.25
];

xticks(1:3);
xticklabels(filterNames);

ylabel('RMSE', 'Color', 'black');

title('Filtering Error Relative to Clean Signal', ...
    'Color', 'black');

ylim([0 max(rmseValues)*1.25]);

for k = 1:3
    text(k, rmseValues(k), ...
        sprintf('%.4f', rmseValues(k)), ...
        'VerticalAlignment', 'bottom', ...
        'HorizontalAlignment', 'center', ...
        'Color', 'black');
end

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 12);

grid on;

exportgraphics(figRMSE, ...
    fullfile(outputDir, 'sensor_rmse.png'), ...
    'Resolution', 300);

close(figRMSE);

%% Edge effect evaluation

edgeLength = round(0.1*Fs);

edgeIndices = [
    1:edgeLength, ...
    N-edgeLength+1:N
];

interiorIndices = ...
    edgeLength+1:N-edgeLength;

firEdgeRMSE = sqrt(mean( ...
    (yFIR(edgeIndices)-clean(edgeIndices)).^2));

iirEdgeRMSE = sqrt(mean( ...
    (yIIR(edgeIndices)-clean(edgeIndices)).^2));

firInteriorRMSE = sqrt(mean( ...
    (yFIR(interiorIndices)-clean(interiorIndices)).^2));

iirInteriorRMSE = sqrt(mean( ...
    (yIIR(interiorIndices)-clean(interiorIndices)).^2));

fprintf('\n--- Edge Effect Analysis ---\n');

fprintf('FIR edge RMSE: %.6f\n', firEdgeRMSE);
fprintf('FIR interior RMSE: %.6f\n', firInteriorRMSE);

fprintf('IIR edge RMSE: %.6f\n', iirEdgeRMSE);
fprintf('IIR interior RMSE: %.6f\n', iirInteriorRMSE);

figEdges = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 750]);

for k = 1:2

    subplot(2,1,k);

    plot(t, clean, 'b', 'LineWidth', 1.8);
    hold on;

    plot(t, yFIR, '--', ...
        'Color', [0.85 0.33 0.10], ...
        'LineWidth', 1.5);

    plot(t, yIIR, '-.', ...
        'Color', [0.15 0.60 0.25], ...
        'LineWidth', 1.5);

    if k == 1
        xlim([0 0.2]);
        title('Beginning of Recording', 'Color', 'black');
    else
        xlim([1.8 2]);
        title('End of Recording', 'Color', 'black');
    end

    xlabel('Time (s)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    legend('Clean', 'FIR', 'IIR', ...
        'Color', 'white', ...
        'TextColor', 'black');

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;
    hold off;

end

sgtitle('Filter Boundary Effects', 'Color', 'black');

exportgraphics(figEdges, ...
    fullfile(outputDir, 'sensor_edge_effects.png'), ...
    'Resolution', 300);

close(figEdges);

disp('Part A completed successfully.');

%% Part B - Audio hum reduction

audioData = load('handel.mat');

xClean = audioData.y(:);

FsAudio = audioData.Fs;

tAudio = (0:numel(xClean)-1)'/FsAudio;

humFrequency = 50;
humAmplitude = 0.15;

assert(FsAudio > 110, ...
    'Audio sampling frequency is too low.');

%% Add controlled 50 Hz interference

hum = humAmplitude * ...
    sin(2*pi*humFrequency*tAudio);

xHum = xClean + hum;

%% Narrow band-stop filter

narrowBand = [49 51];

[bN, aN] = butter(2, ...
    narrowBand/(FsAudio/2), 'stop');

yAudio = filtfilt(bN, aN, xHum);

%% Wide band-stop filter

wideBand = [45 55];

[bW, aW] = butter(2, ...
    wideBand/(FsAudio/2), 'stop');

yAudioWide = filtfilt(bW, aW, xHum);

%% Validate audio outputs

assert(length(yAudio) == length(xClean));
assert(length(yAudioWide) == length(xClean));

assert(all(isfinite(yAudio)));
assert(all(isfinite(yAudioWide)));

fprintf('\n--- Audio Filtering Analysis ---\n');

fprintf('Audio sampling frequency: %d Hz\n', FsAudio);

fprintf('Audio duration: %.3f seconds\n', ...
    length(xClean)/FsAudio);

fprintf('Audio samples: %d\n', length(xClean));

fprintf('Hum frequency: %d Hz\n', humFrequency);

fprintf('Hum amplitude: %.2f\n', humAmplitude);

fprintf('Narrow stop band: %d-%d Hz\n', narrowBand);

fprintf('Wide stop band: %d-%d Hz\n', wideBand);

%% Audio waveform comparison

figAudioTime = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 1000]);

audioSignals = {
    xClean
    xHum
    yAudio
    yAudioWide
};

audioTitles = {
    'Original Clean Audio'
    'Audio with Added 50 Hz Hum'
    'Narrow Band-Stop Filter: 49-51 Hz'
    'Wide Band-Stop Filter: 45-55 Hz'
};

audioColors = [
    0.00 0.45 0.74
    0.85 0.33 0.10
    0.15 0.60 0.25
    0.49 0.18 0.56
];

commonLimit = 1.1*max(abs( ...
    [xClean; xHum; yAudio; yAudioWide]));

for k = 1:4

    subplot(4,1,k);

    plot(tAudio, audioSignals{k}, ...
        'Color', audioColors(k,:), ...
        'LineWidth', 1.2);

    title(audioTitles{k}, 'Color', 'black');

    xlabel('Time (s)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    xlim([1 1.2]);

    ylim([-commonLimit commonLimit]);

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;

end

sgtitle('Audio Hum Reduction: Waveform Comparison', ...
    'Color', 'black');

exportgraphics(figAudioTime, ...
    fullfile(outputDir, 'audio_waveform.png'), ...
    'Resolution', 300);

close(figAudioTime);

disp('Audio waveform comparison completed.');

%% Audio spectrum analysis

windowLength = min(8192, length(xClean));

analysisWindow = hann(windowLength, 'periodic');

overlap = floor(windowLength/2);

nfftAudio = max(16384, ...
    2^nextpow2(windowLength));

[PClean, fAudio] = pwelch( ...
    xClean, analysisWindow, ...
    overlap, nfftAudio, FsAudio);

[PHum, ~] = pwelch( ...
    xHum, analysisWindow, ...
    overlap, nfftAudio, FsAudio);

[PNarrow, ~] = pwelch( ...
    yAudio, analysisWindow, ...
    overlap, nfftAudio, FsAudio);

[PWide, ~] = pwelch( ...
    yAudioWide, analysisWindow, ...
    overlap, nfftAudio, FsAudio);

figAudioSpectrum = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1200 700]);

plot(fAudio, 10*log10(PClean+eps), ...
    'b', 'LineWidth', 1.3);

hold on;

plot(fAudio, 10*log10(PHum+eps), ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.3);

plot(fAudio, 10*log10(PNarrow+eps), ...
    '--', ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 1.5);

plot(fAudio, 10*log10(PWide+eps), ...
    '-.', ...
    'Color', [0.49 0.18 0.56], ...
    'LineWidth', 1.5);

xline(50, '--k', '50 Hz Hum', ...
    'HandleVisibility', 'off');

title('Audio Power Spectrum Before and After Filtering', ...
    'Color', 'black');

xlabel('Frequency (Hz)', 'Color', 'black');

ylabel('Power Spectral Density (dB/Hz)', ...
    'Color', 'black');

xlim([0 250]);

legend('Clean Audio', ...
    'Audio with Hum', ...
    'Narrow Filter', ...
    'Wide Filter', ...
    'Location', 'best', ...
    'Color', 'white', ...
    'TextColor', 'black');

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;
hold off;

exportgraphics(figAudioSpectrum, ...
    fullfile(outputDir, 'audio_spectrum.png'), ...
    'Resolution', 300);

close(figAudioSpectrum);

disp('Audio spectrum analysis completed.');

%% Compare band-stop filter responses

fNotch = linspace(35, 65, 6001);

HN = freqz(bN, aN, fNotch, FsAudio);

HW = freqz(bW, aW, fNotch, FsAudio);

% Effective response after filtfilt
narrowDB = 40*log10(max(abs(HN), eps));

wideDB = 40*log10(max(abs(HW), eps));

figNotch = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 600]);

plot(fNotch, narrowDB, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.8);

hold on;

plot(fNotch, wideDB, ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.8);

xline(50, '--k', '50 Hz', ...
    'HandleVisibility', 'off');

title('Narrow and Wide Band-Stop Filter Responses', ...
    'Color', 'black');

xlabel('Frequency (Hz)', 'Color', 'black');
ylabel('Effective Magnitude (dB)', 'Color', 'black');

xlim([35 65]);
ylim([-100 5]);

legend('49-51 Hz', '45-55 Hz', ...
    'Location', 'southwest', ...
    'Color', 'white', ...
    'TextColor', 'black');

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;
hold off;

exportgraphics(figNotch, ...
    fullfile(outputDir, ...
    'notch_bandwidth_comparison.png'), ...
    'Resolution', 300);

close(figNotch);

disp('Band-stop filter comparison completed.');

%% Measure audio performance

% Estimate the amplitude of the 50 Hz component
% using sinusoidal least-squares fitting

basis = [
    sin(2*pi*50*tAudio), ...
    cos(2*pi*50*tAudio), ...
    ones(size(tAudio))
];

audioAmplitudes = zeros(4,1);
audioRMSE = zeros(4,1);

for k = 1:4

    currentAudio = audioSignals{k};

    coefficients = basis \ currentAudio;

    audioAmplitudes(k) = ...
        hypot(coefficients(1), coefficients(2));

    audioRMSE(k) = sqrt(mean( ...
        (currentAudio-xClean).^2));

end

attenuationDB = 20*log10( ...
    max(audioAmplitudes(2), eps) ./ ...
    max(audioAmplitudes, eps));

methods = {
    'Clean Audio'
    'Hum Added'
    'Narrow Filter'
    'Wide Filter'
};

audioMetrics = table( ...
    methods, ...
    audioAmplitudes, ...
    audioRMSE, ...
    attenuationDB, ...
    'VariableNames', ...
    {'Method', ...
    'Amplitude_50Hz', ...
    'RMSE', ...
    'Attenuation_dB'});

fprintf('\n--- Audio Performance Metrics ---\n');

disp(audioMetrics);

writetable(audioMetrics, ...
    fullfile(outputDir, 'audio_metrics.csv'));

disp('Part B numerical analysis completed.');

%% Audio listening comparison

% Set true when performing the listening experiment
playAudio = true;

if playAudio

    % Same playback gain for every signal
    playbackGain = 0.15/commonLimit;

    playbackDuration = min(4, ...
        length(xClean)/FsAudio);

    playbackSamples = floor( ...
        playbackDuration*FsAudio);

    playbackSignals = {
        xClean
        xHum
        yAudio
        yAudioWide
    };

    for k = 1:4

        fprintf('\nPlaying: %s\n', methods{k});

        player = audioplayer( ...
            playbackGain * ...
            playbackSignals{k}(1:playbackSamples), ...
            FsAudio);

        playblocking(player);

        pause(0.5);

    end

end

disp('All digital filtering experiments completed.');
