% 02.01.2025
% By Elena Cesnaite, University of Münster
%
% This code was created to prepare data for the linear models,
% we would like to predict the ERP amplitude of the SME as a function of
% the number of times a picture was remembered
clear all, close all

% Load toolboxes
addpath \toolboxes\eeglab2023.1\
eeglab

addpath \toolboxes\fieldtrip-master\
ft_defaults

dataDir = '/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outlier
data([14,31]) = []

load('./Output/channel_labels')

% GA ERP of three presentations
for ii = 1:length(data)

    disp(['- - - - Processing subject .... ', num2str(ii), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(ii).name, 'filepath', dataDir);

    % first presentation of pictures and their stimulus ids
    indx_1st_press  = [EEG.event.presentation_no]==1 & [EEG.event.max_presentations] == 3;

    % find all 2nd and 3rd presentations that were correct
    indx_no_1st_press_cor  = [EEG.event.presentation_no] ~= 1 & [EEG.event.ReportCorrect] == 1;

    %correctly remembered stim index 2nd and 3rd presentations
    cor_rem_stim_indx_no_1st = [EEG.event(indx_no_1st_press_cor).stimulus_idx];

    % check if there were pictures that appeared only twice over the
    % experiment but was intended to appear three times
    all_repeated_stimuli = [EEG.event(ismember([EEG.event.stimulus_idx], cor_rem_stim_indx_no_1st')).stimulus_idx]

    [all_num_occur,all_stm_indx_num_occur] = groupcounts(all_repeated_stimuli'); %"GC" are the counts of the corresponding element values in "GR"
    %[all_num_occur,all_stm_indx_num_occur]
    stim_exclude = all_stm_indx_num_occur(find(all_num_occur==2));
    indx_exclude = ismember(cor_rem_stim_indx_no_1st, stim_exclude);
    cor_rem_stim_indx_no_1st(indx_exclude) = []

    %count the number of occurances of stimulus indx: remembered once or
    %twice
    [num_occur,stm_indx_num_occur] = groupcounts(cor_rem_stim_indx_no_1st'); %"GC" are the counts of the corresponding element values in "GR"
    %[num_occur,stm_indx_num_occur]

    %split stimulus index that were correctly recognized once and twice
    stim_indx_rec_once = stm_indx_num_occur(num_occur == 1)
    stim_indx_rec_twice = stm_indx_num_occur(num_occur == 2)

    indx_sme_once = [EEG.event.presentation_no]==1 & ismember([EEG.event.stimulus_idx], stim_indx_rec_once');

    EEG_subseq_cor_once = pop_select(EEG, 'trial', find(indx_sme_once))

    indx_sme_twice = [EEG.event.presentation_no]==1 & ismember([EEG.event.stimulus_idx], stim_indx_rec_twice');

    EEG_subseq_cor_twice = pop_select(EEG, 'trial', find(indx_sme_twice))

    % first presentation that were not remembered
    indx_no_sme = [EEG.event.presentation_no]==1 & [EEG.event.max_presentations]==3 & ~ismember([EEG.event.stimulus_idx], [stim_indx_rec_once;stim_indx_rec_twice]);

    EEG_forgotten_all = pop_select(EEG, 'trial', find(indx_no_sme))

    %% Find average lag for once and twice remembered stimuli
    indx_lag_once = [EEG.event.presentation_no] ~= 1 & ismember([EEG.event.stimulus_idx],stim_indx_rec_once);
    avg_lag_once = mean([EEG.event(indx_lag_once).last_presentation]);

    indx_lag_twice = [EEG.event.presentation_no] ~= 1 & ismember([EEG.event.stimulus_idx],stim_indx_rec_twice);
    avg_lag_twice = mean([EEG.event(indx_lag_twice).last_presentation]);

    stim_indx_forgot = [EEG.event(indx_no_sme).stimulus_idx];
    indx_lag_forgot = [EEG.event.presentation_no] ~= 1 & ismember([EEG.event.stimulus_idx],stim_indx_forgot);
    avg_lag_forgot = mean([EEG.event(indx_lag_forgot).last_presentation]);

    % intersect(find(indx_sme_twice),find(indx_no_sme))
    % average epochs for each response type
    for res = 1:3
        if res == 1
            trial_data = EEG_subseq_cor_once.data;
            avg_lag = avg_lag_once;
        elseif res == 2
            trial_data = EEG_subseq_cor_twice.data;
            avg_lag = avg_lag_twice;
        else
            trial_data = EEG_forgotten_all.data;
            avg_lag = avg_lag_forgot;
        end

        trial_avg = double(nanmean(trial_data, 3)); %mean over trials
        %    plot(EEG.times, lag_avg(38,:)), hold on
        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = trial_avg;%
        fttmp.time      = EEG.times;% 
        fttmp.label     = labels_cell% 
        fttmp.dimord    = 'chan_time';
        fttmp.avg_lag = avg_lag;

        allsubjdat{res,ii} = fttmp;
        clearvars trial_avg fttmp trial_data avg_lag
    end
    clearvars -except data dataDir ii allsubjdat  labels_cell TMP
end
save('.\Output\allsubjdat_SME_sbj_LM','allsubjdat')

%% Take average over a time window for Fz and Pz electrodes
% create an empty matrix
mat_out = []; %
n = 1
for pp = 1:31
    
    %time indx
    indx_time_fs = allsubjdat{pp}.time >=300 & allsubjdat{pp}.time < 550;
    indx_time_ps = allsubjdat{pp}.time >=550;

    %channel indx
    indx_fs = find(ismember(allsubjdat{pp}.label, {'Fz','F1', 'F2', 'AFz'}));
    indx_ps = find(ismember(allsubjdat{pp}.label, {'Pz', 'P1', 'P2', 'CPz'})); %'Pz', 'P1', 'P2', 'CPz'; 'PO7', 'PO3', 'PO8', 'PO4'

    for rem = 1:3%remembered once, twice, none
        mat_out(n,1) = pp; % subject ID
        sbj_data = allsubjdat{rem,pp}.avg;  % subject GA ERP for remembered once, twice, or none conditions

        % average for those channels in those time windows
        avg_Fz = mean(mean(sbj_data(indx_fs,indx_time_fs)));% avg erp at frontal for one trial
        avg_P = mean(mean(sbj_data(indx_ps,indx_time_ps)));% avg erp at Parietal electrodes for one trial

        mat_out(n,2) = avg_Fz;
        mat_out(n,3) = avg_P;

        %average lag
        mat_out(n,5) = allsubjdat{rem,pp}.avg_lag;
        n = n+1;
        clearvars sbj_data avg_Fz avg_P
    end
end
mat_out(:,4) = repmat([1,2,0]',31,1);
save('mat_out_SEM_subj_level','mat_out')

T_lm = array2table(mat_out);
T_lm.Properties.VariableNames = {'subjID', 'Fz', 'Ps', 'num_correct', 'avg_lag'};
min(T_lm.avg_lag)
writetable(T_lm, 'subj_level_SEM_CORENATS_hemisphere_parietal.csv', 'Delimiter',',')



