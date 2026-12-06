%% 1. Load the photograph and pretrained classifier
close all;
clear;
clc;
out = fullfile(fileparts(mfilename('fullpath')),'results');
if ~isfolder(out), mkdir(out); end
targetImage = imread('peppers.png');
[rows,cols,channels] = size(targetImage);
assert(isa(targetImage,'uint8') && channels==3);
fprintf('peppers.png: %d x %d x %d, %s, %d pixels.\n',rows,cols,channels,class(targetImage),rows*cols);
disp('Loading pretrained SqueezeNet...');
timer = tic;
net = squeezenet;
loadTime = toc(timer);
inputSize = net.Layers(1).InputSize;
classNames = string(net.Layers(end).Classes(:));
assert(ismethod(net,'classify') && numel(unique(classNames))==numel(classNames));
fprintf('%s. CPU inference, input %s, %d classes. Load %.3f s.\n', ...
    class(net),mat2str(inputSize),numel(classNames),loadTime);
% The visible subject supplies the target, independent of all predictions.
targetIdx = find(strcmpi(classNames,'bell pepper'));
assert(isscalar(targetIdx),'Expected the verified bell pepper label in the SqueezeNet vocabulary.');
[f,t] = panels(1,1,580,435);
show(t,targetImage,'Original peppers photograph'); saveFig(f,out,'original_image');

%% 2. Segment chromaticity and preserve the assigned cluster choice
rng(42,'twister');
[pixelLabels,ab] = segment(targetImage);
mask = pixelLabels==2;
maskCluster1 = pixelLabels==1;
assert(isequal(size(mask),[rows cols]) && all(mask(:) | maskCluster1(:)));
assert(any(mask(:)) && any(maskCluster1(:)),'Both clusters must be nonempty before cropping.');
isolatedObject = masked(targetImage,mask,0);
isolatedCluster1 = masked(targetImage,maskCluster1,0);
rgbPixels = reshape(targetImage,[],3);
abPixels = reshape(ab,[],2);
stats = zeros(2,7);
for k = 1:2
    keep = pixelLabels(:)==k;
    stats(k,:) = [nnz(keep),100*mean(keep),mean(double(abPixels(keep,:)),1), ...
        mean(double(rgbPixels(keep,:)),1)];
