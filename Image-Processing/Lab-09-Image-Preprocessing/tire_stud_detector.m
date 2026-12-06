%% 1. Inputs and common settings at half resolution
clear;
clc;
close all;
lab = fileparts(mfilename('fullpath'));
out = fullfile(lab,'results');
if ~isfolder(out), mkdir(out); end
imageFiles = ["studded_tire.jpg","summer_tire.jpg"];
expected = ["STUDDED TIRE","NON-STUDDED TIRE"];
p = struct('tire',0.72,'bright',0.42,'contrast',0.15,'window',11, ...
    'minNoise',2,'minA',4,'maxA',120,'minCirc',0.60,'maxEcc',0.85,'cutoff',10);
outputs = cell(1,2); summaries = cell(1,2); components = cell(1,2); sweeps = cell(1,2);
for i = 1:numel(imageFiles)
    source = imread(fullfile(lab,'input',imageFiles(i)));
    I = imresize(source,0.5);
    if size(I,3)==3, gray = rgb2gray(I); else, gray = I; end
    gray = im2double(gray);
    assert(ismatrix(gray) && all(isfinite(gray(:))) && all(gray(:)>=0 & gray(:)<=1));
    assert(isequal(size(gray),ceil([size(source,1),size(source,2)]*0.5)));

    %% 2. Dark tire proxy and tread-facing search region
    dark = gray<p.tire;
    tire = bwareafilt(imclose(dark,strel('disk',2,0)),1);
    % Restore small bright islands only. Preserve large enclosed bright regions.
    holes = imfill(tire,'holes') & ~tire;
    smallHoles = holes & ~bwareaopen(holes,max(2,round(0.002*nnz(tire))));
    tire = tire | smallHoles;
    [r,~] = find(tire);
    assert(~isempty(r),'No dark tire region found.');
    search = false(size(tire));
    first = min(r); span = max(r)-first;
    for row = ceil(first+0.08*span):floor(first+0.92*span)
        cols = find(tire(row,:));
        if isempty(cols), continue; end
        width = cols(end)-cols(1);
        keep = cols(1)+ceil(0.04*width):cols(1)+floor(0.56*width);
        search(row,keep) = tire(row,keep);
    end
    assert(nnz(search)>0 && all(~search(:) | tire(:)));

    %% 3. Absolute threshold baseline and local contrast
    response = gray-medfilt2(gray,[p.window p.window],'symmetric');
    baseline = (gray>p.bright) & search;
    localCand = baseline & (response>p.contrast);
    cand = baseline;
    [clean,T,studMask] = screen(cand,search,p);
    [~,localStats] = screen(localCand,search,p);
    count = nnz(T.Accepted);
    pred = classifyCount(count,p.cutoff);
    rawCC = bwconncomp(cand,8); localCC = bwconncomp(localCand,8);
    assert(count==bwconncomp(studMask,8).NumObjects && all(~studMask(:) | search(:)));
    assert(isequal(size(studMask),size(gray)));
    T.Image = repmat(imageFiles(i),height(T),1);
    components{i} = movevars(T,'Image','Before','ID');

    %% 4. Image-level metrics. Expected labels enter only after prediction.
    S = struct('Image',imageFiles(i),'OriginalRows',size(source,1),'OriginalCols',size(source,2), ...
        'Channels',size(source,3),'SourceType',string(class(source)),'OriginalPixels',size(source,1)*size(source,2), ...
        'Scale',0.5,'ResizedRows',size(I,1),'ResizedCols',size(I,2),'ResizedType',string(class(I)), ...
        'ResizedPixels',numel(gray),'GrayMin',min(gray(:)),'GrayMax',max(gray(:)), ...
        'TireThreshold',p.tire,'TirePixels',nnz(tire),'Tire_pct',100*mean(tire(:)), ...
        'SearchPixels',nnz(search),'Search_pct',100*mean(search(:)),'SearchMedian',median(gray(search)), ...
        'BrightThreshold',p.bright,'ContrastThreshold',p.contrast,'BackgroundMedianWindow',p.window, ...
        'LocalPixels',nnz(localCand),'LocalComponents',localCC.NumObjects,'LocalAccepted',nnz(localStats.Accepted), ...
        'CandidatePixels',nnz(cand),'CandidateComponents',rawCC.NumObjects,'CleanPixels',nnz(clean), ...
        'CleanComponents',height(T),'Accepted',count,'Rejected',height(T)-count, ...
        'PerTirePixel',count/nnz(tire),'PerSearchPixel',count/nnz(search), ...
        'Per10kTire',10000*count/nnz(tire),'Per10kSearch',10000*count/nnz(search), ...
        'CountThreshold',p.cutoff,'Prediction',pred,'Expected',expected(i),'Agreement',pred==expected(i));
    summaries{i} = struct2table(S);
    outputs{i} = struct('rgb',I,'gray',gray,'dark',dark,'tire',tire,'search',search, ...
        'local',localCand,'raw',cand,'clean',clean,'studs',studMask,'stats',T,'prediction',pred);
    sweeps{i} = sensitivity(gray,search,imageFiles(i),p);
    fprintf('%s: original %d x %d x %d, resized %d x %d. Clean candidates %d, accepted %d. %s\n', ...
        imageFiles(i),size(source,1),size(source,2),size(source,3),size(I,1),size(I,2),height(T),count,pred);
