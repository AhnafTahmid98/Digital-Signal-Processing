%% Lab 01: Image as a 2D signal
clear;
close all;
outputDir = fullfile(fileparts(mfilename('fullpath')), 'results');
if ~isfolder(outputDir)
    mkdir(outputDir);
end

%% Load and inspect
if ~isempty(which('peppers.png'))
    source = 'peppers.png';
    rgb = imread(source);
    I = rgb2gray(rgb);
    sourceLabel = 'Original RGB image';
else
    source = 'cameraman.tif';
    I = imread(source);
    rgb = repmat(I, 1, 1, 3);
    sourceLabel = 'Grayscale fallback shown in RGB';
end
[rows, cols] = size(I);
assert(isa(I,'uint8') && isequal(size(rgb),[rows cols 3]));
fprintf('%s: RGB %dx%dx3, grayscale %dx%d, %s, %d pixels, intensities %d to %d\n', ...
    source, rows, cols, rows, cols, class(I), numel(I), min(I(:)), max(I(:)));

[fig, tiles] = panels(1,1,580,470);
ax = nexttile(tiles);
imshow(rgb,'Parent',ax);
title(ax,sourceLabel,'Color','black');
savePlot(fig,outputDir,'original_rgb');

[fig, tiles] = panels(1,1,580,470);
grayPanel(tiles,I,'Grayscale input');
savePlot(fig,outputDir,'grayscale');

%% Quantize without changing the storage class
I8 = I;
I6 = uint8(floor(double(I)/4)*4);
I4 = uint8(floor(double(I)/16)*16);
assert(all(mod(I6(:),4)==0) && all(mod(I4(:),16)==0));
assert(all(I6(:)<=I(:)) && max(I(:)-I6(:))<=3);
assert(all(I4(:)<=I(:)) && max(I(:)-I4(:))<=15);
quantized = {I8,I6,I4};
labels = {'8-bit (step 1)','6-bit (step 4)','4-bit (step 16)'};
[fig, tiles] = panels(2,3,1020,610);
for k = 1:3
    grayPanel(tiles,quantized{k},labels{k});
end
% Enlarge exactly the same patch of smooth pepper skin in every column.
r = round(0.55*rows)+(0:47);
c = round(0.21*cols)+(0:63);
for k = 1:3
    grayPanel(tiles,quantized{k}(r,c),'Same region, enlarged');
end
savePlot(fig,outputDir,'quantization_comparison');

%% Compare histograms, normalization and clipping on a common scale
I_norm = mat2gray(I);
I_stretch = imadjust(I,[0.2 0.8],[0 1]);
assert(min(I_norm(:))==0 && max(I_norm(:))==1);
counts = [imhist(I), imhist(I_stretch)];
assert(all(sum(counts,1)==numel(I)));
assert(all(I_stretch(I<=51)==0) && all(I_stretch(I>=204)==255));
[fig, tiles] = panels(2,1,850,590);
histLabels = {'Original','Contrast-stretched'};
for k = 1:2
    ax = nexttile(tiles);
    bar(ax,0:255,counts(:,k),1,'FaceColor',[0.12 0.35 0.57],'EdgeColor','none');
    xlim(ax,[-1 256]); ylim(ax,[0 1.06*max(counts(:))]);
    set(ax,'Color','white','XColor','black','YColor','black');
    xlabel(ax,'Intensity (0 to 255)'); ylabel(ax,'Pixels per bin');
    title(ax,histLabels{k},'Color','black');
end
savePlot(fig,outputDir,'histogram_comparison');

[fig, tiles] = panels(1,3,1050,320);
grayPanel(tiles,I,'Original');
grayPanel(tiles,255*I_norm,'Linear normalization');
grayPanel(tiles,I_stretch,'Contrast stretch [0.2, 0.8]');
savePlot(fig,outputDir,'contrast_enhancement');

%% Gamma correction
I_gamma_low = imadjust(I,[],[],0.6);
I_gamma_high = imadjust(I,[],[],1.6);
assert(mean(I_gamma_low(:))>mean(I(:)) && mean(I_gamma_high(:))<mean(I(:)));
[fig, tiles] = panels(1,3,1050,320);
grayPanel(tiles,I,'Original');
grayPanel(tiles,I_gamma_low,'Gamma = 0.6');
grayPanel(tiles,I_gamma_high,'Gamma = 1.6');
savePlot(fig,outputDir,'gamma_comparison');

