clear;
clc;
close all;
%%
% Creating the data structure:
headers = {'patient_ID', 'impulsivity', 'early_yellow_banked_mu', 'early_yellow_banked_lambda', 'late_yellow_banked_mu', 'late_yellow_banked_lambda'};
MyTable = table('Size',[0,length(headers)], 'VariableTypes',repmat({'double'},1,length(headers)), 'VariableNames',headers);
%%
% Reading the whole data and filling out the table:s
inputFolderName = '\\155.100.91.44\d\Data\Nill\BART\bhvStruct_Nill_made';
outputFolderName = '\\155.100.91.44\d\Code\Nill\BART\CRCNS\v5_EarlyLateTrialsFit\output'; 

Patients = [201903, 201915, 202004, 202117,  202207];
Patients = string(Patients);
fileList = dir(fullfile(inputFolderName, '*.bhvStruct.mat'));

for i = 1:length(fileList)
    fileNameParts = strsplit(fileList(i).name, '.');
    patientID = fileNameParts{1};
    
    if ismember(patientID, Patients)
        data = load(fullfile(inputFolderName, fileList(i).name));
        disp(['Processing patient ID: ' patientID]);
    else
        continue;
    end


    yellowbankedITs = data.bhvStruct.yellowbankedITs(data.bhvStruct.yellowbankedITs ~= 0);


    %now dealing with interesting trials:
    nTrials = data.bhvStruct.totalTrials;
    QuarterSize = ceil(nTrials/4);
    TrialsEarly = 1:QuarterSize;
    TrialsLate = nTrials-QuarterSize+1:nTrials;
    isCtrl = data.bhvStruct.isCtrl;
    allITs = data.bhvStruct.allITs;
    allITsNotCtr = allITs.*(~isCtrl);

    yellowBanked = data.bhvStruct.yellowBanked;


    yellowBankedITsWholeTrial = yellowBanked .* allITsNotCtr;


    %early trials
    yellowBankedITsWholeTrialEarly = yellowBankedITsWholeTrial(TrialsEarly);
    yellowBankedITsEarly = yellowBankedITsWholeTrialEarly(yellowBankedITsWholeTrialEarly ~= 0);

    % late trials
    yellowBankedITsWholeTrialLate = yellowBankedITsWholeTrial(TrialsLate);
    yellowBankedITsLate = yellowBankedITsWholeTrialLate(yellowBankedITsWholeTrialLate ~= 0);    



    [ pd_yellow_early, pd_yellow_late] = inverse_gaussian_fitter_2data(yellowBankedITsEarly, yellowBankedITsLate, outputFolderName, patientID);

    early_yellow_banked_mu = pd_yellow_early.mu;
    early_yellow_banked_lambda = pd_yellow_early.lambda;

    late_yellow_banked_mu = pd_yellow_late.mu;
    late_yellow_banked_lambda = pd_yellow_late.lambda;

    impulsivity = data.bhvStruct.impulsivityKLD;


    % fill the table with the calculated values
    newRow = table({patientID}, impulsivity, early_yellow_banked_mu, early_yellow_banked_lambda, late_yellow_banked_mu, late_yellow_banked_lambda, ...
        'VariableNames', headers);
    MyTable = [MyTable; newRow];



end

% Saving the whole table
fileName = 'inverse_gaussian_early_late_yellowITs_fit.csv';
fullPath = fullfile(outputFolderName, fileName);
writetable(MyTable, fullPath);



%%

