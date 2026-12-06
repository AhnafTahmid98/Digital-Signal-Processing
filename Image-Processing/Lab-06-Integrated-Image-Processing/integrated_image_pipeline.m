%% 1. Load and inspect the selected photograph
labDir = fileparts(mfilename('fullpath'));
inputDir = fullfile(labDir,'input');
candidates = dir(fullfile(inputDir,'robot_vision.*'));
[~,~,extensions] = cellfun(@fileparts,{candidates.name},'UniformOutput',false);
supported = ismember(lower(string(extensions)),[".jpg",".jpeg",".png",".tif",".tiff",".bmp"]);
candidates = candidates(supported & ~[candidates.isdir]);
assert(numel(candidates)==1,'Lab06:Input', ...
    'Place one approved robot_vision photograph (JPG, PNG, BMP or TIFF) in %s.',inputDir);
filename = candidates(1).name;
creditFile = fullfile(inputDir,'source.txt');
assert(isfile(creditFile),'Add the actual image source or credit line to input/source.txt.');
source = strtrim(string(fileread(creditFile)));
assert(strlength(source)>0,'The image source or credit line is empty.');
[photo,map,alpha] = imread(fullfile(inputDir,filename));
assert(isempty(map) && isempty(alpha) && ismember(size(photo,3),[1 3]), ...
    'Supply a grayscale or RGB photograph without a palette or transparency.');
[rows,cols,channels] = size(photo);
if channels==3
    I = im2double(rgb2gray(photo));
else
    I = im2double(photo);
end
assert(min(size(I))>=3,'The photograph must be at least 3 by 3 pixels.');
checkIntensity(I,[rows cols]);
out = fullfile(labDir,'results');
if ~isfolder(out), mkdir(out); end
fprintf('Image: %s (%s)\nSource: %s\n',filename,class(photo),source);
fprintf('Original: %d x %d x %d. Grayscale: %d x %d (%d pixels).\n', ...
    rows,cols,channels,rows,cols,numel(I));

[f,t] = panels(1,1+(channels==3),520*(1+(channels==3)),430);
if channels==3, show(t,im2double(photo),'Original RGB'); end
show(t,I,'Grayscale input');
saveFigure(f,out,'original_image');

%% 2. Median filtering with the assigned default zero padding
I_filt = medfilt2(I,[3 3]);
checkIntensity(I_filt,size(I));
% Pick an interior edge near the center for the same crop in both comparisons.
% Favor strong transitions while keeping flat images centered.
[gx,gy] = gradient(I_filt);
strength = hypot(gx,gy);
innerRows = max(1,round(rows/4)):min(rows,ceil(3*rows/4));
innerCols = max(1,round(cols/4)):min(cols,ceil(3*cols/4));
inner = strength(innerRows,innerCols);
[r,c] = find(inner==max(inner(:)));
[~,nearest] = min((innerRows(r)-rows/2).^2+(innerCols(c)-cols/2).^2);
rMid = innerRows(r(nearest)); cMid = innerCols(c(nearest));
halfWidth = max(1,round(min(rows,cols)/12));
rr = max(1,rMid-halfWidth):min(rows,rMid+halfWidth);
cc = max(1,cMid-halfWidth):min(cols,cMid+halfWidth);
[f,t] = panels(2,2,850,710);
ax = show(t,I,'Grayscale input');
rectangle(ax,'Position',[cc(1)-0.5 rr(1)-0.5 numel(cc) numel(rr)],'EdgeColor','y');
show(t,I_filt,'3 x 3 median');
show(t,I(rr,cc),'Input detail'); show(t,I_filt(rr,cc),'Median detail');
saveFigure(f,out,'denoising_comparison');

%% 3. Fixed contrast remapping and histograms
I_enh = imadjust(I_filt,[0.2 0.8],[0 1]);
checkIntensity(I_enh,size(I));
[f,t] = panels(1,2,960,430);
show(t,I_filt,'Median output'); show(t,I_enh,'Contrast enhanced');
saveFigure(f,out,'contrast_enhancement');

