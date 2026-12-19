clc;

filePath = "C:\\Users\\darsh\\Downloads\\abs_gain_matrix_D1_spx_cal-agm-v8-2026-191.fits";

fileInfo = fitsinfo(filePath);

disp(fileInfo.Contents);
%% 
gainMatrix = fitsread(filePath, "image");

matrixSize = size(gainMatrix);

dataType = class(gainMatrix);

fprintf("%.6f\n",matrixSize);
fprintf("%.6f\n",dataType, "\n\n");
%% 
minimumValue = min(gainMatrix(:));
maximumValue = max(gainMatrix(:));

fprintf("Minimum Vaalue:- %.6f\n", minimumValue)
fprintf("Maximum Value:- %.6f\n\n", maximumValue)
%% 

meanValue = mean(gainMatrix(:));
medianValue = median(gainMatrix(:));

fprintf("Mean Value:- %.6f\n", meanValue)
fprintf("Median Value:- %.6f\n\n", medianValue)
%% 
standardDeviation = std(gainMatrix(:));

fprintf("Standard Deviation:- %.6f\n\n", standardDeviation)
%% 
percentiles = [0 1 5 25 50 75 95 99 99.9 100];

percentileValues = prctile(gainMatrix(:), percentiles);

for i = 1:length(percentiles)
    fprintf("%.1f Percentile: %.6f\n\n", percentiles(i), percentileValues(i));
end
%% 
negativeCount = sum(gainMatrix(:) < 0);
largePositiveCount = sum(gainMatrix(:) > 1);

fprintf("Negative Values:- %d\n", negativeCount);
fprintf("Values Above 1:- %d\n\n", largePositiveCount);
%% 
minimumIndex = find(gainMatrix == minimumValue, 1);
maximumIndex = find(gainMatrix == maximumValue, 1);

[minimumRow, minimumColumn] = ind2sub(size(gainMatrix), minimumIndex);
[maximumRow, maximumColumn] = ind2sub(size(gainMatrix), maximumIndex);

fprintf("\nMinimum Location:- Row:- %d, Column:- %d\n", minimumRow, minimumColumn);
fprintf("Maximum Location:- Row:- %d, Column:- %d\n\n", maximumRow, maximumColumn);
%% Image data check 1 ..... I'm using imagesc rather than plot()
figure;
imagesc(gainMatrix);
colorbar;
axis image;
title("SPHEREx Gain Matrix");

xlabel("Column");
ylabel("Row");
%% Image data check 2
figure;
imagesc(gainMatrix);
clim([0.10 0.15]);
colorbar;
axis image;
title("SPHEREx Gain Matrix");
xlabel("Column");
ylabel("Row");
%% 
fprintf("\nMinimum Value at Location:- %.6f\n", gainMatrix(minimumRow, minimumColumn));

fprintf("Maximum Value at Location:- %.6f\n", gainMatrix(maximumRow, maximumColumn));

minimumRegion = gainMatrix(minimumRow-2:minimumRow+2, minimumColumn-2:minimumColumn+2);

maximumRegion = gainMatrix(max(1,maximumRow-2):min(2040,maximumRow+2), ...
    max(1,maximumColumn-2):min(2040,maximumColumn+2));

fprintf("\nRegion Around Minimum:-\n");
disp(minimumRegion);

fprintf("\nRegion Around Maximum:-\n\n");
disp(maximumRegion);
%% 
extremeMask = gainMatrix < 0 | gainMatrix > 1;
figure;
imagesc(extremeMask);
colorbar;
axis image;
title("Distribution of Extreme Gain Values");
xlabel("Column");
ylabel("Row");
%% 
selectedRow = 1000;
figure;
plot(gainMatrix(selectedRow, :));
title("Gain Profile for Row 1000");
xlabel("Column");
ylabel("Gain Value");

grid on;
%% 
figure;

plot(gainMatrix(200, :));
hold on;

plot(gainMatrix(600, :));
plot(gainMatrix(1000, :));
plot(gainMatrix(1400, :));
plot(gainMatrix(1800, :));

hold off;

title("Gain Profiles Across Different Detector Rows");

xlabel("Column");
ylabel("Gain Value");

legend("Row:- 200", "Row:- 600", "Row:- 1000", "Row:- 1400", "Row:- 1800");

grid on;
ylim([0.10 0.15]);
%% 
rowMean = mean(gainMatrix, 2);
figure;
plot(rowMean);
title("Mean Gain Across Detector Rows");
xlabel("Row Number");
ylabel("Mean Gain");

grid on;
%% 
rowMean = mean(gainMatrix, 2);
rowMedian = median(gainMatrix, 2);

figure;
plot(rowMean);
hold on;
plot(rowMedian);
hold off;
title("Row-wise Mean vs Median Gain");
xlabel("Row Number");
ylabel("Gain Value");
legend("Mean", "Median");

grid on;
%% 
columnMean = mean(gainMatrix, 1);
columnMedian = median(gainMatrix, 1);

figure;
plot(columnMean);
hold on;
plot(columnMedian);
hold off;
title("Columnwise Mean vs Median Gain");
xlabel("Column Number");
ylabel("Gain Value");
legend("Mean", "Median");

grid on; 