%% 0. Image preparation
close all;
clear;
clc;
out = fullfile(fileparts(mfilename('fullpath')),'results');
if ~isfolder(out), mkdir(out); end
if exist('peppers.png','file')
    I0 = imread('peppers.png');
    source = 'peppers.png';
else
    I0 = repmat(imread('cameraman.tif'),1,1,3);
    source = 'cameraman.tif';
end
I = im2double(rgb2gray(I0));
[M,N] = size(I);
tol = 1e-12;
assert(isa(I,'double') && all(isfinite(I(:))) && all(I(:)>=0 & I(:)<=1));
fprintf('%s: %s %dx%dx%d -> %s %dx%d\n',source,class(I0),size(I0),class(I),M,N);
T = rows("Image",["Rows","Columns","Source channels","Pixels","Minimum","Maximum"], ...
    [M,N,size(I0,3),numel(I),min(I(:)),max(I(:))],["px","px","channels","px","intensity","intensity"]);

%% 1. Fourier transform and magnitude spectrum
F = fft2(I);
Fshift = fftshift(F);
S = log(1 + abs(Fshift));
rec = ifft2(F);
center = floor([M N]/2)+1;
spatialEnergy = sum(I(:).^2);
fftEnergy = sum(abs(F(:)).^2)/(M*N);
parsevalError = abs(fftEnergy-spatialEnergy)/spatialEnergy;
inputSum = sum(I(:));
dc = abs(F(1,1));
dcError = abs(dc-inputSum);
assert(isequal(size(F),[M N]) && Fshift(center(1),center(2))==F(1,1));
assert(dcError<tol*inputSum && max(abs(rec(:)-I(:)))<tol && parsevalError<tol);
T = [T; rows("FFT",["DC magnitude","Input sum","DC absolute error","Inverse maximum error","Inverse RMSE", ...
    "Spatial energy","Normalized FFT energy","Parseval relative error"], ...
    [dc,inputSum,dcError,max(abs(rec(:)-I(:))),rmsValue(rec-I),spatialEnergy,fftEnergy,parsevalError], ...
    ["intensity sum","intensity sum","intensity sum","intensity","intensity","intensity^2","intensity^2","ratio"])];
uBins = -floor(N/2):ceil(N/2)-1;
vBins = -floor(M/2):ceil(M/2)-1;
logLimits = [0 max(S(:))];
[f,L] = panels(1,2,900,400);
pic(L,I,'Grayscale input',[0 1]);
map(L,uBins,vBins,S,logLimits,'Centered spectrum','ln(1 + |F|)');
saveFig(f,out,'magnitude_spectrum');
[f,L] = panels(1,2,950,410);
map(L,0:N-1,0:M-1,log(1+abs(F)),logLimits,'Unshifted: DC at (0,0)','ln(1 + |F|)');
map(L,uBins,vBins,S,logLimits,'Shifted: DC at center','ln(1 + |F|)');
saveFig(f,out,'fftshift_comparison');

%% 2. Low-pass masks in DFT-bin coordinates
[u,v] = meshgrid(uBins,vBins);
D = sqrt(u.^2 + v.^2);
D0 = 40;
H_ideal_LP = double(D <= D0);
sigma = 20;
H_gauss_LP = exp(-(D.^2)/(2*sigma^2));
cy = center(1); cx = center(2);
assert(isequal(size(I),size(H_ideal_LP),size(H_gauss_LP)));
assert(all(ismember(H_ideal_LP(:),[0 1])) && all(H_gauss_LP(:)>=0 & H_gauss_LP(:)<=1));
[~,order] = sort(D(:));
assert(all(diff(H_gauss_LP(order))<=tol));
assert(H_ideal_LP(cy,cx)==1 && H_gauss_LP(cy,cx)==1);
T = [T; rows("Masks",["Ideal DC","Gaussian DC","Ideal pass bins","Gaussian at radius 40","Gaussian minimum"], ...
    [H_ideal_LP(cy,cx),H_gauss_LP(cy,cx),nnz(H_ideal_LP),H_gauss_LP(cy,cx+D0),min(H_gauss_LP(:))], ...
    ["gain","gain","bins","gain","gain"])];
