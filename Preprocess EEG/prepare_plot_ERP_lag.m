% 02.01.2025
% By Elena Cesnaite, University of Münster
%
% This code was created to plot GA ERP for the 5 lag conditions

clear all, close all

% Load toolboxes
addpath /ecesnait/toolboxes/eeglab2023.1/
eeglab

addpath /ecesnait/toolboxes/fieldtrip-master/
ft_defaults


dataDir = '/ecesnait/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outlier
data([14,31],:) = []

labels_cell = {TMP.chanlocs.labels};

% GA ERP of five lags
lags = [0, 10, 16, 24, 38, 60]
for ii = 1:length(data)

    disp(['- - - - Processing subject .... ', num2str(ii), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(ii).name, 'filepath', dataDir);

    % find indices of correct trials all presentations for each lag
    for l = 1:length(lags)
        indx_cor_lag = [EEG.event.last_presentation]== lags(l) & [EEG.event.ReportCorrect]==1;

        % cut data into those trials
        EEG_lag = pop_select(EEG, 'trial', find(indx_cor_lag));
 
        % average epochs for each presentation
        lag_avg = double(mean(EEG_lag.data, 3));

        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = lag_avg;%
        fttmp.time      = EEG.times;% epoch window % start and end of the epoch in milliseconds (e.g., [-100, 1000])
        fttmp.label     = labels_cell% or only important channels{'PO7', 'CP1', 'P3', 'Cz', 'Pz', 'Fz',  'F1',  'FC3' , 'F2'};
        fttmp.dimord    = 'chan_time';

        allsubjdat{l,ii} = fttmp;
        clearvars lag_avg fttmp EEG_lag indx_cor_lag

    end

    clearvars -except data dataDir ii allsubjdat lags TMP labels_cell
end

save('Lag_ERP_LM_new','allsubjdat')

%% Average across lags %%

%  average across subsequent memory effects for the GA ERP
load('./Output/Lag_ERP_LM_new.mat')
allsubjdat(:,14) = []
for res = 1:6
    allgrpdat.(['present_',num2str(res)]) = ft_timelockgrandaverage([], allsubjdat{res,:});
end


%% -------------- Save for plotting ---------------%
% General setup
load('./Output/channel_labels')

channel_label = {'Pz', 'P1', 'P2', 'CPz'}%{'Fz','F1', 'F2', 'AFz'}% 'PO7', 'PO3', 'PO8', 'PO4'; 'Pz', 'P1', 'P2', 'CPz'
indx_chan = find(ismember(labels_cell, channel_label))

% prepare tables for R plotting
time = allgrpdat.present_1.time;
lag_1 = mean(allgrpdat.present_1.avg(indx_chan,:));
lag_2 = mean(allgrpdat.present_2.avg(indx_chan,:));
lag_3 = mean(allgrpdat.present_3.avg(indx_chan,:));
lag_4 = mean(allgrpdat.present_4.avg(indx_chan,:));
lag_5 = mean(allgrpdat.present_5.avg(indx_chan,:));
lag_6 = mean(allgrpdat.present_6.avg(indx_chan,:));

T = array2table([time', lag_1',lag_2', lag_3', lag_4', lag_5',lag_6'], 'VariableNames',...
    {'time','lag_0','lag_1','lag_2', 'lag_3', 'lag_4', 'lag_5'})
writetable(T,'./Output/ERP_lag_parietal.csv','Delimiter',',')




