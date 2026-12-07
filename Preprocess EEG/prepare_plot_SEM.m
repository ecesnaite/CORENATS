% 02.01.2025
% By Elena Cesnaite, University of Münster
% This code was created to visualise the subsequent memory effect

clear all, close all

% Load toolboxes
addpath /toolboxes/eeglab2023.1/
eeglab

addpath /toolboxes/fieldtrip-master/
ft_defaults

dataDir = '/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outlier
data([14,31],:) = []

% GA ERP of three presentations
num_pics_remembered = nan(32,3) 

for ii = 1:length(data)

    disp(['- - - - Processing subject .... ', num2str(ii), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(ii).name, 'filepath', dataDir);
    
    labels_cell = {EEG.chanlocs.labels};

    %indx of a first presentation
    indx_1st_press  = [EEG.event.presentation_no]==1;

    % find all 2nd and 3rd presentations
    indx_no_1st_press_cor  = [EEG.event.presentation_no] ~= 1 & [EEG.event.ReportCorrect] == 1;

    %correctly remembered stim index 2nd and 3rd presentations
    cor_rem_stim_indx_no_1st = [EEG.event(indx_no_1st_press_cor).stimulus_idx];

    %count the number of occurances of stimulus indx: remembered once or
    %twice
    [num_occur,stm_indx_num_occur] = groupcounts(cor_rem_stim_indx_no_1st') %"GC" are the counts of the corresponding element values in "GR"
    [num_occur,stm_indx_num_occur]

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

    % count how many pictures were remembered once or twice
    num_pics_remembered(ii,:) = [length(find(indx_sme_once)),length(find(indx_sme_twice)),length(find(indx_no_sme))];

    % average epochs for each response type
    for res = 1:3
        if res == 1
            trial_data = EEG_subseq_cor_once.data;
        elseif res == 2
            trial_data = EEG_subseq_cor_twice.data;
        else
            trial_data = EEG_forgotten_all.data;

        end
        lag_avg = double(mean(trial_data, 3));
        %    plot(EEG.times, lag_avg(38,:)), hold on
        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = lag_avg;%
        fttmp.time      = EEG.times;% epoch window % start and end of the epoch in milliseconds (e.g., [-100, 1000])
        fttmp.label     = labels_cell% or only important channels{'PO7', 'CP1', 'P3', 'Cz', 'Pz', 'Fz',  'F1',  'FC3' , 'F2'};
        fttmp.dimord    = 'chan_time';

        allsubjdat{res,ii} = fttmp;
        clearvars lag_avg fttmp

    end
    clearvars -except data dataDir ii allsubjdat presentation num_pics_remembered
end

%% average across participants %%

%  average across subsequent memory effects for the GA ERP
%allsubjdat(:,14) =[]

allgrpdat_once = ft_timelockgrandaverage([], allsubjdat{1,:}); % gg here are different lag conditions if you creat one for loop for all 5 lags to loop over
allgrpdat_twice = ft_timelockgrandaverage([], allsubjdat{2,:}); % gg here are different lag conditions if you creat one for loop for all 5 lags to loop over
allgrpdat_never = ft_timelockgrandaverage([], allsubjdat{3,:}); % gg here are different lag conditions if you creat one for loop for all 5 lags to loop over

save(['SEM_rem_once',date],'allgrpdat_once')
save(['SEM_rem_twice',date],'allgrpdat_twice')
save(['SEM_rem_never',date],'allgrpdat_never')


%% -------------- PLOT subsequent memory of the 2nd presentation ---------------%
% General setup
load('./Output/SEM_rem_once05-Feb-2025.mat')
load('./Output/SEM_rem_twice05-Feb-2025.mat')
load('./Output/SEM_rem_never05-Feb-2025.mat')
load('./Output/channel_labels')


channel_label = {'Pz', 'P1', 'P2', 'CPz'}%{'Fz','F1', 'F2', 'AFz'}%{'PO7', 'PO3', 'PO8', 'PO4'}: 'Pz', 'P1', 'P2', 'CPz'
indx_chan = find(ismember(labels_cell, channel_label));

% save tables for plotting in R
T_sem_parietal = array2table([allgrpdat_never.time',mean(allgrpdat_never.avg(indx_chan,:))',mean(allgrpdat_once.avg(indx_chan,:))',...
    mean(allgrpdat_twice.avg(indx_chan,:))'],'VariableNames', {'time', 'never','once','twice'})
writetable(T_sem_parietal,'./Output/SEM_parietal_centroparietal.csv','Delimiter',',')

