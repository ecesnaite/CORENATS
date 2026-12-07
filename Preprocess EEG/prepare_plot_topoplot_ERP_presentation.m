% 02.01.2025
% By Elena Cesnaite, University of Münster
%

clear all, close all
saveDir = '\Corenats\2024\Matlab code\Figures\'

% Load toolboxes
addpath /toolboxes/eeglab2023.1/

eeglab

addpath /toolboxes/fieldtrip-master/

ft_defaults
load('/toolboxes/fieldtrip-master/template/neighbours/biosemi64_neighb.mat');

dataDir = '/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outlier
data([14,31],:) = []

%save('channel_labels','labels_cell')
load('./Output/channel_labels')

labels_cell = {TMP.chanlocs.labels};

% GA ERP of three presentations
for ii = 1:length(data)

  disp(['- - - - Processing subject .... ', num2str(ii), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(ii).name, 'filepath', dataDir);
    
    % find indices of correct trials all presentations
    indx_pres_cor_1  = [EEG.event.presentation_no]== 1 & [EEG.event.ReportCorrect]==1;
    indx_pres_cor_2  = [EEG.event.presentation_no]== 2 & [EEG.event.ReportCorrect]==1;
    indx_pres_cor_3  = [EEG.event.presentation_no]== 3 & [EEG.event.ReportCorrect]==1;

    % cut data into those trials
    EEG_pres1 = pop_select(EEG, 'trial', find(indx_pres_cor_1));
    EEG_pres2 = pop_select(EEG, 'trial', find(indx_pres_cor_2));
    EEG_pres3 = pop_select(EEG, 'trial', find(indx_pres_cor_3));

    indx_time_1 = EEG.times >=300 & EEG.times < 550;
    indx_time_2 = EEG.times >= 550;

    % average epochs for each presentation
    for res = 1:3
        if res == 1
            trial_data = EEG_pres1.data(:,indx_time_2,:);%ch x time x epoch
        elseif res == 2
            trial_data = EEG_pres2.data(:,indx_time_2,:);
        else
            trial_data = EEG_pres3.data(:,indx_time_2,:);
        end

        lag_avg = double(mean(trial_data, 3));% mean over epochs

        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = lag_avg;%
        fttmp.time      = EEG.times(indx_time_2);% epoch window % start and end of the epoch in milliseconds (e.g., [-100, 1000])
        fttmp.label     = labels_cell% or only important channels{'PO7', 'CP1', 'P3', 'Cz', 'Pz', 'Fz',  'F1',  'FC3' , 'F2'};
        fttmp.dimord    = 'chan_time';

        allsubjdat{res,ii} = fttmp;
        clearvars lag_avg fttmp  

    end

    clearvars -except data dataDir ii allsubjdat TMP labels_cell
end
    
save('./Output/allsubjdat_ERP_LPE','allsubjdat')

%% Take average over a time window for Fz and Pz electrodes
load('./Output/allsubjdat_ERP_LPE.mat')

allgrpdat_first = ft_timelockgrandaverage([], allsubjdat{1,:}); % 
allgrpdat_second= ft_timelockgrandaverage([], allsubjdat{2,:}); % 
allgrpdat_third = ft_timelockgrandaverage([], allsubjdat{3,:}); % 


% Difference wave
diff_once = mean(allgrpdat_second.avg') - mean(allgrpdat_first.avg') 
diff_once_twice = mean(allgrpdat_third.avg') - mean(allgrpdat_first.avg') 
T = array2table([diff_once',diff_once_twice'], 'VariableNames',{'second_first','third_first'})
writetable(T,'./Output/ERP_difference_LPE_topo.csv','Delimiter',',')

