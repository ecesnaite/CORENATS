% 02.01.2025
% By Elena Cesnaite, University of Münster
%
% This code was created to prepare data for the linear models, where
% we would like to predict the ERP amplitude of different presentation and
% lag conditions in frontal and parietal electrodes.

clear all, close all

% Load toolboxes
addpath /toolboxes/eeglab2023.1/
eeglab


dataDir = '/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outlier based on accuracy
data([14,31]) = []

%save('channel_labels','labels_cell')
load('./Output/channel_labels')
chan_stand = labels_cell;
clear labels_cell

% GA ERP of three presentations and six lag conditions
for ii =1:length(data)

    disp(['- - - - Processing subject .... ', num2str(ii), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(ii).name, 'filepath', dataDir);

    labels_cell = {EEG.chanlocs.labels};

    % find correct  trials for each presentation and average across them
    for pres = 1:3
        indx_pres_cor_pres  = [EEG.event.ReportCorrect]==1 & [EEG.event.presentation_no] == pres;
        EEG_cor = pop_select(EEG, 'trial', find(indx_pres_cor_pres));

        %average across epochs
        trial_data = EEG_cor.data;
        trial_avg = double(nanmean(trial_data, 3)); %mean over trials

        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = trial_avg;%
        fttmp.time      = EEG.times;% epoch window 
        fttmp.label     = labels_cell% or only important channels{'PO7', 'CP1', 'P3', 'Cz', 'Pz', 'Fz',  'F1',  'FC3' , 'F2'};
        fttmp.dimord    = 'chan_time';

        allsubjdat{pres,ii} = fttmp;
        clearvars trial_avg fttmp trial_data EEG_cor indx_pres_cor_pres
    end

    % find correct  trials for each lag and average across them
    indx_lag = [0,10,16,24,38,60]
    for lag = 1:6
        indx_pres_cor_lag  = [EEG.event.ReportCorrect]==1 & [EEG.event.last_presentation] == indx_lag(lag);
        EEG_lag = pop_select(EEG, 'trial', find(indx_pres_cor_lag));

        %average across epochs
        trial_data = EEG_lag.data;
        trial_avg = double(nanmean(trial_data, 3)); %mean over trials

        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = trial_avg;%
        fttmp.time      = EEG.times;% epoch window % start and end of the epoch in milliseconds (e.g., [-100, 1000])
        fttmp.label     = labels_cell% or only important channels{'PO7', 'CP1', 'P3', 'Cz', 'Pz', 'Fz',  'F1',  'FC3' , 'F2'};
        fttmp.dimord    = 'chan_time';

        allsubjdat_lag{lag,ii} = fttmp;
        clearvars trial_avg fttmp trial_data EEG_lag indx_pres_cor_lag
    end
    clearvars EEG
end


%% Take average over a time window for frontal and parietal electrodes
% create an empty matrix
mat_pres = []; 
mat_lag = [];
n = 1
m=1
for pp = 1:31
    
    %time indx
    indx_time_fs = allsubjdat{pp}.time >=300 & allsubjdat{pp}.time < 550;
    indx_time_ps = allsubjdat{pp}.time >=550;

    %channel indx
    indx_fs = find(ismember(allsubjdat{pp}.label, {'Fz','F1', 'F2', 'AFz'}));
    indx_ps = find(ismember(allsubjdat{pp}.label, {'Pz', 'P1', 'P2', 'CPz'}));

    for pres = 1:3 %correct presentation
        mat_pres(n,1) = pp; % subject ID
        sbj_data = allsubjdat{pres,pp}.avg;  % subject GA ERP for 1st second or third presentation

        % average for those channels in those time windows
        avg_Fz = mean(nanmean(sbj_data(indx_fs,indx_time_fs)));% avg erp at frontal electrodes
        avg_P = mean(nanmean(sbj_data(indx_ps,indx_time_ps)));% avg erp at parietal electrodes 

        mat_pres(n,2) = avg_Fz;
        mat_pres(n,3) = avg_P;
        mat_pres(n,4) = pres;
        %average lag
        n = n+1;
        clearvars sbj_data avg_Fz avg_P
    end
  
     for lag = 1:6 %correct presentation
        mat_lag(m,1) = pp; % subject ID
        sbj_data_lag = allsubjdat_lag{lag,pp}.avg;  % subject GA ERP for different lags

        % average for those channels in those time windows
        avg_Fz_lag = mean(nanmean(sbj_data_lag(indx_fs,indx_time_fs)));% avg erp at Fz for one trial
        avg_P_lag = mean(nanmean(sbj_data_lag(indx_ps,indx_time_ps)));% avg erp at P electrodes for one trial

        mat_lag(m,2) = avg_Fz_lag;
        mat_lag(m,3) = avg_P_lag;
        mat_lag(m,4) = lag;

        %average lag
        m = m+1;
        clearvars sbj_data_lag avg_Fz_lag avg_P_lag
    end
end

% save data
T_lm = array2table(mat_pres);
T_lm.Properties.VariableNames = {'subjID', 'Fz', 'Ps', 'presentation'};

writetable(T_lm, './Output/subj_level_GA_ERP_presentation.csv', 'Delimiter',',')


T_lm_lag = array2table(mat_lag);
T_lm_lag.Properties.VariableNames = {'subjID', 'Fz', 'Ps', 'lag'};
writetable(T_lm_lag, './Output/subj_level_GA_ERP_lag.csv', 'Delimiter',',')

