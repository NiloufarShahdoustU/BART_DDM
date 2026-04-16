clear;
clc;
close all;

% Creating the data structure:
headers = {'patient_ID', 'impulsivity', 'yellow_banked_mu', 'yellow_banked_lambda', 'orange_banked_mu', 'orange_banked_lambda'};
MyTable = table('Size',[0,length(headers)], 'VariableTypes',repmat({'double'},1,length(headers)), 'VariableNames',headers);

% Reading the whole data and filling out the table:s
inputFolderName = '\\155.100.91.44\d\Data\Nill\BART\bhvStruct';
fileList = dir(fullfile(inputFolderName, '*.bhvStruct.mat'));

% Output folder for saving figures
outputFolderName = '\\155.100.91.44\d\Code\Nill\BART\CRCNS\v2\output'; 

for i = 1:length(fileList)
    data = load(fullfile(inputFolderName, fileList(i).name));
   
    fileNameParts = strsplit(fileList(i).name, '.');
    patientID = fileNameParts{1};
    disp(['Processing patient ID: ' patientID]);

    yellowbankedITs = data.bhvStruct.yellowbankedITs(data.bhvStruct.yellowbankedITs ~= 0);
    orangebankedITs = data.bhvStruct.orangebankedITs(data.bhvStruct.orangebankedITs ~= 0);

    [pd_orange, pd_yellow] = inverse_gaussian_fitter_2data(orangebankedITs, yellowbankedITs,outputFolderName ,patientID);

    yellowbanked_mu = pd_yellow.mu;
    yellowbanked_lambda = pd_yellow.lambda;
    
    orangebanked_mu = pd_orange.mu;
    orangebanked_lambda = pd_orange.lambda;

    impulsivity = data.bhvStruct.impulsivityKLD;


    % fill the table with the calculated values
    newRow = table({patientID}, impulsivity, yellowbanked_mu, yellowbanked_lambda, orangebanked_mu, orangebanked_lambda, ...
        'VariableNames', headers);
    MyTable = [MyTable; newRow];
    

end

% Saving the whole table
fileName = 'inverse_gaussian_fit.csv';
fullPath = fullfile(outputFolderName, fileName);
writetable(MyTable, fullPath);
