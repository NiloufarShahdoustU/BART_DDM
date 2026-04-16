clear;
clc;
close all;

% Creating the data structure:
headers = {'patient_ID', 'impulsivity', 'yellow_banked_mu', 'yellow_banked_lambda', 'orange_banked_mu', 'orange_banked_lambda'};
MyTable = table('Size',[0,length(headers)], 'VariableTypes',repmat({'double'},1,length(headers)), 'VariableNames',headers);

% Define input and output folder paths
inputFolderName = '\\155.100.91.44\d\Data\Nill\BART\bhvStruct';
outputFolderName = '\\155.100.91.44\d\Code\Nill\BART\CRCNS\output'; 

% Load data files
fileList = dir(fullfile(inputFolderName, '*.bhvStruct.mat'));

for i = 1:length(fileList)
    data = load(fullfile(inputFolderName, fileList(i).name));
   
    fileNameParts = strsplit(fileList(i).name, '.');
    patientID = fileNameParts{1};
    disp(['Processing patient ID: ' patientID]);

    % Extract relevant data
    yellowbankedITs = data.bhvStruct.yellowbankedITs(data.bhvStruct.yellowbankedITs ~= 0);
    orangebankedITs = data.bhvStruct.orangebankedITs(data.bhvStruct.orangebankedITs ~= 0);


    
    % Plot and save figures
    fig = figure('Visible', 'off'); % Create invisible figure
    hold on;
    
    % Calculate bin edges
    minVal = min(min(yellowbankedITs), min(orangebankedITs));
    maxVal = max(max(yellowbankedITs), max(orangebankedITs));
    binEdges = minVal:1:maxVal;
    
    % Plot histogram with manually specified bin edges
    histogram(yellowbankedITs, binEdges, 'Normalization', 'pdf', 'FaceColor', [1 1 0], 'EdgeColor', 'none', 'LineStyle', '-', 'LineWidth', 0.1);
    histogram(orangebankedITs, binEdges, 'Normalization', 'pdf', 'FaceColor', [1 0.5 0], 'EdgeColor', 'none', 'LineStyle', '-', 'LineWidth', 0.1);
    
    % Fit and plot inverse Gaussian distribution
    pd_yellow = fitdist(yellowbankedITs', 'inverse gaussian');
    pd_orange = fitdist(orangebankedITs', 'inverse gaussian');
    
    x1 = linspace(minVal, maxVal, 100);
    y1 = pdf(pd_yellow, x1);
    plot(x1, y1, 'Color', [1 1 0], 'LineStyle', '-', 'LineWidth', 2);
    
    x2 = linspace(minVal, maxVal, 100);
    y2 = pdf(pd_orange, x2);
    plot(x2, y2, 'Color', [1 0.5 0], 'LineStyle', '-', 'LineWidth', 2);


    
    % Customize the plot
    xlabel('Data');
    ylabel('Density');
    title(['Fitted Distributions for Patient ID: ', patientID]);
    legend('Yellow Banked Data', 'Orange Banked Data', 'Yellow Inverse Gaussian Fit', 'Orange Inverse Gaussian Fit');
    
    hold off;
    
    % Save figure as PDF
    fileName = ['fitted_distribution_', patientID, '.pdf'];
    fullPath = fullfile(outputFolderName, fileName);
    saveas(fig, fullPath, 'pdf');
    close(fig); % Close the figure after saving



    yellowbanked_mu = pd_yellow.mu;
    yellowbanked_lambda = pd_yellow.lambda;
    
    orangebanked_mu = pd_orange.mu;
    orangebanked_lambda = pd_orange.lambda;

    impulsivity = data.bhvStruct.impulsivityKLD;

    newRow = {patientID, impulsivity, yellowbanked_mu, yellowbanked_lambda, orangebanked_mu, orangebanked_lambda};
    MyTable = [MyTable; newRow];
    

end

% Saving the whole table
fileName = 'fit_data.csv';
fullPath = fullfile(outputFolderName, fileName);
writetable(MyTable, fullPath);



%% debug:

