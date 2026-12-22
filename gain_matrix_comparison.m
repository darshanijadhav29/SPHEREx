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

    allValues = [];

    for k = 1:6
        allValues = [allValues; gainMatrices{k}(:)];
    end

    lowerLimit = prctile(allValues, 0.5);
    upperLimit = prctile(allValues, 99.5);
    %% 

    figure;

    tiledlayout(2, 3);

    for k = 1:6

        data = gainMatrices{k}(:);

        data = data(data >= lowerLimit & data <= upperLimit);

        nexttile;

        histogram(data, 100, "Normalization", "probability");

        xlim([lowerLimit upperLimit]);

        title("Detector D" + k);
        xlabel("Gain Value");
        ylabel("Probability");

        grid on;

    end

    sgtitle("Gain matrix Comparison Across Six Detectors");
    %% 

    figure;

    hold on;

    colors = [
        0.0000 0.4470 0.7410
        0.8500 0.3250 0.0980
        0.9290 0.6940 0.1250
        0.4940 0.1840 0.5560
        0.4660 0.6740 0.1880
        0.3010 0.7450 0.9330
        ];

    binEdges = linspace(lowerLimit, upperLimit, 150);

    for k = 1:6

        data = gainMatrices{k}(:);

        data = data(data >= lowerLimit & data <= upperLimit);

        histogram(data, binEdges, ...
            "Normalization", "probability", ...
            "DisplayStyle", "stairs", ...
            "EdgeColor", colors(k,:), ...
            "LineWidth", 1.5);

    end

    hold off;

    xlabel("Gain Value");
    ylabel("Probability");

    title("Gain matrix Comparison Across Six Detectors");

    legend("D1", "D2", "D3", "D4", "D5", "D6", ...
        "Location", "best");

    grid on;
    box on;
    %% 
matlab.git.addSafeDirectory("C:\Users\darsh\SPHEREx")
%% 
cd("C:\Users\darsh\SPHEREx")