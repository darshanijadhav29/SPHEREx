folderPath = uigetdir("C:\Users\darsh\Downloads");

if isequal(folderPath, 0)
    error("No folder selected");
end

fileList = dir(fullfile(folderPath,"abs_gain_matrix_D*_spx_cal-agm-v8-2026-191.fits"));
    %% 

    fprintf("Number of files:- %d\n\n", numel(fileList));

    for k = 1:numel(fileList)
        fprintf("%s\n", fileList(k).name);
    end
    %% 
    gainMatrices = cell(1, 6);

    for k = 1:6

        filePath = fullfile(folderPath, fileList(k).name);

        gainMatrices{k} = fitsread(filePath, "image");

        matrixSize = size(gainMatrices{k});

        fprintf("Detector D%d loaded ; Size: %d x %d ; Type: %s\n", ...
            k, matrixSize(1), matrixSize(2), class(gainMatrices{k}));

    end
    %% 
    minimumValues = zeros(1, 6);
    maximumValues = zeros(1, 6);
    meanValues = zeros(1, 6);
    medianValues = zeros(1, 6);
    standardDeviations = zeros(1, 6);

    negativeCounts = zeros(1, 6);
    largePositiveCounts = zeros(1, 6);
    %% 

    for k = 1:6

        data = gainMatrices{k};

        minimumValues(k) = min(data(:));
        maximumValues(k) = max(data(:));

        meanValues(k) = mean(data(:));
        medianValues(k) = median(data(:));

        standardDeviations(k) = std(data(:));

        negativeCounts(k) = sum(data(:) < 0);
        largePositiveCounts(k) = sum(data(:) > 1);

    end
    %% 

    fprintf("\nDetector; Minimum; Maximum; Mean; Median; Standard Deviation; Negative; Above 1\n");

    for k = 1:6

        fprintf("D%d; %.6f; %.6f; %.6f; %.6f; %.6f; %d; %d\n", ...
            k, minimumValues(k), maximumValues(k), ...
            meanValues(k), medianValues(k), ...
            standardDeviations(k), negativeCounts(k), ...
            largePositiveCounts(k));

    end
    %% 
    figure;

    hold on;
    for k = 1:6
        histogram(gainMatrices{k}(:), 100,"Normalization", "probability");
    end

    hold off;
    xlabel("Gain Value");
    ylabel("Probability");
    title("Gain Distribution Across Six Detectors");
    legend("D1", "D2", "D3", "D4", "D5", "D6");

    grid on;
    %% 

    