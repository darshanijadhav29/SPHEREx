folderPath = uigetdir("C:\Users\darsh\Downloads");
%% 
filesV7 = dir(fullfile(folderPath, ...
    "abs_gain_matrix_D*_spx_cal-agm-v7-2025-218.fits"));

filesV8 = dir(fullfile(folderPath, ...
    "abs_gain_matrix_D*_spx_cal-agm-v8-2026-191.fits"));

if numel(filesV7) ~= 6 || numel(filesV8) ~= 6
    error("Expected six files for each calibration version.");
end

fprintf("V7 files found: %d\n", numel(filesV7));
fprintf("V8 files found: %d\n", numel(filesV8));
%% 
gainV7 = cell(1, 6);
gainV8 = cell(1, 6);

for k = 1:6

    filePathV7 = fullfile(folderPath, filesV7(k).name);
    filePathV8 = fullfile(folderPath, filesV8(k).name);

    gainV7{k} = fitsread(filePathV7, "image");
    gainV8{k} = fitsread(filePathV8, "image");

    fprintf("Detector D%d loaded ; V7: %d x %d ; V8: %d x %d\n",k, size(gainV7{k}, 1), size(gainV7{k}, 2),size(gainV8{k}, 1), size(gainV8{k}, 2));

end
%% 

for k = 1:6

    dataV7 = gainV7{k};
    dataV8 = gainV8{k};

    if ~isequal(size(dataV7), size(dataV8))
        error("Matrix dimensions do not match for Detector D%d.", k);
    end

    difference = dataV8 - dataV7;

    validPixels = isfinite(dataV7) & isfinite(dataV8);

    difference = difference(validPixels);
    valuesV7 = dataV7(validPixels);
    valuesV8 = dataV8(validPixels);

    absoluteDifference = abs(difference);

    changedPixels = sum(absoluteDifference > 1e-10);
    totalPixels = numel(difference);

    percentageChanged = (changedPixels / totalPixels) * 100;

    meanDifference = mean(difference);
    meanAbsoluteDifference = mean(absoluteDifference);
    maximumDifference = max(absoluteDifference);
    rmsDifference = sqrt(mean(difference.^2));

    correlationMatrix = corrcoef(valuesV7, valuesV8);
    correlation = correlationMatrix(1, 2);

    fprintf("\nDetector D%d\n", k);
    fprintf("Changed Pixels: %d / %d (%.4f%%)\n",changedPixels, totalPixels, percentageChanged);
    fprintf("Mean Difference: %.8f\n", meanDifference);
    fprintf("Mean Absolute Difference: %.8f\n", meanAbsoluteDifference);
    fprintf("Maximum Absolute Difference: %.8f\n", maximumDifference);
    fprintf("RMS Difference: %.8f\n", rmsDifference);
    fprintf("Correlation: %.8f\n", correlation);

end
%% 
for k = 1:6

    dataV7 = gainV7{k};
    dataV8 = gainV8{k};

    validPixels = isfinite(dataV7) & isfinite(dataV8);

    valuesV7 = dataV7(validPixels);
    valuesV8 = dataV8(validPixels);

    difference = valuesV8 - valuesV7;

    lowerV7 = prctile(valuesV7, 0.5);
    upperV7 = prctile(valuesV7, 99.5);

    lowerV8 = prctile(valuesV8, 0.5);
    upperV8 = prctile(valuesV8, 99.5);

    centralPixels =valuesV7 >= lowerV7 & valuesV7 <= upperV7 & valuesV8 >= lowerV8 & valuesV8 <= upperV8;

    correlationMatrix = corrcoef(valuesV7(centralPixels), valuesV8(centralPixels));

    fprintf("\nDetector D%d\n", k);

    fprintf("Central 99%% Correlation: %.6f\n",correlationMatrix(1,2));

    fprintf("Median Absolute Difference: %.8f\n",median(abs(difference)));

    fprintf("99th Percentile Absolute Difference: %.8f\n",prctile(abs(difference), 99));

    fprintf("Maximum Absolute Difference: %.8f\n",max(abs(difference)));

    fprintf("Valid Pixels: %d\n", numel(difference));

end
%%

figure;

tiledlayout(2, 3);

for k = 1:6

    difference = gainV8{k} - gainV7{k};

    validPixels = isfinite(difference);

    difference(~validPixels) = NaN;

    limit = prctile(abs(difference(validPixels)), 99);

    nexttile;

    imagesc(difference);

    axis image;
    colorbar;

    clim([-limit limit]);

    title("Detector D" + k);
    xlabel("Column");
    ylabel("Row");

end

sgtitle("Absolute Gain Difference: V8 - V7");

%%

figure;

tiledlayout(1, 2);

for k = 5:6

    difference = gainV8{k} - gainV7{k};
    limit = prctile(abs(difference(:)), 99);

    difference = difference(abs(difference) <= limit);
    nexttile;

    histogram(difference, 100);

    title("Detector D" + k);
    xlabel("V8 - V7");
    ylabel("Number of Pixels");

    grid on;
    box on;

end
sgtitle("Difference Distributions: D5 and D6");