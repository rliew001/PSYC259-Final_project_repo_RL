%This is going to be the preliminary data analysis and exploration of data
%that we will be going through, each chunk will represent the plots that I
%have made.
%Please let me know if the comments are not sufficient and I can try to
%explain in more detail! 

%Keep in mind, when I am unpacking each of the datasets that I have, I have
%to unpack it twice because I have unbedded structures within my structures

%% Unpacking responses done for each subject (this is the embedded structure within the original structure)

% Set your data directory
dataDir = 'C:\Users\Ryanl\OneDrive\Documents\MATLAB\Task_Scheduling\Data_participants_exp1';
files = dir(fullfile(dataDir, '*.mat'));
% Initialize container for all data
responseallData = [];

% Loop through each participant file
for subj = 1:length(files)
    % Load the participant file
    % files are each of the files that are in your folder
    filePath = fullfile(dataDir, files(subj).name);
    % loaded data will then unpack all of the files and have subj as the
    % number of files that you have
    loadedData = load(filePath);
    
    varNames = fieldnames(loadedData);
    % Loading varnames will allow us to access the first variable name in
    % the structure, which is Block, and in block will be trial, and in
    % trial will be all of the data for each of the participant
    participant = loadedData.(varNames{1});

    %The field that is found in the participant structure (which is Trial)
    if isfield(participant, 'Trial')
        for k = 1:length(participant.Trial) % Loop through the trials within each participant (which is block)
            trial = participant.Trial(k); % Access the k-th trial for the current participant

            % Check if the 'ResponsesDone' structure exists in the current trial
            % This is where we are going to start building our new
            % spreadsheet with all of the data unpacked within the original
            % structure...
            if isfield(trial, 'ResponsesDone')
                responsesDone = trial.ResponsesDone;

                % we are going to unpack the data within that
                % structure...
                for resp = 1:length(responsesDone) % Keeping in mind that this is within a larger loop that loops over all files
                    response = responsesDone(resp); % Access the individual response structure

                    % Extract response-level fields, within each of the
                    % trials, for each of the participant file. Here I am
                    % pulling out all of the individual fields to compile
                    % them into a bigger sheet...
                    if isfield(response, 'ResponseSide')
                        responseSide = response.ResponseSide;
                     
                    end
                    if isfield(response, 'ResponseTime')
                        responseTime = response.ResponseTime;
                    
                    end
                    if isfield(response, 'Accuracy')
                        responseAccuracy = response.Accuracy;
                    
                    end
                    if isfield(response, 'TaskRow')
                        responseTaskRow = response.TaskRow;
                    
                    end
                    if isfield(response, 'TaskEase')
                        responseTaskEase = response.TaskEase;
                   
                    end 

                    if isempty(responseAccuracy) % This was to make sure that there are no missing data, There was some glitch that did not allow registration of some responses.
                        responseAccuracy = 1;
                    end
                    if isempty(responseTaskRow) % Same for this...Turns out there was no missing task rows
                        responseTaskRow = 0;
                    end

                    % Build table for this response. This is where we are
                    % going to compile all of the data that we accessed...
                    responseData = table;
                    responseData.subject       = subj; %The number of subjects that we have
                    responseData.trialNumber   = k; % The number of trials that each subject has
                    responseData.responseNumber = resp; % Keep track of the response number within the trial
                    responseData.responseSide  = responseSide; % Which side they responded to
                    responseData.responseTime  = responseTime; % How long it took for them to respond to that row
                    responseData.responseTaskEase = responseTaskEase;
                    responseData.responseAccuracy = responseAccuracy;
                    responseData.responseTaskRow  = responseTaskRow;


                    % Append to allData
                    responseallData = [responseallData; responseData];
                end
            end
        end
    end
end

% Save combined table into an excel sheet that will be saved into your
% directory
writetable(responseallData, 'all_responses_done_data.csv'); 
%disp("All participant trial and responses done data saved to 'all_responses_done_data.csv'.");


%% Unpacking data from trial (This is going to be the original structure)

