%% 1. Reference and Gaussian noise
clear;
clc;
close all;
out = fullfile(fileparts(mfilename('fullpath')),'results');
if ~isfolder(out), mkdir(out); end
rng(42,'twister');
originalImage = im2double(imread('cameraman.tif'));
noiseSigma = 0.04;
noisyImage = imnoise(originalImage,'gaussian',0,noiseSigma^2);
assert(ismatrix(originalImage) && all(isfinite(originalImage(:))) && ...
    min(originalImage(:))>=0 && max(originalImage(:))<=1);
noiseResidual = noisyImage-originalImage;
fprintf('cameraman.tif: %d x %d, %d pixels, %s, range [%g, %g]\n', ...
    size(originalImage),numel(originalImage),class(originalImage),min(originalImage(:)),max(originalImage(:)));
fprintf('Gaussian mean 0, SD %g, variance %g. Residual mean %.8f, SD %.8f, variance %.8f.\n', ...
    noiseSigma,noiseSigma^2,mean(noiseResidual(:)),std(noiseResidual(:)),var(noiseResidual(:)));
panelImages(out,'noise_comparison',{originalImage,noisyImage},["Original","Gaussian noise, SD 0.04"],1,2);

%% 2. Adaptive Wiener filter with known noise variance
traditionalFiltered = wiener2(noisyImage,[5 5],noiseSigma^2);
panelImages(out,'wiener_filtering',{noisyImage,traditionalFiltered},["Noisy","5 x 5 adaptive Wiener"],1,2);

%% 3. Pretrained grayscale DnCNN, full image on CPU
loadTimer = tic;
net = denoisingNetwork('DnCNN');
loadSeconds = toc(loadTimer);
aiFiltered = denoiseImage(noisyImage,net);
parameterCount = sum(cellfun(@numel,net.Learnables.Value));
assert(all(cellfun(@(x) isa(extractdata(x),'single'),net.Learnables.Value)));
fprintf('%s DnCNN, %d layers, %d single-precision trainable values, input layer %s.\n', ...
    class(net),numel(net.Layers),parameterCount,mat2str(net.Layers(1).InputSize));
fprintf('Raw DnCNN output [%g, %g]. Model load %.4f seconds.\n', ...
    min(aiFiltered(:)),max(aiFiltered(:)),loadSeconds);
panelImages(out,'dncnn_filtering',{noisyImage,aiFiltered},["Noisy","Pretrained DnCNN"],1,2);

%% 4. Official comparison and supplementary spatial filters
official = {originalImage,noisyImage,traditionalFiltered,aiFiltered};
officialNames = ["Original","Noisy","Wiener","DnCNN"];
panelImages(out,'traditional_vs_ai',official,officialNames,1,4);

h_mean = fspecial('average',3);
meanFiltered = imfilter(noisyImage,h_mean,'replicate');
medianFiltered = medfilt2(noisyImage,[3 3],'symmetric');
gaussianFiltered = imgaussfilt(noisyImage,0.7,'FilterSize',3,'Padding','replicate');
images = {noisyImage,meanFiltered,medianFiltered,gaussianFiltered,traditionalFiltered,aiFiltered};
names = ["Noisy","Mean","Median","Gaussian","Wiener","DnCNN"];
panelImages(out,'all_filters_comparison',[{originalImage},images],["Original",names],2,4);

%% 5. Full-reference quality measurements
metrics = evaluate(originalImage,noisyImage,images,names,noiseSigma,42);
disp(metrics(:,["Method","MSE","RMSE","PSNR_dB","SSIM","MSE_Reduction_pct","PSNR_Gain_dB","SSIM_Gain"]));
[f,t] = panels(3,1,700,780);
keys = ["MSE","PSNR_dB","SSIM"];
captions = ["Mean squared error (lower is better)","PSNR in dB (higher is better)", ...
    "SSIM (higher is better)"];
