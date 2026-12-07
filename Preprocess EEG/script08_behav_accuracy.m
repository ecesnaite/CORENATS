% 02.03.2025
% By Elena Cesnaite, University of Münster
% Save accuracy measure accross different presentations and lag conditions

clear all, close all
saveDir= '/Corenats/2024/Matlab code/'

% Load toolboxes
addpath /toolboxes/eeglab2023.1/
eeglab

dataDir = '/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outliers
data([14,31],:) = []

%% Loop top store data for all participants together
%arrays to store data
 all_correct_answers=[]
 all_repetitions = [];
 all_RT = [];

for i = 1:length(data)
   disp(['- - - - Processing subject .... ', num2str(i), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(i).name, 'filepath', dataDir);

     my_events = EEG.event % copy the original event structure to a new variable

    field_names_keep = {'type', 'trial_no','stimulus_idx', 'presentation_no','ReportCorrect','RT', 'last_presentation'}  % index which names will be relevant for your Master thesis
    all_names = fieldnames(my_events) %get all column names inside
    named_rm = all_names(~ismember(all_names,field_names_keep)) % index all the names that will not be used by us
    my_events = rmfield(my_events,named_rm) % remove these names in the copied structure


    indx_first = [my_events.presentation_no]==1
    indx_second = [my_events.presentation_no]==2
    indx_third = [my_events.presentation_no]==3

    answers_all = [my_events.ReportCorrect]
    correct_pc_first = nansum(answers_all(indx_first))/length(answers_all(indx_first))*100 % percentage correct first presentations
    correct_pc_second = nansum(answers_all(indx_second))/length(answers_all(indx_second))*100 % percentage correct second presentations
    correct_pc_third = nansum(answers_all(indx_third))/length(answers_all(indx_third))*100 % percentage correct third presentations

    accuracy_plot(i,1) = correct_pc_first
    accuracy_plot(i,2) = correct_pc_second
    accuracy_plot(i,3) = correct_pc_third

    % ------------- Second plot for lags --------------- %
    repetitions_all = [my_events.last_presentation]
    
    %second repetition
    second_repetitions = repetitions_all(find(indx_second))  %all repetitions second all presentation
    response_and_repetition_second = [answers_all(indx_second)' second_repetitions']
    [values,~,all_repeat] = unique(second_repetitions)
    %response_and_repetition_second = [response_and_repetition_second all_repeat]

    all_repetitions_second = accumarray(all_repeat,1)
    lags= [10, 16,24,38,60]
    for l = 1:5
        lag_plot_second(i,l) = nansum(response_and_repetition_second(response_and_repetition_second(:,2)==lags(l)),1)/all_repetitions_second(l)*100
    end
    
    %third repetition

    third_repetitions = repetitions_all(find(indx_third))  %all repetitions third all presentation
    response_and_repetition_third = [answers_all(indx_third)' third_repetitions']  %all answers for the fird repetition and the number of pictures

    [values_third,~,all_repeat_third] = unique(third_repetitions)

    all_repetitions_third = accumarray(all_repeat_third,1)
    for l = 1:5
        lag_plot_third(i,l) = nansum(response_and_repetition_third(response_and_repetition_third(:,2)==lags(l)),1)/all_repetitions_third(l)*100
    end

    clearvars -except accuracy_plot dataDir DataPath i lag_plot_second lag_plot_third data dataDir
end


%save

T1 = array2table(accuracy_plot)
T2 = array2table(lag_plot_second)
T3 = array2table(lag_plot_third)

writetable(T1, 'Accuracy_presentations.csv','Delimiter',',')
writetable(T2,'Accuracy_lag_2nd.csv','Delimiter',',')
writetable(T3,'Accuracy_lag_3rd.csv','Delimiter',',')