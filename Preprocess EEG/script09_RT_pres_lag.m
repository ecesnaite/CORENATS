% 19.02.2025
% By Elena Cesnaite, University of Münster
% Calculate reaction times for different conditions

clear all, close all

saveDir= '/Corenats/2024/Matlab code/'

% Load toolboxes
addpath /toolboxes/eeglab2023.1/%
eeglab

dataDir = '/Corenats/2024/Data/Epoched common ref/'
data = dir([dataDir, '*set'])

% remove outlier. The second outlier is removed in the code
% Predict_RT_repetition_lags.R

data(31) = []

for ii = 1:length(data)

    disp(['- - - - Processing subject .... ', num2str(ii), ' - - - - '] )

    %Import EEG data.
    EEG = pop_loadset('filename', data(ii).name, 'filepath', dataDir);

    % find correct  trials for each presentation and average across them
    for pres = 1:3
        indx_pres_cor_pres  = [EEG.event.ReportCorrect]==1 & [EEG.event.presentation_no] == pres;
        EEG_cor = pop_select(EEG, 'trial', find(indx_pres_cor_pres));

        all_RT_pres = [EEG_cor.event.RT];
        indx_out = find(all_RT_pres>5) % exclude everything that is more than 5 seconds
        all_RT_pres(indx_out) = [];

        mean_RT = mean(all_RT_pres); % in seconds
        RT_pres(pres,ii) = mean_RT;
        clearvars   mean_RT EEG_cor indx_pres_cor_pres indx_out all_RT_pres
    end

    % find correct  trials for each lag and average across them
    indx_lag = [0,10,16,24,38,60]
    pres = [2,3];
    for lag = 1:6
        if lag ==1
            indx_pres_cor_lag  = [EEG.event.ReportCorrect]==1 & [EEG.event.last_presentation] == indx_lag(lag);
            EEG_lag = pop_select(EEG, 'trial', find(indx_pres_cor_lag));

            all_RT_lag = [EEG_lag.event.RT];
            indx_out_lag = find(all_RT_lag>5) % exclude everything that is more than 5seconds
            all_RT_lag(indx_out_lag) = [];

            mean_RT_lag = mean(all_RT_lag); % in seconds

            RT_lag_second(lag,ii) = mean_RT_lag;
            RT_lag_third(lag,ii) = mean_RT_lag;

        else
            for p = 1:2 %for presentaiton 2 and 3 separately
                indx_pres_cor_lag  = [EEG.event.presentation_no]==pres(p) & [EEG.event.ReportCorrect]==1 & [EEG.event.last_presentation] == indx_lag(lag);
                EEG_lag = pop_select(EEG, 'trial', find(indx_pres_cor_lag));

                all_RT_lag = [EEG_lag.event.RT];
                indx_out_lag = find(all_RT_lag>5) % exclude everything that is more than 5seconds
                all_RT_lag(indx_out_lag) = [];

                mean_RT_lag = mean(all_RT_lag); % in seconds
                if p==1
                    RT_lag_second(lag,ii) = mean_RT_lag;
                else
                    RT_lag_third(lag,ii) = mean_RT_lag;
                end
            end

        end
        clearvars mean_RT_lag  EEG_lag indx_pres_cor_lag all_RT_lag indx_out_lag
    end
    clearvars EEG
end

% save data
RT_pres = RT_pres'
T1 = array2table(RT_pres)
writetable(T1,'RT_num_pres.csv','Delimiter',',')

RT_lag_second = RT_lag_second'
T2 = array2table(RT_lag_second)
writetable(T2,'RT_lag_pres_2.csv','Delimiter',',')

RT_lag_third = RT_lag_third'
T3 = array2table(RT_lag_third)
writetable(T3,'RT_lag_pres_3.csv','Delimiter',',')
