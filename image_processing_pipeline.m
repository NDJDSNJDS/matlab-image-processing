[file, path] = uigetfile({'*.png;*.jpg;*.jpeg','Image Files'});
I = imread(fullfile(path, file));
sz = size(I)
Ags = im2gray(I)

figure
imshow(I)
title('Original Image')

figure
imshow(Ags)
title('Grayscale Image')

imwrite(Ags, 'gs.jpg'); 

figure
histogram(Ags(:), 256)
title('Histogram of Grayscale Image')
xlabel('Intensity Value')
ylabel('Number of Pixels')

% Step 1: Adjust the contrast of gs2 and save it to gs2Adj
% Ags2Adj = imadjust(Ags);
Ags2Adj = double(Ags);

minVal = min(Ags2Adj(:));
maxVal = max(Ags2Adj(:));

Ags2Adj = (Ags2Adj - minVal) / (maxVal - minVal);  % normalize to [0,1]



figure
% Step 2: Display them side-by-side using montage
% imshowpair(Ags, Ags2Adj, 'montage');

figure
subplot(1,2,1)
imshow(Ags, [])
title('Original Grayscale Image')

subplot(1,2,2)
imshow(Ags2Adj, [])
title('Contrast Adjusted Image')


BW = Ags2Adj > 0.5;   % threshold in [0,1]
figure
imshow(BW)
title('Binary Image')

BW1 = imbinarize(Ags2Adj);
figure
imshow(BW1)
title('Threshold image')

BWadapt = imbinarize(Ags2Adj,"adaptive","ForegroundPolarity","dark");
imshowpair(Ags2Adj,BWadapt,"montage")

S  = sum(BWadapt,2) 

figure
plot(S)

H = fspecial("average",3)
gssmooth = imfilter(Ags,H);

BWsmooth = imbinarize(gssmooth,"adaptive","ForegroundPolarity","dark");
figure
imshow(BWsmooth)

gssmooth = imfilter(Ags,H,"replicate");
BWsmooth = imbinarize(gssmooth,"adaptive","ForegroundPolarity","dark");
imshow(BWsmooth)

figure
SE = strel("diamond",8);
Ibg = imclose(Ags,SE);
imshow(Ibg)

figure
AgsSub = Ibg - Ags;
imshow(AgsSub)

figure
BWsub = ~imbinarize(AgsSub);
imshow(BWsub)

ASE = strel("rectangle",[3,25]);

figure
BWstripes = imopen(BWsub,SE);
imshow(BWstripes)

figure
S = sum(BWstripes,2);
plot(S)

figure
Sbw = sum(BW,2);
hold on
plot(Sbw)
hold off

ds = imageDatastore(path, ...
    'FileExtensions', {'.jpg','.png','.jpeg'});
dataFilenames = ds.Files
nFiles = numel(dataFilenames);

% Step 3: Process each image in the datastore
for i = 1:nFiles
    currentImage = readimage(ds, i);
    % Perform additional processing on currentImage if needed
end