[f,L] = panels(2,2,920,650);
map(L,uBins,vBins,H_ideal_LP,[0 1],'Ideal low-pass (radius 40 bins)','Gain');
map(L,uBins,vBins,H_gauss_LP,[0 1],'Gaussian low-pass (sigma 20 bins)','Gain');
ax = nexttile(L,[1 2]);
plot(ax,uBins,[H_ideal_LP(cy,:);H_gauss_LP(cy,:)].','LineWidth',1.8);
decorate(ax); grid(ax,'on'); xlim(ax,[-100 100]); ylim(ax,[-0.05 1.05]);
xlabel(ax,'Horizontal frequency u (bins)'); ylabel(ax,'Gain');
title(ax,'Horizontal profiles through DC (v = 0)','Color','black');
legend(ax,{'Ideal','Gaussian'},'Color','white','TextColor','black');
saveFig(f,out,'lowpass_frequency_masks');

%% 3. Filter the image without spatial padding
G_ideal = ifft2(ifftshift(H_ideal_LP .* Fshift));
G_gauss = ifft2(ifftshift(H_gauss_LP .* Fshift));
idealImag = max(abs(imag(G_ideal(:))));
gaussImag = max(abs(imag(G_gauss(:))));
assert(max(idealImag,gaussImag)<tol);
ideal = real(G_ideal);
gauss = real(G_gauss);
T = [T; rows("Ideal LP","Maximum imaginary residual",idealImag,"intensity"); ...
    rows("Gaussian LP","Maximum imaginary residual",gaussImag,"intensity"); ...
    stats("Original",I,I,100); stats("Ideal LP",ideal,I,retained(H_ideal_LP,Fshift)); ...
    stats("Gaussian LP",gauss,I,retained(H_gauss_LP,Fshift))];
[f,L] = panels(1,3,1110,345);
pic(L,I,'Original',[0 1]); pic(L,ideal,'Ideal low-pass',[0 1]); pic(L,gauss,'Gaussian low-pass',[0 1]);
saveFig(f,out,'lowpass_comparison');

%% 3A. Step-edge experiment: measure around the central rising edge
step = zeros(M,N);
step(:,cx:end) = 1;
Fs = fftshift(fft2(step));
stepIdeal = real(ifft2(ifftshift(H_ideal_LP.*Fs)));
stepGauss = real(ifft2(ifftshift(H_gauss_LP.*Fs)));
offset = -floor(N/4):floor(N/4);
idx = cx+offset;
profiles = [step(cy,idx);stepIdeal(cy,idx);stepGauss(cy,idx)].';
stepNames = ["Ideal step","Gaussian step"];
for k = 1:2
    p = profiles(:,k+1);
    over = max(0,max(p)-1);
    under = max(0,-min(p));
    if k==1, assert(over>0.04 && under>0.04); end
    if k==2, assert(max(over,under)<tol); end
    T = [T; rows(stepNames(k),["Overshoot","Undershoot","Last dark pixel","First bright pixel"], ...
        [over,under,p(offset==-1),p(offset==0)],repmat("intensity",1,4))];
end
[f,L] = panels(2,3,1010,570);
stepLimits = [-0.12 1.12];
pic(L,step,'Unit step',stepLimits); pic(L,stepIdeal,'Ideal low-pass',stepLimits);
pic(L,stepGauss,'Gaussian low-pass',stepLimits);
ax = nexttile(L,[1 3]);
plot(ax,offset,profiles,'LineWidth',1.6); decorate(ax); grid(ax,'on');
xlim(ax,[-32 32]); ylim(ax,stepLimits);
xlabel(ax,'Column relative to first bright pixel'); ylabel(ax,'Raw intensity');
title(ax,'Center-row profile at the rising edge','Color','black');
legend(ax,{'Input','Ideal','Gaussian'},'Location','southeast','Color','white','TextColor','black');
saveFig(f,out,'ringing_comparison');

%% 4. Complementary Gaussian high-pass
H_gauss_HP = 1 - H_gauss_LP;
hpComplex = ifft2(ifftshift(H_gauss_HP .* Fshift));
hpImag = max(abs(imag(hpComplex(:))));
assert(hpImag<tol);
G_hp_raw = real(hpComplex);
G_hp = mat2gray(G_hp_raw);
maskError = max(abs(H_gauss_LP+H_gauss_HP-1),[],'all');
err = gauss+G_hp_raw-I;
hpMean = mean(G_hp_raw(:));
assert(H_gauss_HP(cy,cx)==0 && maskError<tol && abs(hpMean)<tol && max(abs(err(:)))<tol);
T = [T; rows("Gaussian HP",["DC gain","Mask complement max error","Maximum imaginary residual","Raw mean", ...
    "Raw minimum","Raw maximum","Complement reconstruction max error","Complement reconstruction RMSE"], ...
    [H_gauss_HP(cy,cx),maskError,hpImag,hpMean,min(G_hp_raw(:)),max(G_hp_raw(:)),max(abs(err(:))),rmsValue(err)], ...
    ["gain","gain",repmat("intensity",1,6)])];
[f,L] = panels(1,3,1140,355);
pic(L,I,'Original',[0 1]); pic(L,G_hp,'High-pass: mat2gray display',[0 1]);
ax = pic(L,G_hp_raw,'Raw high-pass: gray = zero',[-1 1]*max(abs(G_hp_raw(:))));
barLabel(ax,'Signed intensity');
saveFig(f,out,'highpass_comparison');

%% 5. Teacher's comparison: different kernels and boundaries
g1d = fspecial('gaussian',[1 7],1.2);
I_spatial_gauss = imfilter(I,g1d'*g1d,'replicate');
err = I_spatial_gauss-gauss;
T = [T; differences("Teacher spatial minus FFT",err); ...
    rows("Teacher spatial minus FFT",["Spatial mean","FFT mean","Spatial gradient energy","FFT gradient energy","Gradient energy difference"], ...
    [mean(I_spatial_gauss(:)),mean(gauss(:)),gradientEnergy(I_spatial_gauss),gradientEnergy(gauss), ...
    gradientEnergy(I_spatial_gauss)-gradientEnergy(gauss)], ...
    ["intensity","intensity",repmat("intensity^2/px^2",1,3)])];
[f,L] = panels(1,3,1100,345);
pic(L,I_spatial_gauss,'Spatial: 7 x 7, replicate',[0 1]); pic(L,gauss,'FFT: sigma 20 bins, circular',[0 1]);
ax = pic(L,abs(err),'Absolute difference',[0 max(eps,max(abs(err(:))))]); barLabel(ax,'Intensity');
saveFig(f,out,'spatial_frequency_comparison');

%% 5A. Match the kernel, its center and the boundary rule
h_gauss = g1d'*g1d;
I_spatial_circular = imfilter(I,h_gauss,'circular','conv','same');
H_equivalent = psf2otf(h_gauss,[M N]);
I_frequency_equivalent = real(ifft2(fft2(I).*H_equivalent));
circErr = I_spatial_circular-I_frequency_equivalent;
radius = (size(h_gauss)-1)/2;
extended = padarray(I,radius,'replicate','both');
fftExtended = real(ifft2(fft2(extended).*psf2otf(h_gauss,size(extended))));
repErr = I_spatial_gauss-fftExtended(radius(1)+(1:M),radius(2)+(1:N));
assert(max(abs(circErr(:)))<tol && max(abs(repErr(:)))<tol);
T = [T; differences("Matched circular",circErr); differences("Matched replicate",repErr)];
[f,L] = panels(1,3,1130,350);
pic(L,I_spatial_circular,'Circular spatial convolution',[0 1]);
pic(L,I_frequency_equivalent,'FFT with centered kernel',[0 1]);
ax = pic(L,abs(circErr),'Absolute difference',[0 max(eps,max(abs(circErr(:))))]); barLabel(ax,'Intensity');
saveFig(f,out,'convolution_theorem_verification');

%% Save full-precision measurements
writetable(T,fullfile(out,'filter_metrics.csv'));
disp(T);
disp('All Lab 03 checks passed.');

function t = rows(group,metric,value,unit)
t = table(repmat(string(group),numel(value),1),metric(:),value(:),unit(:), ...
    'VariableNames',{'Experiment','Metric','Value','Unit'});
end

function v = rmsValue(x)
v = sqrt(mean(abs(x(:)).^2));
end

function e = gradientEnergy(x)
base = x(1:end-1,1:end-1);
e = mean((x(2:end,1:end-1)-base).^2+(x(1:end-1,2:end)-base).^2,'all');
end

function percent = retained(H,F)
percent = 100*sum(abs(H.*F).^2,'all')/sum(abs(F).^2,'all');
end

function t = stats(name,x,ref,energyPercent)
t = rows(name,["Mean","Sample SD","Minimum","Maximum","RMSE vs original","Gradient energy", ...
    "Spectral energy retained","Below zero","Above one"], ...
    [mean(x(:)),std(x(:)),min(x(:)),max(x(:)),rmsValue(x-ref),gradientEnergy(x), ...
    energyPercent,100*mean(x(:)<0),100*mean(x(:)>1)], ...
    [repmat("intensity",1,5),"intensity^2/px^2",repmat("percent",1,3)]);
end

function t = differences(name,d)
t = rows(name,["Max absolute difference","RMSE","Mean signed difference","Mean absolute difference","Difference sample SD"], ...
    [max(abs(d(:))),rmsValue(d),mean(d(:)),mean(abs(d(:))),std(d(:))],repmat("intensity",1,5));
end

function [f,L] = panels(r,c,w,h)
f = figure('Visible','off','Color','white','Position',[100 100 w h]);
L = tiledlayout(f,r,c,'TileSpacing','compact','Padding','compact');
end

function ax = pic(L,x,label,limits)
ax = nexttile(L);
imshow(x,limits,'Parent',ax,'Interpolation','nearest');
title(ax,label,'Color','black');
end

function map(L,u,v,x,limits,label,unit)
ax = nexttile(L);
imagesc(ax,u,v,x,limits); axis(ax,'xy'); axis(ax,'image'); colormap(ax,parula(256));
decorate(ax); xlabel(ax,'Horizontal u (bins)'); ylabel(ax,'Vertical v (bins)');
title(ax,label,'Color','black'); barLabel(ax,unit);
end

function decorate(ax)
set(ax,'Color','white','XColor','black','YColor','black','FontSize',10);
end

function barLabel(ax,unit)
cb = colorbar(ax); cb.Color = 'black'; cb.Label.String = unit;
end

function saveFig(f,out,name)
exportgraphics(f,fullfile(out,[name '.png']),'Resolution',300,'BackgroundColor','white');
close(f);
end
