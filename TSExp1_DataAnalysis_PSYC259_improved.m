% The first thing to do is to add sections at the top so you know what all
% is in this program 

% Sections 
% 1. Settings 
% 2. Loop for loading participant files 
% 3. Saving the data into a CSV
% 4. Showing quick descriptives
% 5. figure of task switching frequency
% 6. Helper function to exstract data from structure 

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
trialrows    = struct([]); % starting with an empty struct array so we can add the data inside 
responserows = struct([]);

for subjectNumber = 1:numel(participantfiles)
    filename = participantfiles(subjectNumber).name;
    filecontents = load(fullfile(dataFolder, filename));
    columnnames = fieldnames(filecontents);
    trials = filecontents.(columnnames{1}).Trial;

    for trialnumber = 1:numel(trials)
        trial = trials(trialnumber);
        responses = trial.ResponsesDone;


        numberofresponses = numel(responses);
        throwawaytrial = numberofresponses ~= expectedResponses;
        whichtaskyoustartedwith = getvalue(responses(1), 'TaskEase'); % this actually lets me check to see inital task choice whether it is easy or hard 
        whichsideyoustartedwith = getvalue(responses(1), 'ResponseSide'); % checks for left or right first


        for responsenumber = 1:numberofresponses
            response = responses(responsenumber);
            responserows(end+1).subjectNumber = subjectNumber;
            responserows(end).trialnumber = trialnumber;
            responserows(end).responsenumber = responsenumber;
            responserows(end).taskdifficulty = getvalue(response, "TaskEase");
            responserows(end).taskrow = getvalue(response, 'TaskRow');
            responserows(end).responsetime = getvalue(response,'ResponseTime');
            responserows(end).accuracy = getvalue(response,'Accuracy');
            responserows(end).throwawaytrial = throwawaytrial;
            
            % this inside loop is going to be the response level
            % unpacking... listing out all of the columns names that you
            % want/ need to be in your table...
        end 

        
        trialrows(end+1).subjectNumber = subjectNumber;
        trialrows(end).trialnumber = trialnumber;
        trialrows(end).easytaskside = getvalue(trial, 'EasyTaskSide'); 
        trialrows(end).hardtaskside = getvalue(trial, 'HardTaskSide'); 
        trialrows(end).totalaccuracy = getvalue(trial, 'SumAccuracy');
        trialrows(end).completiontime = getvalue(trial, 'CompletionTime');
        trialrows(end).taskswitches = getvalue(trial, 'TaskSwitches');
        trialrows(end).totaleasyrt = sum(trial.EasyTaskRT);
        trialrows(end).totalhardrt = sum(trial.HardTaskRT);
        trialrows(end).numberofresponses = numberofresponses;
        trialrows(end).throwawaytrial = throwawaytrial;
        

    end
end 

trialTable = struct2table(trialrows); %making sure that each of the elements have one row that is in the struct
responseTable = struct2table(responserows);

%% 3  Save the tables
writetable(trialTable,    fullfile(outputFolder, 'TS_Exp1_v7_trials.csv'));
writetable(responseTable, fullfile(outputFolder, 'TS_Exp1_v7_responses.csv'));
    

%% 4 showing quick descriptives (and also flagging throwaway trials and outliars)

responseTable.isoutliarrt = false(height(responseTable), 1); %this is checking to see if the times are outliars and if the trial is a throwawaytrial
for difficulty = 1:2
    for row = 1:4
        inGroup = responseTable.taskdifficulty == difficulty & ...
                  responseTable.taskrow == row & ~responseTable.throwawaytrial;
        times   = responseTable.responsetime(inGroup);
        zScores = (times - mean(times)) / std(times);
        responseTable.isoutliarrt(inGroup) = abs(zScores) > outlierCutoffSD;
    end
end


validResponses = responseTable(~responseTable.throwawaytrial, :);      % not adding the trials that had more responses
keptResponses  = validResponses(~validResponses.isoutliarrt, :);      % taking out the outliars
validTrials    = trialTable(~trialTable.throwawaytrial, :);

fprintf('\nOutliers: %d easy-task responses, %d hard-task responses (of %d).\n', ...
        sum(validResponses.isoutliarrt & validResponses.taskdifficulty == 1), ...
        sum(validResponses.isoutliarrt & validResponses.taskdifficulty == 2), height(validResponses));
fprintf('The 5 slowest responses:\n');
disp(head(sortrows(validResponses(:, {'subjectNumber', 'trialnumber', 'taskdifficulty', ...
     'taskrow', 'responsetime'}), 'responsetime', 'descend'), 5));

fprintf('\n--- Descriptives stats (trials with a valid response) ---\n');
fprintf('Mean completion time:   %.2f s\n', mean(validTrials.completiontime));
fprintf('Mean total easy time:   %.2f s\n', mean(validTrials.totaleasyrt));
fprintf('Mean total hard time:   %.2f s\n', mean(validTrials.totalhardrt));
fprintf('Mean rows correct (out of 8 total rows): %.2f\n', mean(validTrials.totalaccuracy));

%thefprintf is showing all of the quick descriptives that are important to
%the research project.

%% 5 Showing frequncy of task switching figure for quick glance 

figure1 = figure('Name', 'Taskswitches','Color','w');

switchCounts = histcounts(validTrials.taskswitches, 0.5:1:7.5);
bar(1:7, switchCounts, 'FaceColor', easyColor);
text(1:7, switchCounts, string(switchCounts), 'HorizontalAlignment', 'center', ...
     'VerticalAlignment', 'bottom', 'FontSize', 12);
xlabel('Number of task switches in the trial');
ylabel('Number of trials');
title('Task switches per trial');
exportgraphics(figure1, fullfile(outputFolder,"Figure1_Taskswitches.png"))

%cool thing about this is that I can make figures and save them to the
%output folder using exportgraphics function...



%% 6 function 

function value = getvalue(structure, fieldname)
if isfield(structure,fieldname) && ~isempty(structure.(fieldname))
    value = structure.(fieldname);
else
    value = NaN;
end 
end 

