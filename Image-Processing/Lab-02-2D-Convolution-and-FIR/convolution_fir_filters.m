%% 0. Prepare a grayscale image
clear; close all;
out = fullfile(fileparts(mfilename('fullpath')),'results');
if ~isfolder(out), mkdir(out); end
if exist('peppers.png','file')
    source = 'peppers.png';
    I0 = imread(source);
else
    source = 'cameraman.tif';
    I0 = repmat(imread(source),1,1,3);
end
I = im2double(rgb2gray(I0));
tol = 1e-12;
assert(isa(I,'double') && isequal(size(I0),[size(I) 3]));
assert(all(isfinite(I(:))) && min(I(:))>=0 && max(I(:))<=1);
fprintf('%s: input %s %dx%dx%d; grayscale %s %dx%d\n',source,class(I0),size(I0),class(I),size(I));
M = records("Image","Reference",["Rows","Columns","Source channels","Pixels","Minimum","Maximum"], ...
    [size(I),size(I0,3),numel(I),min(I(:)),max(I(:))],["px","px","channels","px","intensity","intensity"]);
[f,L] = panels(1,1,560,445);
picture(L,I,'Grayscale reference',[0 1]);
saveFigure(f,out,'original_grayscale');

%% 1. A centered impulse reveals the FIR kernel
delta = zeros(101,101);
delta(51,51) = 1;
h_avg = ones(3,3)/9;
H_vis = conv2(delta,h_avg,'same');
centerError = max(abs(H_vis(50:52,50:52)-h_avg),[],'all');
tapError = max(abs(H_vis(H_vis~=0)-1/9));
assert(abs(sum(h_avg(:))-1)<tol && nnz(H_vis)==9 && tapError<tol && centerError<tol);
M = [M; records("Impulse","3x3 average",["Kernel sum","Nonzero samples","Max tap error","Max kernel mismatch"], ...
    [sum(h_avg(:)),nnz(H_vis),tapError,centerError],["gain","count","coefficient","coefficient"])];
[f,L] = panels(1,4,1030,270);
picture(L,delta,'Unit impulse',[0 1]);
ax = picture(L,h_avg,'3 x 3 averaging kernel',[0 1/9]);
for row = 1:3
    for col = 1:3
        text(ax,col,row,'1/9','HorizontalAlignment','center','Color','black');
    end
end
for edge = 0.5:1:3.5
    line(ax,[edge edge],[0.5 3.5],'Color',[0.5 0.5 0.5]);
    line(ax,[0.5 3.5],[edge edge],'Color',[0.5 0.5 0.5]);
end
picture(L,H_vis,'Full response (101 x 101)',[0 1/9]);
picture(L,H_vis(47:55,47:55),'Center (9 x 9 crop)',[0 1/9]);
saveFigure(f,out,'impulse_response');

%% 2. Compare box and Gaussian low-pass filters
h_box3 = ones(3,3)/9;
h_box7 = ones(7,7)/49;
sigma = 1.2;
g1d = fspecial('gaussian',[1 7],sigma);
h_gauss = g1d'*g1d;
I_box3 = imfilter(I,h_box3,'replicate');
I_box7 = imfilter(I,h_box7,'replicate');
I_gauss = imfilter(I,h_gauss,'replicate');

images = {I,I_box3,I_box7,I_gauss};
kernels = {h_box3,h_box7,h_gauss};
names = ["Original","Box 3 x 3","Box 7 x 7","Gaussian 7 x 7"];
for k = 1:4
    M = [M; imageStats(names(k),images{k},I)];
    if k>1
        kernelSum = sum(kernels{k-1}(:));
        assert(abs(kernelSum-1)<tol && energy(images{k})<energy(I));
        M = [M; records("Low-pass",names(k),"Kernel sum",kernelSum,"gain")];
    end
end
r = round(size(I,1)*0.43)+(0:47);
c = round(size(I,2)*0.38)+(0:63);
[f,L] = panels(2,4,1150,480);
for k = 1:4, picture(L,images{k},names(k),[0 1]); end
for k = 1:4, picture(L,images{k}(r,c),'Same enlarged crop',[0 1]); end
saveFigure(f,out,'lowpass_comparison');

