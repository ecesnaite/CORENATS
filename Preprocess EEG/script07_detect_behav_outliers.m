%to close everything, Clear Workspace and Command Window
close all; clearvars;

addpath /toolboxes/eeglab2023.1/
eeglab

% load EEGLAB (addpath to the location of the folder and call eeglab)
dataDir = '/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

%% Loop top store data for all patients together, complete Dataset with 3rd repetition
%arrays to store data
 all_correct_answers=[]
 all_repetitions = [];
 all_RT = [];

for i = 1:length(data)

    disp(['- - - - Processing subject .... ', num2str(i), ' - - - - '] )

    EEG = pop_loadset('filename', data(i).name,'filepath', dataDir);

     % Extract relevant data
    my_events = EEG.event; % copy the original event structure to a new variable

    field_names_keep = {'type', 'trial_no','stimulus_idx', 'presentation_no','ReportCorrect','RT', 'last_presentation'};  % index which names will be relevant for your Master thesis
    all_names = fieldnames(my_events); %get all column names inside
    named_rm = all_names(~ismember(all_names,field_names_keep)) ;% index all the names that will not be used by us
    my_events = rmfield(my_events,named_rm); % remove these names in the copied structure


    indx_first = [my_events.presentation_no]==1;
    indx_second = [my_events.presentation_no]==2;
    indx_third = [my_events.presentation_no]==3;

    answers_all = [my_events.ReportCorrect]
    correct_pc_first = nansum(answers_all(indx_first))/length(answers_all(indx_first))*100; % percentage correct first presentations
    correct_pc_second = nansum(answers_all(indx_second))/length(answers_all(indx_second))*100; % percentage correct second presentations
    correct_pc_third = nansum(answers_all(indx_third))/length(answers_all(indx_third))*100; % percentage correct third presentations

    accuracy_plot(i,1) = correct_pc_first;
    accuracy_plot(i,2) = correct_pc_second;
    accuracy_plot(i,3) = correct_pc_third;


    clearvars -except accuracy_plot_niko dataDir DataPath i  data
end

save('accuracy_plot', 'accuracy_plot')

% mean across 3 presentations
% Subject 31 has poor performance: first presentation - 53.7%, second -
% 46,6%, third - 51.9%
mean(mean(accuracy_plot))-3*std(mean(accuracy_plot,2)) %49.5%

figure, boxplot(accuracy_plot, 'Labels',{'1st', '2nd', '3rd'}), ylabel('Accuracy(%)'), xlabel('Presentation'), set(gca,'FontSize',13)
saveas(gcf,'Plot_accuracy_1.png')
close all






         