%% 0. Prepare the reference photograph
close all;
clear;
clc;
out = fullfile(fileparts(mfilename('fullpath')),'results');
if ~isfolder(out), mkdir(out); end
I = im2double(rgb2gray(imread('peppers.png')));
assert(isa(I,'double') && all(isfinite(I(:))) && all(I(:)>=0 & I(:)<=1));
T = metrics("Input","Peppers",["Rows","Columns","Pixel count","Minimum","Maximum","Mean","Sample SD"], ...
    [size(I),numel(I),min(I(:)),max(I(:)),mean(I(:)),std(I(:))], ...
    ["px","px","px",repmat("intensity",1,4)]);
fprintf('peppers.png: %d x %d, %s\n',size(I),class(I));
[f,t] = panels(1,1,580,470);
show(t,I,'Original grayscale'); saveFig(f,out,'original_grayscale');

%% 1. First derivatives: retain MATLAB's automatic thresholds
[edges_sobel,thS] = edge(I,'Sobel');
[edges_prewitt,thP] = edge(I,'Prewitt');
disp('MATLAB Sobel and Prewitt templates (transposes give the other direction):');
disp(fspecial('sobel')); disp(fspecial('prewitt'));
[f,t] = panels(1,1,930,390);
ax = nexttile(t);
montage({edges_sobel,edges_prewitt},'Size',[1 2],'Parent',ax);
title(ax,'Sobel | Prewitt edges','Color','black');
saveFig(f,out,'sobel_prewitt_comparison');

%% 2. Canny with the specified low and high thresholds
edges_canny = edge(I,'Canny',[0.05 0.2]);
[f,t] = panels(1,1,580,470);
show(t,edges_canny,'Canny edges'); saveFig(f,out,'canny_edges');

%% 3. Default Laplacian of Gaussian
[edges_log,thL] = edge(I,'log');
[f,t] = panels(1,1,580,470);
show(t,edges_log,'Laplacian of Gaussian edges'); saveFig(f,out,'log_edges');

%% 3A. Photograph: descriptive statistics, full-frame comparison and crop
maps = {edges_sobel,edges_prewitt,edges_canny,edges_log};
names = ["Sobel","Prewitt","Canny","LoG"];
T = [T; metrics("Threshold","Sobel","Automatic",thS,"response"); ...
    metrics("Threshold","Prewitt","Automatic",thP,"response"); ...
    metrics("Threshold","Canny",["Low","High"],[0.05 0.2],["normalized","normalized"]); ...
    metrics("Threshold","LoG","Automatic",thL,"response")];
for k = 1:4
    E = maps{k}; validateMap(E,I);
    cc = bwconncomp(E,8);
    T = [T; metrics("Photograph",names(k),["Edge count","Edge density","Edge components (8-connected)"], ...
        [nnz(E),100*nnz(E)/numel(I),cc.NumObjects],["px","percent","regions"])];
end
common = nnz(edges_sobel & edges_prewitt);
either = nnz(edges_sobel | edges_prewitt);
T = [T; metrics("Overlap","Sobel / Prewitt",["Intersection","Union","Jaccard"], ...
    [common,either,common/either],["px","px","ratio"])];
images = [{I},maps]; captions = ["Original",names];
r = 145:232; c = 155:290;
[f,t] = panels(2,3,1020,550);
for k = 1:5, show(t,images{k},captions(k)); end
saveFig(f,out,'edge_detector_comparison');
[f,t] = panels(2,3,1020,520);
for k = 1:5, show(t,images{k}(r,c),captions(k)); end
sgtitle(f,'Pepper and stem detail: same 88 x 136 pixels','Color','black');
saveFig(f,out,'edge_detail_comparison');