[f,t] = panels(1,1,800,400);
ax = nexttile(t);
bins = linspace(0,1,65);
histogram(ax,I_filt(:),bins,'DisplayStyle','stairs','EdgeColor',[0 0.4 0.7],'LineWidth',1.6);
hold(ax,'on');
histogram(ax,I_enh(:),bins,'DisplayStyle','stairs','EdgeColor',[0.8 0.27 0.05],'LineWidth',1.6);
xline(ax,0.2,'--k','HandleVisibility','off'); xline(ax,0.8,'--k','HandleVisibility','off');
legend(ax,{'Median output','Enhanced'},'Location','best','Color','white','TextColor','black');
set(ax,'XColor','black','YColor','black','Color','white','FontSize',11);
xlabel(ax,'Normalized intensity'); ylabel(ax,'Pixels per bin');
title(ax,'Intensity distributions on a common scale','Color','black');
xlim(ax,[0 1]); grid(ax,'on'); saveFigure(f,out,'histogram_comparison');

%% 4. Canny on the enhanced image and on both earlier stages
thresholds = [0.1 0.25];
edges = edge(I_enh,'Canny',thresholds);
maps = {edge(I,'Canny',thresholds),edge(I_filt,'Canny',thresholds),edges};
names = ["Original","Median","Enhanced"];
[f,t] = panels(1,3,1180,400);
for k = 1:numel(maps)
    assert(islogical(maps{k}) && isequal(size(maps{k}),size(I)));
    show(t,maps{k},names(k)+" edges");
end
saveFigure(f,out,'preprocessing_edge_comparison');
[f,t] = panels(1,2,960,430);
show(t,I_enh,'Enhanced input'); show(t,edges,'Canny edges');
saveFigure(f,out,'edge_extraction');
overlay = repmat(I_enh,1,1,3);
color = [1 0.25 0];
for k = 1:3
    plane = I_enh; plane(edges) = color(k); overlay(:,:,k) = plane;
end
[f,t] = panels(1,1,650,510);
show(t,overlay,'Canny boundaries on enhanced grayscale');
saveFigure(f,out,'edge_overlay');

%% 5. Ideal low-pass branch and supplementary Gaussian comparison
F = fftshift(fft2(I_enh));
[M,N] = size(F);
[u,v] = meshgrid(-floor(N/2):ceil(N/2)-1,-floor(M/2):ceil(M/2)-1);
radius = sqrt(u.^2+v.^2);
H = double(radius<60);
G = exp(-log(2)/2*(radius/60).^2);
dc = sub2ind([M N],floor(M/2)+1,floor(N/2)+1);
assert(isequal(size(H),size(G),size(I)) && H(dc)==1 && G(dc)==1);
F_lp = F.*H;
inverseIdeal = ifft2(ifftshift(F_lp));
inverseGaussian = ifft2(ifftshift(F.*G));
residuals = [max(abs(imag(inverseIdeal(:)))),max(abs(imag(inverseGaussian(:))))];
assert(all(residuals<1e-10),'Unexpected imaginary residual.');
I_lp = real(inverseIdeal);
I_gauss = real(inverseGaussian);
assert(isequal(size(I_lp),size(I_gauss),size(I)) && ...
    all(isfinite(I_lp(:))) && all(isfinite(I_gauss(:))));
logSpectrum = log1p(abs(F));
spectrumLimits = [0 max(eps,max(logSpectrum(:)))];
[f,t] = panels(2,3,1050,650);
show(t,I_enh,'Enhanced input');
show(t,logSpectrum,'Centered log(1 + |F|)',spectrumLimits);
show(t,H,'Ideal mask (radius < 60)');
show(t,I_lp,'Ideal low-pass output');
show(t,log1p(abs(F_lp)),'Passed log spectrum',spectrumLimits);
saveFigure(f,out,'frequency_domain_filtering');
[f,t] = panels(2,3,1050,640);
show(t,I_enh,'Enhanced input'); show(t,I_lp,'Ideal low-pass'); show(t,I_gauss,'Gaussian low-pass');
show(t,I_enh(rr,cc),'Input detail'); show(t,I_lp(rr,cc),'Ideal detail');
show(t,I_gauss(rr,cc),'Gaussian detail');
saveFigure(f,out,'lowpass_filter_comparison');

%% 6. Five-stage overview (both outputs use the enhanced input)
[f,t] = panels(1,5,1450,375);
show(t,I,'1. Original'); show(t,I_filt,'2. Median'); show(t,I_enh,'3. Enhanced');
show(t,edges,'4a. Canny'); show(t,I_lp,'4b. Ideal low-pass');
saveFigure(f,out,'integrated_pipeline');

%% 7. Numerical measurements using raw processing outputs
T = measures("Input",["Rows","Columns","Channels","Grayscale rows","Grayscale columns","Pixel count"], ...
    [rows cols channels size(I) numel(I)],["px","px","channels","px","px","px"]);
