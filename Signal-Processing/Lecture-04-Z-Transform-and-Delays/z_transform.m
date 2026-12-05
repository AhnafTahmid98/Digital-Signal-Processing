%% Z-Transform and Sample Delays
% Digital Signal Processing

clear;
clc;
close all;

%% Part 1 - Original discrete-time signal

x = [1 2 1];

n = 0:length(x)-1;

%% Apply a one-sample delay

delay = 1;

xDelayed = [zeros(1, delay), x];

nDelayed = 0:length(xDelayed)-1;

%% Visualize original and delayed signals

figDelay = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 900 700]);

subplot(2,1,1);

stem(n, x, ...
    'filled', ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.5, ...
    'MarkerSize', 7);

title('Original Signal x[n]', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

xlim([-0.5 3.5]);
ylim([0 2.5]);
xticks(0:3);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

subplot(2,1,2);

stem(nDelayed, xDelayed, ...
    'filled', ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5, ...
    'MarkerSize', 7);

title('One-Sample Delayed Signal x[n-1]', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

xlim([-0.5 3.5]);
ylim([0 2.5]);
xticks(0:3);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

sgtitle('Original and Delayed Discrete-Time Signals', ...
    'Color', 'black');

%% Export figure

exportgraphics(figDelay, ...
    'original_delayed.png', ...
    'Resolution', 300);

close(figDelay);

%% Numerical verification

assert(isequal(xDelayed, [0 1 2 1]));

assert(isequal(xDelayed(delay+1:end), x));

fprintf('\n--- Part 1: Signal Delay ---\n');

fprintf('Original signal: ');
disp(x);

fprintf('Delayed signal: ');
disp(xDelayed);

fprintf('Delay: %d sample\n', delay);

fprintf('Original signal length: %d\n', length(x));

fprintf('Delayed signal length: %d\n', length(xDelayed));

disp('Signal delay verification: PASSED');

%% Part 2 - Equal-weight FIR filter

b = [0.5 0.5];
a = 1;

% Append zero to capture the final output sample
xInput = [x 0];

% Apply the filter
y = filter(b, a, xInput);

nOutput = 0:length(y)-1;

figEqual = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 900 700]);

subplot(2,1,1);

stem(nOutput, xInput, 'filled', ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.5, ...
    'MarkerSize', 7);

title('Input Signal x[n]', 'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

subplot(2,1,2);

stem(nOutput, y, 'filled', ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5, ...
    'MarkerSize', 7);

title('Output: H(z) = 0.5 + 0.5z^{-1}', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

% Consistent formatting for both subplots
axesList = findall(figEqual, 'Type', 'axes');

for k = 1:numel(axesList)
    set(axesList(k), ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    xlim(axesList(k), [-0.5 3.5]);
    ylim(axesList(k), [0 2.5]);
    xticks(axesList(k), 0:3);
    grid(axesList(k), 'on');
end

sgtitle('Equal-Weight FIR System', 'Color', 'black');

exportgraphics(figEqual, ...
    'output_50_50.png', ...
    'Resolution', 300);

close(figEqual);

%% Verify equal-weight filter

expectedEqual = [0.5 1.5 1.5 0.5];

assert(max(abs(y-expectedEqual)) < 1e-10);

fprintf('\n--- Part 2: Equal-Weight Filter ---\n');

fprintf('Filter coefficients: ');
disp(b);

fprintf('MATLAB output: ');
disp(y);

fprintf('Expected output: ');
disp(expectedEqual);

disp('Equal-weight filter verification: PASSED');

%% Part 3 - Weighted FIR filter

bWeighted = [0.8 0.2];

% Apply the modified filter
yWeighted = filter(bWeighted, a, xInput);

figWeighted = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 900 700]);

subplot(2,1,1);

stem(nOutput, xInput, 'filled', ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.5, ...
    'MarkerSize', 7);

title('Input Signal x[n]', 'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

subplot(2,1,2);

stem(nOutput, yWeighted, 'filled', ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 1.5, ...
    'MarkerSize', 7);

title('Output: H(z) = 0.8 + 0.2z^{-1}', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

%% Format both subplots

axesList = findall(figWeighted, 'Type', 'axes');

for k = 1:numel(axesList)

    set(axesList(k), ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    xlim(axesList(k), [-0.5 3.5]);
    ylim(axesList(k), [0 2.5]);
    xticks(axesList(k), 0:3);
    grid(axesList(k), 'on');

end

sgtitle('Weighted FIR System', 'Color', 'black');

%% Export figure

exportgraphics(figWeighted, ...
    'output_80_20.png', ...
    'Resolution', 300);

close(figWeighted);

%% Numerical verification

expectedWeighted = [0.8 1.8 1.2 0.2];

assert(max(abs(yWeighted-expectedWeighted)) < 1e-10);

fprintf('\n--- Part 3: Weighted Filter ---\n');

fprintf('Filter coefficients: ');
disp(bWeighted);

fprintf('MATLAB output: ');
disp(yWeighted);

fprintf('Expected output: ');
disp(expectedWeighted);

disp('Weighted filter verification: PASSED');

%% Final comparison

fprintf('\n--- Filter Comparison ---\n');

results = table(nOutput', xInput', y', yWeighted', ...
    'VariableNames', ...
    {'Sample', 'Input', 'EqualWeight', 'Weighted'});

disp(results);

disp('All experiments completed successfully.');
