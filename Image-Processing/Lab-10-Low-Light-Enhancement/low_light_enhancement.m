%% 1. Set up the experiment
clear;
clc;
close all;
rng(42,'twister');
lab = fileparts(mfilename('fullpath'));
results = fullfile(lab,'results');
if ~isfolder(results), mkdir(results); end
for fn = ["imnoise","imresize","rgb2gray","imadjust","stretchlim","dlarray","dlnetwork"]
    assert(~isempty(which(fn)),'Required MATLAB function or class unavailable: %s',fn);
end

%% 2. Load the official MathWorks pretrained SID network, outside the project
dataDir = fullfile(tempdir,"Sony2025");
if ~isfolder(dataDir), mkdir(dataDir); end
matName = "trainedLowLightCameraPipelineNet.mat";
modelFile = fullfile(dataDir,matName);
if ~isfile(modelFile)
    matches = dir(fullfile(dataDir,'**',matName));
    if isempty(matches)
        modelURL = "https://ssd.mathworks.com/supportfiles/" + ...
            "vision/data/trainedLowLightCameraPipelineDlnetwork.zip";
        archive = fullfile(dataDir,"trainedLowLightCameraPipelineDlnetwork.zip");
        fprintf('Downloading official pretrained network...\n');
        websave(archive,modelURL,weboptions('Timeout',120));
        disp(unzip(archive,dataDir));
        matches = dir(fullfile(dataDir,'**',matName));
    end
    assert(isscalar(matches),'Expected one extracted %s in %s.',matName,dataDir);
    modelFile = fullfile(matches.folder,matches.name);
end
assert(ismember("netTrained",string(who('-file',modelFile))),'Missing netTrained in MAT file.');
timer = tic;
load(modelFile,"netTrained");
loadSeconds = toc(timer);
assert(isa(netTrained,'dlnetwork') && netTrained.Initialized,'Expected a trained dlnetwork.');
inputLayer = netTrained.Layers(strcmp({netTrained.Layers.Name},netTrained.InputNames{1}));
fprintf('%s loaded in %.3f s; input layer %s, declared size %s.\n', ...
    class(netTrained),loadSeconds,inputLayer.Name,mat2str(inputLayer.InputSize));

%% 3. Read the teacher-supplied dark image and prepare the 512 x 512 RGB input
[original,map,alpha] = imread(fullfile(lab,'input','Example_03.png'));
fprintf('Native image: %s %s, alpha plane present = %d.\n',mat2str(size(original)),class(original),~isempty(alpha));
if ~isempty(map), original = ind2rgb(original,map); end
if ismatrix(original), original = repmat(original,1,1,3); end
assert(size(original,3)==3,'Expected RGB or grayscale image.');
% Only composite if transparency actually affects the image. Keep the
% original integer resize path for an opaque RGB photograph.
if ~isempty(alpha)
    a = im2single(alpha);
    fprintf('Alpha range [%.6f, %.6f], nonopaque pixels %d.\n',min(a(:)),max(a(:)),nnz(a<1));
    if any(a(:)<1), original = im2single(original).*a; end % black backing
end
I = im2single(imresize(original,[512 512]));
assert(isequal(size(I),[512 512 3]) && isa(I,'single') && all(isfinite(I(:))));
assert(min(I(:))>=0 && max(I(:))<=1);
panel(results,"original_image",{original},"Supplied dark image (native size)",1,1);

%% 4. Darken and add Gaussian noise
darkFactor = 0.03;
noiseVariance = 0.002;
I_dark = I*darkFactor;
I_dark_noisy = imnoise(I_dark,"gaussian",0,noiseVariance);
assert(isequal(size(I_dark_noisy),size(I)) && all(isfinite(I_dark_noisy(:))) && ...
    min(I_dark_noisy(:))>=0 && max(I_dark_noisy(:))<=1);
fprintf('Nominal noise SD %.6f; clipped noisy RGB zero samples %.3f%%.\n', ...
    sqrt(noiseVariance),100*mean(I_dark_noisy(:)==0));
panel(results,"low_light_simulation",{I,I_dark,I_dark_noisy}, ...
    ["Supplied (resized)","Darkened x 0.03","Darkened + Gaussian noise"],1,3);

%% 5. Fake planar RAW, one observation on CPU
I_gray = rgb2gray(I_dark_noisy);
rawFake = repmat(I_gray,1,1,4);
assert(isequal(size(I_gray),[512 512]) && isequal(size(rawFake),[512 512 4]));
assert(isa(rawFake,'single') && all(isfinite(rawFake(:))) && all(rawFake==I_gray,'all'));
input = dlarray(rawFake,"SSCB");
assert(strcmp(dims(input),'SSCB') && size(input,4)==1 && ~isa(extractdata(input),'gpuArray'));