%% 2A. Gaussian separability
I_gauss_sep = imfilter(I,g1d,'replicate');
I_gauss_sep = imfilter(I_gauss_sep,g1d','replicate');
residual = abs(I_gauss-I_gauss_sep);
sepMax = max(residual(:));
sepRMSE = sqrt(mean(residual(:).^2));
assert(sepMax<tol);
M = [M; records("Separability","Measured",["Max absolute error","RMSE"],[sepMax,sepRMSE],["intensity","intensity"])];
K = length(g1d);
M = [M; records("Separability","Theoretical",["Direct products","Separable products","Reduction","Count ratio"], ...
    [K^2,2*K,100*(1-2/K),K/2],["multiplications/pixel","multiplications/pixel","percent","ratio"])];
[f,L] = panels(1,3,1000,310);
picture(L,I_gauss,'Direct 2D',[0 1]);
picture(L,I_gauss_sep,'Two 1D passes',[0 1]);
ax = picture(L,residual,'Absolute difference',[0 max(eps,sepMax)]);
scaleBar(ax,'Intensity difference');
saveFigure(f,out,'gaussian_separability');

%% 2B. Normalized 2D responses and horizontal slices
nfft = 512;
freq = (-nfft/2:nfft/2-1)/nfft;
dc = nfft/2+1;
floorDB = -65;
slices = zeros(nfft,3);
[f,L] = panels(2,3,1040,650);
for k = 1:3
    mag = abs(fftshift(fft2(kernels{k},nfft,nfft)));
    gainDC = mag(dc,dc);
    assert(abs(gainDC-1)<tol);
    M = [M; records("Frequency response",names(k+1),"DC gain",gainDC,"gain")];
    db = 20*log10(max(mag/gainDC,10^(floorDB/20)));
    slices(:,k) = db(dc,:).';
    ax = nexttile(L);
    imagesc(ax,freq,freq,db,[floorDB 0]); axis(ax,'xy'); axis(ax,'image');
    colormap(ax,parula(256)); styleAxes(ax);
    xlabel(ax,'Horizontal (cycles/pixel)'); ylabel(ax,'Vertical (cycles/pixel)');
    title(ax,names(k+1),'Color','black'); scaleBar(ax,'dB');
end
ax = nexttile(L,[1 3]);
plot(ax,freq,slices,'LineWidth',1.4); styleAxes(ax); grid(ax,'on');
xlim(ax,[-0.5 0.5]); ylim(ax,[floorDB 2]);
title(ax,'Horizontal slice at zero vertical frequency','Color','black');
xlabel(ax,'Horizontal frequency (cycles/pixel)'); ylabel(ax,'Magnitude (dB)');
legend(ax,names(2:4),'Color','white','TextColor','black','Location','south');
saveFigure(f,out,'frequency_response_comparison');

%% 3. Unsharp masking
I_blur = imfilter(I,h_gauss,'replicate');
mask = I-I_blur;
gain = 1.0;
rawSharp = I+gain*mask;
I_sharp = max(min(I+gain*mask,1),0);
assert(min(mask(:))<0 && max(mask(:))>0 && all(I_sharp(:)>=0 & I_sharp(:)<=1));
M = [M; imageStats("Sharpened",I_sharp,I); ...
    records("Unsharp","Signed mask",["Minimum","Maximum","Mean","Sample SD"], ...
    [min(mask(:)),max(mask(:)),mean(mask(:)),std(mask(:))],repmat("intensity",1,4)); ...
    records("Unsharp","Output",["Minimum","Maximum","Below zero before clamp","Above one before clamp"], ...
    [min(I_sharp(:)),max(I_sharp(:)),100*mean(rawSharp(:)<0),100*mean(rawSharp(:)>1)], ...
    ["intensity","intensity","percent","percent"])];
[f,L] = panels(2,2,830,670);
picture(L,I,'Original',[0 1]);
picture(L,I_blur,'Gaussian blur',[0 1]);
ax = picture(L,mask,'Signed mask (gray = zero)',[-1 1]*max(abs(mask(:)))); scaleBar(ax,'Intensity');
picture(L,I_sharp,'Sharpened (gain = 1)',[0 1]);
saveFigure(f,out,'unsharp_masking');

%% 4. First and second spatial derivatives
h_sobel_x = fspecial('sobel');
h_sobel_y = h_sobel_x';
Gx = imfilter(I,h_sobel_x,'replicate');
Gy = imfilter(I,h_sobel_y,'replicate');
Gmag = hypot(Gx,Gy);
h_lap = fspecial('laplacian',0.2);
I_lap = imfilter(I,h_lap,'replicate');
assert(all(Gmag(:)>=0));
disp('Sobel kernel used for Gx:'); disp(h_sobel_x);
[colRamp,rowRamp] = meshgrid(1:9);
operators = {h_sobel_x,h_sobel_y,h_lap};
opNames = ["Gx","Gy","Laplacian"];
for k = 1:3
    h = operators{k};
    constantError = max(abs(imfilter(ones(9),h,'replicate')),[],'all');
    onRow = imfilter(rowRamp,h,'replicate');
    onCol = imfilter(colRamp,h,'replicate');
    assert(abs(sum(h(:)))<tol && constantError<tol);
    if k==1, assert(abs(onRow(5,5)+8)<tol && abs(onCol(5,5))<tol); end
    if k==2, assert(abs(onCol(5,5)+8)<tol && abs(onRow(5,5))<tol); end
    M = [M; records("Derivative",opNames(k),["Kernel sum","Max constant response","Row ramp center","Column ramp center"], ...
        [sum(h(:)),constantError,onRow(5,5),onCol(5,5)],["gain","response","response","response"])];
end
[f,L] = panels(2,2,900,690);
signedLimit = max(abs([Gx(:);Gy(:)]));
ax = picture(L,Gx,'Gx: row derivative',[-1 1]*signedLimit); scaleBar(ax,'Response');
ax = picture(L,Gy,'Gy: column derivative',[-1 1]*signedLimit); scaleBar(ax,'Response');
ax = picture(L,Gmag,'Gradient magnitude',[0 max(Gmag(:))]); scaleBar(ax,'Magnitude');
ax = picture(L,I_lap,'Laplacian (gray = zero)',[-1 1]*max(abs(I_lap(:)))); scaleBar(ax,'Response');
saveFigure(f,out,'edge_detection');

%% 5. Convolution versus correlation, with zero padding throughout
C1 = conv2(I,h_box3,'same');
C2 = imfilter(I,h_box3,'conv','same');
diff_val = max(abs(C1(:)-C2(:)));
fprintf('Max difference (conv2 vs imfilter with conv): %g\n',diff_val);
symCorr = imfilter(I,h_box3,0,'corr','same');
symDiff = max(abs(C1(:)-symCorr(:)));
assert(isequal(size(C1),size(C2),size(I)) && max(diff_val,symDiff)<tol);
h_asym = [0 0 0; 0 0 1; 0 0 0];
convA = conv2(delta,h_asym,'same');
convB = imfilter(delta,h_asym,0,'conv','same');
corrB = imfilter(delta,h_asym,0,'corr','same');
asymDiff = max(abs(convA(:)-corrB(:)));
assert(isequal(convA,convB) && convA(51,52)==1 && corrB(51,50)==1 && asymDiff==1);
M = [M; records("Convolution","Box 3",["conv2 vs conv","conv2 vs corr"],[diff_val,symDiff],["max abs","max abs"]); ...
    records("Convolution","Asymmetric",["conv2 vs conv","conv2 vs corr"],[max(abs(convA(:)-convB(:))),asymDiff],["max abs","max abs"])];
[f,L] = panels(1,4,1080,265);
zoom = 48:54;
picture(L,delta(zoom,zoom),'Input: centered impulse',[0 1]);
picture(L,convA(zoom,zoom),'conv2: one pixel right',[0 1]);
picture(L,convB(zoom,zoom),'imfilter conv: right',[0 1]);
picture(L,corrB(zoom,zoom),'imfilter corr: left',[0 1]);
saveFigure(f,out,'correlation_vs_convolution');

%% 6. Boundary handling
I_rep = imfilter(I,h_box7,'replicate');
I_sym = imfilter(I,h_box7,'symmetric');
I_cir = imfilter(I,h_box7,'circular');
I_zero = imfilter(I,h_box7,0);
boundary = {I_rep,I_sym,I_cir,I_zero};
modes = ["Replicate","Symmetric","Circular","Zero"];
radius = 3;
border = true(size(I));
border(1+radius:end-radius,1+radius:end-radius) = false;
for j = 1:3
    for k = j+1:4
        err = abs(boundary{j}-boundary{k});
        interiorMax = max(err(~border));
        assert(interiorMax<tol);
        M = [M; records("Boundary",modes(j)+" vs "+modes(k), ...
            ["Border max","Border RMSE","Interior max"], ...
            [max(err(border)),sqrt(mean(err(border).^2)),interiorMax],repmat("intensity",1,3))];
    end
end
[f,L] = panels(2,2,810,645);
for k = 1:4, picture(L,boundary{k},modes(k),[0 1]); end
saveFigure(f,out,'boundary_comparison');
% Select the left-edge strip with the largest replicate/circular difference.
[~,edgeRow] = max(abs(I_rep(:,1)-I_cir(:,1)));
edgeStart = min(max(edgeRow-9,1),size(I,1)-19);
test = repmat(linspace(0,1,32),32,1);
pads = {'replicate','symmetric','circular',0};
[f,L] = panels(3,4,1100,640);
for k = 1:4
    picture(L,boundary{k}(1:20,1:28),modes(k)+" | top-left",[0 1]);
end
for k = 1:4
    picture(L,boundary{k}(edgeStart:edgeStart+19,1:28),modes(k)+" | left edge",[0 1]);
end
for k = 1:4
    testOut = imfilter(test,h_box7,pads{k});
    picture(L,testOut(1:14,:),modes(k)+" | ramp",[0 1]);
end
saveFigure(f,out,'boundary_detail');

%% Save measured quantities and analytical operation counts
M.Properties.VariableNames = {'Experiment','Method','Metric','Value','Unit'};
disp(M);
writetable(M,fullfile(out,'filter_metrics.csv'));
disp('All Lab 02 assertions passed.');

function t = records(section,method,metrics,values,units)
n = numel(values);
t = table(repmat(string(section),n,1),repmat(string(method),n,1), ...
    metrics(:),values(:),units(:),'VariableNames',{'Experiment','Method','Metric','Value','Unit'});
end

function e = energy(x)
% Mean squared forward differences on a common interior grid.
base = x(1:end-1,1:end-1);
e = mean((x(2:end,1:end-1)-base).^2+(x(1:end-1,2:end)-base).^2,'all');
end

function t = imageStats(method,x,ref)
t = records("Image statistics",method,["Mean","Sample SD","RMSE vs original","Gradient energy"], ...
    [mean(x(:)),std(x(:)),sqrt(mean((x(:)-ref(:)).^2)),energy(x)], ...
    ["intensity","intensity","intensity","intensity^2/px^2"]);
end

function [f,L] = panels(rows,cols,w,h)
f = figure('Visible','off','Color','white','Position',[100 100 w h]);
L = tiledlayout(f,rows,cols,'Padding','compact','TileSpacing','compact');
end

function ax = picture(L,x,label,limits)
ax = nexttile(L);
imshow(x,limits,'Parent',ax,'Interpolation','nearest');
title(ax,label,'Color','black','Interpreter','none');
end

function styleAxes(ax)
set(ax,'Color','white','XColor','black','YColor','black','FontSize',10);
end

function scaleBar(ax,unit)
cb = colorbar(ax);
cb.Color = 'black';
cb.Label.String = unit;
end

function saveFigure(f,out,name)
exportgraphics(f,fullfile(out,[name '.png']),'Resolution',300,'BackgroundColor','white');
close(f);
end