%% 3B. Controlled test with a rectangle and disk
[col,row] = meshgrid(1:192,1:144);
rect = row>=28 & row<=108 & col>=16 & col<=77;
disk = (row-70).^2+(col-133).^2<=31^2;
clean = 0.20 + 0.58*rect + 0.30*disk;
% Inner four-neighbor perimeter of the known filled shapes, independent of edge().
truth = bwperim(rect,4) | bwperim(disk,4);
rng(42,'twister');
noisy = min(1,max(0,clean+0.04*randn(size(clean))));
[f,t] = panels(2,6,1270,400);
for j = 1:2
    if j==1, x=clean; condition="Clean"; else, x=noisy; condition="Noisy"; end
    show(t,x,condition+" input"); show(t,truth,'Known boundary');
    synthetic = {edge(x,'Sobel'),edge(x,'Prewitt'),edge(x,'Canny',[0.05 0.2]),edge(x,'log')};
    for k = 1:4
        E = synthetic{k}; validateMap(E,x); show(t,E,names(k));
        hits = matchedCount(E,truth);
        precision = hits/max(1,nnz(E)); recall = hits/nnz(truth);
        f1 = 2*hits/(nnz(E)+nnz(truth));
        assert(hits<=min(nnz(E),nnz(truth)) && all([precision recall f1]>=0 & [precision recall f1]<=1));
        T = [T; metrics("Synthetic "+condition,names(k), ...
            ["Reference pixels","Detected pixels","One-to-one matches","Precision","Recall","F1"], ...
            [nnz(truth),nnz(E),hits,precision,recall,f1],["px","px","px","ratio","ratio","ratio"])];
    end
end
assert(matchedCount(truth,truth)==nnz(truth));
saveFig(f,out,'synthetic_edge_verification');

%% 4. Threshold the original grayscale image, then inspect its histogram
level = graythresh(I);
BW = imbinarize(I,level);
validateMap(BW,I);
fg = nnz(BW); bg = nnz(~BW);
assert(level>=0 && level<=1 && fg+bg==numel(I) && isequal(BW,I>level));
T = [T; metrics("Segmentation","Otsu",["Normalized threshold","Threshold on 0-255 scale","Foreground", ...
    "Background","Foreground fraction","Background fraction"], ...
    [level,255*level,fg,bg,100*fg/numel(I),100*bg/numel(I)], ...
    ["intensity","gray level","px","px","percent","percent"])];
[f,t] = panels(1,1,930,390);
ax = nexttile(t); montage({I,BW},'Size',[1 2],'Parent',ax);
title(ax,'Original | Otsu threshold binary mask','Color','black');
saveFig(f,out,'otsu_segmentation');
[counts,centers] = imhist(I,256);
assert(sum(counts)==numel(I));
[f,t] = panels(1,1,820,420);
ax = nexttile(t); bar(ax,centers,counts,1,'FaceColor',[0.13 0.38 0.57],'EdgeColor','none');
xline(ax,level,'--','Color',[0.75 0.18 0.05],'LineWidth',2);
set(ax,'Color','white','XColor','black','YColor','black'); xlim(ax,[-0.005 1.005]);
xlabel(ax,'Normalized intensity'); ylabel(ax,'Pixels per bin');
title(ax,sprintf('Grayscale histogram | Otsu threshold %.4f',level),'Color','black');
saveFig(f,out,'otsu_histogram');

%% 5. Label the original foreground, measure each region
[L,num] = bwlabel(BW);
rng(17,'twister'); % Make color assignment reproducible across runs.
RGB = label2rgb(L);
assert(isequal(size(L),size(I)) && all(L(~BW)==0) && all(L(BW)>0) && max(L(:))==num);
props = regionprops('table',L,'Area','Centroid','BoundingBox');
assert(height(props)==num && sum(props.Area)==fg);
regions = table((1:num)',props.Area,props.Centroid(:,1),props.Centroid(:,2), ...
    props.BoundingBox(:,1),props.BoundingBox(:,2),props.BoundingBox(:,3),props.BoundingBox(:,4), ...
    'VariableNames',{'Label','Area_px','CentroidX_px','CentroidY_px','BoxLeft_px','BoxTop_px','BoxWidth_px','BoxHeight_px'});
writetable(regions,fullfile(out,'region_statistics.csv'));
[f,t] = panels(1,1,580,470);
show(t,RGB,sprintf('Labeled regions: %d',num)); saveFig(f,out,'labeled_regions');

