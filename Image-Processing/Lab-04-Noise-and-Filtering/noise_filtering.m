%% 0. Prepare the clean reference
close all;
clear;
clc;
out = fullfile(fileparts(mfilename('fullpath')),'results');
if ~isfolder(out), mkdir(out); end
I = im2double(rgb2gray(imread('peppers.png')));
assert(isa(I,'double') && all(isfinite(I(:))) && all(I(:)>=0 & I(:)<=1));
fprintf('peppers.png: %d x %d, %s\n',size(I),class(I));
T = record("Reference","Clean",["Rows","Columns","Pixel count","Minimum","Maximum","Mean","Sample SD"], ...
    [size(I),numel(I),min(I(:)),max(I(:)),mean(I(:)),std(I(:))], ...
    ["px","px","px",repmat("intensity",1,4)]);
[f,L] = panels(1,1,580,470);
pic(L,I,'Clean grayscale reference'); saveFig(f,out,'original_grayscale');

%% 1. Generate each noise realization once, in the specified order
rng(42,'twister');
I_gauss = imnoise(I,'gaussian',0,0.01);
I_sp = imnoise(I,'salt & pepper',0.05);
noise_gauss = I_gauss-I;
noise_sp = I_sp-I;
noiseNames = ["Gaussian","Salt and pepper"];
residuals = {noise_gauss,noise_sp};
inputs = {I_gauss,I_sp};
T = [T; record("Setup","Twister","Random seed",42,"seed"); ...
    record("Setup","Gaussian",["Requested mean","Requested variance","Nominal SD"],[0 0.01 0.1], ...
    ["intensity","intensity^2","intensity"]); record("Setup","Salt and pepper","Requested density",5,"percent")];
for j = 1:2
    e = residuals{j};
    x = inputs{j};
    changed = (e~=0);
    T = [T; record("Noise residual",noiseNames(j), ...
        ["Mean","Population variance","Population SD","Minimum","Maximum","Changed pixels", ...
        "Changed percent","Changed to black","Changed to white"], ...
        [mean(e(:)),var(e(:),1),std(e(:),1),min(e(:)),max(e(:)),nnz(changed), ...
        100*nnz(changed)/numel(I),nnz(changed & x==0),nnz(changed & x==1)], ...
        ["intensity","intensity^2","intensity","intensity","intensity","px","percent","px","px"])];
end
assert(all(I_sp(noise_sp~=0)==0 | I_sp(noise_sp~=0)==1));
r = 175:222; c = 194:257;
[f,L] = panels(2,3,1020,560);
triplet = {I,I_gauss,I_sp};
for k = 1:3
    labels = ["Clean","Gaussian noise","Salt and pepper"];
    pic(L,triplet{k},labels(k));
end
for k = 1:3, pic(L,triplet{k}(r,c),'Same enlarged crop'); end
saveFig(f,out,'noise_comparison');

[f,L] = panels(1,2,900,370);
for j = 1:2
    ax = nexttile(L);
    imshow(residuals{j},[-1 1],'Parent',ax,'Interpolation','nearest');
    title(ax,noiseNames(j)+" residual",'Color','black');
    cb = colorbar(ax); cb.Color = 'black'; cb.Label.String = 'Noisy minus clean';
end
saveFig(f,out,'noise_residuals');

%% 2. Verify quality metrics against a known clean reference
MSE_gauss = immse(I_gauss,I);
MSE_sp = immse(I_sp,I);
tol = 1e-12;
identity = quality(I,I);
assert(isequal(identity,[0 0 Inf Inf]));
baseline = [quality(I_gauss,I); quality(I_sp,I)];
assert(max(abs(baseline(:,1)-[MSE_gauss;MSE_sp]))<tol);

%% 3. Linear filtering on the same pair of inputs
h_avg = fspecial('average',3);
I_avg_gauss = imfilter(I_gauss,h_avg,'replicate');
I_avg_sp = imfilter(I_sp,h_avg,'replicate');
h_gauss = fspecial('gaussian',[3 3],0.7);
I_gauss_gauss = imfilter(I_gauss,h_gauss,'replicate');
I_gauss_sp = imfilter(I_sp,h_gauss,'replicate');
sums = [sum(h_avg(:)),sum(h_gauss(:))];
assert(all(abs(sums-1)<tol));
T = [T; record("Kernel","Mean 3x3","Sum",sums(1),"gain"); ...
    record("Kernel","Gaussian 3x3","Sum",sums(2),"gain")];
[f,L] = panels(2,3,990,550);
pic(L,I_gauss,'Gaussian noise'); pic(L,I_avg_gauss,'Mean filter'); pic(L,I_gauss_gauss,'Gaussian filter');
pic(L,I_sp,'Salt and pepper'); pic(L,I_avg_sp,'Mean filter'); pic(L,I_gauss_sp,'Gaussian filter');
saveFig(f,out,'linear_filtering');

%% 4. Original median filter and supplemental boundary-matched version
I_med_gauss = medfilt2(I_gauss,[3 3]);
I_med_sp = medfilt2(I_sp,[3 3]);
I_med_gauss_sym = medfilt2(I_gauss,[3 3],'symmetric');
I_med_sp_sym = medfilt2(I_sp,[3 3],'symmetric');
methods = ["Noisy","Mean","Gaussian filter","Median (zero)","Median (symmetric)"];
outputs = {I_gauss,I_avg_gauss,I_gauss_gauss,I_med_gauss,I_med_gauss_sym; ...
           I_sp,I_avg_sp,I_gauss_sp,I_med_sp,I_med_sp_sym};
