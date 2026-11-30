% The first thing to do is to add sections at the top so you know what all
% is in this program 

% Sections 
% 1. Settings 
% 2. Loop for loading participant files 
% 3. Checking data rows to see if there are missing rows 
% 4. Catching outliars 
% 5. Saving data that was unpacked 
% 6. Quick descriptives (mean for easy and hard, accuracy for easy and hard
% 7. Figure quickly showing task sswithcing frequency
% 8. Figure showing completion time for every trial for each subject
% (looking at outliars)
% 9. Figure showing accuracy for each subject
% 10. Helper function to exstract data from structure 

%% 1. Settings 
clear ; close all ; clc ;

% Folders (relative to this file, so the script works on any computer)
MainFolder = fileparts(mfilename('fullpath'));
if isempty(MainFolder) || ~exist(fullfile(MainFolder, 'Data_participants_exp1'), 'dir')
    MainFolder = pwd;   % fall back to MATLAB's Current Folder
end
dataFolder   = fullfile(MainFolder, 'Data_participants_exp1');
outputFolder = fullfile(MainFolder, 'TS_Exp1_v7_outputs');
if ~exist(dataFolder, 'dir')
    error('%s. not found, change the folder and run the code again?', dataFolder);
end

% Analysis choices (change them here, nowhere else)
outlierCutoffSD   = 2;   % a response time is an outlier if it is more than 2 SD
                         
firstTrialsToSkip = 2;   % Skipping the first 2 trials due to it being a practice trial
expectedTrials    = 12;  % trials per subject
expectedResponses = 8;   % responses per trial (if the file is downloaded correctly, then each trial should have 8 responses)

% Labels and colors used in every figure
taskNames      = ["Easy task (5 present)", "Hard task (odd & even)"];  % taskDifficulty 1, 2
sideNames      = ["Left", "Right"];                                     % side 1, 2
conditionNames = ["Left Easy", "Right Easy"];                           % easy task on the left / right
easyColor = [0 61 165] / 255;    % blue the RGB codes for each of the task type can be changed here 
hardColor = [200 30 30] / 255;   % red
taskColors = [easyColor; hardColor];

set(groot, 'defaultAxesFontName', 'Times New Roman', 'defaultAxesFontSize', 14, ...
           'defaultTextFontName', 'Times New Roman', 'defaultLineLineWidth', 2, ...
           'defaultErrorbarLineWidth', 2); % setting the default aesthetics for the visualization later...
%% 2 Looping every strcuture from trial to response level 

% The loop runs over the matlab files and unpackes both the trial level and
% response level at the same time. 

participantfiles = dir(fullfile(dataFolder, '*.mat'));
trialrows    = struct([]); % starting with an empty matrix so we can add the data inside 
responserows = struct([]);

for subjectNumber = 1:numel(participantfiles)
    filename = participantfiles(subjectNumber).name;
    filecontents = load(fullfile(dataFolder, filename));
    trials = fileContents.(variableNames{1}).Trial;

    for trialnumber = 1:numel(trials)
        trial = trials(trialNumber);
        responses = trial.ResponsesDone;


        numberofresponses = numel(responses);
        throwawaytrial = numberofresponses ~= expectedResponses;
        isablockingtrial = isequal(sideSequence, [1 1 1 1 2 2 2 2]) || isequal(sideSequence, [2 2 2 2 1 1 1 1]);
        whichtaskyoustartedwith = getvalue(responses(1), 'TaskEase'); % this actually lets me check to see inital task choice whether it is easy or hard 
        whichsideyoustartedwith = getvalue(responses(1), 'ResponseSide'); % checks for left or right first


        for responsesnumber = 1:numberofresponses
            response = repsonses(responseNumber);
            responseRows (end+1).subjectNumber = subjectNumber;
            responseRows(end).trialnumber = trialNumber;
            responseRows(end).responsenumber = responseNumber;
            responseRows(end).taskdifficulty = getValue(response, "TaskEase");
            responseRows(end).taskrow = getValue(response, 'TaskRow');
            responseRows(end).responsetime = getValue(response,'ResponseTime');
            responseRows(end).accuracy = getValue(response,'Accuracy');
            responseRows(end).throwawaytrial = throwawaytrial;
            responseRows(end).isablockingtrial = isablockingtrial;
        end 

        

    











%% function 

function value = getvalue(structure, fieldname)
if isfield(structure,fieldname) && ~isempty(structure.(fieldname))
    value = structure.(fieldname);
else
    value = NaN;
end 
end 

% 