end
metrics = vertcat(summaries{:}); allComponents = vertcat(components{:}); sweep = vertcat(sweeps{:});
writetable(metrics,fullfile(out,'detection_metrics.csv'));
writetable(allComponents,fullfile(out,'component_statistics.csv'));
writetable(sweep,fullfile(out,'threshold_sensitivity.csv'));

%% 5. Image, mask and decision figures
names = ["Studded example","Summer example"];
for field = ["rgb","gray"]
    [f,t] = panels(1,2,950,485);
    for i = 1:2, show(t,outputs{i}.(field),names(i)); end
    if field=="rgb", file="original_images"; else, file="grayscale_comparison"; end
    saveFigure(f,out,file);
end
for i = 1:2
    d = outputs{i}; stem = erase(imageFiles(i),".jpg");
    [f,t] = panels(2,2,860,730);
    show(t,d.gray,'Grayscale'); show(t,d.dark,'Dark pixels');
    show(t,d.tire,'Cleaned tire mask'); ax = show(t,d.gray,'Tread search region');
    outline(ax,d.search,[0.05 0.85 0.95]); saveFigure(f,out,stem+"_mask");
    [f,t] = panels(1,3,1180,520);
    show(t,d.rgb,'Resized input'); show(t,d.clean,'Cleaned candidates');
    ax = show(t,d.rgb,sprintf('%s (%d)',d.prediction,nnz(d.stats.Accepted)));
    outline(ax,d.studs,[0.05 1 0.15]); saveFigure(f,out,stem+"_detection");
end
[f,t] = panels(2,2,860,720);
for i = 1:2
    d = outputs{i}; show(t,d.raw,names(i)+" | brightness only");
    show(t,d.local,names(i)+" | local contrast");
end
saveFigure(f,out,'bright_candidate_comparison');
[f,t] = panels(2,2,860,720);
for i = 1:2
    d = outputs{i}; show(t,d.raw,names(i)+" | before cleaning");
    show(t,d.clean,names(i)+" | after cleaning");
end
saveFigure(f,out,'morphology_comparison');
[f,t] = panels(2,2,990,780);
for i = 1:2
    d = outputs{i};
    for zoom = 0:1
        ax = show(t,d.rgb,names(i)+" | accepted (+), rejected (x)");
        hold(ax,'on'); a = d.stats.Accepted;
        plot(ax,d.stats.CenterX(~a),d.stats.CenterY(~a),'x','Color',[1 0.3 0.15],'MarkerSize',5);
        plot(ax,d.stats.CenterX(a),d.stats.CenterY(a),'+','Color',[0 1 0.2],'MarkerSize',6);
        if zoom
            [r,c] = find(d.search);
            xlim(ax,[min(c)-0.5 max(c)+0.5]); mid = round((min(r)+max(r))/2);
            half = max(1,round((max(r)-min(r))/7));
            ylim(ax,[mid-half mid+half]);
        end
    end
end
saveFigure(f,out,'component_analysis');
[f,t] = panels(1,1,640,390); ax = nexttile(t);
bar(ax,1:2,metrics.Accepted,'FaceColor',[0.18 0.47 0.65]); hold(ax,'on');
yline(ax,p.cutoff,'--k',sprintf('Studded if count > %d',p.cutoff),'LabelHorizontalAlignment','left');
text(ax,1:2,metrics.Accepted',string(metrics.Accepted'),'VerticalAlignment','bottom', ...
    'HorizontalAlignment','center','Color','black');
