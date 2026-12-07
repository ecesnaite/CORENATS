% script 03
% The script calculates ICA weigths only
clear; clc; close all
%%
%add path to my function directory
addpath('');
cfg = get_cfg;
eeglab

% ------------------------------------------------------------------------
% **Important**: these variables determine which data files are used as
% input and output. 
suffix_in  = 'beforeICA_AR_BC';
suffix_out = 'ica_weights_1hp';
do_overwrite = true;
% ------------------------------------------------------------------------

subjects = get_list_of_subjects(cfg.dir, do_overwrite, suffix_in, suffix_out);

for isub = 1:length(subjects) 
    
    % --------------------------------------------------------------
    % Load the dataset.
    % --------------------------------------------------------------
    EEG = pop_loadset('filename', subjects(isub).name, 'filepath', subjects(isub).folder);
   
    % --------------------------------------------------------------
    % If requested, perform ICA on strongly HP filtered data ==> more
    % stable results. We make a backup of the original data. We'll only
    % save the ICA weights produced with the hp-filtered data.
    % --------------------------------------------------------------
    
    if cfg.ica.do_ICA_hp_filter % at this point it should be False (before the first ICA run)
        
        nonhpEEG = EEG;
        switch(cfg.ica.hp_ICA_filter_type)
            case('butterworth')
                EEG  = pop_basicfilter( EEG, cfg.chans.EEGchans, ...
                    'Cutoff',  cfg.ica.hp_ICA_filter_limit, ...
                    'Design', 'butter', 'Filter', 'highpass', 'Order',  2 );
        end
    end
    
    % --------------------------------------------------------------
    % Run ICA.
    % --------------------------------------------------------------
    
    % Remove channels that were used to calculate VEOG and HEG
    
    indx_eye_chan = find(ismember({EEG.chanlocs.labels}, {'Afp9','Afp10','IO1', 'IO2'}))
    EEG = pop_select(EEG, 'nochannel', indx_eye_chan)

    % ICA gets confused if channels have large offsets. One way to get rid
    % of those is a strong HP filter. 
    % Now the script runs on all EEG channels (to control for the excluded ones)

    if cfg.ica.ica_ncomps == 0 % without PCA reduction on all EEG channels included in the data
        [EEG, com] = pop_runica(EEG, 'icatype', 'runica', ...
            'extended', 1, ...
            'chanind', [1:EEG.nbchan]);
    else % with PCA reduction
        [EEG, com] = pop_runica(EEG, 'icatype', 'runica', ...
            'extended', 1, ...
            'chanind', [1:EEG.nbchan]);
    end
    
    % --------------------------------------------------------------
    % If ICA was run on HP filtered data, copy weights + sphere to
    % original, unfiltered data.
    % --------------------------------------------------------------
    if cfg.ica.do_ICA_hp_filter
        nonhpEEG.icaweights  = EEG.icaweights;
        nonhpEEG.icasphere   = EEG.icasphere;
        nonhpEEG.icachansind = EEG.icachansind;
        EEG = nonhpEEG;
        EEG = eeg_checkset(EEG); %let EEGLAB re-compute EEG.icaact & EEG.icawinv
    end
    
    % --------------------------------------------------------------
    % Save data.
    % --------------------------------------------------------------

    EEG = func_saveset(EEG, subjects(isub));

end

% disp('Done.')

%%
disp(EEG.data(g.chanind))