% Set your data directory
dataDir = 'C:\Users\Ryanl\OneDrive\Documents\MATLAB\Task_Scheduling\Data_participants_exp1';
files = dir(fullfile(dataDir, '*.mat'));
%We are going to put all of the data that was unpacked into a matrix so we
%can access it later.
allData = [];
% Loop through each participant file
for subj = 1:length(files)
    % Load the participant file
    filePath = fullfile(dataDir, files(subj).name);
    loadedData = load(filePath);
    % Assume the main structure is the first variable
    varNames = fieldnames(loadedData);
    participant = loadedData.(varNames{1}); % Changed 'block' to 'participant' for clarity

    % Assuming each participant structure has a 'Trial' field which is an array of trial data
    if isfield(participant, 'Trial')
        for k = 1:length(participant.Trial) % Loop through the trials within the participant
            trial = participant.Trial(k); % Access the k-th trial for the current participant



            % Extract trial-level fields (adjust these as needed)
            EasyTask   = trial.EasyTaskSide;
            HardTask   = trial.HardTaskSide;
            rt         = trial.CompletionTime;
            accuracy  = trial.SumAccuracy;        
            taskswitches = trial.TaskSwitches;
            rteasy = trial.EasyTaskRT;
            rthard = trial.HardTaskRT;
            totalrteasy = sum(trial.EasyTaskRT); % Here, I just summed up all 4 rows for the total
            totalrthard = sum(trial.HardTaskRT); % Same here
            %taskserialorder = trial.TaskDifficultySerialOrder;

            if isempty(taskswitches)
                taskswitches = 1; % Here I wanted to make sure that there are no missing data, so I assumed that if there is missign data, most probably that they are not going to switch...
            end
            % Build table for this trial, like the previous section, here I
            % am building the spreadsheet to access for later
            trialData = table;
            trialData.subject       = subj; % Keep track of the subject number
            trialData.trialNumber   = k;
            trialData.EasyTask     = EasyTask;
            trialData.HardTask  = HardTask;
            trialData.accuracy = accuracy;
            %trialData.taskserialorder = taskserialorder;
            trialData.rt     = rt;
            trialData.taskswitches = taskswitches;
            trialData.totalrteasy = totalrteasy;
            trialData.totalrthard = totalrthard;
            response.ResponseSide = responseSide;
            response.ResponseTime = responseTime;
            response.Accuracy = responseAccuracy;
            response.TaskRow = responseTaskRow;
            trialData.rteasy = rteasy;
            trialData.rthard = rthard;



            % Append to allData
            allData = [allData; trialData];

        end
    end
end
% Save combined table
writetable(allData, 'combined_data.csv');
%disp("All participant trial data saved to 'combined_data.csv'.");


%% cleaning the data for rt easy to put nan for those that are 3 sds above the mean 

% Assuming 'allData' is your table loaded from 'combined_data.csv'
% or already existing in your workspace

% Check if 'rteasy' column exists
if ismember('rteasy', allData.Properties.VariableNames)
    rteasy_data = allData.rteasy;

    % Determine the number of rows (which you referred to as "rows" within the 'rteasy' column)
    num_rteasy_rows = size(rteasy_data, 2);

    % Loop through each of the 4 "rows" (columns) in 'rteasy'
    for col = 1:num_rteasy_rows
        row_data = rteasy_data(:, col);

        % Calculate the mean and standard deviation for the current "row"
        mean_rt = mean(row_data, 'omitnan');
        std_rt = std(row_data, 'omitnan');

        % Determine the upper bound for outliers (mean + 3 SD)
        upper_bound = mean_rt + 2 * std_rt;

        % Identify the indices where RTs are more than 3 SD above the mean
        outlier_indices = row_data > upper_bound;

        % Replace those values with NaN in the 'rteasy' column
        allData.rteasy(outlier_indices, col) = NaN;
    end

    disp("Outliers (more than 2 SD above the mean) replaced with NaN in 'rteasy' column.");
else
    warning("Column 'rteasy' not found in the 'allData' table.");
end

% --- Optional: Save the updated 'allData' table ---
writetable(allData, 'cleaned_combined_data_rteasy.csv');
disp("Updated data with 'rteasy' outliers as NaN saved to 'cleaned_combined_data_rteasy.csv'.");

% --- Optional: Display the first few rows of the updated data ---
disp("First few rows of the updated 'allData' table:");
disp(head(allData));

%% cleaning the data for rt hard to put nan for those that are 2 sds above the mean