T = [T; measures("Parameters",["Median height","Median width","Contrast low","Contrast high", ...
    "Canny low","Canny high","Connectivity","Cutoff radius","Gaussian gain at cutoff"], ...
    [3 3 0.2 0.8 thresholds 8 60 1/sqrt(2)], ...
    ["px","px","intensity","intensity","normalized","normalized","neighbors","bins","amplitude ratio"])];
images = {I,I_filt,I_enh};
for k = 1:numel(images)
    A = images{k}; E = maps{k}; components = bwconncomp(E,8);
    T = [T; measures(names(k),["Minimum","Maximum","Range","Mean","Sample SD","Gradient energy", ...
        "Edge pixels","Edge coverage","Edge components"], ...
        [min(A(:)) max(A(:)) range(A(:)) mean(A(:)) std(A(:)) gradEnergy(A) ...
        nnz(E) 100*nnz(E)/numel(E) components.NumObjects], ...
        ["intensity","intensity","intensity","intensity","intensity","intensity^2/px^2","px","percent","components"])];
end
T = [T; measures("Median",["RMSE vs original","Gradient energy change vs original"], ...
    [sqrt(mean((I_filt-I).^2,'all')) gradEnergy(I_filt)-gradEnergy(I)],["intensity","intensity^2/px^2"]); ...
    measures("Enhanced",["Mapped to black","Mapped to white","Input outside interval"], ...
    100*[nnz(I_enh==0) nnz(I_enh==1) nnz(I_filt<0.2 | I_filt>0.8)]/numel(I),repmat("percent",1,3)); ...
    measures("Ideal","Passed bins",nnz(H),"bins")];
masks = {H,G}; outputs = {I_lp,I_gauss}; labels = ["Ideal","Gaussian"];
totalEnergy = sum(abs(F).^2,'all');
for k = 1:2
    A = outputs{k}; mask = masks{k};
    % A zero-energy image has no defined energy fraction.
    retained = 100*sum(abs(F.*mask).^2,'all')/totalEnergy;
    T = [T; measures(labels(k),["DC gain","Energy retained","Max imaginary residual","RMSE vs enhanced", ...
        "Gradient energy","Gradient energy change vs enhanced","Raw minimum","Raw maximum","Outside [0,1]"], ...
        [mask(dc) retained residuals(k) sqrt(mean((A-I_enh).^2,'all')) gradEnergy(A) ...
        gradEnergy(A)-gradEnergy(I_enh) min(A(:)) max(A(:)) 100*nnz(A<0 | A>1)/numel(A)], ...
        ["amplitude ratio","percent","intensity","intensity","intensity^2/px^2","intensity^2/px^2", ...
        "intensity","intensity","percent"])];
end
T.Image = repmat(string(filename),height(T),1);
T.Source = repmat(source,height(T),1);
writetable(T,fullfile(out,'pipeline_metrics.csv'));
disp(T(:,1:4));
fprintf('Saved ten figures and pipeline_metrics.csv to %s\n',out);

%% Local functions
function checkIntensity(A,expectedSize)
assert(isa(A,'double') && isequal(size(A),expectedSize) && all(isfinite(A(:))) && ...
    all(A(:)>=0 & A(:)<=1),'Invalid grayscale intensity or dimensions.');
end

function e = gradEnergy(A)
[dx,dy] = gradient(A);
e = mean(dx.^2+dy.^2,'all');
end

function T = measures(stage,metric,value,unit)
T = table(repmat(stage,numel(value),1),metric(:),value(:),unit(:), ...
    'VariableNames',{'Stage','Metric','Value','Unit'});
end

function [fig,layout] = panels(nrows,ncols,w,h)
fig = figure('Visible','off','Color','white','Units','pixels','Position',[40 40 w h]);
layout = tiledlayout(fig,nrows,ncols,'Padding','compact','TileSpacing','compact');
end

function ax = show(layout,A,caption,limits)
if nargin<4, limits = [0 1]; end
ax = nexttile(layout);
if size(A,3)==3 || islogical(A)
    imshow(A,'Parent',ax);
else
    imshow(A,limits,'Parent',ax);
end
title(ax,caption,'Color','black','FontSize',12,'Interpreter','none');
end

function saveFigure(fig,out,name)
exportgraphics(fig,fullfile(out,[name '.png']),'Resolution',300,'BackgroundColor','white');
close(fig);
end
