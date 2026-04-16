clear;
clc;
close all;

% Creating the data structure:
headers = {'patient_ID', 'impulsivity', 'yellow_banked_a', 'yellow_banked_b', 'orange_banked_a', 'orange_banked_b'};
MyTable = table('Size',[0,length(headers)], 'VariableTypes',repmat({'double'},1,length(headers)), 'VariableNames',headers);

% Reading the whole data and filling out the table:s
inputFolderName = '\\155.100.91.44\d\Data\Nill\BART\bhvStruct';
fileList = dir(fullfile(inputFolderName, '*.bhvStruct.mat'));

% Output folder for saving figures
outputFolderName = '\\155.100.91.44\d\Code\Nill\BART\CRCNS\v3\output'; 

for i = 1:length(fileList)
    data = load(fullfile(inputFolderName, fileList(i).name));
   
    fileNameParts = strsplit(fileList(i).name, '.');
    patientID = fileNameParts{1};
    disp(['Processing patient ID: ' patientID]);

    yellowbankedITs = data.bhvStruct.yellowbankedITs(data.bhvStruct.yellowbankedITs ~= 0);
    orangebankedITs = data.bhvStruct.orangebankedITs(data.bhvStruct.orangebankedITs ~= 0);

    [pd_orange, pd_yellow] = gamma_fit(orangebankedITs, yellowbankedITs,outputFolderName ,patientID);

    yellowbanked_mu = pd_yellow.a;
    yellowbanked_lambda = pd_yellow.b;
    
    orangebanked_mu = pd_orange.a;
    orangebanked_lambda = pd_orange.b;

    impulsivity = data.bhvStruct.impulsivityKLD;


    % fill the table with the calculated values
    newRow = table({patientID}, impulsivity, yellowbanked_mu, yellowbanked_lambda, orangebanked_mu, orangebanked_lambda, ...
        'VariableNames', headers);
    MyTable = [MyTable; newRow];
    

end

% Saving the whole table
fileName = 'gamma_fit.csv';
fullPath = fullfile(outputFolderName, fileName);
writetable(MyTable, fullPath);
