% 02.01.2025
% By Elena Cesnaite, University of Münster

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


    % average epochs for each presentation
    for res = 1:3
        if res == 1
            trial_data = EEG_pres1.data;
        elseif res == 2
            trial_data = EEG_pres2.data;
        else
            trial_data = EEG_pres3.data;
        end

        lag_avg = double(mean(trial_data, 3));

        %  Create a Fieldtrip structure for each participant
        fttmp = [];
        fttmp.avg       = lag_avg;%
        fttmp.time      = EEG.times;% epoch window % start and end of the epoch in milliseconds (e.g., [-100, 1000])
        fttmp.label     = labels_cell% or only important channels{'PO7', 'CP1', 'P3', 'Cz', 'Pz', 'Fz',  'F1',  'FC3' , 'F2'};
        fttmp.dimord    = 'chan_time';

        allsubjdat{res,ii} = fttmp;
        clearvars lag_avg fttmp  

    end

    clearvars -except data dataDir ii allsubjdat TMP labels_cell
end

save('Presentation_ERP_LM','allsubjdat')

%% average across participants %% 
for res = 1:3
    allgrpdat.(['present_',num2str(res)]) = ft_timelockgrandaverage([], allsubjdat{res,:});  
end

% save to plot with R
T = array2table([allgrpdat.present_1.time',mean(allgrpdat.present_1.avg(indx_chan,:))',mean(allgrpdat.present_2.avg(indx_chan,:))',...
    mean(allgrpdat.present_3.avg(indx_chan,:))'],'VariableNames', {'time', 'first','second','third'})
writetable(T,'./Output/ERP_present_parietal.csv','Delimiter',',')





