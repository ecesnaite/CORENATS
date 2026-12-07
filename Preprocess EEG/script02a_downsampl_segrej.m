%% Set preferences, configuration and load list of subjects.
clear; clc; close all
restoredefaultpath
%add path to my fucntion directory
 addpath('');
cfg = get_cfg;
eeglab 

%% ------------------------------------------------------------------------
% **Important**: these variables determine which data files are used as
% input and output.
suffix_in  = 'beforeICA';
suffix_out = 'beforeICA_AR';
do_overwrite = true;% if files in the output folder can be overwritten

% ------------------------------------------------------------------------
% ------------------------------------------------------------------------
% Set variables for data quality check and prepare matrices
check_quality_plot = 1;
rec_length = [];
nevent = numel(cfg.epoch.trig_target); %number of trigger types
events(:,1) = cfg.epoch.trig_target; %here we will store the number of occuraces for each trigger
disp(['Will check data for triggers: ', num2str(cfg.epoch.trig_target)])
% ------------------------------------------------------------------------

subjects = get_list_of_subjects(cfg.dir, do_overwrite, suffix_in, suffix_out);

%% load sets again and do the rest
for isub = 1:length(subjects)

%  Import filtered datasets EEG data.
     EEG = pop_loadset('filename', subjects(isub).name, 'filepath', subjects(isub).folder);
   
    % --------------------------------------------------------------
    % Downsample data if required. IMPORTANT: use resampling only after
    % importing the eye tracking data, or else the ET data will not be in
    % sync with EEG data.
    % --------------------------------------------------------------
    EEG = func_import_downsample(EEG, cfg.prep);

    % ----------------------------------------------------------
    % Artifact rejection. Mark bad data segments and reject them.
    % ----------------------------------------------------------
    pop_eegplot(EEG,1,1,1)
    uiwait() 
    % loop waits until i close the artifact window
    % --------------------------------------------------------------
    % Save the new EEG file in EEGLAB format.
    % --------------------------------------------------------------
    if ~exist(subjects(isub).outdir, 'dir')
        mkdir(subjects(isub).outdir)
    end

% save set 
    EEG = func_saveset(EEG, subjects(isub));

    % --------------------------------------------------------------
    % Create variables that will be used to inspect data quality.
%     % --------------------------------------------------------------
% 
%     % Length of recoding in minutes for each subject
%     rec_length(isub)=size(EEG.data,2)/EEG.srate/60;
% 
%     %count occurances of the events
%     for k = 1:nevent
%         events(k,isub+1) = sum([EEG.event.type]==cfg.epoch.trig_target(k));
%     end

end

% %% Create a report %%
% % --------------------------------------------------------------
% 
% % If the qualitycheck folder  doesn't exist, we create it 
% 
% if ~exist(cfg.dir.qualitycheck, 'dir')
%     mkdir(cfg.dir.qualitycheck)
% end
% 
% fileID = fopen([cfg.dir.qualitycheck, 'project_report.txt'],'a+'); 
% fprintf(fileID,'\n %s',datestr(datetime),'report from script01_import ', ['Data directory: ',cfg.dir.main],...
%     ['Processed subjects: ', strjoin({subjects.name}, ', ')], ['New reference (yes/no): ', num2str(cfg.prep.do_rereference)],...
%     ['Reference channel: ', EEG.chanlocs(cfg.prep.reref_chan).labels]);
% fclose(fileID);
% 
% % ------------------------------------------------------------------------
% % Makes data quality plots based on the collected info on the sample
% % ------------------------------------------------------------------------%%
% 
% if check_quality_plot
%     get_quality_check(subjects, rec_length, events, cfg)% if the folder data -> quality doesn't exist, the code creates it
% end
% 
% 
% 
% 