% Assuming 'allData' is your table loaded and potentially with 'rteasy' cleaned

% Check if 'rthard' column exists
if ismember('rthard', allData.Properties.VariableNames)
    rthard_data = allData.rthard;

    % Determine the number of rows (columns) in 'rthard'    
    num_rthard_rows = size(rthard_data, 2);

    % Loop through each of the "rows" (columns) in 'rthard'
    for col = 1:num_rthard_rows
        row_data = rthard_data(:, col);

        % Calculate the mean and standard deviation for the current "row"
        mean_rt = mean(row_data, 'omitnan');
        std_rt = std(row_data, 'omitnan');

        % Determine the upper bound for outliers (mean + 2 SD)
        upper_bound = mean_rt + 2 * std_rt;

        % Identify the indices where RTs are more than 2 SD above the mean
        outlier_indices = row_data > upper_bound;

        % Replace those values with NaN in the 'rthard' column
        allData.rthard(outlier_indices, col) = NaN;
    end

    disp("Outliers (more than 2 SD above the mean) replaced with NaN in 'rthard' column.");
else
    warning("Column 'rthard' not found in the 'allData' table.");
end

% --- Optional: Save the updated 'allData' table ---
writetable(allData, 'cleaned_combined_data_both_rt.csv');
disp("Updated data with 'rteasy' and 'rthard' outliers as NaN saved to 'cleaned_combined_data_both_rt.csv'.");

% --- Optional: Display the first few rows of the updated data ---
disp("First few rows of the updated 'allData' table:");
disp(head(allData));


%% cleaning responseallData 

% Assuming 'responseallData' is your table loaded

% Check if 'responseTime' and 'responseTaskEase' columns exist
if ~ismember('responseTime', responseallData.Properties.VariableNames)
    error("Column 'responseTime' not found in responseallData table.");
end
if ~ismember('responseTaskEase', responseallData.Properties.VariableNames)
    error("Column 'responseTaskEase' not found in responseallData table.");
end

% --- Process data for responseTaskEase == 1 (Easy) ---
easy_data = responseallData(responseallData.responseTaskEase == 1, 'responseTime');
if ~isempty(easy_data)
    rt_easy = easy_data.responseTime;
    mean_rt_easy = mean(rt_easy, 'omitnan');
    std_rt_easy = std(rt_easy, 'omitnan');
    upper_bound_easy = mean_rt_easy + 2 * std_rt_easy;
    lower_bound_easy = mean_rt_easy - 2 * std_rt_easy;

    % Identify outlier rows for Easy task
    outlier_rows_easy = rt_easy < lower_bound_easy | rt_easy > upper_bound_easy;

    % Replace outliers with NaN in the original table
    indices_easy = find(responseallData.responseTaskEase == 1);
    responseallData.responseTime(indices_easy(outlier_rows_easy)) = NaN;

    fprintf('Outliers (2 SDs from mean) replaced with NaN for responseTaskEase == 1.\n');
else
    fprintf('No data found for responseTaskEase == 1.\n');
end

% --- Process data for responseTaskEase == 2 (Hard) ---
hard_data = responseallData(responseallData.responseTaskEase == 2, 'responseTime');
if ~isempty(hard_data)
    rt_hard = hard_data.responseTime;
    mean_rt_hard = mean(rt_hard, 'omitnan');
    std_rt_hard = std(rt_hard, 'omitnan');
    upper_bound_hard = mean_rt_hard + 2 * std_rt_hard;
    lower_bound_hard = mean_rt_hard - 2 * std_rt_hard;

    % Identify outlier rows for Hard task
    outlier_rows_hard = rt_hard < lower_bound_hard | rt_hard > upper_bound_hard;

    % Replace outliers with NaN in the original table
    indices_hard = find(responseallData.responseTaskEase == 2);
    responseallData.responseTime(indices_hard(outlier_rows_hard)) = NaN;

    fprintf('Outliers (2 SDs from mean) replaced with NaN for responseTaskEase == 2.\n');
else
    fprintf('No data found for responseTaskEase == 2.\n');
end

% --- Save the updated 'responseallData' table ---
writetable(responseallData, 'new_cleaned_responseallData.csv');
disp("Cleaned 'responseallData' saved to 'newcleaned_responseallData.csv' (outliers as NaN).");