for k = 1:3
    ax = nexttile(t);
    values = metrics.(keys(k));
    bar(ax,values,'FaceColor',[0.18 0.42 0.62]);
    set(ax,'XTick',1:numel(names),'XTickLabel',names,'XColor','k','YColor','k','Color','w');
    title(ax,captions(k),'Color','k');
    if k==1, fmt='%.5f'; elseif k==2, fmt='%.2f'; else, fmt='%.3f'; end
    for j = 1:numel(values)
        text(ax,j,values(j),sprintf(fmt,values(j)),'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom','Color','k','FontSize',10);
    end
    ylim(ax,[0 1.2*max(values)]); grid(ax,'on');
end
savePlot(f,out,'quality_metrics_comparison');

%% 5C. Matching crops and signed reconstruction errors
% One-based [first row, first column] of 48 x 48 crops.
corners = [202 207; 129 103; 10 181];
regionNames = ["Grass","Tripod","Sky"];
[f,t] = panels(3,4,920,710);
for j = 1:3
    r = corners(j,1)+(0:47); c = corners(j,2)+(0:47);
    for k = 1:4
        showImage(t,official{k}(r,c),regionNames(j)+" | "+officialNames(k));
    end
end
savePlot(f,out,'detail_preservation');
errorWiener = traditionalFiltered-originalImage;
errorDnCNN = aiFiltered-originalImage;
errors = {errorWiener,errorDnCNN};
lim = max(abs([errorWiener(:);errorDnCNN(:)]));
[f,t] = panels(1,2,850,405);
for k = 1:2
    ax = nexttile(t);
    imagesc(ax,errors{k},[-lim lim]); axis(ax,'image'); axis(ax,'off');
    title(ax,officialNames(k+2)+" minus original",'Color','k');
end
colormap(f,interp1([0 0.5 1],[0.12 0.28 0.67;1 1 1;0.72 0.14 0.12],linspace(0,1,257)));
cb = colorbar(ax); cb.Layout.Tile = 'east'; cb.Color = 'k'; cb.Label.String = 'Signed intensity error';
savePlot(f,out,'residual_comparison');

%% 5D. Noise robustness. Reuse the primary realization at SD 0.04.
levels = [0.02 0.04 0.08];
seeds = [41 42 43];
sweep = cell(3,1);
for j = 1:3
    sigma = levels(j);
    if sigma==noiseSigma
        sweep{j} = metrics([1 5 6],:);
    else
        rng(seeds(j),'twister');
        x = imnoise(originalImage,'gaussian',0,sigma^2);
        yW = wiener2(x,[5 5],sigma^2);
        yD = denoiseImage(x,net);
        sweep{j} = evaluate(originalImage,x,{x,yW,yD},names([1 5 6]),sigma,seeds(j));
    end
end
robustness = vertcat(sweep{:});
[f,t] = panels(1,3,1110,345);
curveNames = names([1 5 6]);
styles = ["-o","--s","-.^"];
for k = 1:3
    ax = nexttile(t); hold(ax,'on');
    for j = 1:3
        v = robustness(robustness.Method==curveNames(j),:);
        plot(ax,v.NoiseSigma,v.(keys(k)),styles(j),'LineWidth',1.6,'MarkerSize',5);
    end
    title(ax,captions(k),'Color','k','FontSize',10);
    set(ax,'XColor','k','YColor','k','Color','w','XTick',levels);
    xlim(ax,[0.015 0.085]); xlabel(ax,'Noise standard deviation'); grid(ax,'on');
    if k==1, legend(ax,curveNames,'Location','northwest','Color','w','TextColor','k'); end
end
savePlot(f,out,'noise_level_comparison');

%% 6. CPU timing, excluding model loading and figure generation
% Both calls have already run on the same full-size input.
times = zeros(5,2);
for j = 1:size(times,1)
    timer = tic; wiener2(noisyImage,[5 5],noiseSigma^2); times(j,1) = toc(timer);
    timer = tic; denoiseImage(noisyImage,net); times(j,2) = toc(timer);