border = true(size(I)); border(2:end-1,2:end-1) = false;
for j = 1:2
    % With radius one, a symmetric extension repeats the nearest edge pixel.
    p = padarray(inputs{j},[1 1],'replicate','both');
    m = medfilt2(p,[3 3]);
    assert(isequal(m(2:end-1,2:end-1),outputs{j,5}));
    d = outputs{j,4}-outputs{j,5};
    assert(all(d(~border)==0));
    T = [T; record("Median boundary",noiseNames(j),["Changed border pixels","Border max difference","Interior max difference"], ...
        [nnz(d(border)),max(abs(d(border))),max(abs(d(~border)))],["px","intensity","intensity"])];
end
[f,L] = panels(2,2,820,650);
pic(L,I_avg_sp,'Salt and pepper: mean'); pic(L,I_med_sp,'Salt and pepper: median');
pic(L,I_avg_gauss,'Gaussian noise: mean'); pic(L,I_med_gauss,'Gaussian noise: median');
saveFig(f,out,'median_filtering');
files = ["gaussian_noise_filter_comparison","salt_pepper_filter_comparison"];
for j = 1:2
    [f,L] = panels(2,3,980,550);
    pic(L,I,'Clean');
    for k = 1:5, pic(L,outputs{j,k},methods(k)); end
    sgtitle(f,noiseNames(j)+" noise: full-image comparison",'Color','black');
    saveFig(f,out,files(j));
end

%% 5. Full-image reference measurements
fprintf('After filtering, MSE S&P avg=%.4f, med=%.4f\n',immse(I_avg_sp,I),immse(I_med_sp,I));
scores = zeros(5,4,2);
for j = 1:2
    for k = 1:5
        x = outputs{j,k};
        assert(isequal(size(x),size(I)) && all(isfinite(x(:))) && all(x(:)>=-tol & x(:)<=1+tol));
        q = quality(x,I);
        assert(abs(q(1)-immse(x,I))<tol && all(q(1:2)>=0));
        assert(abs(q(3)-10*log10(mean(I(:).^2)/q(1)))<tol);
        assert(abs(q(4)-psnr(x,I,1))<tol);
        scores(k,:,j) = q;
        T = [T; record(noiseNames(j),methods(k),["MSE","RMSE","SNR","PSNR","MSE reduction","SNR improvement","PSNR improvement"], ...
            [q,100*(1-q(1)/baseline(j,1)),q(3:4)-baseline(j,3:4)], ...
            ["intensity^2","intensity","dB","dB","percent","dB","dB"])];
    end
    [~,winner] = min(scores(2:4,1,j));
    fprintf('%s: lowest MSE among original filters: %s\n',noiseNames(j),methods(winner+1));
end
[f,L] = panels(2,2,1040,650);
metricNames = ["MSE (intensity squared)","RMSE (intensity)","SNR (dB)","PSNR (dB)"];
for k = 1:4
    ax = nexttile(L);
    b = bar(ax,squeeze(scores(:,k,:)),'grouped');
    b(1).FaceColor = [0.12 0.38 0.65]; b(2).FaceColor = [0.80 0.34 0.13];
    set(ax,'Color','white','XColor','black','YColor','black','XTick',1:5, ...
        'XTickLabel',{'Noisy','Mean','Gaussian','Med-0','Med-sym'},'FontSize',10);
    ylabel(ax,metricNames(k)); grid(ax,'on');
    if k==1, legend(ax,noiseNames,'Color','white','TextColor','black','Location','northeast'); end
end
sgtitle(f,'Quality relative to the clean reference','Color','black');
saveFig(f,out,'quality_metrics_comparison');

%% 5A. Compare the same pepper edge across noise and filter choices
[f,L] = panels(2,5,1200,420);
for j = 1:2
    ref = I(r,c);
    pic(L,ref,noiseNames(j)+": clean");
    for k = 1:4
        crop = outputs{j,k}(r,c);
        pic(L,crop,methods(k));
        err = crop-ref;
        % RMS length of the gradient error vector over the shared interior.
        dx = diff(err(1:end-1,:),1,2);
        dy = diff(err(:,1:end-1),1,1);
        gradError = sqrt(mean(dx(:).^2+dy(:).^2));
        T = [T; record("Edge crop: "+noiseNames(j),methods(k),"Gradient vector RMSE",gradError,"intensity/px")];
    end
end
saveFig(f,out,'edge_preservation');
disp(T);
writetable(T,fullfile(out,'noise_metrics.csv'));
disp('All Lab 04 checks passed.');

function q = quality(x,ref)
err = x-ref;
mse = mean(err(:).^2);
if mse==0
    q = [0 0 Inf Inf];
else
    q = [mse,sqrt(mse),10*log10(sum(ref(:).^2)/sum(err(:).^2)),10*log10(1/mse)];
end
end

function t = record(section,method,metrics,values,units)
n = numel(values);
t = table(repmat(string(section),n,1),repmat(string(method),n,1),metrics(:),values(:),units(:), ...
    'VariableNames',{'Experiment','Method','Metric','Value','Unit'});
end

function [f,L] = panels(nrows,ncols,w,h)
f = figure('Visible','off','Color','white','Position',[100 100 w h]);
L = tiledlayout(f,nrows,ncols,'Padding','compact','TileSpacing','compact');
end

function pic(L,x,label)
ax = nexttile(L);
imshow(x,[0 1],'Parent',ax,'Interpolation','nearest');
title(ax,label,'Color','black');
end

function saveFig(f,folder,name)
exportgraphics(f,fullfile(folder,string(name)+".png"),'Resolution',300,'BackgroundColor','white');
close(f);
end