set(ax,'XTick',1:2,'XTickLabel',names); ylabel(ax,'Accepted components');
ylim(ax,[0 1.22*max([metrics.Accepted;p.cutoff])]); style(ax);
saveFigure(f,out,'classification_comparison');
[f,t] = panels(2,1,880,640);
for i = 1:2
    ax = nexttile(t); v = sweeps{i}; x = 1:height(v);
    bar(ax,x,v.Count,'FaceColor',[0.18 0.47 0.65]); hold(ax,'on');
    plot(ax,x,v.Cutoff,'k--o','LineWidth',1.2,'MarkerSize',4);
    set(ax,'XTick',x,'XTickLabel',v.Setting); xtickangle(ax,25);
    ylim(ax,[0 1.2*max([sweep.Count;sweep.Cutoff])]); ylabel(ax,'Components');
    title(ax,names(i),'Color','k'); style(ax);
    legend(ax,{'Accepted count','Decision threshold'},'Location','best','Color','w','TextColor','k');
end
saveFigure(f,out,'threshold_sensitivity');

%% Component cleaning and shape measurements
function [clean,T,studMask] = screen(raw,search,p)
clean = imfill(bwareaopen(raw,p.minNoise,8),'holes') & search;
CC = bwconncomp(clean,8);
stats = regionprops(CC,'Area','Perimeter','Eccentricity','Centroid','BoundingBox','PixelIdxList');
n = CC.NumObjects; values = zeros(n,10); accept = false(n,1);
studMask = false(size(raw));
for k = 1:n
    s = stats(k); circ = 0;
    if isfinite(s.Perimeter) && s.Perimeter>0, circ = 4*pi*s.Area/s.Perimeter^2; end
    accept(k) = s.Area>=p.minA && s.Area<=p.maxA && circ>=p.minCirc && s.Eccentricity<=p.maxEcc;
    values(k,:) = [s.Area,s.Perimeter,circ,s.Eccentricity,s.Centroid,s.BoundingBox];
    if accept(k), studMask(s.PixelIdxList) = true; end
end
T = array2table(values,'VariableNames',{'Area','Perimeter','Circularity','Eccentricity', ...
    'CenterX','CenterY','BoxX','BoxY','BoxWidth','BoxHeight'});
T.ID = (1:n)'; T.Accepted = accept;
assert(nnz(studMask)==sum(T.Area(accept)) && all(studMask(:)<=clean(:)));
end

function pred = classifyCount(count,threshold)
pred = "NON-STUDDED TIRE";
if count>threshold, pred = "STUDDED TIRE"; end
end

function V = sensitivity(gray,search,name,p)
fields = ["bright","bright","minCirc","minCirc","minA","minA","maxA","maxA","cutoff","cutoff"];
vals = [0.34 0.50 0.45 0.75 3 6 80 160 6 14];
settings = ["Primary","Bright .34","Bright .50","Circ .45","Circ .75","Min 3","Min 6", ...
    "Max 80","Max 160","Count >6","Count >14"]';
n = numel(settings); counts = zeros(n,1); cutoff = zeros(n,1); labels = strings(n,1);
for j = 1:n
    q = p;
    if j>1, q.(fields(j-1)) = vals(j-1); end
    raw = gray>q.bright & search;
    [~,T] = screen(raw,search,q);
    counts(j) = nnz(T.Accepted); cutoff(j) = q.cutoff; labels(j) = classifyCount(counts(j),q.cutoff);
end
V = table(repmat(name,n,1),settings,counts,cutoff,labels,'VariableNames', ...
    {'Image','Setting','Count','Cutoff','Prediction'});
end

function [f,t] = panels(r,c,w,h)
f = figure('Visible','off','Color','white','Units','pixels','Position',[40 40 w h]);
t = tiledlayout(f,r,c,'TileSpacing','compact','Padding','compact');
end
function ax = show(t,A,label)
ax = nexttile(t);
if ismatrix(A) && ~islogical(A), imshow(A,[0 1],'Parent',ax); else, imshow(A,'Parent',ax); end
title(ax,label,'Interpreter','none','Color','black','FontSize',11);
end
function outline(ax,B,color)
if any(B(:)), visboundaries(ax,B,'Color',color,'LineWidth',0.7,'EnhanceVisibility',false); end
end
function style(ax)
set(ax,'Color','white','XColor','black','YColor','black','FontSize',10); grid(ax,'on');
end
function saveFigure(f,out,name)
exportgraphics(f,fullfile(out,name+".png"),'Resolution',300,'BackgroundColor','white'); close(f);
end