end
medianMs = 1000*median(times,1);
fprintf('Median of 5 warmed CPU calls: Wiener %.3f ms, DnCNN %.3f ms.\n',medianMs);

% Store six primary rows and just the six additional robustness rows.
results = [metrics;sweep{1};sweep{3}];
results.MedianRuntime_ms = nan(height(results),1);
results.MedianRuntime_ms([5 6]) = medianMs(:);
results.ModelLoad_s = nan(height(results),1);
results.ModelLoad_s(6) = loadSeconds;
writetable(results,fullfile(out,'denoising_metrics.csv'));

%% Local functions
function T = evaluate(ref,input,images,names,sigma,seed)
n = numel(images);
mse = zeros(n,1); ps = zeros(n,1); si = zeros(n,1); limits = zeros(n,2);
for j = 1:n
    a = images{j};
    assert(isequal(size(a),size(ref)) && all(isfinite(a(:))));
    mse(j) = immse(a,ref); ps(j) = psnr(a,ref); si(j) = ssim(a,ref);
    manual = mean((double(a)-double(ref)).^2,'all');
    assert(abs(manual-mse(j))<1e-12 && isfinite(si(j)));
    if manual==0
        assert(ps(j)==Inf);
    else
        assert(abs(ps(j)-10*log10(1/manual))<1e-8);
    end
    limits(j,:) = [min(a(:)),max(a(:))];
end
assert(isequal(input,images{1}) && all(input(:)>=0 & input(:)<=1));
res = input-ref;
T = table(names(:),mse,sqrt(mse),ps,si,100*(1-mse/mse(1)),ps-ps(1),si-si(1), ...
    limits(:,1),limits(:,2),'VariableNames',{'Method','MSE','RMSE','PSNR_dB','SSIM', ...
    'MSE_Reduction_pct','PSNR_Gain_dB','SSIM_Gain','RawMin','RawMax'});
% A zero-error baseline has undefined relative MSE reduction and PSNR gain.
if mse(1)==0, T.MSE_Reduction_pct(:)=NaN; T.PSNR_Gain_dB(:)=NaN; end
context = table("cameraman.tif",size(ref,1),size(ref,2),numel(ref),string(class(ref)), ...
    min(ref(:)),max(ref(:)),seed,0,sigma,sigma^2,mean(res(:)),std(res(:)),var(res(:)), ...
    'VariableNames',{'Image','Rows','Columns','Pixels','DataType','ReferenceMin','ReferenceMax', ...
    'Seed','NoiseMean','NoiseSigma','NoiseVariance','ResidualMean','ResidualSD','ResidualVariance'});
T = [T context(ones(n,1),:)];
params = ["Input","3x3 replicate","3x3 symmetric","3x3 sigma=0.7 replicate", ...
    "5x5 variance="+string(sigma^2),"Pretrained grayscale DnCNN"];
[~,idx] = ismember(names,["Noisy","Mean","Median","Gaussian","Wiener","DnCNN"]);
T.Parameters = params(idx)';
end

function [f,t] = panels(r,c,w,h)
f = figure('Visible','off','Color','w','Units','pixels','Position',[40 40 w h]);
t = tiledlayout(f,r,c,'TileSpacing','compact','Padding','compact');
end

function showImage(t,A,label)
ax = nexttile(t); imshow(A,[0 1],'Parent',ax); title(ax,label,'Color','k','FontSize',12);
end

function panelImages(out,name,images,labels,r,c)
[f,t] = panels(r,c,260*c,280*r);
for j = 1:numel(images), showImage(t,images{j},labels(j)); end
savePlot(f,out,name);
end

function savePlot(f,out,name)
exportgraphics(f,fullfile(out,[name '.png']),'Resolution',300,'BackgroundColor','white');
close(f);
end