%% 6. Run inference once and retain the numerical output before clipping
timer = tic;
out = predict(netTrained,input);
outRaw = squeeze(extractdata(out));
assert(~isa(outRaw,'gpuArray'),'Expected the CPU output array.');
inferenceSeconds = toc(timer);
assert(ndims(outRaw)==3 && size(outRaw,3)==3 && all(isfinite(outRaw(:))));
fprintf('CPU output %s %s in %.3f s, raw RGB range [%.8f, %.8f].\n', ...
    mat2str(size(outRaw)),class(outRaw),inferenceSeconds,min(outRaw(:)),max(outRaw(:)));
out = im2uint8(outRaw);
writeRGB(out,fullfile(results,"sid_enhanced.png"));

%% 7. Small improvement: fixed 1st/99th percentile contrast stretch per RGB channel
limits = stretchlim(out,[0.01 0.99]);
outAdjusted = imadjust(out,limits,[]);
assert(isequal(size(outAdjusted),size(out)) && isa(outAdjusted,'uint8'));
disp('Lower and upper stretch limits (columns R, G, B):'); disp(limits);
writeRGB(outAdjusted,fullfile(results,"sid_enhanced_adjusted.png"));
panel(results,"improvement_comparison",{out,outAdjusted},["SID output","SID + contrast stretch"],1,2);
panel(results,"low_light_enhancement_comparison",{I,I_dark_noisy,out}, ...
    ["Supplied (resized)","Simulated low light + noise","Pretrained SID output"],1,3);
panel(results,"complete_pipeline",{I,I_dark_noisy,out,outAdjusted}, ...
    ["Supplied (resized)","Simulated low light + noise","Pretrained SID output","SID + contrast stretch"],2,2);

%% 8. Descriptive statistics and common-bin grayscale histograms
stages = {original,I,I_dark,I_dark_noisy,outRaw,out,outAdjusted};
names = ["Supplied native";"Supplied resized";"Darkened";"Dark + noise";"SID raw";"SID uint8";"SID adjusted"];
columns = {'Rows','Columns','Channels','GrayMin','GrayMax','GrayMean','GraySD','GrayRange', ...
    'GrayAtOrBelowZero_pct','GrayAtOrAboveOne_pct','RGBMin','RGBMax','RGBBelowZero_pct','RGBAboveOne_pct'};
values = zeros(numel(stages),numel(columns)); types = strings(numel(stages),1);
gray = cell(size(stages));
for k = 1:numel(stages)
    A = im2double(stages{k}); g = rgb2gray(A);
    assert(all(isfinite(g(:))) && all(isfinite(A(:))));
    gray{k} = g; types(k) = string(class(stages{k}));
    lo = min(g(:)); hi = max(g(:));
    values(k,:) = [size(A),lo,hi,mean(g(:)),std(g(:)),hi-lo,100*mean(g(:)<=0), ...
        100*mean(g(:)>=1-4*eps),min(A(:)),max(A(:)),100*mean(A(:)<0),100*mean(A(:)>1)];
end
metrics = [table(names,types,'VariableNames',{'Stage','DataType'}),array2table(values,'VariableNames',columns)];
disp(metrics); writetable(metrics,fullfile(results,'enhancement_metrics.csv'));
low = min([0;metrics.GrayMin]); high = max([1;metrics.GrayMax]);
bins = linspace(low,high,101);
[f,t] = layoutFigure(2,3,1110,630);
for k = 2:numel(stages)
    ax = nexttile(t);
    % Common bins and logarithmic fraction axis reveal small tails.
    counts = histcounts(gray{k},bins,'Normalization','probability');
    stairs(ax,bins,[counts counts(end)],'LineWidth',1.3,'Color',[0.12 0.36 0.58]);
    set(ax,'YScale','log','XColor','k','YColor','k','Color','w');
    xlim(ax,[low high]); ylim(ax,[1e-6 1]); grid(ax,'on');
    title(ax,names(k),'Color','k'); xlabel(ax,'Grayscale intensity'); ylabel(ax,'Fraction per bin');
end
savePlot(f,results,"intensity_histograms");

%% Figure helpers
function writeRGB(A,path)
imwrite(A,path,'ResolutionUnit','meter','XResolution',11811,'YResolution',11811);
assert(isequal(imread(path),A),'Saved image failed lossless readback.');
end
function panel(results,file,images,labels,r,c)
[f,t] = layoutFigure(r,c,310*c,330*r);
for j = 1:numel(images)
    ax = nexttile(t); imshow(images{j},'Parent',ax);
    title(ax,labels(j),'Color','black','FontSize',11,'Interpreter','none');
end
savePlot(f,results,file);
end
function [f,t] = layoutFigure(r,c,w,h)
f = figure('Visible','off','Color','white','Units','pixels','Position',[40 40 w h]);
t = tiledlayout(f,r,c,'TileSpacing','compact','Padding','compact');
end
function savePlot(f,results,file)
exportgraphics(f,fullfile(results,file+".png"),'Resolution',300,'BackgroundColor','white'); close(f);
end