end
assert(sum(stats(:,1))==rows*cols);
clusters = array2table([(1:2)' stats],'VariableNames', ...
    {'Cluster','Pixels','Area_pct','Mean_a','Mean_b','Mean_R','Mean_G','Mean_B'});
disp(clusters); writetable(clusters,fullfile(out,'cluster_statistics.csv'));
palette = [0.20 0.53 0.77; 0.94 0.53 0.16];
[f,t] = panels(2,3,1060,580);
show(t,targetImage,'Original'); show(t,label2rgb(pixelLabels,palette),'Cluster 1 blue | 2 orange');
show(t,isolatedObject,'Teacher-selected region');
show(t,maskCluster1,'Cluster 1 mask'); show(t,mask,'Cluster 2 mask');
saveFig(f,out,'kmeans_segmentation');
[f,t] = panels(2,2,740,550);
show(t,maskCluster1,'Cluster 1 mask'); show(t,isolatedCluster1,'Cluster 1 retained');
show(t,mask,'Cluster 2 mask'); show(t,isolatedObject,'Cluster 2 retained');
saveFig(f,out,'cluster_selection_comparison');

%% 3. Classify each input using the same model, resize and CPU settings
% The inclusive rectangle encloses every selected pixel, even disconnected ones.
[r,c] = find(mask);
rr = min(r):max(r); cc = min(c):max(c);
cropped = isolatedObject(rr,cc,:);
fprintf('Cluster 2 rectangle: rows %d:%d, columns %d:%d.\n',rr(1),rr(end),cc(1),cc(end));
grayBackground = masked(targetImage,mask,128);
sources = {targetImage,isolatedObject,isolatedCluster1,cropped,grayBackground};
methods = ["Original";"Cluster 2";"Cluster 1";"Cluster 2 crop";"Cluster 2 gray"];
retained = 100*[1;mean(mask(:));mean(maskCluster1(:));mean(mask(rr,cc),'all');mean(mask(:))];
n = numel(methods);
inputs = cell(n,1);
scores = zeros(numel(classNames),n);
order = zeros(size(scores));
topLabels = strings(n,1);
targetRank = zeros(n,1);
for k = 1:n
    inputs{k} = imresize(sources{k},inputSize(1:2));
    assert(isequal(size(inputs{k}),inputSize));
    [YPred,probs] = classify(net,inputs{k},'ExecutionEnvironment','cpu');
    v = double(probs(:));
    assert(numel(v)==numel(classNames) && all(isfinite(v)) && all(v>=0 & v<=1));
    assert(abs(sum(v)-1)<1e-5,'Unexpected probability normalization.');
    scores(:,k) = v;
    [~,order(:,k)] = sort(v,'descend');
    topLabels(k) = classNames(order(1,k));
    assert(string(YPred)==topLabels(k));
    targetRank(k) = find(order(:,k)==targetIdx);
end
topScores = max(scores,[],1)';
targetScores = scores(targetIdx,:)';
metrics = table(methods,topLabels,topScores,100*(topScores-topScores(1)), ...
    repmat(classNames(targetIdx),n,1),targetScores,targetRank,100*(targetScores-targetScores(1)), ...
    retained,cellfun(@(x)size(x,1),sources)',cellfun(@(x)size(x,2),sources)', ...
    repmat(inputSize(1),n,1),repmat(inputSize(2),n,1),repmat(inputSize(3),n,1), ...
    'VariableNames',{'Method','TopClass','TopScore','TopDelta_pp','TargetClass','TargetScore', ...
    'TargetRank','TargetDelta_pp','Retained_pct','SourceRows','SourceColumns','InputRows','InputColumns','InputChannels'});
topIdx = order(1:5,:);
topValues = zeros(5,n);
for k = 1:n, topValues(:,k) = scores(topIdx(:,k),k); end
assert(all(diff(topValues,1,1)<=0,'all'));
ranked = table(repelem(methods,5),repmat((1:5)',n,1),classNames(topIdx(:)),topValues(:), ...
    'VariableNames',{'Method','Rank','Class','Score'});
disp(metrics); disp(ranked);
writetable(metrics,fullfile(out,'classification_metrics.csv'));
writetable(ranked,fullfile(out,'top5_predictions.csv'));

%% 4. Visualize the official pipeline and controlled comparisons
[f,t] = panels(2,2,810,640);
show(t,targetImage,'Original'); show(t,mask,'Traditional K-means mask');
show(t,isolatedObject,'Cluster 2 on black');
show(t,inputs{2},sprintf('Network input | %s (%.4f)',topLabels(2),topScores(2)));
saveFig(f,out,'hybrid_pipeline');
[f,t] = panels(1,2,840,350);
show(t,inputs{2},'Cluster 2 classifier input');
scorePlot(t,classNames(topIdx(:,2)),topValues(:,2),'SqueezeNet top five');
saveFig(f,out,'ai_classification');
[f,t] = panels(1,3,900,325);
for k = 1:3
    show(t,inputs{k},{char(methods(k)),sprintf('%s (%.4f)',topLabels(k),topScores(k))});
end
saveFig(f,out,'original_vs_hybrid');
[f,t] = panels(1,4,1170,330);
for k = [1 2 4 5]
    show(t,inputs{k},{char(methods(k)),sprintf('Bell pepper score %.4f',targetScores(k))});
end
saveFig(f,out,'preprocessing_comparison');
[f,t] = panels(3,2,1000,860);
for k = 1:n
    scorePlot(t,classNames(topIdx(:,k)),topValues(:,k),methods(k));
end
saveFig(f,out,'classification_scores');

%% 5. Warmed CPU timing on the original and the assigned hybrid path
% The first iteration warms the timed paths. Reset seed outside the timer.
timings = zeros(6,5);
for k = 1:size(timings,1)
    timer = tic;
    originalInput = imresize(targetImage,inputSize(1:2));
    classify(net,originalInput,'ExecutionEnvironment','cpu');
    timings(k,4) = toc(timer);
    rng(42,'twister');
    totalTimer = tic;
    timer = tic; labels = segment(targetImage); timings(k,1) = toc(timer);
    timer = tic;
    iso = targetImage; iso(repmat(labels~=2,1,1,3)) = 0;
    hybridInput = imresize(iso,inputSize(1:2));
    timings(k,2) = toc(timer);
    timer = tic;
    classify(net,hybridInput,'ExecutionEnvironment','cpu');
    timings(k,3) = toc(timer);
    timings(k,5) = toc(totalTimer);
    assert(isequal(labels,pixelLabels) && isequal(hybridInput,inputs{2}));
end
fprintf('Median of 5 warmed CPU runs (ms): Lab + K-means %.3f, mask + resize %.3f, inference %.3f, AI-only total %.3f, hybrid total %.3f.\n', ...
    1000*median(timings(2:end,:),1));

%% Local functions
function [labels,ab] = segment(rgb)
imgLab = rgb2lab(rgb);
assert(isequal(size(imgLab),size(rgb)));
ab = im2single(imgLab(:,:,2:3));
labels = imsegkmeans(ab,2);
end

function isolated = masked(rgb,mask,background)
keep = repmat(mask,1,1,3);
isolated = rgb; isolated(~keep) = background;
assert(all(isolated(~keep)==background) && isequal(isolated(keep),rgb(keep)));
end

function [f,t] = panels(r,c,w,h)
f = figure('Visible','off','Color','white','Units','pixels','Position',[40 40 w h]);
t = tiledlayout(f,r,c,'TileSpacing','compact','Padding','compact');
end

function show(t,A,label)
ax = nexttile(t); imshow(A,'Parent',ax);
title(ax,label,'Color','black','Interpreter','none','FontSize',12);
end

function scorePlot(t,labels,v,caption)
ax = nexttile(t);
barh(ax,1:5,v,'FaceColor',[0.18 0.42 0.62]);
set(ax,'YDir','reverse','YTick',1:5,'YTickLabel',labels,'TickLabelInterpreter','none', ...
    'XColor','black','YColor','black','Color','white','FontSize',10);
for j = 1:5
    text(ax,min(v(j)+0.01,0.87),j,sprintf('%.4f',v(j)), ...
        'Color','black','BackgroundColor','white','Margin',0.2,'FontSize',9);
end
xlim(ax,[0 1]); xlabel(ax,'Normalized class score'); grid(ax,'on');
title(ax,caption,'Color','black','Interpreter','none');
end

function saveFig(f,out,name)
exportgraphics(f,fullfile(out,[name '.png']),'Resolution',300,'BackgroundColor','white');
close(f);
end