%% Spatial sampling: teacher's experiment and anti-aliased comparison
scale = 0.1;
I_small = imresize(I,scale,'nearest');
I_back = imresize(I_small,size(I),'nearest');
I_smallAA = imresize(I,scale,'bicubic','Antialiasing',true);
I_backAA = imresize(I_smallAA,size(I),'nearest');
assert(isequal(size(I_small),ceil(size(I)*scale),size(I_smallAA)));
assert(isequal(size(I_back),size(I_backAA),size(I)));
assert(~isequal(I_small,I_smallAA));
reduction = 100*(1-numel(I_small)/numel(I));
fprintf('Downsampled to %dx%d. Pixel reduction %.5f%%\n',size(I_small),reduction);
[fig, tiles] = panels(1,3,1050,320);
grayPanel(tiles,I,sprintf('Original (%d x %d)',size(I)));
ax = grayPanel(tiles,I_small,sprintf('Sample grid (%d x %d)',size(I_small)));
% Give each small-image pixel the same space as an original pixel.
xlim(ax, size(I_small,2)/2 + [-cols cols]/2);
ylim(ax, size(I_small,1)/2 + [-rows rows]/2);
grayPanel(tiles,I_back,'Nearest-neighbor enlargement');
savePlot(fig,outputDir,'spatial_sampling');

[fig, tiles] = panels(1,3,1050,320);
grayPanel(tiles,I,'Original');
grayPanel(tiles,I_back,'Nearest sampling');
grayPanel(tiles,I_backAA,'Anti-aliased sampling');
savePlot(fig,outputDir,'antialiasing_comparison');

%% Moire: a known grating sampled on a coarser grid
[u,v] = meshgrid(0:399);
pattern = uint8(round(127.5*(1+cos(2*pi*(0.195*u + 0.0025*v)))));
smallPattern = imresize(pattern,scale,'nearest');
backPattern = imresize(smallPattern,size(pattern),'nearest');
aaPattern = imresize(pattern,scale,'bicubic','Antialiasing',true);
backPatternAA = imresize(aaPattern,size(pattern),'nearest');
% A factor of ten maps (0.195,0.0025) to (-0.05,0.025) cycles/sample.
% In the 40 x 40 FFT this is column bin -2 and row bin +1 (or conjugate).
spectrum = abs(fft2(double(smallPattern)-mean(smallPattern(:))));
[~,peak] = max(spectrum(:));
[peakRow,peakCol] = ind2sub(size(spectrum),peak);
assert(ismember([peakRow-1 peakCol-1],[1 38;39 2],'rows'));
assert(std(double(aaPattern(:))) < 0.1*std(double(smallPattern(:))));
[fig, tiles] = panels(2,2,780,700);
grayPanel(tiles,pattern(1:100,1:100),'Source stripes (100 x 100 crop)');
grayPanel(tiles,smallPattern,'Nearest samples (40 x 40)');
grayPanel(tiles,backPattern,'Nearest reconstruction (400 x 400)');
grayPanel(tiles,backPatternAA,'Anti-aliased reconstruction');
savePlot(fig,outputDir,'moire_comparison');

%% Numerical results: intensities in equivalent 0-255 units
names = ["Original";"6-bit";"4-bit";"Normalized";"Stretched";"Gamma 0.6"; ...
    "Gamma 1.6";"Nearest small";"Nearest back";"AA small";"AA back"; ...
    "Grating";"Grating nearest small";"Grating AA small"];
images = {I,I6,I4,255*I_norm,I_stretch,I_gamma_low,I_gamma_high, ...
    I_small,I_back,I_smallAA,I_backAA,pattern,smallPattern,aaPattern};
values = zeros(numel(images),12);
for k = 1:numel(images)
    z = double(images{k});
    p = z(:);
    values(k,:) = [size(z), numel(p), min(p), max(p), max(p)-min(p), ...
        mean(p), std(p), numel(unique(p)), 100*mean(p==0), 100*mean(p==255), NaN];
end
for k = [9 11]
    values(k,12) = sqrt(mean((double(images{k}(:))-double(I(:))).^2));
end
metrics = array2table(values,'VariableNames',{'Rows','Columns','Pixels','Minimum', ...
    'Maximum','Range','Mean','SampleSD','UniqueLevels','BlackPercent','WhitePercent','ReconstructionRMSE'});
metrics = addvars(metrics,names,'Before',1,'NewVariableNames','Image');
assert(metrics.UniqueLevels(2)<=64 && metrics.UniqueLevels(3)<=16);
disp(metrics);
writetable(metrics,fullfile(outputDir,'image_metrics.csv'));
disp('All image lab checks passed.');

%% Common figure settings
function [fig,tiles] = panels(nrows,ncols,w,h)
fig = figure('Visible','off','Color','white','Position',[100 100 w h]);
tiles = tiledlayout(fig,nrows,ncols,'Padding','compact','TileSpacing','compact');
end

function ax = grayPanel(tiles,imageData,caption)
ax = nexttile(tiles);
imshow(imageData,[0 255],'Parent',ax,'Interpolation','nearest');
title(ax,caption,'Color','black');
end

function savePlot(fig,folder,name)
exportgraphics(fig,fullfile(folder,[name '.png']),'Resolution',300,'BackgroundColor','white');
close(fig);
end
