% 02.01.2025
% By Elena Cesnaite, University of Münster
%

clear all, close all
saveDir = '\Corenats\2024\Matlab code\Figures\'

% Load toolboxes
addpath \toolboxes\eeglab2023.1\
eeglab

addpath \toolboxes\fieldtrip-master\
ft_defaults
load('/toolboxes/fieldtrip-master/template/neighbours/biosemi64_neighb.mat');

dataDir = '/ecesnait/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outlier
data([14,31],:) = []

%save('channel_labels','labels_cell')
load('./Output/channel_labels')

% GA ERP of three presentations
for ii = 1:length(data)

    disp(['- - - - Processing subject .... ', num2str(ii), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(ii).name, 'filepath', dataDir);

    % are the labesl matching?
    [indx_ch,pl_ch] = ismember({EEG.chanlocs.labels}, labels_cell);
    if ~issorted(pl_ch) %|| sum(indx_ch)~=64
        error('Inspect: something wrong with channels')
    end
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

    indx_time_1 = EEG.times >=300 & EEG.times < 550;
    indx_time_2 = EEG.times >= 550;

    % intersect(find(indx_sme_twice),find(indx_no_sme))
    % average epochs for each response type
    for res = 1:3
        if res == 1
            trial_data = EEG_subseq_cor_once.data(:,indx_time_1,:);
        elseif res == 2
            trial_data = EEG_subseq_cor_twice.data(:,indx_time_1,:);
        else
            trial_data = EEG_forgotten_all.data(:,indx_time_1,:);
        end

        trial_avg = double(nanmean(trial_data, 3)); %mean over trials
        %    plot(EEG.times, lag_avg(38,:)), hold on
        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = trial_avg;%
        fttmp.time      = EEG.times(indx_time_1);% epoch window % start and end of the epoch in milliseconds (e.g., [-100, 1000])
        fttmp.label     = {EEG.chanlocs.labels}% or only important channels{'PO7', 'CP1', 'P3', 'Cz', 'Pz', 'Fz',  'F1',  'FC3' , 'F2'};
        fttmp.dimord    = 'chan_time';

        allsubjdat{res,ii} = fttmp;
        clearvars trial_avg fttmp trial_data avg_lag
    end
    clearvars -except data dataDir ii allsubjdat  labels_cell TMP
end
    
save('allsubjdat_SME_FN400','allsubjdat')

%% Take average over a time window for Fz and Pz electrodes
load('.\Output\allsubjdat_SME_FN400.mat')

EEG = pop_loadset('filename', data(1).name, 'filepath', dataDir);

allgrpdat_first = ft_timelockgrandaverage([], allsubjdat{1,:}); % remembered once
allgrpdat_second= ft_timelockgrandaverage([], allsubjdat{2,:}); % remembered twice
allgrpdat_third = ft_timelockgrandaverage([], allsubjdat{3,:}); % forgotten

EEGtest = EEG
EEGtest.data = allgrpdat_second.avg;
EEGtest.times = allgrpdat_second.time;

% Difference wave
diff_once =  mean(allgrpdat_first.avg') - mean(allgrpdat_third.avg')
diff_once_twice =   mean(allgrpdat_second.avg')- mean(allgrpdat_third.avg')
T = array2table([diff_once',diff_once_twice'], 'VariableNames',{'once_never','twice_never'})
writetable(T,'SEM_difference_FN400_topo.csv','Delimiter',',')