%% 5A. Compare 4- and 8-connectivity on the identical Otsu mask
[L4,num4] = bwlabel(BW,4);
[L8,num8] = bwlabel(BW,8);
assert(isequal(L,L8) && num==num8 && num8<=num4 && isequal(L4>0,BW));
T = [T; metrics("Regions","Otsu mask",["4-connected","8-connected","Sum of areas","Smallest area","Largest area", ...
    "Mean area","Median area","Single-pixel regions"],[num4,num8,sum(props.Area),min(props.Area), ...
    max(props.Area),mean(props.Area),median(props.Area),nnz(props.Area==1)], ...
    ["regions","regions","px","px","px","px","px","regions"])];
% Choose a real diagonal join between different four-connected labels.
a = L4(1:end-1,1:end-1); b = L4(2:end,2:end);
[rr,cc] = find(a>0 & b>0 & a~=b,1);
if isempty(rr)
    a = L4(1:end-1,2:end); b = L4(2:end,1:end-1);
    [rr,cc] = find(a>0 & b>0 & a~=b,1);
end
if isempty(rr), rr=ceil(size(I,1)/2); cc=ceil(size(I,2)/2); end
r0 = max(1,min(rr-5,size(I,1)-11)); c0 = max(1,min(cc-5,size(I,2)-11));
ri = r0:r0+11; ci = c0:c0+11;
[f,t] = panels(2,2,820,660);
show(t,label2rgb(L4),sprintf('Four neighbors: %d regions',num4));
show(t,RGB,sprintf('Eight neighbors: %d regions',num8));
% Compact local palettes make distinct label IDs easy to see in the crop.
show(t,cropColors(L4(ri,ci)),'Same crop | four neighbors');
show(t,cropColors(L8(ri,ci)),'Same crop | eight neighbors');
saveFig(f,out,'connectivity_comparison');
disp(T);
fprintf('Saved statistics for %d foreground regions.\n',num);
writetable(T,fullfile(out,'segmentation_metrics.csv'));
disp('All Lab 05 checks passed.');

function n = matchedCount(E,truth)
% Sparse bipartite graph: connect detected and reference centers <=2 px apart.
% dmperm with one output returns a maximum-cardinality structural matching.
[y,x] = find(E);
ids = zeros(size(truth)); ids(truth) = 1:nnz(truth);
src = []; dst = [];
for dy = -2:2
    for dx = -2:2
        if dx^2+dy^2>4, continue; end
        yy = y+dy; xx = x+dx;
        keep = find(yy>=1 & yy<=size(E,1) & xx>=1 & xx<=size(E,2));
        target = ids(sub2ind(size(E),yy(keep),xx(keep)));
        src = [src;keep(target>0)]; dst = [dst;target(target>0)];
    end
end
graph = sparse(src,dst,ones(size(src)),nnz(E),nnz(truth));
n = nnz(dmperm(graph));
end

function img = cropColors(labels)
compact = zeros(size(labels));
[~,~,local] = unique(labels(labels>0));
compact(labels>0) = local;
img = label2rgb(compact,lines(max(1,max(compact(:)))),'k','noshuffle');
end

function validateMap(E,I)
assert(islogical(E) && isequal(size(E),size(I)) && nnz(E)<=numel(I));
end

function tab = metrics(section,method,metric,value,unit)
n = numel(value);
tab = table(repmat(string(section),n,1),repmat(string(method),n,1),metric(:),value(:),unit(:), ...
    'VariableNames',{'Experiment','Method','Metric','Value','Unit'});
end

function [f,t] = panels(r,c,w,h)
f = figure('Visible','off','Color','white','Position',[100 100 w h]);
t = tiledlayout(f,r,c,'TileSpacing','compact','Padding','compact');
end

function show(t,x,label)
ax = nexttile(t);
if ismatrix(x) && ~islogical(x)
    imshow(x,[0 1],'Parent',ax,'Interpolation','nearest');
else
    imshow(x,'Parent',ax,'Interpolation','nearest');
end
title(ax,label,'Color','black');
end

function saveFig(f,out,name)
exportgraphics(f,fullfile(out,[name '.png']),'Resolution',300,'BackgroundColor','white');
close(f);
end
